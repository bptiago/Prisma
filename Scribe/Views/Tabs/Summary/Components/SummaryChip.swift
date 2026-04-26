//
//  ChipsSummaryView.swift
//  Scribe
//
//  Created by Muchinski on 26/03/26.
//


import SwiftUI

struct SummaryChip: View {
    let title: String
    var imageName: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.sm) {
            if let imageName {
                Image(systemName: imageName)
                    .font(.body)
            }

            Text(title)
                .font(.body)
                .fontWeight(.semibold)
                .lineLimit(1)
        }
        .foregroundColor(.white)
        .padding(Padding.md)
        .frame(height: 36, alignment: .center)
        .background(Gradient.accentGradient)
        .cornerRadius(100)
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack(spacing: 12) {
            SummaryChip(
                title: "2 pessoas",
                imageName: "person.2"
            )

            SummaryChip(
                title: "1h30",
                imageName: "clock"
            )

            SummaryChip(
                title: "Sprint"
            )
        }
        .padding()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.white)
}
