//
//  GenerativeService.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import Foundation
import FoundationModels

class FoundationService: GenerativeServicing {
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
}
