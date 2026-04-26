//
//  DialogueModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 30/03/26.
//

import Foundation
import FoundationModels

struct Dialogue: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let text: String
    let speakerId: String?
    let timeValue: Double // time in seconds
}
