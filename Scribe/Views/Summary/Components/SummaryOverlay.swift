//
//  SummaryOverlay.swift
//  Scribe
//
//  Created by Muchinski on 26/03/26.
//


import SwiftUI

struct SummaryOverlay: View {
    @Binding var prompt: String

    var onClose: () -> Void = {}
    var onConfirm: () -> Void = {}
    var maxCharacters: Int = 100

    var body: some View {
        VStack(alignment: .center, spacing: Spacing.lg) {
            HStack(alignment: .center) {
                Text(String(localized: .summaryOverlayTitle))
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(.textPrimary)
                        .frame(width: 32, height: 32)
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(String(localized: .summaryOverlayText))
                    .font(.footnote)
                    .foregroundColor(.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                TextField(
                    String(localized: .summaryOverlayInputPlaceholder),
                    text: limitedPrompt
                )
                    .font(.footnote)
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, Padding.md)
                    .padding(.vertical, Padding.sm)
                    .background(.inputFill)
                    .clipShape(.rect(cornerRadius: 8))
                
                Text("max caracteres: \(maxCharacters - prompt.count)")
                    .font(.caption)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            RoundedButton(
                label: String(localized: .summaryOverlayButtonLabel),
                action: onConfirm
            )
        }
        .padding(.horizontal, Padding.lg)
        .padding(.vertical, Padding.md)
        .background(.base)
        .clipShape(.rect(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.borderFill, lineWidth: 2)
        )
    }

    private var limitedPrompt: Binding<String> {
        Binding(
            get: { prompt },
            set: { newValue in
                prompt = String(newValue.prefix(maxCharacters))
            }
        )
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var prompt = ""

        var body: some View {
            ZStack {
                Color.black.opacity(0.85)
                    .ignoresSafeArea()

                SummaryOverlay(
                    prompt: $prompt,
                    onClose: {},
                    onConfirm: {}
                )
            }
        }
    }

    return PreviewWrapper()
}
