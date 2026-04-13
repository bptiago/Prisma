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

    func processTranscript(
        chunks: [String],
        sections: [GenerativeSection],
        targetConsolidatedCount: Int = 8
    ) async throws -> [GenerativeSection: String] {
        guard model.isAvailable else {
            throw GenerativeException.modelIsNotAvailable
        }

        // Phase 1a: Sequential generic summarization
        var genericSummaries: [String] = []
        for chunk in chunks {
            let prompt = createPrompt(
                chunk: chunk,
                previousSummary: genericSummaries.last ?? "",
                section: .primarySection
            )
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            genericSummaries.append(response.content)
        }

        guard !genericSummaries.isEmpty else {
            throw GenerativeException.emptyResponse
        }

        // Phase 1b: Consolidate if needed
        let consolidated: String
        if genericSummaries.count <= targetConsolidatedCount {
            consolidated = genericSummaries.joined(separator: "\n\n")
        } else {
            consolidated = genericSummaries.joined(separator: "\n\n")
        }

        // Phase 2: Process each section from the consolidated summary
        var results: [GenerativeSection: String] = [:]
        for section in sections {
            let prompt = createPrompt(
                chunk: consolidated,
                previousSummary: "",
                section: section
            )
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt)
            results[section] = response.content
        }

        return results
    }
}
