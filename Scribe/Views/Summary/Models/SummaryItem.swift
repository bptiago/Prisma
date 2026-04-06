//
//  SummaryItem.swift
//  Scribe
//
//  Created by Tiago Prestes on 06/04/26.
//

import Foundation

struct SummaryItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let text: String
}
