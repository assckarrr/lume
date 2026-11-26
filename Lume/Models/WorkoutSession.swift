import Foundation

// MARK: - Interval Timer Phase

enum IntervalTimerPhase: String, Codable {
    case work
    case rest
}

// MARK: - Circuit Config

struct WorkoutCircuitConfig: Codable, Equatable {
    var rounds: Int
    var restBetweenSets: Int        // seconds between sets of the same exercise
    var restBetweenExercises: Int   // seconds when moving to the next exercise
    var restEnabled: Bool

    static let `default` = WorkoutCircuitConfig(rounds: 1, restBetweenSets: 30, restBetweenExercises: 15, restEnabled: true)

    init(rounds: Int = 1, restBetweenSets: Int = 30, restBetweenExercises: Int = 15, restEnabled: Bool = true) {
        self.rounds = rounds
        self.restBetweenSets = restBetweenSets
        self.restBetweenExercises = restBetweenExercises
        self.restEnabled = restEnabled
    }
}

// MARK: - Workout Session

struct WorkoutSession: Identifiable, Codable, Equatable {
    var id: UUID
    var workoutTemplateId: UUID
    var workoutName: String
    var startDate: Date
    var endDate: Date?
    var plannedExercises: [PlannedExercise]
    var completedSets: [CompletedSet]
    var isCompleted: Bool
    var caloriesBurned: Double?
    var userRating: Int?                    // 1–5 stars
    // Active player state — persisted for background resume
    var currentExerciseIndex: Int
    var currentSetIndex: Int
    var restEndDate: Date?                  // non-nil when resting between sets
    // Circuit / round support
    var currentRound: Int
    var totalRounds: Int
    var restBetweenSets: Int
    var restBetweenExercises: Int
    var restEnabled: Bool
    // Interval timer mode
    var isIntervalMode: Bool
    var workDuration: Int           // seconds per work interval
    var intervalRestDuration: Int   // seconds per rest interval
    var repsPerSet: Int             // repetitions per set
    var currentPhase: IntervalTimerPhase?
    var phaseEndDate: Date?         // absolute time for background restore
    var exerciseEndDate: Date?      // absolute time for exercise timer background restore

    init(template: WorkoutTemplate, config: WorkoutCircuitConfig = .default) {
        self.id = UUID()
        self.workoutTemplateId = template.id
        self.workoutName = template.name
        self.startDate = Date()
        self.endDate = nil
        self.plannedExercises = template.exercises.sorted { $0.order < $1.order }
        self.completedSets = []
        self.isCompleted = false
        self.caloriesBurned = nil
        self.userRating = nil
        self.currentExerciseIndex = 0
        self.currentSetIndex = 0
        self.restEndDate = nil
        self.currentRound = 1
        self.totalRounds = config.rounds
        self.restBetweenSets = config.restBetweenSets
        self.restBetweenExercises = config.restBetweenExercises
        self.restEnabled = config.restEnabled
        self.isIntervalMode = false
        self.workDuration = 30
        self.intervalRestDuration = 10
        self.repsPerSet = 0
        self.currentPhase = nil
        self.phaseEndDate = nil
        self.exerciseEndDate = nil
    }

    /// Interval timer mode init
    init(template: WorkoutTemplate, sets: Int, workDuration: Int, restDuration: Int, repsPerSet: Int = 0) {
        self.id = UUID()
        self.workoutTemplateId = template.id
        self.workoutName = template.name
        self.startDate = Date()
        self.endDate = nil
        self.plannedExercises = template.exercises.sorted { $0.order < $1.order }
        self.completedSets = []
        self.isCompleted = false
        self.caloriesBurned = nil
        self.userRating = nil
        self.currentExerciseIndex = 0
        self.currentSetIndex = 0
        self.restEndDate = nil
        self.currentRound = 1
        self.totalRounds = sets
        self.restBetweenSets = restDuration
        self.restBetweenExercises = 0
        self.restEnabled = restDuration > 0
        self.isIntervalMode = true
        self.workDuration = workDuration
        self.intervalRestDuration = restDuration
        self.repsPerSet = repsPerSet
        self.currentPhase = .work
        self.phaseEndDate = nil
        self.exerciseEndDate = nil
    }

