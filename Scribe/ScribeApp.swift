//
//  ScribeApp.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import SwiftUI
import RevenueCat
import RevenueCatUI

@main
struct ScribeApp: App {
    init() {
        guard let key = readPlistDict(for: "secrets", in: "REVENUECAT_API_KEY") else {
            NSLog("Unable to get API key")
            fatalError("RevenueCat API key is missing")
        }
//        Purchases.configure(withAPIKey: key)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
//                .presentPaywallIfNeeded(requiredEntitlementIdentifier: "Prisma Pro")
        }
    }
}
