//
//  SummaryViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

@Observable
class SummaryViewModel {
    private let generativeService: GenerativeService
    
    var focusPrompt: String = ""
    private(set) var coordinator: Coordinator?
    private(set) var isLoading = false
    private(set) var summaryItems: [SummaryItem] = []
    private(set) var chips: [ChipType] = []

    private(set) var transcriptModel: TranscriptModel?

    init(generativeService: GenerativeService = GenerativeService()) {
        self.generativeService = generativeService
    }

    func loadSummaries(from transcript: TranscriptModel) {
        setTranscriptModel(with: transcript)

        Task {
            isLoading = true
            defer { isLoading = false }

            do {
                let summaryItems = try await generateSummaries(
                    text: transcript.data.text
                )
                self.summaryItems = summaryItems

                let chips = try await generateChips(transcript: transcript)
                self.chips = chips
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
        async let contextProcess = generativeService.multisessionProcessing(
            for: text,
            section: .primarySection
        )
        async let decisionsProcess = generativeService.multisessionProcessing(
            for: text,
            section: .secundarySection
        )
        async let nextStepsProcess = generativeService.multisessionProcessing(
            for: text,
            section: .tertiarySection
        )

        let context = try await contextProcess
        let desicions = try await decisionsProcess
        let nextSteps = try await nextStepsProcess

        let summaryItems: [SummaryItem] = [
            .init(title: String(localized: .summaryPointsPrimary), text: context.description),
            .init(title: String(localized: .summaryPointsSecondary), text: desicions.description),
            .init(title: String(localized: .summaryPointsTertiary), text: nextSteps.description),
        ]
        return summaryItems
    }

    private func generateFocusedSummary(text: String, subject: String) async throws -> String {
        let focusedSummary = try await generativeService.multisessionProcessing(
            for: text,
            section: .promptedSection(subject: subject)
        )
        return focusedSummary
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
        let keyword = try await generativeService.multisessionProcessing(
            for: text,
            section: .keyword
        )
        return keyword
    }

    private func handleError(_ error: Error) {
        if let fileError = error as? FileException {
            presentError(with: fileError.message)
        } else if let scribeError = error as? ScribeException {
            presentError(with: scribeError.message)
        } else if let foundationError = error as? GenerativeException {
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
