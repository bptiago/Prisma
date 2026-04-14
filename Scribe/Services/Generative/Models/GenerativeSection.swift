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
            Characterize what kind of session this is, what it aims to accomplish, and the arc of topics it moves through — woven together so a reader grasps its category, intent, and shape at once.
            """

        case .secundarySection:
            return """
            Surface the substantive topics, positions taken, and anything notable — sharp critiques, unexpected insights, disagreements, or shifts in tone — as an integrated account of how the discussion unfolded, including sentiment toward its objectives.
            """

        case .tertiarySection:
            return """
            Capture what must happen next: commitments, tasks, unresolved questions, follow-ups, deadlines, and future milestones, as a connected account of forward obligations. Name a speaker only when they own a decision or contribute a data point that needs attribution.
            """

        case .promptedSection(let subject):
            return """
            Focus exclusively on material relevant to: "\(subject)". Integrate every pertinent detail, technical reference, and conclusion into a continuous account of how this subject is addressed. Ignore unrelated content.
            """

        case .keyword:
            return """
            Return a label of at most three words identifying the genre of this transcript (e.g., User Interview, Sprint Review, Design Critique). Output only the label — no punctuation, quotes, or explanation.
            """
        }
    }
}