    // Custom decoder — provides defaults for new fields so old persisted sessions still load
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        workoutTemplateId = try c.decode(UUID.self, forKey: .workoutTemplateId)
        workoutName = try c.decode(String.self, forKey: .workoutName)
        startDate = try c.decode(Date.self, forKey: .startDate)
        endDate = try c.decodeIfPresent(Date.self, forKey: .endDate)
        plannedExercises = try c.decode([PlannedExercise].self, forKey: .plannedExercises)
        completedSets = try c.decode([CompletedSet].self, forKey: .completedSets)
        isCompleted = try c.decode(Bool.self, forKey: .isCompleted)
        caloriesBurned = try c.decodeIfPresent(Double.self, forKey: .caloriesBurned)
        userRating = try c.decodeIfPresent(Int.self, forKey: .userRating)
        currentExerciseIndex = try c.decode(Int.self, forKey: .currentExerciseIndex)
        currentSetIndex = try c.decode(Int.self, forKey: .currentSetIndex)
        restEndDate = try c.decodeIfPresent(Date.self, forKey: .restEndDate)
        currentRound = try c.decodeIfPresent(Int.self, forKey: .currentRound) ?? 1
        totalRounds = try c.decodeIfPresent(Int.self, forKey: .totalRounds) ?? 1
        restBetweenSets = try c.decodeIfPresent(Int.self, forKey: .restBetweenSets) ?? 30
        restBetweenExercises = try c.decodeIfPresent(Int.self, forKey: .restBetweenExercises) ?? 15
        restEnabled = try c.decodeIfPresent(Bool.self, forKey: .restEnabled) ?? true
        isIntervalMode = try c.decodeIfPresent(Bool.self, forKey: .isIntervalMode) ?? false
        workDuration = try c.decodeIfPresent(Int.self, forKey: .workDuration) ?? 30
        intervalRestDuration = try c.decodeIfPresent(Int.self, forKey: .intervalRestDuration) ?? 10
        repsPerSet = try c.decodeIfPresent(Int.self, forKey: .repsPerSet) ?? 0
        currentPhase = try c.decodeIfPresent(IntervalTimerPhase.self, forKey: .currentPhase)
        phaseEndDate = try c.decodeIfPresent(Date.self, forKey: .phaseEndDate)
        exerciseEndDate = try c.decodeIfPresent(Date.self, forKey: .exerciseEndDate)
    }

    enum CodingKeys: String, CodingKey {
        case id, workoutTemplateId, workoutName, startDate, endDate, plannedExercises,
             completedSets, isCompleted, caloriesBurned, userRating,
             currentExerciseIndex, currentSetIndex, restEndDate,
             currentRound, totalRounds, restBetweenSets, restBetweenExercises, restEnabled,
             isIntervalMode, workDuration, intervalRestDuration, repsPerSet, currentPhase, phaseEndDate,
             exerciseEndDate
    }

    // MARK: Computed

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

    var currentExercise: PlannedExercise? {
        guard currentExerciseIndex < plannedExercises.count else { return nil }
        return plannedExercises[currentExerciseIndex]
    }

    var isLastExercise: Bool {
        currentExerciseIndex >= plannedExercises.count - 1
    }

    var isLastSet: Bool {
        guard let exercise = currentExercise else { return true }
        return currentSetIndex >= exercise.sets - 1
    }

    var progressFraction: Double {
        guard !plannedExercises.isEmpty else { return 0 }
        let totalExercises = plannedExercises.count * totalRounds
        let doneExercises = (currentRound - 1) * plannedExercises.count + currentExerciseIndex
        return Double(doneExercises) / Double(totalExercises)
    }

    /// Interval mode: completed sets count
    var intervalSetsCompleted: Int {
        currentRound - 1 + (currentPhase == .rest ? 1 : 0)
    }

    /// Estimated calories: ~5 cal/min for moderate workout
    var estimatedCalories: Double {
        caloriesBurned ?? (duration / 60.0 * 5.0)
    }
}

// MARK: - Completed Set

struct CompletedSet: Identifiable, Codable, Equatable {
    var id: UUID
    var exerciseId: String
    var setNumber: Int
    var completedReps: Int?
    var completedDuration: Int?
    var completedAt: Date

    init(exerciseId: String, setNumber: Int, completedReps: Int? = nil, completedDuration: Int? = nil) {
        self.id = UUID()
        self.exerciseId = exerciseId
        self.setNumber = setNumber
        self.completedReps = completedReps
        self.completedDuration = completedDuration
        self.completedAt = Date()
    }
}
