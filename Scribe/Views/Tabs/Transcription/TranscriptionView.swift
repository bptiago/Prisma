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

    @State private var audioPlayerViewModel: AudioPlayerViewModel
    @State private var dialogueViewModel: DialogueViewModel
    let transcript: TranscriptModel

    init(
        transcript: TranscriptModel,
        audioPlayerViewModel: AudioPlayerViewModel = AudioPlayerViewModel(),
        dialogueViewModel: DialogueViewModel = DialogueViewModel()
    ) {
        self.transcript = transcript
        _audioPlayerViewModel = State(wrappedValue: audioPlayerViewModel)
        _dialogueViewModel = State(wrappedValue: dialogueViewModel)
    }
    
    private func onPaywallButtonPress() {
        dialogueViewModel.isPaywallPresented = true
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            AppNavigationBar(
                title: String(localized: .transcriptionTitle),
                onBack: coordinator.popToRoot,
                onPaywall: onPaywallButtonPress
            )
            
            VStack(spacing: Spacing.lg) {
                AudioPlayer(viewModel: audioPlayerViewModel)
                    .padding(.horizontal, Padding.md)

                if dialogueViewModel.dialogues.isEmpty {
                    Text(String(localized: .transcriptionEmptyLabel))
                        .foregroundStyle(.white)
                        .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    DialoguesList(
                        dialogues: dialogueViewModel.dialogues,
                        handleColor: dialogueViewModel.colorForSpeaker(_:),
                        action: audioPlayerViewModel.seekTo(time:)
                    )
                }
            }
        }
        .ignoresSafeArea(edges: .top)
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
        .background(background)
    }

    private var background: some View {
        Rectangle()
            .fill(Gradient.accentGradient)
            .overlay(alignment: .top) {
                PolygonBackground()
                    .frame(height: 300)
            }
            .overlay(alignment: .bottom) {
                PolygonBackground()
                    .rotationEffect(.degrees(180))
                    .frame(height: 300)
            }
            .ignoresSafeArea(edges: .bottom)
    }
}

private struct DialoguesList: View {
    var dialogues: [Dialogue]
    var handleColor: (String?) -> Color
    var action: (Double) -> Void

    private func toClipboard(text: String) {
        UIPasteboard.general.string = text
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.lg) {
                ForEach(dialogues) { dialogue in
                    ChatDialogue(
                        personName: dialogue.name,
                        time: DialogueViewModel.formatTime(dialogue.timeValue),
                        message: dialogue.text,
                        color: handleColor(dialogue.speakerId),
                        action: { action(dialogue.timeValue) }
                    )
                    .contextMenu {
                        Button(
                            String(localized: .transcriptionContextmenuGoTo),
                            systemImage: "play.circle",
                            action: { action(dialogue.timeValue) }
                        )
                        Button(
                            String(localized: .transcriptionContextmenuCopyLabel),
                            systemImage: "document.on.document",
                            action: { toClipboard(text: dialogue.text) }
                        )
                    }
                    .padding(.horizontal, Padding.md)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var c = Coordinator()
    let vmAudio = AudioPlayerViewModel()
    let vmDialogue = DialogueViewModel()
    let t = TranscriptModel(data: ScribeResponse.mock, file: ImportedFile.mock)

    TranscriptionView(
        transcript: t,
        audioPlayerViewModel: vmAudio,
        dialogueViewModel: vmDialogue,
    )
    .environment(c)
}
