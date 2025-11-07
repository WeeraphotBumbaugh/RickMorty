//
//  ActivityManager.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/6/25.
//

import Foundation
import CoreMotion

@MainActor
final class ActivityManager: ObservableObject {
    private let pedometer = CMPedometer()
    private var demoTimer: Timer?

    @Published var steps: Int = 0
    @Published var distanceMeters: Double = 0

    func start() {
        // Real pedometer if available, else demo.
        guard CMPedometer.isStepCountingAvailable() else {
            startDemo()
            return
        }
        pedometer.startUpdates(from: Date()) { [weak self] data, _ in
            guard let self, let d = data else { return }
            Task { @MainActor in
                self.steps = d.numberOfSteps.intValue
                self.distanceMeters = d.distance?.doubleValue ?? 0
                self.checkMilestones()
            }
        }
    }

    func stop() {
        pedometer.stopUpdates()
        stopDemo()
    }

    private func checkMilestones() {
        let m = (steps / 500) * 500
        if m > 0, steps == m { Notifier.shared.notify(title: "Milestone", body: "You’ve walked \(m) steps.") }
    }

    // MARK: demo
    private func startDemo() {
        stopDemo()
        demoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                let inc = Int.random(in: 6...18)
                self.steps += inc
                self.distanceMeters += Double(inc) * 0.7   // rough meter/step
                self.checkMilestones()
            }
        }
    }
    private func stopDemo() {
        demoTimer?.invalidate()
        demoTimer = nil
    }
}
