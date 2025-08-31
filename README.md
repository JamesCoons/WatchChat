# WatchChat (iOS + watchOS project)

This project was generated with XcodeGen and includes:
- iOS companion app (minimal UI)
- watchOS app container
- watchOS watch extension with Swift scaffolding:
  - RealtimeWebSocketClient (URLSessionWebSocketTask loop)
  - AudioIO (AVAudioEngine capture/playback)
  - RealtimeProtocol (JSON control + base64 fallback)
  - RealtimeViewModel (UI wiring + configurable auto-stop)
  - Configuration (server-assisted session stub)

Getting started
1) Generate the Xcode project (already installed):
   xcodegen generate

2) Open the generated project in Xcode:
   open WatchChat.xcodeproj

3) Choose a signing team in Xcode for all three targets:
   - WatchChat (iOS)
   - WatchChat Watch App (watchOS)
   - WatchChat Watch Extension (watchOS)

4) Update bundle identifiers if desired:
   - Default prefix is com.example. You can change it in project.yml (bundleIdPrefix).

5) Replace the session stub with your relay call:
   - See Watch/Extension/Configuration.swift (fetchRealtimeSession()).
   - Your relay should mint a short-lived token and return the wss URL and audio config.

6) Test on a real Apple Watch:
   - Microphone capture and audio playback require real hardware.
   - Try Wi‑Fi, LTE, and Bluetooth handoff scenarios.

Notes
- Auto-stop is configurable in the watch UI (Stepper: 10–120 seconds, default 60).
- Audio format is 16 kHz, mono, 16-bit PCM by default.
- Control messages are JSON; audio frames are sent as raw binary (with JSON+base64 fallback).
- NSMicrophoneUsageDescription is included in the watch extension target.

Adjust deployment targets
- project.yml currently uses iOS 18.0 and watchOS 11.0 as placeholders. Update to match your Xcode beta if needed.

