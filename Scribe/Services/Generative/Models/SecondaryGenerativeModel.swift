//
//  SecondaryGenerativeModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 24/03/26.
//

import Foundation
import FoundationModels

@Generable(description: "A deep-dive analysis of transcript topics, critical outliers, and overall situational sentiment.")
struct SecondaryGenerativeModel: Generative {
    @Guide(description: "A single, high-density paragraph synthesizing the depth of the discussion. Focus on the progression of ideas, significant friction points, and any critical feedback or unexpected insights.")
    var summary: String
    
    @Guide(description: "A list of the primary topics discussed, categorized by subject. Limit to 3-5 distinct topics.")
    var topics: [String]
    
    @Guide(description: "Analyze the general sentiment regarding the main objectives (e.g., Optimistic, Contentious, Skeptical). Provide a single-word descriptor followed by a brief justification.")
    var sentiment: String
}
