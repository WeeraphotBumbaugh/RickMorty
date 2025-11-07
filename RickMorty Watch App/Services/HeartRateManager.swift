//
//  HeartRateManager.swift
//  RickMorty
//import Foundation
import HealthKit

@MainActor
final class HeartRateManager: NSObject, ObservableObject {
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var hrQuery: HKAnchoredObjectQuery?
    private var hrAnchor: HKQueryAnchor?
    private var demoTimer: Timer?

    @Published var bpm: Int = 0
    @Published var isAuthorized = false
    @Published var isRunning = false

    private let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!

    // Ask once on app entry (DashboardView already calls this)
    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            isAuthorized = true // we’ll run demo
            return
        }
        do {
            try await store.requestAuthorization(toShare: [], read: [hrType])
            isAuthorized = store.authorizationStatus(for: hrType) != .notDetermined
        } catch {
            isAuthorized = false
        }
    }

    func start() {
        // If Health is unavailable or not authorized, use demo.
        guard HKHealthStore.isHealthDataAvailable(),
              store.authorizationStatus(for: hrType) == .sharingAuthorized
        else {
            startDemo()
            isRunning = true
            return
        }

        // Entitlement missing → workout session creation throws. Catch and fall back.
        let cfg = HKWorkoutConfiguration()
        cfg.activityType = .other
        cfg.locationType = .indoor

        do {
            let s = try HKWorkoutSession(healthStore: store, configuration: cfg)
            session = s
            s.startActivity(with: Date())
            startHeartRateQuery()
            isRunning = true
        } catch {
            // e.g. Missing com.apple.developer.healthkit entitlement
            startDemo()
            isRunning = true
        }
    }

    func stop() {
        if let q = hrQuery { store.stop(q) }
        hrQuery = nil

        session?.stopActivity(with: Date())
        session?.end()
        session = nil

        stopDemo()
        isRunning = false
    }

    // Live HR via anchored query
    private func startHeartRateQuery() {
        let predicate = HKQuery.predicateForSamples(withStart: Date(), end: nil, options: .strictStartDate)

        let q = HKAnchoredObjectQuery(type: hrType, predicate: predicate, anchor: hrAnchor, limit: HKObjectQueryNoLimit) {
            [weak self] _, samples, _, newAnchor, _ in
            guard let self else { return }
            Task { @MainActor in
                self.hrAnchor = newAnchor
                self.handle(samples: samples)
            }
        }

        q.updateHandler = { [weak self] _, samples, _, newAnchor, _ in
            guard let self else { return }
            Task { @MainActor in
                self.hrAnchor = newAnchor
                self.handle(samples: samples)
            }
        }

        hrQuery = q
        store.execute(q)
    }

    private func handle(samples: [HKSample]?) {
        guard let qs = samples as? [HKQuantitySample], let last = qs.last else { return }
        let unit = HKUnit.count().unitDivided(by: .minute())
        let value = last.quantity.doubleValue(for: unit)
        bpm = Int(value.rounded())
        if bpm >= 130 { Notifier.shared.notify(title: "High heart rate", body: "Slow down a bit.") }
    }

    // Demo mode (simulator / entitlement missing / not authorized)
    private func startDemo() {
        stopDemo()
        demoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.bpm = Int.random(in: 65...125) }
        }
    }
    private func stopDemo() {
        demoTimer?.invalidate()
        demoTimer = nil
    }
}
