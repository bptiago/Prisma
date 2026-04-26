//
//  ChatDialogue.swift
//  Scribe
//
//  Created by Muchinski on 30/03/26.
//


import SwiftUI

struct ChatDialogue: View {
    let personName: String
    let time: String
    let message: String
    let color: Color
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(spacing: Spacing.sm) {
                    CircledImage(
                        imageName: "person",
                        size: .small,
                        foregroundColor: .white,
                        backgroundStyle: AnyShapeStyle(color)
                    )
                    .foregroundStyle(color)
                    
                    Text(personName)
                        .font(.caption.bold())
                        .foregroundColor(color)
                    
                    Text(time)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Text(message)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, Padding.lg)
            .padding(.vertical, Padding.md)
            .background(.base)
            .clipShape(.rect(cornerRadius: 16))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


#Preview {
    VStack {
        ChatDialogue(
            personName: "Pessoa 1",
            time: "03:15",
            message: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir",
            color: .textSecondary
        )
        .padding(16)

        Spacer()
    }
    .background(Gradient.accentGradient)

}
