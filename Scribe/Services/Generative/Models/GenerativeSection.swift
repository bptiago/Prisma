//
//  GenerativeSection.swift
//  Scribe
//
//  Created by Tiago Prestes on 12/04/26.
//

import Foundation

enum GenerativeSection: Hashable {
    case primarySection
    case secundarySection
    case tertiarySection
    case promptedSection(subject: String)
    case keyword

    var title: String {
        return switch self {
        case .primarySection:
            String(localized: .summaryPointsPrimary)
        case .secundarySection:
            String(localized: .summaryPointsSecondary)
        case .tertiarySection:
            String(localized: .summaryPointsTertiary)
        case .promptedSection:
            String(localized: .summaryPointsPrompted)
        case .keyword:
            "Keyword"
        }

    }

    var prompt: String {
        switch self {
        case .primarySection:
            return """
            Describe what kind of session this is and what it set out to accomplish. Then trace the main arc of topics it moved through, so a reader understands the category, purpose, and overall shape of the conversation.
            """

        case .secundarySection:
            return """
            Highlight the most substantive topics that came up, along with the positions people took. Pay special attention to anything notable — sharp critiques, unexpected insights, open disagreements, or shifts in tone — and convey the overall sentiment toward the objectives discussed.
            """

        case .tertiarySection:
            return """
            Describe what needs to happen next: any commitments made, tasks assigned, unresolved questions, deadlines, or milestones mentioned. Only name a speaker when they personally own a decision or action item.
            """

        case .promptedSection(let subject):
            return """
            Focus only on material related to "\(subject)". Gather every relevant detail, technical reference, and conclusion into a coherent account of how this subject was addressed. Ignore everything else.
            """

        case .keyword:
            return """
            Return a label of at most three words identifying the genre of this transcript (e.g., User Interview, Sprint Review, Design Critique). Output only the label — no punctuation, quotes, or explanation.
            """
        }
    }
}
