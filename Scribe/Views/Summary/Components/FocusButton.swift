//
//  FocusButton.swift
//  Scribe
//
//  Created by Muchinski on 27/03/26.
//

import SwiftUI

struct FocusButton: View {
    var action: () -> Void
    
    var body: some View {
        VStack(alignment: .center, spacing: Spacing.md) {
            VStack(spacing: Spacing.sm) {
                Image(systemName: "sparkles")
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Text(verbatim: "Especifique seu foco com a transcrição para filtrarmos sua busca")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: action) {
                Text(verbatim: "Focar")
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Padding.md)
                    .padding(.vertical, 12)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.textPrimary)
                    .background(.base)
                    .clipShape(.rect(cornerRadius: 16))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Padding.lg)
        .padding(.vertical, Padding.md)
        .background(Gradient.accentGradient)
        .clipShape(.rect(cornerRadius: 16))
    }
}

#Preview {
    FocusButton {
        //
    }
}
