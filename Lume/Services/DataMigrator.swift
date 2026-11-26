import Foundation
import SwiftData

struct DataMigrator {
    static func migrateIfNeeded(context: ModelContext) {
        let migrated = UserDefaults.standard.bool(forKey: "swiftDataMigrated")
        guard !migrated else { return }

        // 1. Migrate OnboardingModel → UserProfile
        if let data = UserDefaults.standard.data(forKey: "onboardingModel"),
           let old = try? JSONDecoder().decode(LegacyOnboardingModel.self, from: data) {
            let profile = UserProfile()
            profile.selectedGoalRaw = old.selectedGoal?.rawValue
            profile.genderRaw = old.gender?.rawValue
            profile.age = old.age
            profile.heightCm = old.heightCm
            profile.currentWeightKg = old.currentWeightKg
            profile.targetWeightKg = old.targetWeightKg
            profile.unitSystemRaw = old.unitSystem.rawValue
            profile.fitnessLevelRaw = old.fitnessLevel?.rawValue
            profile.workoutLocationRaw = old.workoutLocation?.rawValue
            profile.selectedEquipmentRaw = old.selectedEquipment.map(\.rawValue).sorted()
            profile.workoutDurationRaw = old.workoutDuration.rawValue
            profile.selectedDaysRaw = old.selectedDays.map(\.rawValue).sorted()
            profile.selectedInjuriesRaw = old.selectedInjuries.map(\.rawValue).sorted()
            profile.hasCompletedOnboarding = old.hasCompletedOnboarding
            context.insert(profile)
        }

        // 2. Migrate AppState snapshot
        if let data = UserDefaults.standard.data(forKey: "appState"),
           let snapshot = try? JSONDecoder().decode(LegacyAppStateSnapshot.self, from: data) {

            // Training plan
            if let plan = snapshot.trainingPlan {
                let entity = TrainingPlanEntity.from(plan)
                context.insert(entity)
            }

            // Completed sessions
            for session in snapshot.completedSessions where session.isCompleted {
                let entity = WorkoutSessionEntity.from(session)
                context.insert(entity)
            }

            // Progress entries
            for entry in snapshot.progressEntries {
                let entity = ProgressEntryEntity(
                    id: entry.id,
                    date: entry.date,
                    weightKg: entry.weightKg,
                    bodyFatPercent: entry.bodyFatPercent,
                    notes: entry.notes
                )
                context.insert(entity)
            }

            // Notifications setting
            if let enabled = snapshot.notificationsEnabled {
                UserDefaults.standard.set(enabled, forKey: "notificationsEnabled")
                UserDefaults.standard.set(true, forKey: "notificationsEnabledSet")
            }
        }

        try? context.save()
        UserDefaults.standard.set(true, forKey: "swiftDataMigrated")

        // Clean up old keys
        UserDefaults.standard.removeObject(forKey: "onboardingModel")
        UserDefaults.standard.removeObject(forKey: "appState")
    }
}

// MARK: - Legacy Codable Types (for migration decoding only)

private struct LegacyOnboardingModel: Codable {
    var selectedGoal: FitnessGoal?
    var gender: Gender?
    var age: Int
    var heightCm: Double
    var currentWeightKg: Double
    var targetWeightKg: Double
    var unitSystem: UnitSystem
    var fitnessLevel: FitnessLevel?
    var workoutLocation: WorkoutLocation?
    var selectedEquipment: Set<Equipment>
    var workoutDuration: WorkoutDuration
    var selectedDays: Set<Weekday>
    var selectedInjuries: Set<Injury>
    var hasCompletedOnboarding: Bool
}

private struct LegacyAppStateSnapshot: Codable {
    var trainingPlan: TrainingPlan?
    var completedSessions: [WorkoutSession]
    var progressEntries: [ProgressEntry]
    var allExercises: [Exercise]?
    var notificationsEnabled: Bool?
}
