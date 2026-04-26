//
//  FloatingButton.swift
//  Scribe
//
//  Created by Tiago Prestes on 30/03/26.
//

import SwiftUI

struct FloatingButton: View {
    var action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: Spacing.sm) {
                CircledImage(
                    imageName: "text.redaction",
                    size: .medium,
                    foregroundColor: .gradientStart,
                    backgroundStyle: AnyShapeStyle(.white)
                )
                
                Text("transcription.floatingbutton.label")
                    .font(.caption)
                    .foregroundStyle(.white)
            }
            .padding(Padding.lg)
            .background(Gradient.accentGradient)
            .clipShape(.rect(cornerRadius: 24))
        }
    }
}

#Preview {
    FloatingButton {
        //
    }
}
