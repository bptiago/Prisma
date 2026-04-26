//
//  TranscriptModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 10/04/26.
//

import Foundation

struct TranscriptModel: Identifiable {
    let id = UUID()
    let data: ScribeResponse
    let file: ImportedFile
}
