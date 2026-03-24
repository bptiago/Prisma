//
//  HomeViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation
import SwiftUI

@Observable
final class HomeViewModel {
    
    var isFileImporterPresented: Bool = false
    private(set) var importedFile: ImportedFile?
    private var error: Error? // Error should be displayed as toast or something else
    
    func setImportedFile(with url: URL) {
        do {
            guard let name = getFileName(from: url),
                  let size = try getFileSize(from: url),
                  let data = try getFileData(from: url) else {
                throw FileException.unableToGetFileInformation
            }
            
            self.importedFile = ImportedFile(
                url: url,
                data: data,
                name: name,
                path: url.relativePath,
                ext: url.pathExtension,
                size: size
            )
        } catch {
            setError(with: error)
        }
    }
    
    func setError(with error: Error) {
        NSLog("Error: \(error.localizedDescription)")
        self.error = error
    }
    
    func removeImportedFile() {
        withAnimation {
            importedFile = nil
        }
    }
    
    func presentFileImporter() {
        isFileImporterPresented = true
    }
    
    // MARK: - Helper functions
    
    private func getFileName(from url: URL) -> String? {
        return url.pathComponents.last
    }
    
    private func getFileSize(from url: URL) throws -> Double? {
        let _ = url.startAccessingSecurityScopedResource()
        defer { url.stopAccessingSecurityScopedResource() }
        
        let attributes = try FileManager.default.attributesOfItem(
            atPath: url.relativePath
        )
        return attributes[.size] as? Double
    }
    
    private func getFileData(from url: URL) throws -> Data? {
        let _ = url.startAccessingSecurityScopedResource()
        defer { url.stopAccessingSecurityScopedResource() }
        
        let data = try Data(contentsOf: url)
        return data
    }
}
