//
//  GenerateTranscriptionButton.swift
//  Scribe
//
//  Created by Muchinski on 28/03/26.
//


import SwiftUI

struct RoundedButton: View {
    var label: String
    var imageName: String?
    var isLoading: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.textPrimary)
                        .frame(width: 16, height: 16)
                } else if let imageName {
                    Image(systemName: imageName)
                        .font(.callout)
                        .frame(width: 16, height: 16)
                }

                Text(label)
                    .font(.callout)
                    .lineLimit(1)
            }
            .foregroundColor(
                !isLoading ? .buttonTextPrimary : .buttonTextSecondary
            )
            
            .padding(.horizontal, Padding.md)
            .padding(.vertical, Padding.md)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .foregroundStyle(
                        !isLoading ? Gradient.accentGradient : grayColor
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.buttonBorderFill, lineWidth: 3)
                    }
            )
        }
        .buttonStyle(.plain)
    }
    
    private var grayColor: LinearGradient {
        LinearGradient(
            colors: [.buttonFill],
            startPoint: .bottom,
            endPoint: .top
        )
    }
}

#Preview {
    RoundedButton(label: "asd") {}
    
    RoundedButton(label: "asd", imageName: "waveform") {}
    
    RoundedButton(label: "asd", imageName: "waveform") {}
        .disabled(true)
}
