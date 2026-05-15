//
//  OnboardingView.swift
//  Prisma
//
//  Created by Tiago Prestes on 14/05/26.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var currentPage: Int = 0
    @State private var playingViewResetTrigger: Int = 0
    @State private var playingViewStartTrigger: Int = 0

    var body: some View {
        ZStack {
            Image(.onboardingBackground)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            TabView(selection: $currentPage) {
                StepsView()
                    .onboardingCard(currentPage: currentPage, totalPages: 2)
                    .tag(0)
                PlayingView(onFinish: finishOnboarding, resetTrigger: playingViewResetTrigger, startTrigger: playingViewStartTrigger)
                    .onboardingCard(currentPage: currentPage, totalPages: 2)
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: currentPage) { oldValue, newValue in
                if oldValue == 1 && newValue != 1 {
                    playingViewResetTrigger += 1
                } else if newValue == 1 && oldValue != 1 {
                    playingViewStartTrigger += 1
                }
            }
        }
    }

    private func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            coordinator.changeRoot(to: .home)
        }
    }
}

private extension View {
    func onboardingCard(currentPage: Int, totalPages: Int) -> some View {
        self
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .background(Color(uiColor: .base))
            .clipShape(.rect(cornerRadius: 32))
            .overlay(alignment: .bottom) {
                PageIndicator(currentPage: currentPage, totalPages: totalPages)
                    .padding(.bottom, Padding.xl)
            }
            .padding(.horizontal, 36)
            .padding(.vertical, 90)
    }
}

private struct PageIndicator: View {
    let currentPage: Int
    let totalPages: Int

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<totalPages, id: \.self) { index in
                RoundedRectangle(cornerRadius: 100)
                    .fill(index == currentPage ? Color.textPrimary : Color.textSecondary.opacity(0.4))
                    .frame(width: index == currentPage ? 24 : 8, height: 8)
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentPage)
            }
        }
    }
}

#Preview {
    OnboardingView()
        .environment(Coordinator())
}
