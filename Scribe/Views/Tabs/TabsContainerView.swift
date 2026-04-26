//
//  TabsContainerView.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//

import SwiftUI

struct TabsContainerView: View {
    @Environment(Coordinator.self) private var coordinator
    let transcript: TranscriptModel

    @State private var audioPlayerViewModel = AudioPlayerViewModel()
    @State private var dialogueViewModel = DialogueViewModel()
    @State private var summaryViewModel = SummaryViewModel()
    @State private var isFocusToggled: Bool = false

    private func onFocusAction() {}

    var body: some View {
        @Bindable var coordinator = coordinator

        ZStack {
            switch coordinator.tab {
            case .transcription:
                TranscriptionView(
                    transcript: transcript,
                    audioPlayerViewModel: audioPlayerViewModel,
                    dialogueViewModel: dialogueViewModel
                )
                .environment(coordinator)
                .ignoresSafeArea(edges: .top)
            case .summary:
                SummaryView(summaryViewModel: summaryViewModel)
                    .environment(coordinator)
            case .focus:
                EmptyView()
            }

            if isFocusToggled {
                // TODO: maybe create a VStack with a dummy layer background for the bottom and only move the actual keyboard part
                FocusCard(
                    prompt: $summaryViewModel.focusPrompt,
                    onSetFocus: summaryViewModel.loadFocusedSummary
                )
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea()
                    .transition(.move(edge: .bottom)) // TODO: need to find a fix for this
                    .zIndex(2)
                /// zIndex needs to be explicity set for compiler to track
                /// the layers and not cut out the removal animation
            }

            CustomTabBar(
                selectedTab: coordinator.tab,
                isFocusToggled: $isFocusToggled,
                onFocusAction: onFocusAction
            )
            .padding(.horizontal, 25)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(.keyboard) /// This is cool, didn't knew about it
            .zIndex(3)
        }
        .onAppear {
            audioPlayerViewModel.loadAudio(data: transcript.file.data)
            dialogueViewModel.loadDialogues(transcript: transcript.data)
        }
        .task {
            if summaryViewModel.summaryItems.isEmpty && !summaryViewModel.isLoading {
                summaryViewModel.loadSummaries(from: transcript)
            }
        }
        /// Allows to dismiss keyboard when clicking outside
        .contentShape(Rectangle())
        .onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil
            )
        }
    }
}

#Preview {
    let c = Coordinator()
    let t = TranscriptModel(data: ScribeResponse.mock, file: ImportedFile.mock)
    TabsContainerView(
        transcript: t
    )
        .environment(c)
}
