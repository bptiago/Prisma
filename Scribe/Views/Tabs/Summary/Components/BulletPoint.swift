//
//  BulletPoint.swift
//  Scribe
//
//  Created by Tiago Prestes on 01/04/26.
//

import SwiftUI

struct BulletPoint: View {
    var label: String
    var shouldBeHighlighted: Bool = false
    
    var body: some View {
        HStack(alignment: .center) {
            Image(systemName: "circle.fill")
                .font(.system(size: 6))
                .foregroundStyle(.textPrimary)
                .padding(Padding.xs)
            
            Text(label)
                .font(shouldBeHighlighted ? .body.bold() : .subheadline)
                .foregroundStyle(
                    shouldBeHighlighted ? .textPrimary : .textSecondary
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
