import Foundation
import Observation
import SwiftData

@Observable
final class AppState {

    // MARK: - SwiftData Context
    private var modelContext: ModelContext?

    // MARK: - Exercise Catalog (transient, fetched from API)
    var allExercises: [Exercise] = []
    var isLoadingExercises = false
    var exerciseLoadError: String? = nil

    // MARK: - Global Exercise Search
    var exerciseSearchText: String = ""

    // MARK: - HealthKit Data (refreshed on foreground)
    var todaySteps: Int = 0
    var todayCalories: Double = 0
    var latestHeartRate: Double? = nil

    // MARK: - Change Tracking (triggers SwiftUI updates)
    private var dataVersion: Int = 0

    // MARK: - Settings
    var notificationsEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "notificationsEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "notificationsEnabled") }
    }

    // MARK: - Init

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        // Ensure notificationsEnabled defaults to true on first launch
        if !UserDefaults.standard.bool(forKey: "notificationsEnabledSet") {
            UserDefaults.standard.set(true, forKey: "notificationsEnabled")
            UserDefaults.standard.set(true, forKey: "notificationsEnabledSet")
        }
    }

    /// Convenience init for previews (in-memory)
    init() {
        self.modelContext = nil
    }

    // MARK: - Training Plan (from SwiftData)

    var trainingPlan: TrainingPlanEntity? {
        get {
            _ = dataVersion
            guard let modelContext else { return nil }
            var descriptor = FetchDescriptor<TrainingPlanEntity>(
                sortBy: [SortDescriptor(\.generatedDate, order: .reverse)]
            )
            descriptor.fetchLimit = 1
            return try? modelContext.fetch(descriptor).first
        }
        set {
            // Allow setting to nil (delete)
            guard let modelContext else { return }
            if let old = trainingPlan {
                modelContext.delete(old)
            }
            if let newPlan = newValue {
                modelContext.insert(newPlan)
            }
            try? modelContext.save()
            dataVersion += 1
        }
    }

    // MARK: - Completed Sessions (from SwiftData)

    var completedSessions: [WorkoutSessionEntity] {
        _ = dataVersion
        guard let modelContext else { return [] }
        let descriptor = FetchDescriptor<WorkoutSessionEntity>(
            predicate: #Predicate { $0.isCompleted },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Progress Entries (from SwiftData)

    var progressEntries: [ProgressEntryEntity] {
        _ = dataVersion
        guard let modelContext else { return [] }
        let descriptor = FetchDescriptor<ProgressEntryEntity>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Computed

    var streak: Int {
        let sessions = completedSessions
        guard !sessions.isEmpty else { return 0 }
        let calendar = Calendar.current
        let today     = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let sortedDates = sessions
            .map { calendar.startOfDay(for: $0.startDate) }
            .sorted(by: >)
        // If the most recent session is older than yesterday, streak is broken
        guard let mostRecent = sortedDates.first, mostRecent >= yesterday else { return 0 }
        // Start from today if there's a workout today, otherwise from yesterday
        var checkDate = mostRecent >= today ? today : yesterday
        var count = 0
        var idx = 0
        while idx < sortedDates.count {
            let sessionDate = sortedDates[idx]
            if sessionDate == checkDate {
                count += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
                idx += 1
            } else if sessionDate < checkDate {
                break
            } else {
                idx += 1
            }
        }
        return count
    }

    var totalWorkoutsCompleted: Int {
        completedSessions.count
    }

    var totalMinutesTraining: Int {
        Int(completedSessions.reduce(0) { $0 + $1.duration } / 60)
    }

    var totalCaloriesBurned: Double {
        completedSessions.reduce(0) { $0 + $1.estimatedCalories }
    }

    // MARK: - Exercise by ID

    func exercise(for id: String) -> Exercise? {
        allExercises.first { $0.id == id }
    }

    // MARK: - Load Exercises

    func loadExercises() async {
        await MainActor.run { isLoadingExercises = true; exerciseLoadError = nil }
        do {
            let kaggle = try await KaggleService.shared.fetchExercises()
            let enrichments = ExerciseLoader.loadLocalEnrichments()
            let merged = ExerciseLoader.merge(kaggle: kaggle, enrichments: enrichments)
            await MainActor.run {
                self.allExercises = merged
                self.isLoadingExercises = false
            }
        } catch {
            await MainActor.run {
                self.exerciseLoadError = error.localizedDescription
                self.isLoadingExercises = false
            }
        }
    }

    // MARK: - Plan

    func generatePlan(from profile: UserProfile) {
        guard !allExercises.isEmpty, let modelContext else { return }
        // Delete old plan
        if let old = trainingPlan {
            modelContext.delete(old)
        }
        // Generate new plan from struct-based service
        let plan = PlanGenerationService.generate(profile: profile, exercises: allExercises)
        // Convert to entity and insert
        let entity = TrainingPlanEntity.from(plan)
        modelContext.insert(entity)
        try? modelContext.save()
        dataVersion += 1
    }

    // MARK: - Sessions

    func completeSession(_ session: WorkoutSession) {
        guard let modelContext else { return }
        var s = session
        if s.endDate == nil { s.endDate = Date() }
        s.isCompleted = true
        let entity = WorkoutSessionEntity.from(s)
        modelContext.insert(entity)
        try? modelContext.save()
        dataVersion += 1
    }

    func updateSessionRating(_ sessionId: UUID, rating: Int) {
        guard let modelContext else { return }
        var descriptor = FetchDescriptor<WorkoutSessionEntity>(
            predicate: #Predicate { entity in entity.id == sessionId }
        )
        descriptor.fetchLimit = 1
        guard let entity = try? modelContext.fetch(descriptor).first else { return }
        entity.userRating = rating
        try? modelContext.save()
        dataVersion += 1
    }

    // MARK: - Progress

    func logProgress(_ entry: ProgressEntryEntity) {
        guard let modelContext else { return }
        modelContext.insert(entry)
        try? modelContext.save()
        dataVersion += 1
    }

    // MARK: - Explicit Save

    func save() {
        try? modelContext?.save()
    }
}
