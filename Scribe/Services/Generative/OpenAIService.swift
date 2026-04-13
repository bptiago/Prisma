//
//  OpenAIService.swift
//  Scribe
//
//  Created by Tiago Prestes on 12/04/26.
//

import Foundation
import OpenAI

class OpenAIService: GenerativeServicing {
    private let client: OpenAI
    private let model: Model
    // SAVE WHEN IT CONSOLIDATES SUMMARY SO FOCUS FUNCTION CAN AVOID NEW PROCESSING
    private var consolidatedSummaries: [String] = []

    init() {
        guard let key = readPlistDict(for: "secrets", in: "OPENAI_API_KEY") else {
            fatalError("Missing API key")
        }
        self.client = OpenAI(apiToken: key)
        self.model = .gpt5_mini
    }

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

    private func createConsolidationPrompt(summaries: [String], targetCount: Int) -> String {
        let joined = summaries.enumerated()
            .map { "[\($0 + 1)] \($1)" }
            .joined(separator: "\n\n")

        return """
        # Role
        You are an objective transcript scribe consolidating summaries.
        
        # Task
        Below are \(summaries.count) sequential summaries of a transcript. Merge them into exactly \(targetCount) dense paragraphs that together preserve the full narrative arc. Each paragraph should cover a roughly equal portion of the transcript in order.
        
        # Output Rules
        - Exactly \(targetCount) paragraphs, separated by a single blank line.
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

    func processTranscript(
        chunks: [String],
        sections: [GenerativeSection],
        targetConsolidatedCount: Int = 8
    ) async throws -> [GenerativeSection: String] {

        // TODO: IF THERE IS CONSOLIDATE CHUNKS SAVED, SKIP TO PHASE 2

        // Phase 1a: Sequential generic summarization (needs prior context)
        var genericSummaries: [String] = []
        for (index, chunk) in chunks.enumerated() {
            let prompt = createGenericPrompt(
                chunk: chunk,
                previousSummary: genericSummaries.last ?? ""
            )
            let response = try await sendChatRequest(prompt: prompt)
            NSLog("PHASE 1: summarized chunk %d of %d", index + 1, chunks.count)
            genericSummaries.append(response)
        }

        // Phase 1b: Consolidate down to target count (skip if already small enough)
        let consolidated: String
        if genericSummaries.count <= targetConsolidatedCount {
            consolidated = genericSummaries.joined(separator: "\n\n")
        } else {
            let consolidationPrompt = createConsolidationPrompt(
                summaries: genericSummaries,
                targetCount: targetConsolidatedCount
            )
            consolidated = try await sendChatRequest(prompt: consolidationPrompt)
            NSLog("PHASE 1: consolidated to %d paragraphs", targetConsolidatedCount)
        }

        // Phase 2: Parallel section processing
        let results = try await withThrowingTaskGroup(
            of: (GenerativeSection, String).self
        ) { group in
            for section in sections {
                group.addTask {
                    let prompt = await self.createSectionPrompt(
                        consolidatedSummary: consolidated,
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
