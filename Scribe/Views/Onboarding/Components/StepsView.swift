//
//  StepsView.swift
//  Prisma
//
//  Created by Tiago Prestes on 14/05/26.
//

import SwiftUI

struct StepsView: View {
    @State private var count: Int = 0

    var body: some View {
        VStack(alignment: .center, spacing: Spacing.xl) {
            Image(.onboarding1)
                .frame(width: 300, height: 250)

            Text(verbatim: "Decodifique conversas.")
                .font(.title.bold())
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.center)

            Text(verbatim: "O Prisma transforma áudio em informação organizada")
                .font(.title3)
                .fontWeight(.regular)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: Spacing.md) {
                OnboardingChip(
                    label: "Resumo de Transcrições",
                    isActive: count == 0
                )
                OnboardingChip(
                    label: "Diferenciação de vozes",
                    isActive: count == 1
                )
                OnboardingChip(
                    label: "Hierarquia de pontos chave",
                    isActive: count == 2
                )
            }
            .animation(.easeInOut, value: count)
        }
        .padding(.horizontal, Padding.xl)
        .padding(.vertical, Padding.md)
    }
}

private struct OnboardingChip: View {
    let label: String
    var isActive: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 115)
            .fill(.gradientStart)
            .frame(height: 45)
            .overlay {
                if isActive {}
                RoundedRectangle(cornerRadius: 115)
                    .fill(.backgroundFill)
                    .offset(x: isActive ? 5 : 0)
            }
            .overlay(alignment: .center) {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(isActive ? .textPrimary : .secondary)
            }
    }
}

#Preview {
    StepsView()
}
