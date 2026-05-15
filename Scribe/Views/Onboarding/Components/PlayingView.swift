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
}

struct PlayingView: View {
    var onFinish: () -> Void = {}
    var resetTrigger: Int = 0
    var startTrigger: Int = 0

    @State private var audioVM = AudioPlayerViewModel()
    @State private var cardsShown: Int = 0
    @State private var showButton: Bool = false
    @State private var cardSequenceTask: Task<Void, Never>?
    @State private var progressTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let cardInterval: Double = 3
    private let firstCardDelay: Double = 1.5

    var body: some View {
        VStack(spacing: Spacing.xl) {
            VStack {
                Text(verbatim: "Veja como o Prisma separa")
                    .foregroundStyle(.textSecondary)
                Text(verbatim: "o que importa.")
                    .fontWeight(.bold)
                    .foregroundStyle(.gradientStart)
            }
            .font(.title)
            .multilineTextAlignment(.center)

            AudioPlayer(viewModel: audioVM, customAction: startPlayback)
                .transition(.opacity)

            ZStack(alignment: .bottom) {
                if cardsShown >= 1 {
                    OnboardingCard(
                        positionState: positionFor(card: 1),
                        title: "Contexto",
                        description: "Apresentação do Prisma, e seu objetivo de filtrar conversas dentro de transcrições"
                    )
                    .stackStyle(for: positionFor(card: 1), reduceMotion: reduceMotion)
                    .transition(cardTransition)
                }
                if cardsShown >= 2 {
                    OnboardingCard(
                        positionState: positionFor(card: 2),
                        title: "Decisões",
                        description: "É para ser utilizado no contexto de conversas, testes e reuniões."
                    )
                    .stackStyle(for: positionFor(card: 2), reduceMotion: reduceMotion)
                    .transition(cardTransition)
                }
                if cardsShown >= 3 {
                    OnboardingCard(
                        positionState: .front,
                        title: "Próximos Passos",
                        description: "Use o Prisma e torne sua gestão de informações mais fácil!"
                    )
                    .stackStyle(for: .front, reduceMotion: reduceMotion)
                    .transition(cardTransition)
                }
            }
            .animation(.easeInOut, value: cardsShown)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .bottom)

            if showButton {
                RoundedButton(label: "Próximo", action: onFinish)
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

        let totalDuration = firstCardDelay + cardInterval * 2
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
        default: .back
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
        withAnimation(.easeInOut(duration: 0.4)) { showButton = true }
    }
}

private extension View {
    func stackStyle(for position: PositionState, reduceMotion: Bool) -> some View {
        let scale: CGFloat = switch position {
        case .front: 1.0
        case .middle: reduceMotion ? 1.0 : 0.95
        case .back: reduceMotion ? 1.0 : 0.90
        }
        let bottomPadding: CGFloat = switch position {
        case .front: 0
        case .middle: reduceMotion ? 0 : 20
        case .back: reduceMotion ? 0 : 40
        }
        return self
            .scaleEffect(scale)
            .padding(.bottom, bottomPadding)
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
        case .back: 0.2
        }
    }

    private var labelColor: Color {
        switch positionState {
        case .front: Color.gradientStart
        default: Color.textSecondary
        }
    }

    private var backgroundColor: Color {
        switch positionState {
        case .front: Color.base
        default: Color.backgroundFill
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(.body.bold())
                .foregroundStyle(labelColor)

            Text(description)
                .font(.body)
                .foregroundStyle(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(backgroundColor)
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(.borderFill, lineWidth: 2)
        }
        .clipShape(.rect(cornerRadius: 24))
        .opacity(opacity)
    }
}

#Preview {
    PlayingView()
}
