//
//  SummaryViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

@Observable
class SummaryViewModel {
    private let generativeService: GenerativeServicing

    var focusPrompt: String = ""
    private(set) var coordinator: Coordinator?
    private(set) var isLoading = false
    private(set) var summaryItems: [SummaryItem] = []
    private(set) var chips: [ChipType] = []

    private(set) var transcriptModel: TranscriptModel?

    init(generativeService: GenerativeServicing = OpenAIService()) {
        self.generativeService = generativeService
    }

    func loadSummaries(from transcript: TranscriptModel) {
        setTranscriptModel(with: transcript)

        Task {
            isLoading = true
            defer { isLoading = false }

            do {
                let chunks = generativeService.chunkTranscript(transcript.data.text)
                let results = try await generativeService.processTranscript(
                    chunks: chunks,
                    sections: [.primarySection, .secundarySection, .tertiarySection]
                )

                // TODO: CHANGE SUMMARYITEMS CREATION TO ENSURE CORRECT ORDER (CONTEXT, DECISIONS, NEXT STEPS)

                self.summaryItems = results.map { (key, value) in
                    SummaryItem(title: key.title, text: value)
                }

                // Single section convenience:
//                let keyword = try await generativeService.processSingleSection(
//                    text: transcript.data.text,
//                    section: .keyword
//                )
//                chips.append(.keyword(keyword))
            } catch {
                handleError(error)
            }
        }
    }

    func loadFocusedSummary() {
        guard !focusPrompt.isEmpty else { return }
        guard let transcriptText = transcriptModel?.data.text else { return }

        defer { clearPrompt() }

        Task {
            isLoading = true
            defer { isLoading = false }

            do {
                let subject = focusPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
                let focusedSummary = try await generateFocusedSummary(
                    text: transcriptText,
                    subject: subject
                )
                summaryItems.append(
                    .init(
                        title: String(localized: "Focused on \(subject)"),
                        text: focusedSummary
                    )
                )

                coordinator?.dismissOverlay()
            } catch {
                handleError(error)
            }
        }
    }

    func setCoordinator(with coordinator: Coordinator) {
        self.coordinator = coordinator
    }

    func setTranscriptModel(with transcript: TranscriptModel) {
        self.transcriptModel = transcript
    }

    private func generateSummaries(text: String) async throws -> [SummaryItem] {
        let chunks = generativeService.chunkTranscript(text)
        let sections: [GenerativeSection] = [.primarySection, .secundarySection, .tertiarySection]
        let results = try await generativeService.processTranscript(chunks: chunks, sections: sections)

        let summaryItems: [SummaryItem] = [
            .init(title: String(localized: .summaryPointsPrimary), text: results[.primarySection] ?? ""),
            .init(title: String(localized: .summaryPointsSecondary), text: results[.secundarySection] ?? ""),
            .init(title: String(localized: .summaryPointsTertiary), text: results[.tertiarySection] ?? ""),
        ]
        return summaryItems
    }

    private func generateFocusedSummary(text: String, subject: String) async throws -> String {
        try await generativeService.processSingleSection(
            text: text,
            section: .promptedSection(subject: subject)
        )
    }

    private func generateChips(transcript: TranscriptModel) async throws -> [ChipType] {
        let durationChip = ChipType.duration(transcript.file.duration)

        let uniqueSpeakers = Set(transcript.data.words.compactMap { $0.speakerId})
        let speakersChip = ChipType.people(uniqueSpeakers.count)

        let keyword = try await generateChipKeyword(text: transcript.data.text)
        let keywordChip = ChipType.keyword(keyword)

        let chips: [ChipType] = [
            speakersChip,
            durationChip,
            keywordChip
        ]
        return chips
    }

    private func generateChipKeyword(text: String) async throws -> String {
        try await generativeService.processSingleSection(
            text: text,
            section: .keyword
        )
    }

    private func handleError(_ error: Error) {
        if let foundationError = error as? GenerativeException {
            presentError(with: foundationError.message)
        } else {
            self.presentError(with: String(localized: .errorUnknownMessage))
        }
    }

    private func clearPrompt() {
        focusPrompt = ""
    }

    private func presentError(with message: String) {
        coordinator?.present(toast: .error(message))
    }
}
