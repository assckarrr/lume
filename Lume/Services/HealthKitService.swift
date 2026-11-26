import Foundation
import HealthKit

final class HealthKitService {
    static let shared = HealthKitService()
    private let store = HKHealthStore()
    private init() {}

    // MARK: - Permissions (already requested during onboarding)

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: - Read Today's Stats

    func fetchTodaySteps() async -> Int {
        guard isAvailable else { return 0 }
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return 0 }
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date())
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                let value = stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: Int(value))
            }
            store.execute(query)
        }
    }

    func fetchTodayCalories() async -> Double {
        guard isAvailable else { return 0 }
        guard let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return 0 }
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date())
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                let value = stats?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }

    func fetchLatestHeartRate() async -> Double? {
        guard isAvailable else { return nil }
        guard let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return nil }
        return await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                let bpm = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
                continuation.resume(returning: bpm)
            }
            store.execute(query)
        }
    }

    func fetchWeeklySteps() async -> [Date: Int] {
        guard isAvailable else { return [:] }
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return [:] }
        let calendar = Calendar.current
        let end = Date()
        guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: end)) else { return [:] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let interval = DateComponents(day: 1)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: start,
                intervalComponents: interval
            )
            query.initialResultsHandler = { _, results, _ in
                var dict: [Date: Int] = [:]
                results?.enumerateStatistics(from: start, to: end) { stats, _ in
                    let value = stats.sumQuantity()?.doubleValue(for: .count()) ?? 0
                    dict[stats.startDate] = Int(value)
                }
                continuation.resume(returning: dict)
            }
            store.execute(query)
        }
    }

    // MARK: - Save Workout to HealthKit

    func saveWorkout(_ session: WorkoutSession) async throws {
        guard isAvailable else { return }
        guard let endDate = session.endDate else { return }

        let workoutBuilder = HKWorkoutBuilder(healthStore: store, configuration: HKWorkoutConfiguration(), device: .local())
        try await workoutBuilder.beginCollection(at: session.startDate)

        if session.estimatedCalories > 0 {
            let energy = HKQuantity(unit: .kilocalorie(), doubleValue: session.estimatedCalories)
            let sample = HKQuantitySample(
                type: HKQuantityType(.activeEnergyBurned),
                quantity: energy,
                start: session.startDate,
                end: endDate
            )
            try await workoutBuilder.addSamples([sample])
        }

        try await workoutBuilder.endCollection(at: endDate)
        try await workoutBuilder.finishWorkout()
    }
}
