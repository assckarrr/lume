import Foundation
import SwiftData

// MARK: - Training Plan Entity

@Model
final class TrainingPlanEntity {
    var id: UUID = UUID()
    var generatedDate: Date = Date()
    var programTypeRaw: String = ProgramType.generalFitness.rawValue

    @Relationship(deleteRule: .cascade, inverse: \WorkoutTemplateEntity.trainingPlan)
    var workoutTemplates: [WorkoutTemplateEntity] = []

    init(id: UUID = UUID(), generatedDate: Date = Date(), programType: ProgramType = .generalFitness) {
        self.id = id
        self.generatedDate = generatedDate
        self.programTypeRaw = programType.rawValue
    }

    var programType: ProgramType {
        get { ProgramType(rawValue: programTypeRaw) ?? .generalFitness }
        set { programTypeRaw = newValue.rawValue }
    }

    // MARK: - Computed (mirrors TrainingPlan struct)

    var weeklySchedule: [String: WorkoutTemplateEntity] {
        Dictionary(uniqueKeysWithValues: workoutTemplates.map { ($0.dayKey, $0) })
    }

    func workout(for day: Weekday) -> WorkoutTemplateEntity? {
        workoutTemplates.first { $0.dayKey == day.rawValue }
    }

    var orderedDays: [(Weekday, WorkoutTemplateEntity)] {
        Weekday.allCases.compactMap { day in
            guard let workout = workout(for: day) else { return nil }
            return (day, workout)
        }
    }

    var todaysWorkout: WorkoutTemplateEntity? {
        let today = Calendar.current.component(.weekday, from: Date())
        let weekdayMap: [Int: Weekday] = [
            1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday,
            5: .thursday, 6: .friday, 7: .saturday
        ]
        guard let weekday = weekdayMap[today] else { return nil }
        return workout(for: weekday)
    }

    var currentDay: Int {
        let days = Calendar.current.dateComponents([.day], from: generatedDate, to: Date()).day ?? 0
        return max(1, days + 1)
    }
}

// MARK: - Workout Template Entity

@Model
final class WorkoutTemplateEntity: Identifiable {
    var id: UUID = UUID()
    var dayKey: String = ""
    var name: String = ""
    var estimatedMinutes: Int = 30
    var difficultyRaw: String = FitnessLevel.intermediate.rawValue
    var focusRaw: String = WorkoutFocus.fullBody.rawValue
    var exercisesData: Data = Data()

    var trainingPlan: TrainingPlanEntity?

    init(id: UUID = UUID(), dayKey: String = "", name: String = "", estimatedMinutes: Int = 30,
         difficulty: FitnessLevel = .intermediate, focus: WorkoutFocus = .fullBody,
         exercises: [PlannedExercise] = []) {
        self.id = id
        self.dayKey = dayKey
        self.name = name
        self.estimatedMinutes = estimatedMinutes
        self.difficultyRaw = difficulty.rawValue
        self.focusRaw = focus.rawValue
        self.exercisesData = (try? JSONEncoder().encode(exercises)) ?? Data()
    }

    var difficulty: FitnessLevel {
        get { FitnessLevel(rawValue: difficultyRaw) ?? .intermediate }
        set { difficultyRaw = newValue.rawValue }
    }

    var focus: WorkoutFocus {
        get { WorkoutFocus(rawValue: focusRaw) ?? .fullBody }
        set { focusRaw = newValue.rawValue }
    }

    var exercises: [PlannedExercise] {
        get { (try? JSONDecoder().decode([PlannedExercise].self, from: exercisesData)) ?? [] }
        set { exercisesData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var exerciseCount: Int { exercises.count }

    // MARK: - Convert to struct for WorkoutPlayerService

    func toStruct() -> WorkoutTemplate {
        WorkoutTemplate(
            id: id, name: name, exercises: exercises,
            estimatedMinutes: estimatedMinutes,
            difficulty: difficulty, focus: focus
        )
    }
}

// MARK: - Workout Session Entity (completed history only)

@Model
final class WorkoutSessionEntity: Identifiable {
    var id: UUID = UUID()
    var workoutTemplateId: UUID = UUID()
    var workoutName: String = ""
    var startDate: Date = Date()
    var endDate: Date?
    var isCompleted: Bool = false
    var caloriesBurned: Double?
    var userRating: Int?
    var plannedExercisesData: Data = Data()
    var completedSetsData: Data = Data()

    init() {}

    var plannedExercises: [PlannedExercise] {
        (try? JSONDecoder().decode([PlannedExercise].self, from: plannedExercisesData)) ?? []
    }

    var completedSets: [CompletedSet] {
        (try? JSONDecoder().decode([CompletedSet].self, from: completedSetsData)) ?? []
    }

    var duration: TimeInterval {
        let end = endDate ?? Date()
        return end.timeIntervalSince(startDate)
    }

    var durationFormatted: String {
        let mins = Int(duration) / 60
        let secs = Int(duration) % 60
        return String(format: "%d:%02d", mins, secs)
    }

    var exercisesCompleted: Int {
        Set(completedSets.map(\.exerciseId)).count
    }

    var estimatedCalories: Double {
        caloriesBurned ?? (duration / 60.0 * 5.0)
    }

    // MARK: - Create from WorkoutSession struct

    static func from(_ session: WorkoutSession) -> WorkoutSessionEntity {
        let entity = WorkoutSessionEntity()
        entity.id = session.id
        entity.workoutTemplateId = session.workoutTemplateId
        entity.workoutName = session.workoutName
        entity.startDate = session.startDate
        entity.endDate = session.endDate
        entity.isCompleted = session.isCompleted
        entity.caloriesBurned = session.caloriesBurned
        entity.userRating = session.userRating
        entity.plannedExercisesData = (try? JSONEncoder().encode(session.plannedExercises)) ?? Data()
        entity.completedSetsData = (try? JSONEncoder().encode(session.completedSets)) ?? Data()
        return entity
    }
}

// MARK: - Progress Entry Entity

@Model
final class ProgressEntryEntity: Identifiable {
    var id: UUID = UUID()
    var date: Date = Date()
    var weightKg: Double?
    var bodyFatPercent: Double?
    var notes: String?

    init(id: UUID = UUID(), date: Date = Date(), weightKg: Double? = nil, bodyFatPercent: Double? = nil, notes: String? = nil) {
        self.id = id
        self.date = date
        self.weightKg = weightKg
        self.bodyFatPercent = bodyFatPercent
        self.notes = notes
    }
}

// MARK: - TrainingPlan struct → Entity conversion

extension TrainingPlanEntity {
    static func from(_ plan: TrainingPlan) -> TrainingPlanEntity {
        let entity = TrainingPlanEntity(
            id: plan.id,
            generatedDate: plan.generatedDate,
            programType: plan.programType
        )
        entity.workoutTemplates = plan.weeklySchedule.map { day, template in
            WorkoutTemplateEntity(
                id: template.id,
                dayKey: day,
                name: template.name,
                estimatedMinutes: template.estimatedMinutes,
                difficulty: template.difficulty,
                focus: template.focus,
                exercises: template.exercises
            )
        }
        return entity
    }
}
