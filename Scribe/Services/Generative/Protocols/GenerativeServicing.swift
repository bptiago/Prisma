//
//  GenerativeServicing.swift
//  Scribe
//
//  Created by Tiago Prestes on 12/04/26.
//

import Foundation

// There will be an adapter that will define which implementation to use
protocol GenerativeServicing {
    func processTranscript(
        chunks: [String],
        sections: [GenerativeSection],
        targetConsolidatedCount: Int
    ) async throws -> [GenerativeSection: String]
}

extension GenerativeServicing {
    func processTranscript(
        chunks: [String],
        sections: [GenerativeSection]
    ) async throws -> [GenerativeSection: String] {
        try await processTranscript(chunks: chunks, sections: sections, targetConsolidatedCount: 8)
    }

    func processSingleSection(
        text: String,
        section: GenerativeSection
    ) async throws -> String {
        let chunks = chunkTranscript(text)
        let results = try await processTranscript(chunks: chunks, sections: [section])
        guard let result = results[section] else {
            throw GenerativeException.emptyResponse
        }
        return result
    }

    func chunkTranscript(_ text: String, maxCharacters: Int = 1000) -> [String] {
        var chunks: [String] = []
        var currentChunk = ""
        
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { (sentence, _, _, _) in
            guard let sentence = sentence else { return }
            
            let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // If one single sentence is somehow bigger than maxCharacters,
            // we append the current chunk and then force-add the giant sentence.
            if (currentChunk.count + trimmed.count) > maxCharacters {
                if !currentChunk.isEmpty {
                    chunks.append(currentChunk)
                    currentChunk = "" // Reset completely
                }
                
                // If the single sentence is STILL bigger than max,
                // it becomes its own chunk immediately
                if trimmed.count > maxCharacters {
                    chunks.append(trimmed)
                } else {
                    currentChunk = trimmed
                }
            } else {
                // Normal behavior: append to current block
                currentChunk += (currentChunk.isEmpty ? "" : " ") + trimmed
            }
        }
        
        if !currentChunk.isEmpty {
            chunks.append(currentChunk)
        }
        
        return chunks
    }
    
    
    func createPrompt(
        chunk: String,
        previousSummary: String,
        section: GenerativeSection
    ) -> String {
        var prompt = """
        # Role
        You are an objective transcript scribe. Distill the transcript segment below into a single dense paragraph, filtered through the analytical lens.
        
        # Analytical Lens
        \(section.prompt)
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
        - One paragraph of flowing prose, at most 3 lines. No headers, labels, field prefixes ("Nature:", "Objective:"), bullets, or line breaks.
        - Connect ideas with natural transitions, not discrete segments.
        - Begin directly with substance. No "In this segment", "The transcript", etc.
        - Strictly factual. Do not infer motives or outcomes not present.
        - If nothing relevant to the lens, write one sentence noting what the segment does cover instead.
        
        # Transcript Segment
        \(chunk)
        """

        return prompt
    }
}
