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
    let transcript: ScribeResponse
    
//    private let service = GenerativeService()
    private let service = GenerativeService()
    
    var body: some View {
        VStack {
            Button("Try to get summary") {
                generateSummary()
            }
        }
        .onAppear {
            print(transcript.text)
        }
    }
    
    private func generateSummary() {
        Task {
            do {
                let _ = try await service.multisessionProcessing(for: transcript.text)
//                // 1. Get Primary Macro Analysis
//                // Note: generateChunkedData returns the struct (e.g., PrimaryGenerativeModel) directly
//                let primary: PrimaryGenerativeModel = try await service.generateChunkedData(
//                    with: transcript.text,
//                    for: .primarySection
//                )
//                
//                // 2. Get Secondary Situational Depth
//                let secondary: SecondaryGenerativeModel = try await service.generateChunkedData(
//                    with: transcript.text,
//                    for: .secundarySection
//                )
//                
//                // 3. Get Actionable Goals
//                let goals: GoalsGenerativeModel = try await service.generateChunkedData(
//                    with: transcript.text,
//                    for: .goalsSection
//                )
//                
//                // Now you can access properties directly (e.g., primary.category)
//                print(primary)
//                print(secondary)
//                print(goals)
//                
//                // To update your UI, you would typically assign these to @State variables
//                // await MainActor.run {
//                //    self.summaryResult = primary.summary
//                // }
                
            } catch {
                print("Generation Error: \(error.localizedDescription)")
            }
        }
    }
}
//
//#Preview {
//    TranscriptionView()
//}
