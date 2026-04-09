//
//  ToastView.swift
//  Scribe
//
//  Created by Tiago Prestes on 08/04/26.
//

import SwiftUI

struct ToastView: View {
    let type: Toast
    let message: String
    
    var body: some View {
        HStack(spacing: Spacing.sm) {
            switch type {
            case .success(_):
                Image(
                    systemName: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)
            case .error(_):
                Image(
                    systemName: "exclamationmark.triangle.fill"
                )
                .foregroundStyle(.red)
            }

            Text(message)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Padding.md)
        .background(.base) // Use your theme color
        .clipShape(.rect(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(.borderFill, lineWidth: 1)
        }

    }
}

#Preview {
    ToastView(
        type: .success("asd"),
        message: "Operation successful"
    )
}
