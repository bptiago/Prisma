//
//  ChipsSummaryView.swift
//  Scribe
//
//  Created by Tiago Prestes on 01/04/26.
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
        .foregroundColor(.textPrimary)
        .padding(Padding.md)
        .frame(height: 36, alignment: .center)
        .background(.fill)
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
