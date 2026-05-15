//
//  File.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//

import Foundation
import Combine
import SwiftUI

@Observable
final class Coordinator {
    
    var path = NavigationPath()
    var tab: Tab = .transcription
    private(set) var rootPage: Page
    private(set) var toast: Toast?

    init() {
        let hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        self.rootPage = hasSeenOnboarding ? .home : .onboarding
    }
    
    func push(_ page: Page) {
        path.append(page)
    }

    func present(toast: Toast) {
        Task { @MainActor in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                self.toast = toast
            }

            try? await Task.sleep(for: .seconds(3))
            dismissToast()
        }
    }

    func pop() {
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
    
    func changeRoot(to page: Page) {
        withAnimation(.default) {
            self.rootPage = page
        }
    }

    func dismissToast() {
        withAnimation(.easeInOut(duration: 0.5)) {
            self.toast = nil
        }
    }

    @ViewBuilder
    func buildToast(toast: Toast) -> some View {
        switch toast {
        case .success(let message):
            ToastView(
                type: toast,
                message: message
            )
        case .error(let message):
            ToastView(
                type: toast,
                message: message
            )
        }
    }

    @ViewBuilder
    func build(page: Page) -> some View {
        switch page {
        case .onboarding:
            OnboardingView()
        case .home:
            HomeView()
        case .tabsContainer(let model):
            TabsContainerView(transcript: model)
                .navigationBarBackButtonHidden()
        }
    }
}
