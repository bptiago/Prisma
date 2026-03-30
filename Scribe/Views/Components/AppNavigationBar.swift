//
//  AppNavigationBar.swift
//  Scribe
//
//  Created by Tiago Prestes on 29/03/26.
//

import SwiftUI

struct AppNavigationBar: View {
    var body: some View {
        Rectangle()
            .frame(height: 166)
            .foregroundStyle(Gradient.accentGradient)
            .clipShape(
                .rect(
                    cornerRadii: .init(
                        topLeading: 0,
                        bottomLeading: 16,
                        bottomTrailing: 16,
                        topTrailing: 0
                    )
                )
            )
            .overlay(alignment: .trailing) { PolygonBackground() }
            .overlay {
                VStack(spacing: Spacing.md) {
                    Text(verbatim: "Voltar")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack {
                        Text(verbatim: "Transcrições")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        
                        Spacer()
                        
                        CircledImage(
                            imageName: "square.and.arrow.up",
                            size: .medium
                        )
                        CircledImage(
                            imageName: "dollarsign.circle",
                            size: .medium
                        )
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .safeAreaPadding(.top, Padding.xxxl)
                .padding(.horizontal, Padding.md)
                
            }
    }
}

#Preview {
    AppNavigationBar()
}
