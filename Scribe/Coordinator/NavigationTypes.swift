//
//  Page.swift
//  physics
//
//  Created by Tiago Prestes on 13/02/26.
//


//
//  Page.swift
//  Finders
//
//  Created by Tiago Prestes on 29/01/26.
//

import Foundation

enum Page: String, Identifiable {
    case onboarding
    case home
    
    var id: String {
        self.rawValue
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

enum Overlay: String, Identifiable {
    case alert
    
    var id: String {
        self.rawValue
    }
}
