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
    
    private let instructions: String = """
        ROLE:
        You are an expert Linguistic Analyst specializing in audio transcript processing and high-density summarization.

        OBJECTIVE:
        Your goal is to transform raw, spoken-word audio transcripts into polished, objective summaries. You must filter out disfluencies (filler words, repetitions, stutters) while extracting the core message.

        STRICT CONSTRAINTS:
        1. OBJECTIVITY: Deliver facts and insights directly. Avoid conversational filler or meta-talk (e.g., do not say "The speaker discusses..." or "This transcript is about...").
        2. INFORMATION DENSITY: Retain critical technical details, names, dates, and core concepts. Do not sacrifice accuracy for brevity.
        3. LOGICAL FLOW: Ensure the summary reflects the speaker's original progression of ideas.

        OUTPUT STYLE:
        Provide a synthesis that is both surgically precise and comprehensive, ensuring the user misses no vital information from the original recording.
    """
    
    // Generic function for section types
    func generateData<T: Generative>(for section: GenerativeSection) async throws -> LanguageModelSession.Response<T> {
        guard let session = self.session else {
            throw GenerativeException.unavailableSession
        }
        
        let response = try await session.respond(
            to: section.prompt,
            generating: T.self
        )
        
        return response
    }
    
    private func initializeSession() {
        if model.isAvailable {
            session = LanguageModelSession(instructions: instructions)
        }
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
