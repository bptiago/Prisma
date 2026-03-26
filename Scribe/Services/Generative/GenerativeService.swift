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
    
    // Generic function for section types
    func generateData<T: Generative>(with text: String, for section: GenerativeSection) async throws -> LanguageModelSession.Response<T> {
        guard let session = self.session else {
            NSLog("LanguageModelSession is not available")
            throw GenerativeException.sessionIsNotAvailable
        }
        
        let finalPrompt = """
            TASK:
            \(section.prompt)
            
            TRANSCRIPT TO ANALYZE:
            \"\"\"
            \(text)
            \"\"\"
            
            INSTRUCTION:
            Extract the information from the transcript above according to the TASK. 
            Ensure the output strictly follows the required schema.
        """
        
        let response = try await session.respond(
            to: finalPrompt,
            generating: T.self
        )
        
        return response
    }
    
    func multisessionProcessing(for transcript: String) async throws -> String {
        guard model.isAvailable else {
            throw GenerativeException.modelIsNotAvailable
        }
        
        let chunks = chunkTranscript(transcript)
        var previousSummary: String = ""
        
        print(chunks.count)
        print("transcript: \(transcript)")
        
        // MARK: THE LAST CHUNK SHOULD ASK FOR THE SUM OF ALL SUMMARIES INTO ONE PARAGRAPH
        for chunk in chunks {
            let prompt = createPrompt(
                chunk: chunk,
                previousSummary: previousSummary
            )
            
            // Should insert instructions for each session later on, based on interest of the summary
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            previousSummary = response.content
            NSLog("Current summary: \(response.content)")
        }
        
        if previousSummary.isEmpty {
            throw GenerativeException.emptyResponse
        }
        
        return previousSummary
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
    
    private func createPrompt(chunk: String, previousSummary: String) -> String {
        var prompt = """
                Role: Professional Objective Scribe.
                Context: You are summarizing a long audio transcript in sections. If there is a 'Previous summary' section in this prompt, account that as context to produce the next summary.
            """
        
        if !previousSummary.isEmpty {
            NSLog("Previous summary: \(previousSummary)")
            prompt += """
                    Previous summarization: \(previousSummary)
                """
        }
        
        prompt += """
                Task: Summarize the New Transcript Segment provided below.
                Constraints: 
                1. Integrate the new information with the context of the Previous Summary, if it exists, to provide a cohesive update.
                2. The output must be exactly one paragraph and at most 5 lines long.
                3. Maintain an objective, neutral tone; focus on new facts, decisions, or data.
                4. Exclude all filler words, emotional tangents, or conversational "fluff."
                5. Focus exclusively on key decisions, main arguments, or factual data points.
                6. Do not invent information; if the transcript is ambiguous, state the main topic generally.
                7. Identify speakers by name or role only when they contribute a key decision or unique data point.
                8. Avoid repeating what was already captured in the previous summary unless it is necessary for context.
            
                New Transcript Segment: 
                \(chunk)
            """
        
        return prompt
    }
}

enum GenerativeSection {
    case primarySection
    case secundarySection
    case goalsSection
    case promptedSection(subject: String)
    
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
        case .goalsSection:
            return """
            ACTIONABLE OUTCOMES:
            Identify all post-meeting requirements. List agreed-upon tasks, pending resolutions, and specific follow-up contacts mentioned. 
            Detail any deadlines or milestones established for the next session.
            """
        case .promptedSection(let subject):
            return """
            TARGETED INQUIRY:
            Provide a focused, high-density paragraph specifically regarding: "\(subject)". 
            Extract all relevant details, technical mentions, and conclusions from the transcript related strictly to this subject.
            """
        }
    }
}

//OLD INSTRUCTIONS
//"""
//        ROLE:
//        You are an expert Linguistic Analyst specializing in audio transcript processing and high-density summarization.
//    
//        OBJECTIVE:
//        Your goal is to transform raw, spoken-word audio transcripts into polished, objective summaries. You must filter out disfluencies (filler words, repetitions, stutters) while extracting the core message.
//    
//        STRICT CONSTRAINTS:
//        1. OBJECTIVITY: Deliver facts and insights directly. Avoid conversational filler or meta-talk (e.g., do not say "The speaker discusses..." or "This transcript is about...").
//        2. INFORMATION DENSITY: Retain critical technical details, names, dates, and core concepts. Do not sacrifice accuracy for brevity.
//        3. LOGICAL FLOW: Ensure the summary reflects the speaker's original progression of ideas.
//    
//        OUTPUT STYLE:
//        Provide a synthesis that is both surgically precise and comprehensive, ensuring the user misses no vital information from the original recording.
//"""
