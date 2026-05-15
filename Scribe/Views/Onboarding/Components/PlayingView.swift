//
//  PlayingView.swift
//  Prisma
//
//  Created by Tiago Prestes on 14/05/26.
//

import SwiftUI

enum PositionState {
    case front
    case middle
    case back
    case hidden
}

struct PlayingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Coordinator.self) private var coordinator

    var onFinish: () -> Void = {}
    var resetTrigger: Int = 0
    var startTrigger: Int = 0

    @State private var audioVM = AudioPlayerViewModel()
    @State private var cardsShown: Int = 0
    @State private var showButton: Bool = false
    @State private var cardSequenceTask: Task<Void, Never>?
    @State private var progressTask: Task<Void, Never>?

    private let cardInterval: Double = 4
    private let firstCardDelay: Double = 1.5

    var body: some View {
        VStack(spacing: Spacing.xl) {
            VStack {
                Text(String(localized: .onboardingPlayingTitleLine1))
                    .foregroundStyle(.onboardingTextSecondary)
                Text(String(localized: .onboardingPlayingTitleLine2))
                    .fontWeight(.bold)
                    .foregroundStyle(.onboardingAccent)
            }
            .font(.title)
            .multilineTextAlignment(.center)

            VStack(spacing: Spacing.md) {
                OnboardingProgressPlayer(viewModel: audioVM)
                    .transition(.opacity)

                ZStack(alignment: .bottom) {
                    if cardsShown >= 1 {
                        OnboardingCard(
                            positionState: positionFor(card: 1),
                            title: String(localized: .onboardingPlayingCardContextTitle),
                            description: String(localized: .onboardingPlayingCardContextDescription)
                        )
                        .stackStyle(for: positionFor(card: 1), reduceMotion: reduceMotion)
                        .transition(cardTransition)
                    }
                    if cardsShown >= 2 {
                        OnboardingCard(
                            positionState: positionFor(card: 2),
                            title: String(localized: .onboardingPlayingCardDecisionsTitle),
                            description: String(localized: .onboardingPlayingCardDecisionsDescription)
                        )
                        .stackStyle(for: positionFor(card: 2), reduceMotion: reduceMotion)
                        .transition(cardTransition)
                    }
                    if cardsShown >= 3 {
                        OnboardingCard(
                            positionState: positionFor(card: 3),
                            title: String(localized: .onboardingPlayingCardNextstepsTitle),
                            description: String(localized: .onboardingPlayingCardNextstepsDescription)
                        )
                        .stackStyle(for: positionFor(card: 3), reduceMotion: reduceMotion)
                        .transition(cardTransition)
                    }

                    if cardsShown >= 4 {
                        OnboardingCard(
                            positionState: positionFor(card: 4),
                            title: String(localized: .onboardingPlayingCardFocusTitle),
                            description: String(localized: .onboardingPlayingCardFocusDescription)
                        )
                        .stackStyle(for: positionFor(card: 4), reduceMotion: reduceMotion)
                        .transition(cardTransition)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 150, alignment: .bottom)
            }
            .animation(.easeInOut, value: cardsShown)

            if showButton, coordinator.rootPage == .onboarding {
                OnboardingPrimaryButton(label: String(localized: .onboardingPlayingButtonLabel), action: onFinish)
                    .transition(cardTransition)
            }
        }
        .padding(Padding.lg)
        .onAppear {
            startPlayback()
        }
        .onChange(of: resetTrigger) { _, _ in
            resetState()
        }
        .onChange(of: startTrigger) { _, _ in
            startPlayback()
        }
        .onDisappear {
            cardSequenceTask?.cancel()
            progressTask?.cancel()
        }
    }

    private func resetState() {
        cardSequenceTask?.cancel()
        progressTask?.cancel()
        cardSequenceTask = nil
        progressTask = nil
        audioVM.isPlaying = false
        audioVM.progress = 0
        cardsShown = 0
        showButton = false
    }

    private func startPlayback() {
        guard cardsShown == 0, !audioVM.isPlaying else { return }
        audioVM.isPlaying = true

        let totalDuration = firstCardDelay + cardInterval * 4
        progressTask = Task { @MainActor in
            let startTime = Date.now
            while !Task.isCancelled {
                let elapsed = Date.now.timeIntervalSince(startTime)
                let progress = min(elapsed / totalDuration, 1.0)
                audioVM.progress = progress
                if progress >= 1.0 {
                    audioVM.isPlaying = false
                    return
                }
                try? await Task.sleep(for: .milliseconds(50))
            }
        }

        cardSequenceTask = Task { @MainActor in
            await runCardSequence()
        }
    }

    private func positionFor(card: Int) -> PositionState {
        switch cardsShown - card {
        case 0: .front
        case 1: .middle
        case 2: .back
        default: .hidden
        }
    }

    private var cardTransition: AnyTransition {
        reduceMotion ? .opacity : .scale(scale: 0.85).combined(with: .opacity)
    }

    private func runCardSequence() async {
        try? await Task.sleep(for: .seconds(firstCardDelay))
        if Task.isCancelled { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 1 }

        try? await Task.sleep(for: .seconds(cardInterval))
        if Task.isCancelled { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 2 }

        try? await Task.sleep(for: .seconds(cardInterval))
        if Task.isCancelled { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 3 }

        try? await Task.sleep(for: .seconds(cardInterval))
        if Task.isCancelled { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 4 }

        try? await Task.sleep(for: .seconds(cardInterval))
        if Task.isCancelled { return }
        withAnimation(.easeInOut(duration: 0.4)) { showButton = true }
    }
}

