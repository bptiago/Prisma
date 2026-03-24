//
//  GoalsGenerativeModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 24/03/26.
//

import Foundation
import FoundationModels

@Generable(description: "A summary of actionable outcomes, tasks, and follow-ups extracted from a transcript.")
struct GoalsGenerativeModel: Generative {    
    @Guide(description: "A high-density summary paragraph synthesizing the next steps and the overall urgency of the pending items.")
    var summary: String
    
    @Guide(description: "A list of concrete, agreed-upon tasks. Start each item with an imperative verb (e.g., 'Update', 'Send', 'Research').")
    var tasks: [String]
    
    @Guide(description: "Any pending resolutions or questions that remain unanswered and require a decision before the next session.")
    var pendingTopics: [String]
    
    @Guide(description: "Specific deadlines, dates, or milestones established for the next meeting or project phase.")
    var deadlines: [String]
    
    @Guide(description: "Specific individuals or teams that need to be contacted for follow-up, including the reason for contact.")
    var followUpContacts: [String]
}
