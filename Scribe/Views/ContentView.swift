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
        .environment(coordinator)
    }
}

#Preview {
    ContentView()
}
