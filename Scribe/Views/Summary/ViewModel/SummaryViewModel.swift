//
//  SummaryViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

@Observable
class SummaryViewModel {
    var focusPrompt: String = ""
    
    func clearPrompt() {
        focusPrompt = ""
    }
}
