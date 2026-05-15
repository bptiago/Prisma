//
//  HomeViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation
import SwiftUI
import AVFoundation
import RevenueCat

enum PickerSelection: Int {
    case importFile = 0
    case record = 1
}

@Observable
class HomeViewModel {
    // State properties
    var isFileImporterPresented: Bool = false
    var isPaywallPresented: Bool = false
    var isOnboardingSelected: Bool = false
    var pickerSelection: PickerSelection = .importFile
    private(set) var importedFile: ImportedFile?
    private(set) var isLoading: Bool = false
    private var error: Error? // Error should be displayed as toast or something else

    // Dependencies
    private var scribeService: ScribeService?
    private var coordinator: Coordinator?
    private let userStorage: UserStorage

    init(
        scribeService: ScribeService? = nil,
        userStorage: UserStorage = UserStorage()
    ) {
        self.scribeService = try? ScribeService()
        self.userStorage = userStorage
    }

    /// Checks access proactively when HomeView appears
    @MainActor
    func checkAccessOnAppear() async {
        if !userStorage.hasReachedLimit {
            isPaywallPresented = false
            return
        }

        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            if customerInfo.entitlements["Prisma Pro"]?.isActive == true {
                isPaywallPresented = false
                return
            }
        } catch {
            print("RevenueCat Error: \(error.localizedDescription)")
        }

        isPaywallPresented = true
    }

    /// Checks RevenueCat subscription status and UserStorage limits
    @MainActor
    func hasAccess() async -> Bool {
        if !userStorage.hasReachedLimit {
            return true
        }

        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            if customerInfo.entitlements["Prisma Pro"]?.isActive == true {
                return true
            }
        } catch {
            print("RevenueCat Error: \(error.localizedDescription)")
            handleError(error)
        }

        /// not Pro and limit reached? Trigger paywall
        isPaywallPresented = true
        return false
    }

    @MainActor
    func generateTranscript(_ file: ImportedFile) {
        guard let service = scribeService else {
            NSLog("Error: service not set (nil value)")
            return
        }

        Task {
            guard await hasAccess() else { return }

            isLoading = true
            defer { isLoading = false }

            do {
                let response = try await service.createTranscript(
                    fileName: file.name,
                    fileData: file.data
                )
                coordinator?.push(
                    .tabsContainer(.init(data: response, file: file))
                )
                userStorage.addToUsedMinutes(file.duration)
                userStorage.incrementUsageCount()
                setImportedFile(with: nil) /// Clear imported file after processing
            } catch {
                handleError(error)
            }
        }
    }

    func setImportedFile(with url: URL) {
        Task {
            do {
                guard let name = getFileName(from: url),
                      let size = try getFileSize(from: url),
                      let data = try getFileData(from: url) else {
                    throw FileException.unableToGetFileInformation
                }
                
                let duration = await getAudioDuration(from: url) ?? 0.0
                if duration < Constants.MIN_FILE_DURATION {
                    throw FileException.fileDurationIsTooShort
                } else if duration > Constants.MAX_FILE_DURATION {
                    throw FileException.fileDurationIsTooLong
                }

                self.importedFile = ImportedFile(
                    url: url,
                    data: data,
                    name: name,
                    path: url.relativePath,
                    ext: url.pathExtension,
                    size: size,
                    duration: duration
                )
            } catch {
                handleError(error)
            }
        }
    }

    func setImportedFile(with file: ImportedFile?) {
        importedFile = file
    }

    func setCoordinator(with coordinator: Coordinator) {
        self.coordinator = coordinator
    }

    func removeImportedFile() {
        withAnimation {
            importedFile = nil
        }
    }

    func handleError(_ error: Error) {
        if let fileError = error as? FileException {
            self.presentError(with: fileError.message)
        } else if let scribeError = error as? ScribeException {
            self.presentError(with: scribeError.message)
        } else {
            self.presentError(with: String(localized: .errorUnknownMessage))
        }
    }

    private func presentError(with message: String) {
        coordinator?.present(toast: .error(message))
    }

    func presentFileImporter() {
        Task {
            if await hasAccess() {
                isFileImporterPresented = true
            }
        }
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

    private func getAudioDuration(from url: URL) async -> Double? {
        let _ = url.startAccessingSecurityScopedResource()
        defer { url.stopAccessingSecurityScopedResource() }

        let asset = AVURLAsset(url: url)
        do {
            let duration = try await asset.load(.duration)
            let durationInSeconds = CMTimeGetSeconds(duration)
            guard durationInSeconds.isFinite else {
                throw FileException.unableToGetAudioDuration
            }
            return durationInSeconds / 60.0
        } catch {
            print("Failed to load audio duration: \(error)")
            return nil
        }
    }
}
