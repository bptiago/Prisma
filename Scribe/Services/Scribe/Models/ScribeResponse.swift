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
}

extension ScribeResponse {
    init(data: Data) throws {
        let decoder = JSONDecoder()
        self = try decoder.decode(ScribeResponse.self, from: data)
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        languageCode = try container.decode(String.self, forKey: .languageCode)
        languageProbability = try container.decode(Double.self, forKey: .languageProbability)
        text = try container.decode(String.self, forKey: .text)
        words = try container.decode([ScribeWord].self, forKey: .words)
        channelIndex = try container.decodeIfPresent(Int.self, forKey: .channelIndex)
        additionalFormats = try container.decodeIfPresent([ScribeAdditionalFormat].self, forKey: .additionalFormats)
        transcriptionId = try container.decodeIfPresent(String.self, forKey: .transcriptionId)
        entities = try container.decodeIfPresent([ScribeEntity].self, forKey: .entities)
    }
}

extension ScribeResponse {
    static let mock: ScribeResponse = {
        let words = [
            ScribeWord(text: "When", type: .word, logprob: -0.1, start: 0.0, end: 0.4, speakerId: "1", characters: nil),
            ScribeWord(text: " ", type: .spacing, logprob: 0.0, start: 0.4, end: 0.4, speakerId: "1", characters: nil),
            ScribeWord(text: "facilitating", type: .word, logprob: -0.2, start: 0.4, end: 1.1, speakerId: "1", characters: nil),
            ScribeWord(text: " ", type: .spacing, logprob: 0.0, start: 1.1, end: 1.1, speakerId: "1", characters: nil),
            ScribeWord(text: "usability", type: .word, logprob: -0.05, start: 1.1, end: 1.6, speakerId: "1", characters: nil),
            ScribeWord(text: " ", type: .spacing, logprob: 0.0, start: 1.6, end: 1.6, speakerId: "1", characters: nil),
            ScribeWord(text: "testing", type: .word, logprob: -0.1, start: 1.6, end: 2.0, speakerId: "1", characters: nil),
            ScribeWord(text: ".", type: .word, logprob: 0.0, start: 2.0, end: 2.1, speakerId: "1", characters: nil)
        ]
        
        let entities = [
            ScribeEntity(text: "usability testing", entityType: "TOPIC", startChar: 18, endChar: 35)
        ]
        
        return ScribeResponse(
            languageCode: "en",
            languageProbability: 0.99,
            text: "When facilitating usability testing.",
            words: words,
            channelIndex: 0,
            additionalFormats: nil,
            transcriptionId: "mock-uuid-12345",
            entities: entities
        )
    }()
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
