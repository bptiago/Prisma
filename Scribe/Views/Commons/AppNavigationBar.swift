//
//  AppNavigationBar.swift
//  Scribe
//
//  Created by Tiago Prestes on 29/03/26.
//

import SwiftUI

struct AppNavigationBar: View {
    var title: String
    var subtitle: String?
    var onBack: (() -> Void)?
    var onShare: (() -> URL)?
    var onPaywall: (() -> Void)?

    var body: some View {
        Rectangle()
            .frame(height: 166)
            .foregroundStyle(Gradient.accentGradient)
            .clipShape(
                .rect(
                    cornerRadii: .init(
                        topLeading: 0,
                        bottomLeading: 16,
                        bottomTrailing: 16,
                        topTrailing: 0
                    )
                )
            )
            .overlay(alignment: .trailing) { PolygonBackground() }
            .overlay {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if let onBack {
                        BackButton(action: onBack)
                    }
                    
                    HStack(
                        alignment: subtitle == nil ? .center : .top,
                        spacing: Spacing.md
                    ) {
                        VStack() {
                            Text(title)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if let subtitle {
                                Text(subtitle)
                                    .font(.headline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        if let onShare {
                            ShareLink(item: onShare()) {
                                CircledImage(
                                    imageName: "square.and.arrow.up",
                                    size: .medium
                                )
                            }
                        }

                        if let onPaywall {
                            Button(action: onPaywall) {
                                CircledImage(
                                    imageName: "crown",
                                    size: .medium
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .safeAreaPadding(.top, Padding.xxxl)
                .safeAreaPadding(.bottom, Padding.xl)
                .padding(.horizontal, Padding.md)
            }
    }
}


private struct BackButton: View {
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "arrow.left")
                Text(String(localized: .navigationBackbuttonLabel))
            }
            .font(.subheadline)
            .foregroundStyle(.white)
        }
    }
}

#Preview {
    let c = Coordinator()
    AppNavigationBar(
        title: "Test",
        onBack: {},
        onPaywall: {})

    AppNavigationBar(title: "Test")
    
    AppNavigationBar(
        title: "Test",
        subtitle: "das Transcrições",
        onBack: {
        })
}
