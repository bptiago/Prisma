//
//  Page.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//

import Foundation
import SwiftUI

enum Page: Identifiable, Hashable {
    case onboarding
    case home
    case tabsContainer(TranscriptModel)

    var id: String {
        switch self {
        case .onboarding: return "onboarding"
        case .home: return "home"
        case .tabsContainer: return "tabsContainer"
        }
    }

    static func == (lhs: Page, rhs: Page) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum Tab: String, Identifiable {
    case transcription, summary, focus

    var id: String {
        self.rawValue
    }
}

enum fullScreenCover: String, Identifiable {
    case alert
    
    var id: String {
        self.rawValue
    }
}

enum Toast: Identifiable, Hashable {
    case success(String)
    case error(String)

    var id: String {
        switch self {
        case .success: return "success"
        case .error: return "error"
        }
    }
}
