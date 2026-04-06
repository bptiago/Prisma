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
    private(set) var dialogues: [Dialogue] = []
    
    /// Groups words into sentences by speaker and sentence-ending punctuation.
    /// Returns an array of Dialogue objects for chat display.
    func loadDialogues(transcript: ScribeResponse) {
        var result: [Dialogue] = []
        var currentWords: [ScribeWord] = []
        var currentSpeaker: String? = nil
        let sentenceEndings: Set<Character> = [".", "?", "!"]
        
        func flush() {
            guard !currentWords.isEmpty else { return }
            let text = currentWords.map { $0.text }.joined(separator: " ")
            let startTime = currentWords.first?.start ?? 0
            let speakerId = currentWords.first?.speakerId
            let name = speakerId ?? "Speaker"
            let time = formatTime(startTime)
            result.append(Dialogue(name: name, time: time, text: text, speakerId: speakerId))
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
        guard let id = speakerId else { return .textSecondary }
        let colors: [Color] = [
            .detailPrimary,
            .detailSecondary,
            .detailTertiary,
            .detailQuarternary,
            .detailQuinary
        ]
        let hash = abs(id.hashValue)
        return colors[hash % colors.count]
    }
    
    private func formatTime(_ seconds: Double) -> String {
        guard seconds > 0 else { return "00:00" }
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
