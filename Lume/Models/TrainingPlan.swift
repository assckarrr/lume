import Foundation

// MARK: - Training Plan

struct TrainingPlan: Codable {
    var id: UUID
    var generatedDate: Date
    var weeklySchedule: [String: WorkoutTemplate]   // Weekday.rawValue → WorkoutTemplate
    var programType: ProgramType

    init(id: UUID = UUID(), generatedDate: Date = Date(), weeklySchedule: [String: WorkoutTemplate] = [:], programType: ProgramType) {
        self.id = id
        self.generatedDate = generatedDate
        self.weeklySchedule = weeklySchedule
        self.programType = programType
    }

    /// Returns the workout for a given weekday, or nil if it's a rest day
    func workout(for day: Weekday) -> WorkoutTemplate? {
        weeklySchedule[day.rawValue]
    }

    /// Ordered training days (following Mon→Sun order)
    var orderedDays: [(Weekday, WorkoutTemplate)] {
        Weekday.allCases.compactMap { day in
            guard let workout = weeklySchedule[day.rawValue] else { return nil }
            return (day, workout)
        }
    }

    /// Today's workout, if scheduled
    var todaysWorkout: WorkoutTemplate? {
        let today = Calendar.current.component(.weekday, from: Date())
        // Calendar.weekday: 1=Sun, 2=Mon, ..., 7=Sat → map to Weekday enum
        let weekdayMap: [Int: Weekday] = [
            1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday,
            5: .thursday, 6: .friday, 7: .saturday
        ]
        guard let weekday = weekdayMap[today] else { return nil }
        return weeklySchedule[weekday.rawValue]
    }

    /// Day number within the program (days since generated)
    var currentDay: Int {
        let days = Calendar.current.dateComponents([.day], from: generatedDate, to: Date()).day ?? 0
        return max(1, days + 1)
    }
}

// MARK: - Workout Template

struct WorkoutTemplate: Identifiable, Codable {
    var id: UUID
    var name: String
    var exercises: [PlannedExercise]
    var estimatedMinutes: Int
    var difficulty: FitnessLevel
    var focus: WorkoutFocus

    init(id: UUID = UUID(), name: String, exercises: [PlannedExercise] = [], estimatedMinutes: Int, difficulty: FitnessLevel, focus: WorkoutFocus) {
        self.id = id
        self.name = name
        self.exercises = exercises
        self.estimatedMinutes = estimatedMinutes
        self.difficulty = difficulty
        self.focus = focus
    }

    var exerciseCount: Int { exercises.count }
}

// MARK: - Planned Exercise

struct PlannedExercise: Identifiable, Codable, Equatable {
    var id: UUID
    var exerciseId: String
    var sets: Int
    var reps: Int?
    var durationSeconds: Int?
    var restSeconds: Int
    var order: Int

    init(id: UUID = UUID(), exerciseId: String, sets: Int, reps: Int? = nil, durationSeconds: Int? = nil, restSeconds: Int, order: Int) {
        self.id = id
        self.exerciseId = exerciseId
        self.sets = sets
        self.reps = reps
        self.durationSeconds = durationSeconds
        self.restSeconds = restSeconds
        self.order = order
    }

    var isRepBased: Bool { reps != nil }

    var setsRepsLabel: String {
        if let reps { return "\(sets) × \(reps) reps" }
        if let dur { return "\(sets) × \(dur)s" }
        return "\(sets) sets"
    }

    private var dur: Int? { durationSeconds }
}
