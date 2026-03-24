//
//  HomeView.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import SwiftUI
internal import UniformTypeIdentifiers

// (in order of pritority)
// TODO: apple intelligence setup to resume transcript
// TODO: make feedback toast appear when error happens
// TODO: allow to select files outside the app and open then with the menu
// TODO: allow multiple file selection

struct HomeView: View {
    
    @State private var homeViewModel = HomeViewModel()
    
    var body: some View {
        VStack {
            Text("Press the button to select a file")
            Button("Select a file") {
                homeViewModel.presentFileImporter()
            }
            
            // Show button and selected file info
            if let file = homeViewModel.importedFile {
                Text("File selected: \(file.name)")
                Text("File path: \(file.path)")
                Text("Extension: \(file.ext)")
            }
        }
        .fileImporter(
            isPresented: $homeViewModel.isFileImporterPresented,
            allowedContentTypes: [.mp3, .wav, .audio],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    homeViewModel.setImportedFile(with: url)
                case .failure(let error):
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
