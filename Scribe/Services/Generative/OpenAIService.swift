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
        You are an objective transcript scribe. Distill the transcript segment below into a single dense paragraph capturing its essential content.
        """

        if !previousSummary.isEmpty {
            prompt += """
            
            # Prior Context
            Already captured from earlier segments — use to avoid redundancy, do not restate:
            \(previousSummary)
            """
        }

        prompt += """
        
        # Output Rules
        - One paragraph of flowing prose, at most 7 sentences. No headers, labels, field prefixes, bullets, or line breaks.
        - Capture topics, decisions, notable statements, and anything a later analysis might need.
        - Begin directly with substance. No "In this segment", "The transcript", etc.
        - Strictly factual. Do not infer motives or outcomes not present.
        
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
        You are an objective transcript scribe consolidating summaries.
        
        # Task
        Below are \(summaries.count) sequential summaries of a transcript. Merge them into exactly \(TARGET_PARAGRAPHS_COUNT) dense paragraphs that together preserve the full narrative arc. Each paragraph should cover a roughly equal portion of the transcript in order.
        
        # Output Rules
        - Exactly \(TARGET_PARAGRAPHS_COUNT) paragraphs, separated by a single blank line.
        - Each paragraph is flowing prose, at most 7 sentences, no headers or labels.
        - Preserve chronological order. Do not reorder events.
        - Strictly factual. Do not add interpretation.
        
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
    You are an objective transcript scribe. Distill the content below into a single dense paragraph, filtered through the analytical lens.
    
    # Analytical Lens
    \(section.prompt)
    
    # Output Rules
    - One paragraph of flowing prose, at most 7 sentences. No headers, labels, field prefixes ("Nature:", "Objective:"), bullets, or line breaks.
    - Connect ideas with natural transitions, not discrete segments.
    - Begin directly with substance. No "In this segment", "The transcript", etc.
    - Strictly factual. Do not infer motives or outcomes not present.
    - If nothing relevant to the lens, write one sentence noting what the content does cover instead.
    
    # Content
    \(consolidatedSummary)
    """
    }
}
