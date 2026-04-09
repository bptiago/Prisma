//
//  SummaryView.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import SwiftUI

struct SummaryView: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var summaryViewModel: SummaryViewModel
    
    init(viewModel: SummaryViewModel = SummaryViewModel()) {
        _summaryViewModel = State(initialValue: viewModel)
    }
    
    private var items: [SummaryItem] = [
        .init(
            title: String(localized: .summaryPointsPrimary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        ),
        .init(
            title: String(localized: .summaryPointsSecondary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        ),
        .init(
            title: String(localized: .summaryPointsTertiary),
            text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
        )
    ]
    
    private func onBackButtonPress() {
        coordinator.pop()
    }
    
    private func onCloseOverlay() {
        coordinator.dismissOverlay()
    }
    
    private func onFinishFocusPrompt() {
        if summaryViewModel.focusPrompt.isEmpty { return }
        print(summaryViewModel.focusPrompt)
        // TODO: CALL FUNCTION TO EXECUTE FOUNDATION MODEL
        coordinator.dismissOverlay()
        summaryViewModel.clearPrompt()
    }
    
    private func onOpenOverlay() {
        withAnimation {
            coordinator.present(
                overlay: .focus(
                    $summaryViewModel.focusPrompt,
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
                    ChipsSection()
                    TopicsSection(items: items)
                }
            }
            .padding(Padding.md)
        }
    }
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: String(localized: .summaryTitle),
                subtitle: String(localized: .summarySubtitle),
                onBack: onBackButtonPress,
                onShare: onShare
            )
            
            ScrollView(.vertical) {
                VStack(spacing: Spacing.lg) {
                    // OverviewSection(items: items)
                    VStack(spacing: Spacing.md) {
                        ScrollView(.horizontal) {
                            ChipsSection()
                        }
                        TopicsSection(items: items)
                    }
                }
                .padding(.horizontal, Padding.md)
            }
        }
        .background(.base)
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) {
            FocusButton {
                onOpenOverlay()
            }
            .padding(.horizontal, Padding.md)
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
    // Make accept a list of ChipSource i guess
    
    var body: some View {
        HStack(alignment: .center, spacing: Spacing.sm) {
            SummaryChip(title: "2 pessoas", imageName: "person.2")
            SummaryChip(title: "1h30", imageName: "clock")
            SummaryChip(title: "Sprint")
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
    SummaryView(viewModel: SummaryViewModel())
        .environment(c)
}
