//
//  SummaryViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

@Observable
class SummaryViewModel {
    private let generativeService: OpenAIService

    var isPaywallPresented: Bool = false
    var focusPrompt: String = ""
    private(set) var coordinator: Coordinator?
    private(set) var isLoading = false
    private(set) var summaryItems: [SummaryItem] = []
    private(set) var chips: [ChipType] = []

    private(set) var transcriptModel: TranscriptModel?

    init(generativeService: OpenAIService = OpenAIService()) {
        self.generativeService = generativeService
    }

    func loadSummaries(from transcript: TranscriptModel) async {
        setTranscriptModel(with: transcript)
        isLoading = true
        defer { isLoading = false }

        do {
            let summaryItems = try await generateSummaries(text: transcript.data.text)
            let chips = try await generateChips(transcript: transcript)
            self.summaryItems = summaryItems
            self.chips = chips
        } catch is CancellationError {
            NSLog("Summary loading cancelled")
        } catch {
            handleError(error)
        }
    }

    func loadFocusedSummary() async {
        guard !focusPrompt.isEmpty else { return }
        guard let transcriptText = transcriptModel?.data.text else { return }

        isLoading = true
        defer { isLoading = false }
        defer { clearPrompt() }

        do {
            let subject = focusPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
            let focusedSummary = try await generateFocusedSummary(
                text: transcriptText,
                subject: subject
            )
            summaryItems.append(
                .init(
                    title: String(localized: .summaryFocusedSectionTitle(subject)),
                    text: focusedSummary
                )
            )
        } catch is CancellationError {
            NSLog("Focused summary cancelled")
        } catch {
            handleError(error)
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
        let results = try await generativeService.processTranscript(
            chunks: chunks,
            sections: [.primarySection, .secundarySection, .tertiarySection]
        )

        let sections: [GenerativeSection] = [.primarySection, .secundarySection, .tertiarySection]
        let summaryItems: [SummaryItem] = sections.compactMap { section in
            guard let text = results[section] else { return nil }

            NSLog("GENERATED TEXT FOR SECTION \(section.title): \(text)")
            return SummaryItem(title: section.title, text: text)
        }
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

        let keyword = try await generativeService.processSingleSection(
            text: transcript.data.text,
            section: .keyword
        )
        let keywordChip = ChipType.keyword(keyword)

        let chips: [ChipType] = [
            speakersChip,
            durationChip,
            keywordChip
        ]
        return chips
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
