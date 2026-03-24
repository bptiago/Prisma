//
//  ScribeService.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import Foundation

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            self.append(data)
        }
    }
}

class ScribeService {
    private let BASE_URL: String = "https://api.elevenlabs.io/v1/speech-to-text"
    private let API_KEY: String
    
    init() throws {
        guard let key = readPlistDict(for: "secrets", in: "SCRIBE_API_KEY") else {
            NSLog("Unable to get API key")
            throw ScribeException.missingApiKey
        }
        API_KEY = key
    }
    
    // SHOULD RECEIVE FILENAME AND FILEDATA AS PARAMETERS
    func createTranscript() async throws -> ScribeResponse {
        // Might remove this
        guard let path = Bundle.main.path(forResource: "test", ofType: "mp3") else {
            print("Error: Could not find test.mp3 in the app bundle.")
            throw ScribeException.invalidFileName
        }
        let fileURL = URL(fileURLWithPath: path)
        let fileData = try Data(contentsOf: fileURL)
        let filename = fileURL.lastPathComponent
        
        // Setup request
        guard let url = URL(string: "\(BASE_URL)?enable_logging=true") else {
            throw ScribeException.unableToUseURL
        }
        
        // Headers
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue(API_KEY, forHTTPHeaderField: "xi-api-key")
        
        
        // Body
        var httpBody = Data()
        
        let parameters: [String: String] = [
            "model_id": "scribe_v2",
            "language_code": "en",
            "tag_audio_events": "true",
            "diarize": "true"
        ]
        
        for (key, value) in parameters {
            httpBody.append("--\(boundary)\r\n")
            httpBody.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            httpBody.append("\(value)\r\n")
        }
        httpBody.append("--\(boundary)\r\n")
        httpBody.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n")
        httpBody.append("Content-Type: audio/mpeg\r\n\r\n") // Critical for the server to recognize the file
        httpBody.append(fileData)
        httpBody.append("\r\n")
        httpBody.append("--\(boundary)--\r\n") // Close the Body
        
        request.httpBody = httpBody
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let error = String(data: data, encoding: .utf8) ?? "Unknown Error"
            NSLog("Error in generating transcript: \(error)")
            throw ScribeException.serverError
        }
        
        let parsedResponse = try ScribeResponse(data: data)
        return parsedResponse
    }
}
