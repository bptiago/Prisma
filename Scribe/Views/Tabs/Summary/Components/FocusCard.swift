//
//  FocusCard.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//

import SwiftUI

struct FocusCard: View {
    @Binding var prompt: String
    var isFocused: FocusState<Bool>.Binding
    var onSetFocus: () -> Void
    var isLoading: Bool

    private let height: CGFloat = 220

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Gradient.accentGradient)
                .clipShape(.rect(cornerRadii: .init(
                    topLeading: 16,
                    bottomLeading: 0,
                    bottomTrailing: 0,
                    topTrailing: 16
                )))
                .overlay(alignment: .trailing, content: { PolygonBackground() })

            VStack(spacing: Spacing.md) {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Image(systemName: "sparkles")
                        .font(.headline)

                    Text(verbatim: "Specify your focus in the transcript so we can refine your search")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .foregroundStyle(.white)
                .fontWeight(.semibold)

                inputSection
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(Padding.md)
        }
        .frame(height: height)
    }

    private var inputSection: some View {
        VStack(alignment: .trailing, spacing: Spacing.sm) {
            ZStack(alignment: .topLeading) {
                FocusInput(
                    isFocused: isFocused,
                    prompt: $prompt,
                    isLoading: isLoading
                )
                .overlay {
                    // Border
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                }
                .overlay(alignment: .bottomTrailing) {
                    FocusButton(
                        prompt: prompt,
                        action: onSetFocus,
                        isLoading: isLoading
                    )
                    .padding(.trailing, Padding.sm)
                    .padding(.bottom, Padding.sm)
                }

                if prompt.isEmpty {
                    Text(String(localized: .summaryOverlayInputPlaceholder))
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.horizontal, Padding.md)
                        .padding(.vertical, Padding.sm)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

private struct FocusButton: View {
    var prompt: String
    var action: () -> Void
    var isLoading: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.textPrimary)
                        .frame(width: 16, height: 16)
                } else { Image(systemName: "paperplane.fill") }

                Text(
                    isLoading ? String(localized: .summaryFocusbuttonLabelLoading)
                    : String(localized: .summaryFocusbuttonLabel)
                )
                .fontWeight(.semibold)
            }
            .font(.subheadline)
            .foregroundStyle(.textPrimary)
            .padding(.horizontal, Padding.md)
            .padding(.vertical, Padding.sm)
            .background(.base)
            .clipShape(.rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
        .opacity(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
    }
}

private struct FocusInput: View {
    var isFocused: FocusState<Bool>.Binding
    @Binding var prompt: String
    var isLoading: Bool

    var body: some View {
        TextField("", text: $prompt, axis: .vertical)
            .font(.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .lineLimit(3, reservesSpace: true)
            .frame(minHeight: 115, alignment: .top)
            .padding(.horizontal, Padding.md)
            .padding(.vertical, Padding.sm)
            .background(.focusInputFill)
            .clipShape(.rect(cornerRadius: 12))
            .focused(isFocused)
            .disabled(isLoading)
            .onChange(of: prompt) { oldValue, newValue in
                if newValue.contains("\n") {
                    prompt = newValue.replacingOccurrences(of: "\n", with: "")
                    isFocused.wrappedValue = false
                }
            }
    }
}

#Preview {
    struct PreviewWrapper: View {
        @FocusState var isFocused: Bool
        @State private var prompt = "asdsada"

        var body: some View {
            FocusCard(
                prompt: $prompt,
                isFocused: $isFocused,
                onSetFocus: {},
                isLoading: false
            )

            FocusCard(
                prompt: $prompt,
                isFocused: $isFocused,
                onSetFocus: {},
                isLoading: true
            )
        }
    }
    return PreviewWrapper()
}
