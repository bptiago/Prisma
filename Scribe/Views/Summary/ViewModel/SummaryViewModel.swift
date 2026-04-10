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
    private(set) var transcriptText: String?
    private(set) var isLoading = false
    private(set) var summaryItems: [SummaryItem] = []

    init(generativeService: GenerativeService = GenerativeService()) {
        self.generativeService = generativeService
    }

    func loadSummaries(text: String) {
        setTranscriptText(with: text)

        Task {
            isLoading = true
            defer { isLoading = false }

            do {
                let summaryItems = try await generateSummaries(text: text)
                self.summaryItems = summaryItems
            } catch {
                handleError(error)
            }
        }
    }

    func loadFocusedSummary() {
        guard !focusPrompt.isEmpty else { return }
        guard let transcriptText else { return }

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

    func setTranscriptText(with text: String) {
        self.transcriptText = text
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
