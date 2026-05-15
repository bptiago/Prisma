//
//  File.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//

import Foundation
import UIKit
import SwiftUI

enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 40
    static let xxxl: CGFloat = 58
    static let mega: CGFloat = 80
}

enum Padding {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 40
    static let xxxl: CGFloat = 58
    static let mega: CGFloat = 80
}

enum Gradient: ShapeStyle {
    static let accentGradient = LinearGradient(
        colors: [.gradientStart, .gradientStop],
        startPoint: .bottom,
        endPoint: .top
    )
}
