//
//  ScribeResponse.swift
//  Scribe
//
//  Created by Tiago Prestes on 20/03/26.
//

import Foundation

// MARK: NOT ALL PARAMETERS FROM THE RESPONSE ARE SPECIFIED
// MARK: IF SOMETHING IS NOT SHOWING, LOOK IF IT'S INCLUDED OR NOT

struct ScribeResponse: Codable, Hashable {
    let languageCode: String
    let languageProbability: Double
    let text: String
    let words: [ScribeWord]
    let channelIndex: Int?
    let additionalFormats: [ScribeAdditionalFormat]?
    let transcriptionId: String?
    let entities: [ScribeEntity]?

    enum CodingKeys: String, CodingKey {
        case languageCode = "language_code"
        case languageProbability = "language_probability"
        case text, words, entities
        case channelIndex = "channel_index"
        case additionalFormats = "additional_formats"
        case transcriptionId = "transcription_id"
    }
    
    init(data: Data) throws {
        let decoder = JSONDecoder()
        self = try decoder.decode(ScribeResponse.self, from: data)
    }
}

extension ScribeResponse {
    // Mock Init
    init() {
        languageCode = ""
        languageProbability = 0
        text = ""
        words = []
        channelIndex = nil
        additionalFormats = nil
        transcriptionId = nil
        entities = nil
    }
}

struct ScribeWord: Codable, Hashable {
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

struct ScribeCharacter: Codable, Hashable {
    let text: String
    let start: Double?
    let end: Double?
}

struct ScribeAdditionalFormat: Codable, Hashable {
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

struct ScribeEntity: Codable, Hashable {
    let text: String
    let entityType: String
    let startChar: Int
    let endChar: Int
    
    enum CodingKeys: String, CodingKey {
        case text
        case entityType = "entity_type"
        case startChar = "start_char"
        case endChar = "end_char"
    }
}
