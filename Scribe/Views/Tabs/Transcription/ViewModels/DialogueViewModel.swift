//
//  DialogueViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 30/03/26.
//

import Foundation
import SwiftUI

@Observable
class DialogueViewModel {
    var isPaywallPresented: Bool = false
    private(set) var dialogues: [Dialogue] = []
    private var speakerColorMap: [String: Int] = [:] // Maps speakerId to color index
    private var nextColorIndex: Int = 0

    /// Groups words into sentences by speaker and sentence-ending punctuation.
    /// Returns an array of Dialogue objects for chat display.
    func loadDialogues(transcript: ScribeResponse) {
        // Reset color map for each new transcript
        speakerColorMap = [:]
        nextColorIndex = 0
        
        var result: [Dialogue] = []
        var currentWords: [ScribeWord] = []
        var currentSpeaker: String? = nil
        let sentenceEndings: Set<Character> = [".", "?", "!"]
        
        func flush() {
            guard !currentWords.isEmpty else { return }
            let text = currentWords.map { $0.text }.joined(separator: " ")
            let startTime = currentWords.first?.start ?? 0
            let speakerId = currentWords.first?.speakerId
            let name = speakerId.map { Self.formatSpeakerName($0) } ?? "Speaker"
            result.append(Dialogue(name: name, text: text, speakerId: speakerId, timeValue: startTime))
            currentWords.removeAll()
        }
        
        for word in transcript.words where word.type == .word {
            if let speaker = word.speakerId, speaker != currentSpeaker {
                flush()
                currentSpeaker = speaker
            }
            currentWords.append(word)
            if let lastChar = word.text.last, sentenceEndings.contains(lastChar) {
                flush()
            }
        }
        flush()
        dialogues = result
    }
    
    func colorForSpeaker(_ speakerId: String?) -> Color {
        let colors: [Color] = [
            .detailPrimary,
            .detailSecondary,
            .detailTertiary,
            .detailQuarternary,
            .detailQuinary
        ]
        guard let id = speakerId else { return .textSecondary }
        if let idx = speakerColorMap[id] {
            return colors[idx]
        } else {
            // Assign next unused color index
            let assignedIndex = nextColorIndex
            speakerColorMap[id] = assignedIndex
            nextColorIndex = (nextColorIndex + 1) % colors.count
            return colors[assignedIndex]
        }
    }
    
    private static func formatSpeakerName(_ id: String) -> String {
        id
            .replacingOccurrences(
                of: "speaker_",
                with: "\(String(localized: .sumaryChipCountLabelSingular)) ",
                options: .caseInsensitive
            )
    }

    static func formatTime(_ seconds: Double) -> String {
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let mins = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, mins, secs)
        } else {
            return String(format: "%d:%02d", mins, secs)
        }
    }
}
