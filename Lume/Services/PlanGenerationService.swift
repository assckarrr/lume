import Foundation

struct PlanGenerationService {

    static func generate(profile: OnboardingModel, exercises: [Exercise]) -> TrainingPlan {
        let programType = programType(for: profile.selectedGoal)
        let filtered = filteredExercises(exercises, profile: profile)
        let schedule = buildSchedule(days: orderedDays(profile.selectedDays),
                                     exercises: filtered,
                                     profile: profile,
                                     programType: programType)
        return TrainingPlan(
            generatedDate: Date(),
            weeklySchedule: schedule,
            programType: programType
        )
    }

    // MARK: - Program Type

    private static func programType(for goal: FitnessGoal?) -> ProgramType {
        switch goal {
        case .loseWeight, .improveEndurance: return .fatLoss
        case .buildMuscle: return .muscleGain
        default: return .generalFitness
        }
    }

    // MARK: - Exercise Filtering

    private static func filteredExercises(_ exercises: [Exercise], profile: OnboardingModel) -> [Exercise] {
        exercises.filter { ex in
            // Equipment check: exercise must be doable with user's equipment
            let hasEquipment = ex.equipmentTypes.contains(.noEquipment) ||
                !Set(ex.equipmentTypes).isDisjoint(with: profile.selectedEquipment)
            guard hasEquipment else { return false }

            // Injury check
            let hasConflict = !Set(ex.unsafeForInjuries).isDisjoint(with: profile.selectedInjuries)
            guard !hasConflict else { return false }

            // Difficulty check
            guard let level = profile.fitnessLevel else { return true }
            return difficultyIndex(ex.difficulty) <= difficultyIndex(level)
        }
    }

    private static func difficultyIndex(_ level: FitnessLevel) -> Int {
        switch level {
        case .beginner: return 0
        case .intermediate: return 1
        case .advanced: return 2
        }
    }

    // MARK: - Schedule Building

    private static func buildSchedule(days: [Weekday],
                                      exercises: [Exercise],
                                      profile: OnboardingModel,
                                      programType: ProgramType) -> [String: WorkoutTemplate] {
        var schedule: [String: WorkoutTemplate] = [:]
        let maxExercises = max(3, profile.workoutDuration.rawValue / 5)

        let focuses = distributeFocuses(count: days.count, programType: programType)

        for (index, day) in days.enumerated() {
            let focus = focuses[index % focuses.count]
            let workoutExercises = selectExercises(from: exercises,
                                                    focus: focus,
                                                    programType: programType,
                                                    max: maxExercises,
                                                    profile: profile)
            let planned = workoutExercises.enumerated().map { i, ex in
                PlannedExercise(
                    exerciseId: ex.id,
                    sets: sets(for: programType, exercise: ex),
                    reps: ex.isRepBased ? reps(for: programType, exercise: ex) : nil,
                    durationSeconds: ex.isRepBased ? nil : ex.defaultDurationSeconds,
                    restSeconds: rest(for: programType),
                    order: i
                )
            }
            let template = WorkoutTemplate(
                name: workoutName(focus: focus),
                exercises: planned,
                estimatedMinutes: profile.workoutDuration.rawValue,
                difficulty: profile.fitnessLevel ?? .intermediate,
                focus: focus
            )
            schedule[day.rawValue] = template
        }
        return schedule
    }

    // MARK: - Focus Distribution

    private static func distributeFocuses(count: Int, programType: ProgramType) -> [WorkoutFocus] {
        switch programType {
        case .fatLoss:
            return [.fullBody, .cardio, .core, .fullBody, .cardio, .flexibility, .fullBody]
        case .muscleGain:
            return [.upperBody, .lowerBody, .upperBody, .lowerBody, .fullBody, .core, .upperBody]
        case .generalFitness:
            return [.fullBody, .cardio, .core, .fullBody, .flexibility, .upperBody, .lowerBody]
        }
    }

    private static func selectExercises(from exercises: [Exercise],
                                         focus: WorkoutFocus,
                                         programType: ProgramType,
                                         max count: Int,
                                         profile: OnboardingModel) -> [Exercise] {
        let tags = targetTags(for: programType)
        let scored = exercises
            .filter { matches(exercise: $0, focus: focus) }
            .sorted { lhs, rhs in
                let lScore = lhs.tags.filter { tags.contains($0) }.count
                let rScore = rhs.tags.filter { tags.contains($0) }.count
                return lScore > rScore
            }
        return Array(scored.prefix(count))
    }

    private static func matches(exercise: Exercise, focus: WorkoutFocus) -> Bool {
        let target = exercise.target.lowercased()
        switch focus {
        case .cardio:
            return exercise.category == .cardio
        case .core:
            return exercise.category == .core ||
                (exercise.category == .strength && ["abdominals", "obliques"].contains(target))
        case .flexibility:
            return exercise.category == .flexibility
        case .upperBody:
            return exercise.category == .strength &&
                ["chest", "biceps", "triceps", "shoulders", "lats", "middle back",
                 "upper back", "traps", "forearms", "neck", "back"].contains(target)
        case .lowerBody:
            return exercise.category == .strength &&
                ["quadriceps", "hamstrings", "glutes", "calves",
                 "abductors", "adductors", "upper legs", "lower legs"].contains(target)
        case .fullBody:
            return exercise.category == .strength || exercise.category == .cardio
        }
    }

    private static func targetTags(for program: ProgramType) -> [String] {
        switch program {
        case .fatLoss: return ["fat-loss"]
        case .muscleGain: return ["muscle-gain"]
        case .generalFitness: return ["general-fitness"]
        }
    }

    // MARK: - Sets / Reps / Rest by Program

    private static func sets(for program: ProgramType, exercise: Exercise) -> Int {
        switch program {
        case .fatLoss: return 3
        case .muscleGain: return 4
        case .generalFitness: return 3
        }
    }

    private static func reps(for program: ProgramType, exercise: Exercise) -> Int {
        switch program {
        case .fatLoss: return 15
        case .muscleGain: return 8
        case .generalFitness: return 12
        }
    }

    private static func rest(for program: ProgramType) -> Int {
        switch program {
        case .fatLoss: return 30
        case .muscleGain: return 90
        case .generalFitness: return 60
        }
    }

    // MARK: - Workout Names

    private static func workoutName(focus: WorkoutFocus) -> String {
        switch focus {
        case .upperBody: return "Upper Body Strength"
        case .lowerBody: return "Lower Body Power"
        case .fullBody: return "Full Body Workout"
        case .cardio: return "Cardio Burn"
        case .core: return "Core & Abs"
        case .flexibility: return "Mobility & Stretch"
        }
    }

    // MARK: - Sort Days Mon→Sun

    private static func orderedDays(_ days: Set<Weekday>) -> [Weekday] {
        Weekday.allCases.filter { days.contains($0) }
    }
}
