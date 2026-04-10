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
    case transcription(ScribeResponse, ImportedFile)
    case summary(SummaryViewModel)

    var id: String {
        switch self {
        case .onboarding: return "onboarding"
        case .home: return "home"
        case .transcription: return "transcription"
        case .summary: return "summary"
        }
    }

    static func == (lhs: Page, rhs: Page) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

//enum Sheet: String, Identifiable {
//    case permission, home
//    
//    var id: String {
//        self.rawValue
//    }
//}

enum fullScreenCover: String, Identifiable {
    case alert
    
    var id: String {
        self.rawValue
    }
}

enum Overlay: Identifiable, Hashable {
    case focus(Binding<String>, () -> Void, () -> Void)
    
    var id: String {
        switch self {
        case .focus: return "focus"
        }
    }
    
    static func == (lhs: Overlay, rhs: Overlay) -> Bool {
        switch (lhs, rhs) {
        case (.focus, .focus): return true
        }
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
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
