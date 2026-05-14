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
    @State private var positionState: PositionState = .front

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


            Text(verbatim: "Oiê! esse é o Prisma, o objetivo é de ajudarmos a filtramos melhor conversas, testes e reuniões, o próximo passo é você usar ele de verdade!")
                .font(.body.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.textSecondary)

            VStack {
                OnboardingCard(
                    positionState: .front,
                    title: "Contexto",
                    description: "Apresentação do Prisma, e seu objetivo de filtrar conversas dentro de transcrições"
                )
                OnboardingCard(
                    positionState: .middle,
                    title: "Decisões",
                    description: "É para ser utilizado no contexto de conversas, testes e reuniões."
                )
                OnboardingCard(
                    positionState: .back,
                    title: "Próximos Passos",
                    description: "Use o Prisma agora de verdade!"
                )
            }

            RoundedButton(
                label: "Próximo",
                action: {
                })
        }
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
        return switch positionState {
        case .front: Color.gradientStart
        default: Color.textSecondary
        }
    }

    private var backgroundColor: Color {
        return switch positionState {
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
