//
//  SummaryView.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import SwiftUI
import RevenueCat
import RevenueCatUI

struct SummaryView: View {
    @Environment(Coordinator.self) private var coordinator
    @Environment(SummaryViewModel.self) private var summaryViewModel

    private func onBackButtonPress() {
        coordinator.pop()
    }

    private func onPaywallButtonPress() {
        summaryViewModel.isPaywallPresented = true
    }

    private func onCloseOverlay() {
        coordinator.dismissOverlay()
    }
    
    private func onFinishFocusPrompt() {
        summaryViewModel.loadFocusedSummary()
    }
    
    private func onOpenOverlay() {
        @Bindable var viewModel = summaryViewModel
        withAnimation {
            coordinator.present(
                overlay: .focus(
                    $viewModel.focusPrompt,
                    onCloseOverlay,
                    onFinishFocusPrompt
                )
            )
        }
    }
    
    private func onShare() -> URL {
        return exportPDF {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.md) {
                    ChipsSection(chips: summaryViewModel.chips)
                    TopicsSection(items: summaryViewModel.summaryItems)
                }
            }
            .padding(Padding.md)
        }
    }
    
    var body: some View {
        @Bindable var summaryViewModel = summaryViewModel

        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: String(localized: .summaryTitle),
                subtitle: String(localized: .summarySubtitle),
                onBack: onBackButtonPress,
                onShare: onShare,
                onPaywall: onPaywallButtonPress
            )

            if summaryViewModel.summaryItems.isEmpty && !summaryViewModel.isLoading {
                Text(String(localized: .summaryEmptyLabel))
                    .frame(maxHeight: .infinity, alignment: .center)
            } else {
                VStack(spacing: Spacing.lg) {
                    VStack(spacing: Spacing.md) {
                        if summaryViewModel.isLoading {
                            ProgressView()
                                .frame(maxHeight: .infinity, alignment: .center)
                                .tint(.textPrimary)
                        } else {
                            ScrollView(.vertical) {
                                ScrollView(.horizontal) {
                                    ChipsSection(chips: summaryViewModel.chips)
                                }
                                .scrollIndicators(.hidden)

                                TopicsSection(items: summaryViewModel.summaryItems)
                            }
                            .scrollIndicators(.hidden)
                        }
                    }
                }
                .padding(.horizontal, Padding.md)
            }
        }
        .background(.base)
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) {
            if !summaryViewModel.isLoading {
                FocusButton {
                    onOpenOverlay()
                }
                .padding(.horizontal, Padding.md)
            }
        }
        .fullScreenCover(isPresented: $summaryViewModel.isPaywallPresented) {
            PaywallView(displayCloseButton: true)
                .onPurchaseCompleted { customerInfo in
                    summaryViewModel.isPaywallPresented = false
                }
                .onRestoreCompleted { customerInfo in
                    if customerInfo.entitlements["Prisma Pro"]?.isActive == true {
                        summaryViewModel.isPaywallPresented = false
                    }
                }
        }
    }
}

private struct OverviewSection: View {
    var items: [SummaryItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: .summaryPointsTitle))
                .font(.body)
                .fontWeight(.semibold)
            
            ForEach(items) { item in
                BulletPoint(label: item.title)
            }
        }
        .padding(.vertical, Padding.sm)
        .padding(.horizontal, Padding.md)
        .background(.base)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(.borderFill, lineWidth: 2)
        }
    }
}

private struct ChipsSection: View {
    var chips: [ChipType]

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.sm) {
            ForEach(chips, id: \.self) { chip in
                SummaryChip(title: chip.label, imageName: chip.imageName)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct TopicsSection: View {
    var items: [SummaryItem]
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            ForEach(items) { item in
                SummaryCard(
                    title: item.title,
                    text: item.text
                )
            }
        }
    }
}

#Preview {
    @Previewable let c = Coordinator()
    @Previewable let vm = SummaryViewModel()

    SummaryView()
    .environment(vm)
    .environment(c)
}
