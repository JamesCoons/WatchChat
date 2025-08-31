//
//  WatchChatApp.swift
//  WatchChat (iOS companion)
//
import SwiftUI

@main
struct WatchChatApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 8) {
                Text("WatchChat iOS Companion")
                    .font(.title3)
                Text("This app hosts the paired Watch app.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }
}

