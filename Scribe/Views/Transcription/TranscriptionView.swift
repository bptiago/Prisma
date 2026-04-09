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
    
    let transcript: ScribeResponse
    let file: ImportedFile
    
    init(
        transcript: ScribeResponse,
        file: ImportedFile,
        audioPlayerViewModel: AudioPlayerViewModel = AudioPlayerViewModel(),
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
        .overlay(alignment: .bottomTrailing) {
            FloatingButton {
                coordinator.push(.summary(transcript))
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
    
    TranscriptionView(
        transcript: ScribeResponse.mock,
        file: ImportedFile.mock
    )
    .environment(c)
}
