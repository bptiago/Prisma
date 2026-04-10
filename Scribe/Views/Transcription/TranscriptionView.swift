//
//  TranscriptionView.swift
//  Scribe
//
//  Created by Tiago Prestes on 25/03/26.
//

import SwiftUI
import Foundation
import FoundationModels

struct TranscriptionView: View {
    @Environment(Coordinator.self) private var coordinator
    
    @State private var audioPlayerViewModel = AudioPlayerViewModel()
    @State private var dialogueViewModel = DialogueViewModel()
    @State private var summaryViewModel = SummaryViewModel()

    let transcript: ScribeResponse
    let file: ImportedFile
//    let transcript: TranscriptModel

    init(
        transcript: ScribeResponse,
        file: ImportedFile,
        audioPlayerViewModel: AudioPlayerViewModel = AudioPlayerViewModel(),
        summaryViewModel: SummaryViewModel = SummaryViewModel(),
        dialogueViewModel: DialogueViewModel = DialogueViewModel()
    ) {
        self.transcript = transcript
        self.file = file
        _audioPlayerViewModel = State(wrappedValue: audioPlayerViewModel)
        _dialogueViewModel = State(wrappedValue: dialogueViewModel)
    }
    
    private func onBackButtonPress() {
        coordinator.pop()
    }
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: String(localized: .transcriptionTitle),
                onBack: onBackButtonPress
            )
            
            VStack(spacing: Spacing.lg) {
                AudioPlayer(viewModel: audioPlayerViewModel)
                if dialogueViewModel.dialogues.isEmpty {
                    Text(String(localized: .transcriptionEmptyLabel))
                        .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    ScrollView {
                        LazyVStack(spacing: Spacing.lg) {
                            ForEach(dialogueViewModel.dialogues) { dialogue in
                                ChatDialogue(
                                    personName: dialogue.name,
                                    time: DialogueViewModel.formatTime(dialogue.timeValue),
                                    message: dialogue.text,
                                    color: dialogueViewModel.colorForSpeaker(dialogue.speakerId),
                                    action: {
                                        audioPlayerViewModel.seekTo(time: dialogue.timeValue)
                                    }
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Padding.md)
        }
        .ignoresSafeArea(edges: .top)
        .onAppear {
            audioPlayerViewModel.loadAudio(data: file.data)
            dialogueViewModel.loadDialogues(transcript: transcript)
        }
        .task {
            if summaryViewModel.summaryItems.isEmpty {
                summaryViewModel.loadSummaries(text: transcript.text)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            FloatingButton {
                coordinator.push(
                    .summary(summaryViewModel)
                )
            }
            .safeAreaPadding(.trailing)
        }
        .background(.base)
    }
}

#Preview {
    @Previewable @State var c = Coordinator()
    let vmAudio = AudioPlayerViewModel()
    let vmDialogue = DialogueViewModel()
    let vmSummary = SummaryViewModel()

    TranscriptionView(
        transcript: ScribeResponse.mock,
        file: ImportedFile.mock,
        audioPlayerViewModel: vmAudio,
        summaryViewModel: vmSummary,
        dialogueViewModel: vmDialogue,
    )
    .environment(c)
}
