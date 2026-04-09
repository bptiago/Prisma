//
//  SwiftUIView.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//

import SwiftUI

struct ContentView: View {
    
    @State private var coordinator = Coordinator()
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            coordinator.build(page: coordinator.rootPage)
                .navigationDestination(for: Page.self) { page in
                    coordinator.build(page: page)
                }
        }
        .overlay {
            if let overlay = coordinator.overlay {
                coordinator.build(overlay: overlay)
            }
        }
        .overlay(alignment: .top) {
            if let toast = coordinator.toast {
                coordinator.buildToast(toast: toast)
                    .padding(.horizontal, Spacing.md)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .environment(coordinator)
    }
}

#Preview {
    ContentView()
}
