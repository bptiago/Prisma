//
//  HomeViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation
import SwiftUI

enum PickerSelection: Int {
    case importFile = 0
    case record = 1
}

@Observable
class HomeViewModel {
    var isFileImporterPresented: Bool = false
    var pickerSelection: PickerSelection = .importFile
    private(set) var importedFile: ImportedFile?
    private(set) var isLoading: Bool = false
    private var error: Error? // Error should be displayed as toast or something else
    
    // SERVICE (CHANGE LATER)
    private var scribeService: ScribeService?
    private var coordinator: Coordinator?
    
    init(
        scribeService: ScribeService? = nil
    ) {
        self.scribeService = try? ScribeService()
    }
    
    func generateTranscript(_ file: ImportedFile) {
        guard let service = scribeService else {
            NSLog("Error: service not set (nil value)")
            return
        }
        
        isLoading = true
        
        Task {
            defer { isLoading = false }
            
            do {
                let response = try await service.createTranscript(
                    fileName: file.name,
                    fileData: file.data
                )
                coordinator?.push(.transcription(response, file))
            } catch {
                print(error.localizedDescription)
                setError(with: error)
            }
        }
    }
    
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
    
    func setImportedFile(with file: ImportedFile) {
        importedFile = file
    }
    
    func setError(with error: Error) {
        NSLog("Error: \(error.localizedDescription)")
        self.error = error
    }
    
    func setCoordinator(with coordinator: Coordinator) {
        self.coordinator = coordinator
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
