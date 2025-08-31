//
//  RealtimeViewModel.swift
//  WatchChat Watch Extension
//
import Foundation
import AVFoundation

@MainActor
final class RealtimeViewModel: ObservableObject {
    enum UIState: String { case idle, connecting, connected, streaming, playing, error }

    @Published var uiState: UIState = .idle
    @Published var log: [String] = []
    @Published var isConnected = false
    @Published var isMicActive = false
    @Published var autoStopSeconds: Int = 60
    @Published var lastText: String = ""

    private let client = RealtimeWebSocketClient()
    private let audio = AudioIO()
    private var config: RealtimeSessionConfig?
    private var autoStopTask: Task<Void, Never>?
    private var pendingPTT = false

    func connect() {
        Task {
            do {
                uiState = .connecting
                let cfg = try await fetchRealtimeSession()
                config = cfg
                try audio.configure(inputRate: cfg.inputSampleRate, outputRate: cfg.outputSampleRate)

                await client.setHandlers(
                    onTextEvent: { [weak self] env in
                        Task { @MainActor in self?.handleServerEvent(env) }
                    },
                    onBinaryAudio: { [weak self] data in
                        Task { @MainActor in
                            if let rate = self?.config?.outputSampleRate {
                                self?.audio.feedPCM16ForPlayback(data, sampleRate: rate)
                                self?.uiState = .playing
                            }
                        }
                    },
                    onStateChange: { [weak self] st in
                        Task { @MainActor in
                            self?.isConnected = (st == .connected)
                            if st == .connected {
                                self?.uiState = .connected
                                if self?.pendingPTT == true {
                                    self?.pendingPTT = false
                                    self?.startPTT()
                                }
                            }
                        }
                    },
                    onError: { [weak self] err in
                        Task { @MainActor in
                            self?.log.append("WS error: \(err.localizedDescription)")
                            self?.uiState = .error
                        }
                    }
                )

                await client.connect(to: cfg)
                log.append("Connected to \(cfg.wssURL)")
            } catch {
                uiState = .error
                log.append("Connect error: \(error.localizedDescription)")
            }
        }
    }

    func disconnect() {
        Task {
            await client.disconnect()
            audio.stopCapture()
            audio.stopPlayback()
            isMicActive = false
            uiState = .idle
        }
    }

    func startPTT() {
        // Auto-connect on demand
        if !isConnected {
            pendingPTT = true
            connect()
            return
        }
        guard let cfg = config else { return }
        lastText = ""
        Task {
            try? audio.start()
            try? audio.startCapture()
            isMicActive = true
            uiState = .streaming

            audio.onCapturedPCM16Frame = { [weak self] data in
                guard let self else { return }
                Task {
                    do {
                        if cfg.useBinaryAudioFrames {
                            try await self.client.sendBinary(data)
                        } else {
                            let b64 = data.base64EncodedString()
                            let msg = InputAudioAppendBase64(audio: b64, sampleRate: cfg.inputSampleRate)
                            try await self.client.sendJSON(msg)
                        }
                    } catch {
                        Task { @MainActor in
                            self.log.append("Send frame error: \(error.localizedDescription)")
                        }
                    }
                }
            }

            autoStopTask?.cancel()
            autoStopTask = Task { [weak self] in
                guard let self else { return }
                let secs = self.autoStopSeconds
                try? await Task.sleep(nanoseconds: UInt64(secs) * 1_000_000_000)
                self.stopPTT()
            }
        }
    }

    func stopPTT() {
        guard config != nil else { return }
        Task {
            audio.stopCapture()
            isMicActive = false
            do {
                try await client.sendJSON(InputAudioCommit())
                try await client.sendJSON(ResponseCreate(instructions: nil))
            } catch {
                log.append("Commit/response.create error: \(error.localizedDescription)")
            }
        }
    }

    private func handleServerEvent(_ env: EventEnvelope) {
        // Show any text the server emits to the user while audio plays
        if let t = env.text, !t.isEmpty {
            // Append incremental text if streaming, else replace
            if uiState == .streaming || uiState == .playing {
                lastText += t
            } else {
                lastText = t
            }
        }
        switch env.type {
        case "output_audio.delta":
            if let b64 = env.audio, let data = Data(base64Encoded: b64) {
                audio.feedPCM16ForPlayback(data, sampleRate: config?.outputSampleRate ?? 16000)
                uiState = .playing
            }
        case "output_audio.done":
            audio.stopPlayback()
        default:
            break
        }
    }
}

