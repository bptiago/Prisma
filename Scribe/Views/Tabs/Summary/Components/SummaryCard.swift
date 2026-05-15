//
//  SummaryText.swift
//  Scribe
//
//  Created by Tiago Prestes on 01/04/26.
//

import SwiftUI

struct SummaryCard: View {
    let title: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            
            HStack {
                BulletPoint(
                    label: title,
                    shouldBeHighlighted: true
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // TODO: ADD DRAG AND DROP FUNCTIONALITY
//                Image(systemName: "line.3.horizontal")
            }
            
            VStack(spacing: Spacing.md) {
                Text(text)
                    .font(.body)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.borderFill)
            }
        }
    }
}

#Preview {
    SummaryCard(
        title: "Teste",
        text: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir"
    )
}
