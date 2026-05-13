//
//  OpenAIService.swift
//  Scribe
//
//  Created by Tiago Prestes on 12/04/26.
//

import Foundation
import OpenAI

class OpenAIService {
    private let client: OpenAI
    private let model: Model

    private var consolidatedSummary: String = ""
    private let TARGET_PARAGRAPHS_COUNT: Int = 8

    private var outputLanguage: String {
        Locale.current.language.languageCode?.identifier == "pt" ? "Brazilian Portuguese" : "English"
    }

    init() {
        guard let key = readPlistDict(for: "secrets", in: "OPENAI_API_KEY") else {
            fatalError("Missing API key")
        }
        self.client = OpenAI(apiToken: key)
        self.model = .gpt5_mini
    }

    func processTranscript(
        chunks: [String],
        sections: [GenerativeSection],
    ) async throws -> [GenerativeSection: String] {

        if consolidatedSummary.isEmpty {
            // Sequential generic summarization
            let genericSummaries = try await createGenericSummaries(chunks)

            // Consolidate summaries down to target count
            try await setConsolidatedSummary(summaries: genericSummaries)
        }

        // Parallel section processing
        let results = try await withThrowingTaskGroup(
            of: (GenerativeSection, String).self
        ) { group in
            for section in sections {
                group.addTask { [weak self] in
                    try Task.checkCancellation()
                    guard let self else { return (section, "") }

                    let prompt = await self.createSectionPrompt(
                        consolidatedSummary: consolidatedSummary,
                        section: section
                    )
                    let response = try await self.sendChatRequest(prompt: prompt)
                    
                    NSLog("PHASE 2: completed section %@", String(describing: section))
                    return (section, response)
                }
            }

            var output: [GenerativeSection: String] = [:]
            for try await (section, summary) in group {
                output[section] = summary
            }
            return output
        }

        return results
    }

    func processSingleSection(text: String, section: GenerativeSection) async throws -> String {
        let chunks = chunkTranscript(text)
        let results = try await processTranscript(chunks: chunks, sections: [section])
        guard let result = results[section] else {
            throw GenerativeException.emptyResponse
        }
        return result
    }

    /// Chunks the transcript text to a manageable context size for the AI tool
    func chunkTranscript(_ text: String, maxCharacters: Int = 1000) -> [String] {
        var chunks: [String] = []
        var currentChunk = ""

        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { (sentence, _, _, _) in
            guard let sentence = sentence else { return }

            let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)

            if (currentChunk.count + trimmed.count) > maxCharacters {
                if !currentChunk.isEmpty {
                    chunks.append(currentChunk)
                    currentChunk = ""
                }

                if trimmed.count > maxCharacters {
                    chunks.append(trimmed)
                } else {
                    currentChunk = trimmed
                }
            } else {
                currentChunk += (currentChunk.isEmpty ? "" : " ") + trimmed
            }
        }

        if !currentChunk.isEmpty {
            chunks.append(currentChunk)
        }

        return chunks
    }

    /// Creates a generic summary for each chunk taken from the original transcript.
    /// The size is around seven sentences per summary
    private func createGenericSummaries(_ chunks: [String]) async throws -> [String] {
        var genericSummaries: [String] = []

        for (index, chunk) in chunks.enumerated() {
            try Task.checkCancellation()

            let prompt = createGenericPrompt(
                chunk: chunk,
                previousSummary: genericSummaries.last ?? ""
            )

            let response = try await sendChatRequest(prompt: prompt)
            genericSummaries.append(response)

            NSLog("PHASE 1: summarized chunk %d of %d", index + 1, chunks.count)
        }
        return genericSummaries
    }

    /// Creates a unified text from every summary generated from the chunk
    /// If the number of summaries is bigger than TARGET_PARAGRAPHS_COUNT, the summaries are reduced
    /// to exactly have TARGET_PARAGRAPHS_COUNT.
    private func setConsolidatedSummary(summaries: [String]) async throws {
        try Task.checkCancellation()

        if summaries.count <= TARGET_PARAGRAPHS_COUNT {
            consolidatedSummary = summaries.joined(separator: "\n\n")
        } else {
            let consolidationPrompt = createConsolidationPrompt(
                summaries: summaries,
            )
            consolidatedSummary = try await sendChatRequest(prompt: consolidationPrompt)

            NSLog("PHASE 1: consolidated to %d paragraphs", TARGET_PARAGRAPHS_COUNT)
        }
    }


    private func sendChatRequest(prompt: String) async throws -> String {
        let query = ChatQuery(
            messages: [.init(role: .developer, content: prompt)!],
            model: model,
        )

        let response = try await client.chats(query: query)
        guard let content = response.choices.first?.message.content else {
            throw GenerativeException.emptyResponse
        }

        return content
    }
}

