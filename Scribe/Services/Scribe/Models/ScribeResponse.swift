//
//  ScribeResponse.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation

// MARK: NOT ALL PARAMETERS FROM THE RESPONSE ARE SPECIFIED
// MARK: IF SOMETHING IS NOT SHOWING, LOOK IT IT'S INCLUDED OR NOT

struct ScribeResponse: Codable {
    let languageCode: String
    let languageProbability: Double
    let text: String
    let words: [ScribeWord]
    let channelIndex: Int?
    let additionalFormats: [ScribeAdditionalFormat]?
    let transcriptionId: String?
//    let entities: [ScribeEntity]

    enum CodingKeys: String, CodingKey {
        case languageCode = "language_code"
        case languageProbability = "language_probability"
        case text, words
        case channelIndex = "channel_index"
        case additionalFormats = "additional_formats"
        case transcriptionId = "transcription_id"
    }
    
    init(data: Data) throws {
        let decoder = JSONDecoder()
        self = try decoder.decode(ScribeResponse.self, from: data)
    }
}

struct ScribeWord: Codable {
    let text: String
    let type: ScribeWordType
    let logprob: Double
    let start: Double?
    let end: Double?
    let speakerId: String?
    let characters: [ScribeCharacter]?

    enum CodingKeys: String, CodingKey {
        case text, type, logprob, start, end, characters
        case speakerId = "speaker_id"
    }
    
    enum ScribeWordType: String, Codable {
        case word
        case spacing
        case audioEvent = "audio_event"
    }
}

struct ScribeCharacter: Codable {
    let text: String
    let start: Double?
    let end: Double?
}

struct ScribeAdditionalFormat: Codable {
    let requestedFormat: String
    let fileExtension: String
    let contentType: String
    let isBase64Encoded: Bool
    let content: String
    
    enum CodingKeys: String, CodingKey {
        case requestedFormat = "requested_format"
        case fileExtension = "file_extension"
        case contentType = "content_type"
        case isBase64Encoded = "is_base64_encoded"
        case content
    }
}
