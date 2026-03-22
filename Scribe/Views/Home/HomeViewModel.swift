//
//  HomeViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation

@Observable
final class HomeViewModel {
    
    var isFileImporterPresented: Bool = false
    private var importedFile: Data?
    private var error: Error? // Error should be displayed as toast
    
    func setImportedFile(with url: URL) {
        if url.startAccessingSecurityScopedResource() {
            do {
                let data = try Data(contentsOf: url)
                self.importedFile = data
            } catch {
                setError(with: error)
            }
        }
        url.stopAccessingSecurityScopedResource()
    }
    
    func setError(with error: Error) {
        NSLog("Error: \(error.localizedDescription)")
        self.error = error
    }
    
    func presentFileImporter() {
        isFileImporterPresented = true
    }
}
