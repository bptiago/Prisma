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
    private(set) var rootPage: Page
    private(set) var overlay: Overlay?
    private(set) var toast: Toast?

    init() {
        self.rootPage = .home
    }
    
    func push(_ page: Page) {
        path.append(page)
    }
    
    func present(overlay: Overlay) {
        self.overlay = overlay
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
        self.rootPage = page
    }
    
    func dismissOverlay() {
        overlay = nil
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
            EmptyView()
        case .home:
            HomeView()
        case .transcription(let transcript, let file):
            TranscriptionView(
                transcript: transcript,
                file: file
            )
            .navigationBarBackButtonHidden()
        case .summary(let viewModel):
            SummaryView()
                .environment(viewModel)
                .navigationBarBackButtonHidden()
        }
    }
    
    @ViewBuilder
    func build(overlay: Overlay) -> some View {
        switch overlay {
        case .focus(
            let prompt,
            let onClose,
            let onConfirm
        ):
            ZStack {
                Color.black.opacity(0.4).ignoresSafeArea()
                
                SummaryOverlay(
                    prompt: prompt,
                    onClose: onClose,
                    onConfirm: onConfirm
                )
                .padding(.horizontal, Padding.md)
            }
        }
    }
}
