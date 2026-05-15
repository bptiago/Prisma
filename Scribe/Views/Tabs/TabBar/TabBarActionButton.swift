//
//  TabBarActionButton.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//

import SwiftUI

struct TabBarActionButton: View {
    var icon: String
    @Binding var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button {
            action()
            withAnimation { isSelected.toggle() }
        } label: {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(Gradient.accentGradient)
                        .frame(width: 90, height: 54)
                }
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .fontWeight(.semibold)
                    .foregroundStyle(isSelected ? .white : .textSecondary)
            }
            .frame(height: 64)
            .frame(maxWidth: 64)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    @State @Previewable var isSelected: Bool = false
    TabBarActionButton(
        icon: "sparkles",
        isSelected: $isSelected,
        action: {}
    )
}
