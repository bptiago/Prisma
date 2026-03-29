//
//  GenerateTranscriptionButton.swift
//  Scribe
//
//  Created by Tiago Prestes on 28/03/26.
//


import SwiftUI

struct RoundedButton: View {
    @Environment(\.isEnabled) private var isEnabled
    var label: String
    var imageName: String?
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let imageName, !imageName.isEmpty {
                    Image(systemName: imageName)
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(
                            isEnabled ? .white : Color(uiColor: .secondaryLabel)
                        )
                        .frame(width: 16, height: 16)
                }
                
                Text(label)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(
                        isEnabled ? .white : Color(uiColor: .secondaryLabel)
                    )
                    .lineLimit(1)
            }
            .padding(.horizontal, Padding.md)
            .padding(.vertical, Padding.md)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .foregroundStyle(
                        isEnabled ? Gradient.accentGradient : grayGradient
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.appGray.opacity(0.5), lineWidth: 3)
                    }
            )
        }
        .buttonStyle(.plain)
    }
    
    private var grayGradient: LinearGradient {
        LinearGradient(
            colors: [Color(uiColor: .systemFill)],
            startPoint: .bottom,
            endPoint: .top
        )
    }
}

#Preview {
    RoundedButton(label: "asd")
        .disabled(true)
    
    RoundedButton(label: "asd", imageName: "waveform")
        .disabled(true)
}