/// Prompt generation implementations
extension OpenAIService {
    private func createGenericPrompt(chunk: String, previousSummary: String) -> String {
        var prompt = """
        # Role
        You are an objective transcript scribe. Read the transcript segment and write a short summary that captures what matters most.

        # Writing Style
        Write naturally, as if explaining to a colleague what was discussed. Use complete sentences connected by transitions — not compressed lists separated by semicolons or slashes. Prefer saying "and" or starting a new sentence over chaining clauses with ";" or "/".

        Silently skip anything unintelligible, garbled, or that looks like a placeholder (e.g. {REDACTED}, [inaudible]). Do not mention that you skipped it.
        """

        if !previousSummary.isEmpty {
            prompt += """

            # Prior Context
            This has already been captured from earlier segments. Use it only to avoid repeating the same information:
            \(previousSummary)
            """
        }

        prompt += """

        # Language
        Always write in \(outputLanguage).

        # Output Format
        One paragraph, at most 4 sentences. No headers, bullets, labels, or line breaks. Begin directly with substance — never with "In this segment" or "The transcript."

        # Transcript Segment
        \(chunk)
        """

        return prompt
    }

    private func createConsolidationPrompt(summaries: [String]) -> String {
        let joined = summaries.enumerated()
            .map { "[\($0 + 1)] \($1)" }
            .joined(separator: "\n\n")

        return """
        # Role
        You are an objective transcript scribe. Your job is to merge the summaries below into a single cohesive narrative.

        # Task
        The \(summaries.count) summaries below cover sequential parts of one transcript. Combine them into exactly \(TARGET_PARAGRAPHS_COUNT) paragraphs that together tell the full story from start to finish, with each paragraph covering a roughly equal portion.

        # Writing Style
        Write in natural, flowing prose. Each paragraph should read like a short narrative — sentences connected by transitions, not compressed lists joined by semicolons or slashes. Keep the chronological order and stay strictly factual.

        Silently omit any content that looks like a placeholder or is unintelligible (e.g. {REDACTED}, [inaudible]).

        # Language
        Always write in \(outputLanguage).

        # Output Format
        Exactly \(TARGET_PARAGRAPHS_COUNT) paragraphs separated by a blank line. Each paragraph should have at most 5 sentences. No headers, labels, or bullets.

        # Summaries
        \(joined)
        """
    }

    private func createSectionPrompt(
        consolidatedSummary: String,
        section: GenerativeSection
    ) -> String {
    """
    # Role
    You are an objective transcript scribe. Read the content below and extract only what is relevant to the analytical lens.

    # Analytical Lens
    \(section.prompt)

    # Writing Style
    Write naturally in 3 to 4 complete sentences. Each sentence should flow into the next using transitions — do not chain ideas with semicolons or separate concepts with slashes.

    Silently omit any unintelligible or placeholder content. Stay strictly factual and begin directly with substance, never with "In this segment" or "The content discusses."

    If nothing in the content is relevant to the lens, write a single sentence describing what the content actually covers.

    # Language
    Always write in \(outputLanguage).

    # Output Format
    One paragraph, 3 to 4 sentences. No headers, labels, field prefixes (like "Nature:" or "Objective:"), bullets, or line breaks.

    # Content
    \(consolidatedSummary)
    """
    }
}
