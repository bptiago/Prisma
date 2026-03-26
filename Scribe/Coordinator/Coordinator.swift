//
//  File.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//

import Foundation
import Combine
import SwiftUI

final class Coordinator: ObservableObject {
    
    @Published var path = NavigationPath()
    @Published private(set) var rootPage: Page
    @Published private(set) var overlay: Overlay?
    
    init() {
        self.rootPage = .home
    }
    
    func push(_ page: Page) {
        path.append(page)
    }
    
    func present(_ overlay: Overlay) {
        self.overlay = overlay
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
    
    @ViewBuilder
    func build(page: Page) -> some View {
        switch page {
        case .onboarding:
            EmptyView()
        case .home:
            HomeView()
        case .transcription(let transcript):
            TranscriptionView(transcript: transcript)
        }
    }
    
    @ViewBuilder
    func build(overlay: Overlay) -> some View {
        switch overlay {
        case .alert:
            EmptyView()
        }
    }
}
