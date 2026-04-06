//
//  AppNavigationBar.swift
//  Scribe
//
//  Created by Tiago Prestes on 29/03/26.
//

import SwiftUI

struct AppNavigationBar: View {
    var title: String
    var subtitle: String?
    var onBack: (() -> Void)?
    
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
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if let onBack {
                        LabeledButton(
                            label: title,
                            imageName: "arrow.left",
                            action: onBack
                        )
                    }
                    
                    HStack(
                        alignment: subtitle == nil ? .center : .top,
                        spacing: Spacing.md
                    ) {
                        VStack(alignment: .leading) {
                            Text(title)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            
                            if let subtitle {
                                Text(subtitle)
                                    .font(.headline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.white)
                            }
                        }
                        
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
                .frame(maxHeight: .infinity, alignment: .bottom)
                .safeAreaPadding(.top, Padding.xxxl)
                .safeAreaPadding(.bottom, Padding.xl)
                .padding(.horizontal, Padding.md)
            }
    }
}


private struct LabeledButton: View {
    var label: String
    var imageName: String?
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                if let imageName {
                    Image(systemName: imageName)
                }
                Text(verbatim: "Voltar")
            }
            .font(.subheadline)
            .foregroundStyle(.white)
        }
    }
}

#Preview {
    let c = Coordinator()
    AppNavigationBar(title: "Test", onBack: {})
    
    AppNavigationBar(title: "Test")
    
    AppNavigationBar(
        title: "Test",
        subtitle: "das Transcrições",
        onBack: {
        })
}
