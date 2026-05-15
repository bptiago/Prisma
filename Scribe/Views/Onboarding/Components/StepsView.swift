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
        VStack(alignment: .center, spacing: Spacing.lg) {
            Image(.onboarding1)
                .resizable()
                .scaledToFit()
                .frame(width: 260, height: 200)
                .accessibilityHidden(true)
                .clipped()

            Text(String(localized: .onboardingStepsTitle))
                .font(.title.bold())
                .foregroundStyle(.onboardingAccent)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text(String(localized: .onboardingStepsSubtitle))
                .font(.title3)
                .fontWeight(.regular)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            VStack(spacing: Spacing.md) {
                OnboardingChip(label: String(localized: .onboardingStepsChipVoices), isActive: count == 0)
                OnboardingChip(label: String(localized: .onboardingStepsChipScript), isActive: count == 1)
                OnboardingChip(label: String(localized: .onboardingStepsChipSummary), isActive: count == 2)
            }
            .padding(.horizontal, 38)
            .frame(maxHeight: .infinity, alignment: .top)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(2))
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                        count = (count + 1) % 3
                    }
                }
            }
        }
    }
}

private struct OnboardingChip: View {
    let label: String
    var isActive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RoundedRectangle(cornerRadius: 115)
            .fill(.onboardingAccent)
            .frame(height: 45)
            .overlay {
                RoundedRectangle(cornerRadius: 115)
                    .fill(.backgroundFill)
                    .offset(x: isActive ? 5 : 0)
            }
            .overlay(alignment: .center) {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        isActive ? .textPrimary : .onboardingTextSecondary
                    )
            }
            .scaleEffect(reduceMotion ? 1.0 : (isActive ? 1.03 : 1.0))
            .opacity(reduceMotion ? (isActive ? 1.0 : 0.6) : 1.0)
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: isActive)
    }
}

#Preview {
    StepsView()
}
