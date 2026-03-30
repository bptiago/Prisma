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
    @Environment(\.dismiss) private var dismiss
    
    @State private var transcriptionViewModel = TranscriptionViewModel()
    
    let transcript: ScribeResponse
    let file: ImportedFile
    
    var body: some View {
        VStack {
            AppNavigationBar()
            
            VStack {
                if transcriptionViewModel.isFileLoaded {
                    AudioPlayer(viewModel: transcriptionViewModel)
                }
                
                ScrollView {
                    LazyVStack(spacing: Spacing.lg) {
                        ForEach(transcript.dialogues(), id: \ .self) { dialogue in
                            ChatDialogue(
                                personName: dialogue.name,
                                time: dialogue.time,
                                message: dialogue.text,
                                color: colorForSpeaker(dialogue.speakerId)
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, Padding.md)
        }
        .ignoresSafeArea(edges: .top)
        .onAppear {
            transcriptionViewModel.loadAudio(data: file.data)
            print(transcript.text)
        }
    }
    
    private func colorForSpeaker(_ speakerId: String?) -> Color {
        // Simple color assignment for demo; customize as needed
        guard let id = speakerId else { return .appGray }
        let colors: [Color] = [.appGray, .appWine, .appBrown, .appLightGray]
        let hash = abs(id.hashValue)
        return colors[hash % colors.count]
    }
}

#Preview {
    @Previewable @State var c = Coordinator()
    let mockFile = ImportedFile(
        url: URL(string: "file:///mock/path/audio.mp3")!,
        data: Data(),
        name: "audio.mp3",
        path: "/mock/path/audio.mp3",
        ext: "mp3",
        size: 123456.0
    )
    TranscriptionView(
        transcript: .init(),
        file: mockFile
    )
    .environment(c)
}
