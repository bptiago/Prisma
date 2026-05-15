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
    let duration: Double // duration in seconds
}

extension ImportedFile {
    static let mock = ImportedFile(
        url: URL(string: "file:///mock/path/audio.mp3")!,
        data: Data(),
        name: "audio.mp3",
        path: "/mock/path/audio.mp3",
        ext: "mp3",
        size: 123456.0,
        duration: 0.0
    )
}
