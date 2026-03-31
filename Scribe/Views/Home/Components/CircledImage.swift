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
    var foregroundColor: Color?
    var backgroundColor: Color?
    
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
    
    private var frameSize: CGFloat {
        switch size {
        case .small:
            27
        case .medium:
            36
        case .large:
            70
        }
    }
    
    var body: some View {
        Image(systemName: imageName)
            .frame(width: frameSize, height: frameSize, alignment: .center)
            .font(imageSize)
            .foregroundStyle(foregroundColor ?? .textPrimary)
            .background(backgroundColor ?? .interactiveItemsFill)
            .clipShape(.circle)
    }
}

#Preview {
    VStack {
        CircledImage(imageName: "square.and.arrow.down", size: .medium)
        CircledImage(
            imageName: "square.and.arrow.down",
            size: .medium,
            foregroundColor: .white,
            backgroundColor: .black
        )
    }
    
    
}
