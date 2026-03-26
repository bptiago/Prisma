//
//  MessageBubble.swift
//
//  Created by Muchinski on 27/03/26.
//

import SwiftUI

struct MessageBubble: View {
    let personName: String
    let time: String
    let message: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header com avatar, nome e tempo
            HStack(spacing: 12) {
                // Avatar
                Circle()
                    .fill(color)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 24))
                    )
                
                // Nome
                Text(personName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
                
                // Tempo
                Text(time)
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
                
                Spacer()
            }
            
            // Balão de mensagem
            Text(message)
                .font(.system(size: 24))
                .foregroundColor(.black)
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(color, lineWidth: 3)
                        )
                )
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Preview com exemplo de conversação

struct MessageBubblePreview: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                MessageBubble(
                    personName: "Pessoa 1",
                    time: "03:15",
                    message: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir",
                    color: Color(red: 0.9, green: 0.3, blue: 0.7) // Rosa
                )
                
                MessageBubble(
                    personName: "Pessoa 2",
                    time: "03:15",
                    message: "Importa una plantilla PDF, agrega números VIN y genera documentos listos para imprimir",
                    color: Color(red: 0.9, green: 0.3, blue: 0.3) // Vermelho
                )
                
                MessageBubble(
                    personName: "Pessoa 1",
                    time: "03:15",
                    message: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                    color: Color(red: 0.9, green: 0.3, blue: 0.7) // Rosa
                )
            }
            .padding(.vertical, 20)
        }
        .background(Color(UIColor.systemGray6))
    }
}

#Preview {
    MessageBubblePreview()
}
