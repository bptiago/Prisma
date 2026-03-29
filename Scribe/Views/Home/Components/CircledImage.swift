//
//  CircledImage.swift
//  Scribe
//
//  Created by Tiago Prestes on 28/03/26.
//

import SwiftUI

enum ImageSize {
    case small
    case medium
    case large
}

struct CircledImage: View {
    var imageName: String
    var size: ImageSize
    
    private var imageSize: Font {
        switch size {
        case .small:
            .caption
        case .medium:
            .body
        case .large:
            .largeTitle
        }
    }
    
    private var padding: CGFloat {
        switch size {
        case .small:
            4
        case .medium:
            8
        case .large:
            16
        }
    }
    
    var body: some View {
        Image(systemName: imageName)
            .font(imageSize)
            .padding(padding)
            .background()
            .clipShape(.circle)
    }
}

#Preview {
    CircledImage(imageName: "square.and.arrow.down", size: .medium)
}
