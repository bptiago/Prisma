//
//  TranscriptionView.swift
//  Scribe
//
//  Created by Tiago Prestes on 25/03/26.
//

import SwiftUI
import RevenueCat
import RevenueCatUI

struct TranscriptionView: View {
    @Environment(Coordinator.self) private var coordinator
    
    @State private var audioPlayerViewModel = AudioPlayerViewModel()
    @State private var dialogueViewModel = DialogueViewModel()
    @State private var summaryViewModel = SummaryViewModel()
    let transcript: TranscriptModel

    init(
        transcript: TranscriptModel,
        audioPlayerViewModel: AudioPlayerViewModel = AudioPlayerViewModel(),
        summaryViewModel: SummaryViewModel = SummaryViewModel(),
        dialogueViewModel: DialogueViewModel = DialogueViewModel()
    ) {
        self.transcript = transcript
        _audioPlayerViewModel = State(wrappedValue: audioPlayerViewModel)
        _dialogueViewModel = State(wrappedValue: dialogueViewModel)
    }
    
    private func onBackButtonPress() {
        coordinator.pop()
    }

    private func onPaywallButtonPress() {
        dialogueViewModel.isPaywallPresented = true
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: String(localized: .transcriptionTitle),
                onBack: onBackButtonPress,
                onPaywall: onPaywallButtonPress
            )
            
            VStack(spacing: Spacing.lg) {
                AudioPlayer(viewModel: audioPlayerViewModel)
                if dialogueViewModel.dialogues.isEmpty {
                    Text(String(localized: .transcriptionEmptyLabel))
                        .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    // TODO: COMPONENTIZAR ISSO PARA TIRAR FICAR LEGÍVEL
                    ScrollView {
                        LazyVStack(spacing: Spacing.lg) {
                            ForEach(dialogueViewModel.dialogues) { dialogue in
                                ChatDialogue(
                                    personName: dialogue.name,
                                    time: DialogueViewModel.formatTime(dialogue.timeValue),
                                    message: dialogue.text,
                                    color: dialogueViewModel.colorForSpeaker(dialogue.speakerId),
                                    action: { audioPlayerViewModel.seekTo(time: dialogue.timeValue) }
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
            audioPlayerViewModel.loadAudio(data: transcript.file.data)
            dialogueViewModel.loadDialogues(transcript: transcript.data)
        }
        .task {
            if summaryViewModel.summaryItems.isEmpty && !summaryViewModel.isLoading {
                summaryViewModel.loadSummaries(from: transcript)
            }
        }
        .fullScreenCover(isPresented: $dialogueViewModel.isPaywallPresented) {
            PaywallView(displayCloseButton: true)
                .onPurchaseCompleted { customerInfo in
                    dialogueViewModel.isPaywallPresented = false
                }
                .onRestoreCompleted { customerInfo in
                    if customerInfo.entitlements["Prisma Pro"]?.isActive == true {
                        dialogueViewModel.isPaywallPresented = false
                    }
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
    let t = TranscriptModel(data: ScribeResponse.mock, file: ImportedFile.mock)

    TranscriptionView(
        transcript: t,
        audioPlayerViewModel: vmAudio,
        summaryViewModel: vmSummary,
        dialogueViewModel: vmDialogue,
    )
    .environment(c)
}
