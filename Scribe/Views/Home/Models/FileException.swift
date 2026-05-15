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
    case fileDurationIsTooShort
    case fileDurationIsTooLong

    var message: String {
        return switch self {
        case .fileDurationIsTooShort:
            String(localized: .errorFileTooShortMessage(minDuration: Constants.MIN_FILE_DURATION))
       case .fileDurationIsTooLong:
            String(localized: .errorFileTooLongMessage(maxDuration: Constants.MAX_FILE_DURATION))
        default:
            String(localized: .errorFileGeneralMessage)
        }

    }
}
