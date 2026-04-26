//
//  TabBarButton.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//


import SwiftUI


struct TabBarButton: View {
    var icon: String
    var label: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isSelected {
                    Capsule()
                        .fill(Gradient.accentGradient)
                        .frame(width: 90, height: 54)
                }

                VStack(spacing: Spacing.sm) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .fontWeight(.semibold)

                    Text(label)
                        .font(.caption2)
                        .fontWeight(.semibold)
                }
                .foregroundStyle(isSelected ? .white : .textSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}


#Preview {
    TabBarButton(
        icon: "sparkles",
        label: "asd",
        isSelected: true,
        action: {}
    )

    TabBarButton(
        icon: "sparkles",
        label: "asd",
        isSelected: false,
        action: {}
    )
}
