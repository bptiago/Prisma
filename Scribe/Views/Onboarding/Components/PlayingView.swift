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

    @State private var cardsShown: Int = 0
    @State private var showButton: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

            if cardsShown == 0 {
                Text(verbatim: "Oiê! esse é o Prisma, o objetivo é de ajudarmos a filtramos melhor conversas, testes e reuniões, o próximo passo é você usar ele de verdade!")
                    .font(.body.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.textSecondary)
            }

            ZStack(alignment: .bottom) {
                if cardsShown >= 1 {
                    OnboardingCard(
                        positionState: positionFor(card: 1),
                        title: "Contexto",
                        description: "Apresentação do Prisma, e seu objetivo de filtrar conversas dentro de transcrições"
                    )
                    .stackStyle(for: positionFor(card: 1), reduceMotion: reduceMotion)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: cardsShown)
                    .transition(cardTransition)
                }
                if cardsShown >= 2 {
                    OnboardingCard(
                        positionState: positionFor(card: 2),
                        title: "Decisões",
                        description: "É para ser utilizado no contexto de conversas, testes e reuniões."
                    )
                    .stackStyle(for: positionFor(card: 2), reduceMotion: reduceMotion)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: cardsShown)
                    .transition(cardTransition)
                }
                if cardsShown >= 3 {
                    OnboardingCard(
                        positionState: .front,
                        title: "Próximos Passos",
                        description: "Use o Prisma e torne sua gestão de informações mais fácil!"
                    )
                    .stackStyle(for: .front, reduceMotion: reduceMotion)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: cardsShown)
                    .transition(cardTransition)
                }
            }
            .task {
                await runCardSequence()
            }

            if showButton {
                RoundedButton(label: "Próximo", action: onFinish)
                    .transition(cardTransition)
            }
        }
        .padding(Padding.lg)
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
        let intervalBetweenAnimations: Double = 3

        try? await Task.sleep(for: .seconds(intervalBetweenAnimations))
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 1 }
        try? await Task.sleep(for: .seconds(intervalBetweenAnimations))
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 2 }
        try? await Task.sleep(for: .seconds(intervalBetweenAnimations))
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { cardsShown = 3 }
        try? await Task.sleep(for: .seconds(intervalBetweenAnimations))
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
