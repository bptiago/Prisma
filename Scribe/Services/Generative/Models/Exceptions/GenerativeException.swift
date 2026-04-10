//
//  GenerativeException.swift
//  Scribe
//
//  Created by Tiago Prestes on 24/03/26.
//

import Foundation

enum GenerativeException: Error {
    case modelIsNotAvailable
    case emptyResponse

    var message: String {
        switch self {
        case .modelIsNotAvailable:
            String(localized: .errorFoundationNotAvailable)
        case .emptyResponse:
            String(localized: .errorFoundationEmptyResponse)
        }
    }
}
