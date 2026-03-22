//
//  HomeView.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import SwiftUI
internal import UniformTypeIdentifiers

struct HomeView: View {
    
    @State private var homeViewModel = HomeViewModel()
    
    var body: some View {
        VStack {
            Text("Press the button to select a file")
            Button("Select a file") {
                homeViewModel.presentFileImporter()
            }
        }
        // Should also allow to select files outside the app and open then with the menu
        .fileImporter(
            isPresented: $homeViewModel.isFileImporterPresented,
            allowedContentTypes: [.mp3, .wav, .audio],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    // should show button to proceed to transcription
                    homeViewModel.setImportedFile(with: url)
                    
                case .failure(let error):
                    // should hide the button for transcription
                    // should show feedback message.
                    homeViewModel.setError(with: error)
                }
            }
        )
    }
}

#Preview {
    HomeView()
}
