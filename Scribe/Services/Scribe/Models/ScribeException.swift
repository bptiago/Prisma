//
//  ScribeException.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import Foundation

enum ScribeException: Error {
    case unableToUseURL
    case invalidFileName
    case missingApiKey
    case serverError

    var message: String {
        String(localized: .errorServiceScribeMessage)
    }
}