private extension View {
    func stackStyle(for position: PositionState, reduceMotion: Bool) -> some View {
        let scale: CGFloat = switch position {
        case .front: 1.0
        case .middle: reduceMotion ? 1.0 : 0.95
        case .back: reduceMotion ? 1.0 : 0.90
        case .hidden: reduceMotion ? 1.0 : 0.85
        }
        let bottomPadding: CGFloat = switch position {
        case .front: 0
        case .middle: reduceMotion ? 0 : 20
        case .back: reduceMotion ? 0 : 40
        case .hidden: reduceMotion ? 0 : 60
        }
        return self
            .scaleEffect(scale)
            .padding(.bottom, bottomPadding)
    }
}

private struct OnboardingProgressPlayer: View {
    @Bindable var viewModel: AudioPlayerViewModel
    private let cornerRadius: CGFloat = 100
    private let barHeight: CGFloat = 25

    private var progressText: String {
        "\(Int((viewModel.progress * 100).rounded()))%"
    }

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Text(progressText)
                .font(.callout.bold())
                .foregroundStyle(Color.onboardingAccent)
                .monospacedDigit()

            GeometryReader { geometry in
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.onboardingAccent)
                    .frame(
                        width: geometry.size.width * CGFloat(viewModel.progress),
                        height: barHeight
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: barHeight)
        }
        .padding(.horizontal, Padding.md)
        .padding(.vertical, Padding.sm)
        .background(Color.onboardingCardBackground)
        .clipShape(.rect(cornerRadius: cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color.onboardingCardStroke, lineWidth: 2)
        }
    }
}

private struct OnboardingPrimaryButton: View {
    var label: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.callout)
                .lineLimit(1)
                .foregroundColor(.textPrimaryInverted)
                .padding(.horizontal, Padding.md)
                .padding(.vertical, Padding.md)
                .frame(maxWidth: .infinity, alignment: .center)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .foregroundStyle(Color.onboardingAccent)
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    .onboardingAccent.opacity(0.3),
                                    lineWidth: 3
                                )
                        }
                )
        }
        .buttonStyle(.plain)
    }
}

private struct OnboardingCard: View {
    var positionState: PositionState
    var title: String
    var description: String

    private var opacity: CGFloat {
        switch positionState {
        case .front: 1
        case .middle: 0.5
        case .back: 0.3
        case .hidden: 0.15
        }
    }

    private var labelColor: Color {
        switch positionState {
        case .front: Color.onboardingAccent
        default: Color.onboardingTextSecondary
        }
    }

    private var backgroundColor: Color {
        switch positionState {
        case .front: Color.onboardingCardBackground
        default: Color.onboardingCardBackground
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(.body.bold())
                .foregroundStyle(labelColor)

            Text(description)
                .font(.body)
                .foregroundStyle(.onboardingTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(backgroundColor)
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(.onboardingCardStroke, lineWidth: 2)
        }
        .clipShape(.rect(cornerRadius: 24))
        .opacity(opacity)
    }
}

#Preview {
    let c = Coordinator()
    PlayingView()
        .environment(c)
}
