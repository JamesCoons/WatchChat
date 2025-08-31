//
//  AudioIO.swift
//  WatchChat Watch Extension
//
import AVFoundation

final class AudioIO: NSObject {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()

    private var inputConverter: AVAudioConverter?
    private var targetInputFormat: AVAudioFormat?
    private var captureChunkFrames: AVAudioFrameCount = 320 // 20 ms @ 16 kHz
    private var captureFloatCache = [Float]()

    var onCapturedPCM16Frame: ((Data) -> Void)?
    var onError: ((Error) -> Void)?

    private(set) var inputSampleRate: Double = 16000
    private(set) var outputSampleRate: Double = 16000

    func configure(inputRate: Double, outputRate: Double) throws {
        inputSampleRate = inputRate
        outputSampleRate = outputRate

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP, .duckOthers])
        try session.setActive(true, options: [])

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: engine.mainMixerNode.outputFormat(forBus: 0))

        NotificationCenter.default.addObserver(self, selector: #selector(handleRouteChange), name: AVAudioSession.routeChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
    }

    func start() throws {
        if engine.isRunning { return }
        try engine.start()
    }

    func stop() {
        engine.stop()
        player.stop()
    }

    func startCapture() throws {
        let inputNode = engine.inputNode
        let inputFormat = inputNode.inputFormat(forBus: 0)

        let desired = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: inputSampleRate, channels: 1, interleaved: false)
        guard let desiredFmt = desired else { return }
        targetInputFormat = desiredFmt
        inputConverter = AVAudioConverter(from: inputFormat, to: desiredFmt)

        let bus = AVAudioNodeBus(0)
        let bufferSize: AVAudioFrameCount = 1024

        inputNode.removeTap(onBus: bus)
        inputNode.installTap(onBus: bus, bufferSize: bufferSize, format: inputFormat) { [weak self] buffer, _ in
            guard let self else { return }
            guard let conv = self.inputConverter, let outFmt = self.targetInputFormat else { return }

            let outCapacity = AVAudioFrameCount(Double(buffer.frameLength) * (self.inputSampleRate / inputFormat.sampleRate) + 1024)
            guard let outBuffer = AVAudioPCMBuffer(pcmFormat: outFmt, frameCapacity: outCapacity) else { return }

            var err: NSError?
            let status = conv.convert(to: outBuffer, error: &err) { _, outStatus in
                outStatus.pointee = .haveData
                return buffer
            }
            if status == .error, let e = err { self.onError?(e) }

            let frames = Int(outBuffer.frameLength)
            if frames > 0, let chPtr = outBuffer.floatChannelData?.pointee {
                let count = Int(frames)
                for i in 0..<count { self.captureFloatCache.append(chPtr[i]) }
                self.flushCaptureFramesIfEnough()
            }
        }
    }

    private func flushCaptureFramesIfEnough() {
        let needed = Int(captureChunkFrames)
        while captureFloatCache.count >= needed {
            let slice = Array(captureFloatCache.prefix(needed))
            captureFloatCache.removeFirst(needed)
            if let data = float32MonoToPCM16LE(slice) {
                onCapturedPCM16Frame?(data)
            }
        }
    }

    func stopCapture() {
        engine.inputNode.removeTap(onBus: 0)
        captureFloatCache.removeAll()
    }

    func startPlayback() {
        if !engine.isRunning { try? engine.start() }
        if !player.isPlaying { player.play() }
    }

    func stopPlayback() {
        player.stop()
    }

    func feedPCM16ForPlayback(_ data: Data, sampleRate: Double) {
        let maybeFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: sampleRate, channels: 1, interleaved: true)
        guard let fmt = maybeFormat else { return }
        let frames = AVAudioFrameCount(data.count / 2)
        guard let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: frames) else { return }
        buf.frameLength = frames
        data.withUnsafeBytes { raw in
            let ptr = raw.bindMemory(to: Int16.self)
            if let ch = buf.int16ChannelData?.pointee, let base = ptr.baseAddress { ch.update(from: base, count: Int(frames)) }
        }
        if !player.isPlaying { startPlayback() }
        player.scheduleBuffer(buf, at: nil, options: []) { }
    }

    @objc private func handleRouteChange(_ note: Notification) {
        if !engine.isRunning { try? engine.start() }
    }

    @objc private func handleInterruption(_ note: Notification) {
        stopCapture()
        stopPlayback()
    }
}

private func float32MonoToPCM16LE(_ samples: [Float]) -> Data? {
    var data = Data(capacity: samples.count * 2)
    for s in samples {
        let clipped = max(-1.0, min(1.0, s))
        let v = Int16(clipped * Float(Int16.max))
        var le = v.littleEndian
        withUnsafeBytes(of: &le) { data.append(contentsOf: $0) }
    }
    return data
}

