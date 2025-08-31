//
//  RealtimeProtocol.swift
//  WatchChat Watch Extension
//
import Foundation

// Generic inbound event envelope (adjust types to your server schema)
struct EventEnvelope: Decodable, Hashable {
    let type: String
    let eventId: String?
    let audio: String?
    let sampleRate: Double?
    let text: String?
    let role: String?
    let message: String?
}

// Outbound control messages
struct SessionUpdate: Encodable {
    let type = "session.update"
    let inputAudioFormat: AudioFormat
    let outputAudioFormat: AudioFormat

    struct AudioFormat: Encodable {
        let encoding: String   // "pcm16" default
        let sampleRateHz: Double
        let channels: Int
    }
}

struct InputAudioCommit: Encodable { let type = "input_audio_buffer.commit" }

struct ResponseCreate: Encodable {
    let type = "response.create"
    let instructions: String?
}

// Fallback: send audio frames as base64 if binary streaming isn’t available
struct InputAudioAppendBase64: Encodable {
    let type = "input_audio_buffer.append"
    let audio: String            // base64 of PCM16 mono
    let sampleRate: Double
}

func encodeJSON<T: Encodable>(_ value: T) throws -> String {
    let data = try JSONEncoder().encode(value)
    return String(data: data, encoding: .utf8) ?? "{}"
}

func decodeEnvelope(_ text: String) throws -> EventEnvelope {
    let data = Data(text.utf8)
    return try JSONDecoder().decode(EventEnvelope.self, from: data)
}

