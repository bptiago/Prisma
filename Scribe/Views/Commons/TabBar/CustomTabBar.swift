//
//  CustomTabBar.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//

import SwiftUI

struct CustomTabBar: View {
    @Environment(Coordinator.self) private var coordinator
    var selectedTab: Tab
    var showFocusButton: Bool
    var showSearchButton: Bool
    @Binding var isFocusToggled: Bool
    @Binding var isSearchToggled: Bool
    var onFocusAction: () -> Void

    private var showTabWithBackgroundFill: Bool {
        isFocusToggled || isSearchToggled
    }

    var body: some View {
        HStack(alignment: .center) {
            HStack(spacing: 0) {
                TabBarButton(
                    icon: "waveform",
                    label: String(localized: .tabsTranscriptionLabel),
                    isSelected: selectedTab == .transcription,
                    action: {
                        coordinator.tab = .transcription
                        isFocusToggled = false
                    }
                )

                TabBarButton(
                    icon: "text.redaction",
                    label: String(localized: .tabsSummaryLabel),
                    isSelected: selectedTab == .summary,
                    action: { coordinator.tab = .summary }
                )
            }
            .frame(width: 200, height: 64)
            .background {
                if showTabWithBackgroundFill {
                    Color.base
                } else {
                    Rectangle().fill(.ultraThinMaterial)
                }
            }
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 0)

            Spacer()

            if showFocusButton {
                TabBarActionButton(
                    icon: "sparkles",
                    isSelected: $isFocusToggled,
                    action: onFocusAction
                )
                .background {
                    if showTabWithBackgroundFill {
                        Color.base
                    } else {
                        Rectangle().fill(.ultraThinMaterial)
                    }
                }
                .clipShape(.circle)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 0)
            } else if showSearchButton {
                TabBarActionButton(
                    icon: "magnifyingglass",
                    isSelected: $isSearchToggled,
                    action: {}
                )
                .background {
                    if showTabWithBackgroundFill {
                        Color.base
                    } else {
                        Rectangle().fill(.ultraThinMaterial)
                    }
                }
                .clipShape(.circle)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 0)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showFocusButton)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showSearchButton)
    }
}

#Preview {
    @State @Previewable var isFocusToggled: Bool = false
    @State @Previewable var isSearchToggled: Bool = false
    let c = Coordinator()

    CustomTabBar(
        selectedTab: .summary,
        showFocusButton: true,
        showSearchButton: false,
        isFocusToggled: $isFocusToggled,
        isSearchToggled: $isSearchToggled,
        onFocusAction: {}
    )
    .environment(c)
}
