//
//  DashboardView.swift
//  RickMorty
//
import SwiftUI

struct DashboardView: View {
    @StateObject private var activity = ActivityManager()
    @StateObject private var heart = HeartRateManager()

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(activity.steps)")
                        .font(.system(size: 28, weight: .bold))
                    Text("steps")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(heart.bpm)")
                        .font(.system(size: 28, weight: .bold))
                    Text("BPM")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Button(heart.isRunning ? "Stop" : "Start") {
                    if heart.isRunning {
                        heart.stop()
                        activity.stop()
                    } else {
                        heart.start()
                        activity.start()
                    }
                }
                .buttonStyle(.bordered)

                Button("Notify test") {
                    Notifier.shared.notify(title: "Test", body: "This is a test notification.")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.horizontal, 8)
        .task {
            Notifier.shared.requestAuth()
            await heart.requestAuthorization()
        }
        .navigationTitle("Dashboard")
    }
}
