//
//  FileException.swift
//  Scribe
//
//  Created by Tiago Prestes on 23/03/26.
//

import Foundation

enum FileException: Error {
    case unableToGetFileInformation
    case unableToGetAudioDuration
}
