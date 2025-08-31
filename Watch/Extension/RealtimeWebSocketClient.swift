//
//  RealtimeWebSocketClient.swift
//  WatchChat Watch Extension
//
import Foundation

actor RealtimeWebSocketClient {
    enum State { case idle, connecting, connected, disconnecting, disconnected, failed }

    private var session: URLSession?
    private var task: URLSessionWebSocketTask?
    private var pingTask: Task<Void, Never>?

    private(set) var state: State = .idle

    // Callback types and storage (actor-isolated)
    typealias TextHandler = @Sendable (EventEnvelope) -> Void
    typealias BinaryHandler = @Sendable (Data) -> Void
    typealias StateHandler = @Sendable (State) -> Void
    typealias ErrorHandler = @Sendable (Error) -> Void

    private var onTextEvent: TextHandler?
    private var onBinaryAudio: BinaryHandler?
    private var onStateChange: StateHandler?
    private var onError: ErrorHandler?

    // Register handlers from outside the actor
    func setHandlers(
        onTextEvent: TextHandler? = nil,
        onBinaryAudio: BinaryHandler? = nil,
        onStateChange: StateHandler? = nil,
        onError: ErrorHandler? = nil
    ) {
        if let onTextEvent { self.onTextEvent = onTextEvent }
        if let onBinaryAudio { self.onBinaryAudio = onBinaryAudio }
        if let onStateChange { self.onStateChange = onStateChange }
        if let onError { self.onError = onError }
    }

    private var outputBinaryAudio = true

    func connect(to config: RealtimeSessionConfig) async {
        await setState(.connecting)
        outputBinaryAudio = config.useBinaryAudioFrames

        var request = URLRequest(url: config.wssURL)
        request.timeoutInterval = 30
        request.setValue("Bearer \(config.clientToken)", forHTTPHeaderField: "Authorization")

        let sess = URLSession(configuration: .default)
        session = sess
        let ws = sess.webSocketTask(with: request)
        task = ws
        ws.resume()

        await setState(.connected)
        startPing()
        Task { [weak self] in
            await self?.receiveLoop()
        }

        do {
            let sessionUpdate = SessionUpdate(
                inputAudioFormat: .init(encoding: config.encoding, sampleRateHz: config.inputSampleRate, channels: 1),
                outputAudioFormat: .init(encoding: config.encoding, sampleRateHz: config.outputSampleRate, channels: 1)
            )
            try await sendJSON(sessionUpdate)
        } catch {
            await handleError(error)
        }
    }

    func disconnect() async {
        await setState(.disconnecting)
        pingTask?.cancel()
        task?.cancel(with: .goingAway, reason: nil)
        session?.invalidateAndCancel()
        task = nil
        session = nil
        await setState(.disconnected)
    }

    func sendJSON<T: Encodable>(_ value: T) async throws {
        let text = try encodeJSON(value)
        try await sendText(text)
    }

    func sendText(_ text: String) async throws {
        guard let ws = task else { return }
        try await ws.send(.string(text))
    }

    func sendBinary(_ data: Data) async throws {
        guard let ws = task else { return }
        try await ws.send(.data(data))
    }

    // MARK: - Internal

    private func receiveLoop() async {
        while true {
            if Task.isCancelled { break }
            guard let ws = task else { break }
            do {
                let msg = try await ws.receive()
                switch msg {
                case .string(let text):
                    if let cb = onTextEvent {
                        do { cb(try decodeEnvelope(text)) } catch { onError?(error) }
                    }
                case .data(let data):
                    onBinaryAudio?(data)
                @unknown default:
                    break
                }
            } catch {
                await handleError(error)
                break
            }
        }
    }

    private func startPing() {
        pingTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 20_000_000_000) // 20s
                await self.sendPing()
            }
        }
    }

    private func sendPing() async {
        guard let ws = task else { return }
        ws.sendPing { _ in }
    }

    private func setState(_ new: State) async {
        state = new
        onStateChange?(new)
    }

    private func handleError(_ error: Error) async {
        onError?(error)
        await setState(.failed)
    }
}

