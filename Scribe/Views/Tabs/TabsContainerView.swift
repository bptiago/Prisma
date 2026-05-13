//
//  TabsContainerView.swift
//  Prisma
//
//  Created by Tiago Prestes on 25/04/26.
//

import SwiftUI

struct TabsContainerView: View {
    @Environment(Coordinator.self) private var coordinator
    @FocusState private var isFocused: Bool
    let transcript: TranscriptModel

    @State private var audioPlayerViewModel = AudioPlayerViewModel()
    @State private var dialogueViewModel = DialogueViewModel()
    @State private var summaryViewModel = SummaryViewModel()

    @State private var isFocusToggled: Bool = false
    @State private var isSearchToggled: Bool = false
    @FocusState private var isSearchFocused: Bool

    private var selectedTab: Tab { coordinator.tab }
    private var showFocusButton: Bool {
        selectedTab == .summary /*&& !summaryViewModel.summaryItems.isEmpty*/
    }
    private var showSearchButton: Bool {
        selectedTab == .transcription
    }

    private let tabBarHeight: CGFloat = 120

    private func onFocusAction() {}

    var body: some View {
        @Bindable var coordinator = coordinator

        ZStack {
            switch selectedTab {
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
                Rectangle()
                    .fill(.gradientStart)
                    .frame(height: tabBarHeight)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea(edges: .bottom)
                    .ignoresSafeArea(.keyboard)
                    .transition(.move(edge: .bottom))
                    .zIndex(1)

                FocusCard(
                    prompt: $summaryViewModel.focusPrompt,
                    isFocused: $isFocused,
                    onSetFocus: { Task { await summaryViewModel.loadFocusedSummary() } },
                    isLoading: summaryViewModel.isLoading
                )
                .frame(maxHeight: .infinity, alignment: .bottom)
                .safeAreaPadding(.bottom, isFocused ? 0 : tabBarHeight - 40)
                .transition(.move(edge: .bottom))
                .zIndex(2)
                /// zIndex needs to be explicity set for compiler to track
                /// the layers and not cut out the removal animation
            }

            if isSearchToggled {
                Rectangle()
                    .fill(.gradientStart)
                    .frame(height: tabBarHeight)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea(edges: .bottom)
                    .ignoresSafeArea(.keyboard)
                    .transition(.move(edge: .bottom))
                    .zIndex(1)

                SearchCard(
                    searchText: $dialogueViewModel.searchText,
                    matchLabel: dialogueViewModel.matchCountLabel,
                    isFocused: $isSearchFocused,
                    onNext: dialogueViewModel.nextMatch,
                    onPrevious: dialogueViewModel.previousMatch,
                    onDismiss: {
                        dialogueViewModel.clearSearch()
                    }
                )
                .frame(maxHeight: .infinity, alignment: .bottom)
                .safeAreaPadding(.bottom, isSearchFocused ? 0 : tabBarHeight - 40)
                .transition(.move(edge: .bottom))
                .zIndex(2)
            }

            CustomTabBar(
                selectedTab: selectedTab,
                showFocusButton: showFocusButton,
                showSearchButton: showSearchButton,
                isFocusToggled: $isFocusToggled,
                isSearchToggled: $isSearchToggled,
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
                await summaryViewModel.loadSummaries(from: transcript)
            }
        }
        .onChange(of: dialogueViewModel.searchText) { _, _ in
            dialogueViewModel.performSearch()
        }
        .onChange(of: coordinator.tab) { _, newTab in
            if newTab != .transcription && isSearchToggled {
                isSearchToggled = false
                dialogueViewModel.clearSearch()
            }
        }
        .onChange(of: isSearchToggled) { _, newValue in
            if !newValue { dialogueViewModel.clearSearch() }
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
