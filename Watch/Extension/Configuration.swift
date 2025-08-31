//
//  Configuration.swift
//  WatchChat Watch Extension
//
import Foundation

struct RealtimeSessionConfig: Sendable {
    let wssURL: URL
    let clientToken: String
    let model: String
    let inputSampleRate: Double
    let outputSampleRate: Double
    let encoding: String   // "pcm16" by default
    let useBinaryAudioFrames: Bool
}

enum ConfigError: Error { case invalidURL, httpError, decodingError }

// MARK: - Relay contract (adjust to your backend)
private struct RelayRequest: Encodable {
    let deviceId: String
    let platform: String
    let app: String
    let preferredModel: String?
}

private struct RelayResponse: Decodable {
    let wssURL: String
    let clientToken: String
    let model: String
    let inputSampleRate: Double
    let outputSampleRate: Double
    let encoding: String
    let useBinaryAudioFrames: Bool
}

// Replace RELAY_URL with your server endpoint that mints a short-lived token
private let RELAY_URL = URL(string: "https://watchchat-relay.vercel.app/api/realtime/session")

func fetchRealtimeSession() async throws -> RealtimeSessionConfig {
    guard let url = RELAY_URL else { throw ConfigError.invalidURL }

    // Basic client context (no secrets)
    let payload = RelayRequest(
        deviceId: UUID().uuidString,
        platform: "watchOS",
        app: "WatchChat",
        preferredModel: "gpt-realtime-preview"
    )

    var req = URLRequest(url: url)
    req.httpMethod = "POST"
    req.timeoutInterval = 20
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    req.httpBody = try JSONEncoder().encode(payload)

    let (data, response) = try await URLSession.shared.data(for: req)
    guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        throw ConfigError.httpError
    }
    guard let relay = try? JSONDecoder().decode(RelayResponse.self, from: data) else {
        throw ConfigError.decodingError
    }
    guard let wss = URL(string: relay.wssURL) else { throw ConfigError.invalidURL }

    return RealtimeSessionConfig(
        wssURL: wss,
        clientToken: relay.clientToken,
        model: relay.model,
        inputSampleRate: relay.inputSampleRate,
        outputSampleRate: relay.outputSampleRate,
        encoding: relay.encoding,
        useBinaryAudioFrames: relay.useBinaryAudioFrames
    )
}

