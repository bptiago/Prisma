//
//  GenerativeException.swift
//  Scribe
//
//  Created by Tiago Prestes on 24/03/26.
//

import Foundation

enum GenerativeException: Error {
    case sessionIsNotAvailable
    case modelIsNotAvailable
    case emptyResponse
}
