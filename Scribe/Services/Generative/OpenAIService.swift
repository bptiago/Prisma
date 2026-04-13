//
//  OpenAIService.swift
//  Scribe
//
//  Created by Tiago Prestes on 12/04/26.
//

import Foundation
import OpenAI

class OpenAIService: GenerativeServicing {
    private let client: OpenAI
    private let model: Model

    init() {
        guard let key = readPlistDict(for: "secrets", in: "OPENAI_API_KEY") else {
            fatalError("Missing API key")
        }
        self.client = OpenAI(apiToken: key)
        self.model = .gpt5_mini
    }

    func multisessionProcessing(for transcript: String, section: GenerativeSection) async throws -> String {
        let chunks = chunkTranscript(transcript)
        guard !chunks.isEmpty else {
            throw GenerativeException.emptyResponse
        }

        // First pass: summarize each chunk sequentially (preserves context flow)
        var summaries: [String] = []
        for (index, chunk) in chunks.enumerated() {
            let prompt = createPrompt(
                chunk: chunk,
                previousSummary: summaries.last ?? "",
                section: section
            )
            let response = try await sendChatRequest(prompt: prompt)

            NSLog(
                "PROCESSING: summarized chunk \(index) of \(chunks.count - 1) for \(section)"
            )
            summaries.append(response)
        }

        // Pairwise reduction until one summary remains
        while summaries.count > 1 {
            summaries = try await withThrowingTaskGroup(of: (Int, String).self) { group in
                NSLog("PROCESSING: summaries count \(summaries.count)")

                for i in stride(from: 0, to: summaries.count, by: 2) {
                    let idx = i / 2
                    if i + 1 < summaries.count {
                        let combined = summaries[i] + "\n\n" + summaries[i + 1]
                        let section = section
                        group.addTask {
                            let prompt = await self.createPrompt(
                                chunk: combined,
                                previousSummary: "",
                                section: section
                            )
                            return (idx, try await self.sendChatRequest(prompt: prompt))
                        }
                    } else {
                        let carry = summaries[i]
                        group.addTask { (idx, carry) }
                    }
                }
                var results = [(Int, String)]()
                for try await result in group { results.append(result) }
                return results.sorted { $0.0 < $1.0 }.map(\.1)
            }
        }

        return summaries.first ?? ""
    }

    func streamSummary(prompt: String) async throws {
        let query = ChatQuery(
            messages: [.init(role: .developer, content: prompt)!],
            model: model,
            stream: true // Enable streaming
        )

        for try await result in client.chatsStream(query: query) {
            if let content = result.choices.first?.delta.content {
                print(content) // Update your UI/State here in real-time
            }
        }
    }

    private func sendChatRequest(prompt: String) async throws -> String {
        let query = ChatQuery(
            messages: [.init(role: .developer, content: prompt)!],
            model: model,
        )

        let response = try await client.chats(query: query)
        guard let content = response.choices.first?.message.content else {
            throw GenerativeException.emptyResponse
        }

        return content
    }
}
