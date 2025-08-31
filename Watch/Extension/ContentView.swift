//
//  ContentView.swift
//  WatchChat Watch Extension
//
import SwiftUI

struct ContentView: View {
    @StateObject private var vm = RealtimeViewModel()

    var body: some View {
        VStack(spacing: 10) {
            // Transcript (optional)
            if !vm.lastText.isEmpty {
                Text(vm.lastText)
                    .font(.caption2)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Voice chat ready")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            // Single large Chat button
            Button(action: {
                vm.isMicActive ? vm.stopPTT() : vm.startPTT()
            }) {
                Text(vm.isMicActive ? "Stop" : "Chat")
                    .font(.headline)
                    .frame(maxWidth: .infinity, maxHeight: 44)
            }
            .buttonStyle(.borderedProminent)

            // Small status line
            Text("State: \(vm.uiState.rawValue) • Auto-stop \(vm.autoStopSeconds)s")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            if !vm.log.isEmpty {
                Divider()
                ForEach(vm.log.suffix(2), id: \.self) { line in
                    Text(line)
                        .font(.caption2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

