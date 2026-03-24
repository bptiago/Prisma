//
//  PrimarySectionModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 24/03/26.
//

import Foundation
import FoundationModels

@Generable(description: "A macro-level analysis of the transcript's nature, objective, and milestones.")
struct PrimaryGenerativeModel: Generative {    
    @Guide(description: "Classify the interaction type into a specific category (e.g., Sprint Planning, Usability Test, Stakeholder Review). Limit to 3 words.")
    var category: String
    
    @Guide(description: "A high-density paragraph defining the primary objective of the session. Use active verbs and omit all conversational filler.")
    var summary: String
    
    @Guide(description: "A list of 3-5 high-level milestones or key topics that were scheduled or reached during the session, formatted as objective bullet points.")
    var topics: [String]
}
