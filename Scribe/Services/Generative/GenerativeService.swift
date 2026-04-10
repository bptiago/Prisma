//
//  GenerativeService.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import Foundation
import FoundationModels

class GenerativeService {
    private var model = SystemLanguageModel.default
    
    var session: LanguageModelSession?
    var availability: SystemLanguageModel.Availability {
        // Important states: appleIntelligenceNotEnabled, modelNotReady
        model.availability
    }
    
    // SHOULD BE RECURSIVE AND RETURN A SINGLE SUMMARY
    func multisessionProcessing(for transcript: String, section: GenerativeSection) async throws -> String {
        guard model.isAvailable else {
            throw GenerativeException.modelIsNotAvailable
        }

        let chunks = chunkTranscript(transcript)
        var summaries: [String] = []

        for chunk in chunks {
            // Passing the section instructions into the prompt creator
            let prompt = createPrompt(
                chunk: chunk,
                previousSummary: summaries.last ?? "",
                section: section
            )

            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            summaries.append(response.content)
        }

        guard !summaries.isEmpty else {
            throw GenerativeException.emptyResponse
        }

        // Recursive condensation if we have multiple chunks
        if summaries.count > 1 {
            return try await multisessionProcessing(
                for: summaries.joined(separator: " "),
                section: section
            )
        }

        return summaries.first ?? ""
    }

    private func createPrompt(
        chunk: String,
        previousSummary: String,
        section: GenerativeSection
    ) -> String {
        var prompt = """
            Role: Professional Objective Scribe.
            
            Core Instructions:
            \(section.prompt)
            
            Context: You are summarizing a transcript segment. 
            """

        if !previousSummary.isEmpty {
            prompt += "\nPrevious context captured: \(previousSummary)"
        }

        prompt += """
            \nTask: Extract information strictly relevant to the instructions above from the New Transcript Segment.
            
            Constraints: 
            1. Output must be a single, high-density paragraph.
            2. Do not use conversational filler or introductory phrases like "In this segment, the transcript's segment, etc."
            3. If the segment contains no relevant info for this specific section, return a brief transitionary summary.
            4. Do not make explicit mentions to the segment's title at the beginning of the text, like "post-meeting requirements:" 
            
            New Transcript Segment: 
            \(chunk)
            """

        return prompt
    }

    private func chunkTranscript(_ text: String, maxCharacters: Int = 1000) -> [String] {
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
}

enum GenerativeSection {
    case primarySection
    case secundarySection
    case tertiarySection
    case promptedSection(subject: String)
    case keyword

    var title: String {
        return switch self {
        case .primarySection:
            "Context"
        case .secundarySection:
            "Decisions"
        case .tertiarySection:
            "Next Steps"
        case .promptedSection:
            "Focus"
        case .keyword:
            "Keyword"
        }

    }

    var prompt: String {
        switch self {
        case .primarySection:
            return """
            MACRO ANALYSIS:
            Classify the nature of this transcript. Identify the specific category of interaction (e.g., Sprint Planning, Usability Test, Stakeholder Review, General Meeting). 
            Define the primary objective of the recorded session and the high-level milestones discussed.
            """
        case .secundarySection:
            return """
            SITUATIONAL DEPTH:
            Extract the primary topics discussed. Highlight significant outliers, such as critical feedback, unexpected insights, or points of intense debate. 
            Synthesize the general sentiment regarding the main objectives.
            """
        case .tertiarySection:
            return """
            ACTIONABLE OUTCOMES:
            Identify all post-meeting requirements. List agreed-upon tasks, pending resolutions, and specific follow-up contacts mentioned. 
            Detail any deadlines or milestones established for the next session.
            Identify speakers by name or role only when they contribute a key decision or unique data point.
            """
        case .promptedSection(let subject):
            return """
            TARGETED INQUIRY:
            Provide a focused, high-density paragraph specifically regarding: "\(subject)". 
            Extract all relevant details, technical mentions, and conclusions from the transcript related strictly to this subject.
            """
        case .keyword:
            return """
            CORE CLASSIFICATION:
            Provide a concise, high-level label (maximum 3 words) that identifies the specific nature or genre of this transcript. 
            Examples: "User Interview", "Sprint Review", "Technical Deep-Dive", "Sales Discovery", "Design Critique".
            Return ONLY the label without punctuation or introductory text.
            """
        }
    }
}
