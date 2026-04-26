//
//  PolygonBackground.swift
//  Scribe
//
//  Created by Tiago Prestes on 29/03/26.
//

import SwiftUI

struct PolygonBackground: View {
    var body: some View {
        Image(.polygon)
            .resizable()
            .offset(x: 80)
            .clipped()
            .blur(radius: 12)
    }
}
