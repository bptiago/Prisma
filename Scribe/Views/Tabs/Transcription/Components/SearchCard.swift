//
//  SearchCard.swift
//  Scribe
//
//  Created by Tiago Prestes on 26/05/13.
//

import SwiftUI

struct SearchCard: View {
    @Binding var searchText: String
    var matchLabel: String
    var isFocused: FocusState<Bool>.Binding
    var onNext: () -> Void
    var onPrevious: () -> Void
    var onDismiss: () -> Void

    private let height: CGFloat = 70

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
                .overlay(alignment: .trailing) { PolygonBackground() }

            HStack(spacing: Spacing.md) {
                SearchInput(
                    isFocused: isFocused,
                    searchText: $searchText
                )

                if !matchLabel.isEmpty {
                    Text(matchLabel)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white.opacity(0.7))
                        .fixedSize()
                }

                HStack(spacing: Spacing.sm) {
                    SearchNavButton(icon: "chevron.up", action: onPrevious)
                    SearchNavButton(icon: "chevron.down", action: onNext)
                }

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .contentShape(Circle())
                }
                .disabled(matchLabel.isEmpty)
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Padding.md)
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.top, Padding.md)
        }
        .frame(height: height)
    }
}

private struct SearchInput: View {
    var isFocused: FocusState<Bool>.Binding
    @Binding var searchText: String

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.5))

            ZStack(alignment: .leading) {
                if searchText.isEmpty {
                    Text(String(localized: .transcriptionSearchPlaceholder))
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white.opacity(0.7))
                        .allowsHitTesting(false)
                }

                TextField("", text: $searchText)
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .focused(isFocused)
            }
        }
        .padding(.horizontal, Padding.md)
        .padding(.vertical, Padding.sm)
        .background(.focusInputFill)
        .clipShape(.rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        }
    }
}

private struct SearchNavButton: View {
    var icon: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @FocusState var isFocused: Bool
        @State private var searchText = ""

        var body: some View {
            VStack {
                Spacer()
                SearchCard(
                    searchText: $searchText,
                    matchLabel: "2 of 5",
                    isFocused: $isFocused,
                    onNext: {},
                    onPrevious: {},
                    onDismiss: {}
                )
            }
            .background(Color.black)
        }
    }
    return PreviewWrapper()
}
