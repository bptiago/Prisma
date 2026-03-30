//
//  ImportedFile.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import Foundation

struct ImportedFile: Identifiable, Equatable, Hashable {
    let id = UUID()
    let url: URL
    let data: Data
    let name: String
    let path: String
    let ext: String
    let size: Double
}
