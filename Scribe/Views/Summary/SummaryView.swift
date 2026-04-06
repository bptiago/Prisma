//
//  SummaryView.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import SwiftUI

struct SummaryView: View {
    @Environment(Coordinator.self) private var coordinator
    private var items: [SummaryItem] = [
        .init(title: "Introdução", text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"),
        .init(title: "Temas Relevantes", text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"),
        .init(title: "Próximos Passos", text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir")
    ]
    
    private func onBackButtonPress() {
        coordinator.pop()
    }
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: "Resumo",
                subtitle: "de Transcrição",
                onBack: onBackButtonPress
            )
            ScrollView(.vertical) {
                VStack(spacing: Spacing.lg) {
                    OverviewSection(items: items)
                    VStack(spacing: Spacing.md) {
                        ChipsSection()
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
                //
            }
            .padding(.horizontal, Padding.md)
        }
    }
}

private struct OverviewSection: View {
    var items: [SummaryItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Sumário")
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
        ScrollView(.horizontal) {
            HStack(alignment: .center, spacing: Spacing.sm) {
                SummaryChip(title: "2 pessoas", imageName: "person.2")
                SummaryChip(title: "1h30", imageName: "clock")
                SummaryChip(title: "Sprint")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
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
    let c = Coordinator()
    SummaryView()
        .environment(c)
}
