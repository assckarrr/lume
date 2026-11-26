import SwiftUI
import SwiftData

// MARK: - Enums

enum FitnessGoal: String, CaseIterable, Identifiable, Codable {
    case loseWeight = "Lose Weight"
    case buildMuscle = "Build Muscle"
    case stayFit = "Stay Fit"
    case improveEndurance = "Improve Endurance"
    case improveFlexibility = "Improve Flexibility"
    var id: Self { self }
    var icon: String {
        switch self {
        case .loseWeight: return "flame.fill"
        case .buildMuscle: return "dumbbell.fill"
        case .stayFit: return "heart.fill"
        case .improveEndurance: return "figure.run"
        case .improveFlexibility: return "figure.cooldown"
        }
    }
}

enum Gender: String, CaseIterable, Identifiable, Codable {
    case male = "Male"
    case female = "Female"
    case preferNotToSay = "Prefer not to say"
    var id: Self { self }
    var icon: String {
        switch self {
        case .male: return "person.fill"
        case .female: return "person.fill"
        case .preferNotToSay: return "person.fill.questionmark"
        }
    }
}

enum FitnessLevel: String, CaseIterable, Identifiable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    var id: Self { self }
    var subtitle: String {
        switch self {
        case .beginner: return "I rarely exercise"
        case .intermediate: return "I exercise sometimes"
        case .advanced: return "I train regularly"
        }
    }
    var icon: String {
        switch self {
        case .beginner: return "1.circle.fill"
        case .intermediate: return "2.circle.fill"
        case .advanced: return "3.circle.fill"
        }
    }
}

enum WorkoutLocation: String, CaseIterable, Identifiable, Codable {
    case home = "Home"
    case gym = "Gym"
    case both = "Both"
    var id: Self { self }
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .gym: return "building.2.fill"
        case .both: return "arrow.triangle.2.circlepath"
        }
    }
    var subtitle: String {
        switch self {
        case .home: return "I work out at home"
        case .gym: return "I prefer the gym"
        case .both: return "I use both"
        }
    }
}

enum Equipment: String, CaseIterable, Identifiable, Codable {
    case noEquipment = "No Equipment"
    case dumbbells = "Dumbbells"
    case resistanceBands = "Resistance Bands"
    case basicGym = "Basic Gym Equipment"
    case fullGym = "Full Gym"
    var id: Self { self }
    var icon: String {
        switch self {
        case .noEquipment: return "xmark.circle.fill"
        case .dumbbells: return "dumbbell.fill"
        case .resistanceBands: return "figure.strengthtraining.functional"
        case .basicGym: return "figure.strengthtraining.traditional"
        case .fullGym: return "building.2.crop.circle.fill"
        }
    }
}

enum WorkoutDuration: Int, CaseIterable, Identifiable, Codable {
    case ten = 10
    case twenty = 20
    case thirty = 30
    case fortyFive = 45
    case sixty = 60
    var id: Self { self }
    var label: String { "\(rawValue) min" }
}

enum Weekday: String, CaseIterable, Identifiable, Codable {
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"
    case saturday = "Sat"
    case sunday = "Sun"
    var id: Self { self }
}

enum Injury: String, CaseIterable, Identifiable, Codable {
    case none = "None"
    case kneePain = "Knee Pain"
    case backPain = "Back Pain"
    case shoulderInjury = "Shoulder Injury"
    case other = "Other"
    var id: Self { self }
    var icon: String {
        switch self {
        case .none: return "checkmark.circle.fill"
        case .kneePain: return "figure.walk"
        case .backPain: return "figure.stand"
        case .shoulderInjury: return "figure.arms.open"
        case .other: return "exclamationmark.circle.fill"
        }
    }
}

enum UnitSystem: String, CaseIterable, Identifiable, Codable {
    case metric = "Metric"
    case imperial = "Imperial"
    var id: Self { self }
}

// MARK: - Main Model

@Model
final class UserProfile {

    // Step 1 — Goal
    var selectedGoalRaw: String?

    // Step 2 — Basic Profile
    var genderRaw: String?
    var age: Int = 25

    // Step 3 — Body Measurements (always stored in metric internally)
    var heightCm: Double = 170.0
    var currentWeightKg: Double = 70.0
    var targetWeightKg: Double = 65.0
    var unitSystemRaw: String = UnitSystem.metric.rawValue

    // Step 4 — Fitness Level
    var fitnessLevelRaw: String?

    // Step 5 — Workout Location
    var workoutLocationRaw: String?

    // Step 6 — Equipment (multi-select, stored as raw values)
    var selectedEquipmentRaw: [String] = []

    // Step 7 — Workout Preferences
    var workoutDurationRaw: Int = WorkoutDuration.thirty.rawValue
    var selectedDaysRaw: [String] = [Weekday.monday.rawValue, Weekday.wednesday.rawValue, Weekday.friday.rawValue]

    // Step 8 — Injuries (multi-select, stored as raw values)
    var selectedInjuriesRaw: [String] = []

    // Onboarding completion per Firebase user
    var hasCompletedOnboarding: Bool {
        get {
            UserDefaults.standard.bool(forKey: onboardingCompletedKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: onboardingCompletedKey)
            NotificationCenter.default.post(name: .onboardingStatusChanged, object: nil)
        }
    }

    private var onboardingCompletedKey: String {
        let userId = AuthService.shared.currentUserId ?? "guest"
        return "hasCompletedOnboarding_\(userId)"
    }

    init() {}

    // MARK: - Computed Enum Accessors

    var selectedGoal: FitnessGoal? {
        get { selectedGoalRaw.flatMap { FitnessGoal(rawValue: $0) } }
        set { selectedGoalRaw = newValue?.rawValue }
    }

    var gender: Gender? {
        get { genderRaw.flatMap { Gender(rawValue: $0) } }
        set { genderRaw = newValue?.rawValue }
    }

    var unitSystem: UnitSystem {
        get { UnitSystem(rawValue: unitSystemRaw) ?? .metric }
        set { unitSystemRaw = newValue.rawValue }
    }

    var fitnessLevel: FitnessLevel? {
        get { fitnessLevelRaw.flatMap { FitnessLevel(rawValue: $0) } }
        set { fitnessLevelRaw = newValue?.rawValue }
    }

    var workoutLocation: WorkoutLocation? {
        get { workoutLocationRaw.flatMap { WorkoutLocation(rawValue: $0) } }
        set { workoutLocationRaw = newValue?.rawValue }
    }

    var selectedEquipment: Set<Equipment> {
        get { Set(selectedEquipmentRaw.compactMap { Equipment(rawValue: $0) }) }
        set { selectedEquipmentRaw = newValue.map(\.rawValue).sorted() }
    }

    var workoutDuration: WorkoutDuration {
        get { WorkoutDuration(rawValue: workoutDurationRaw) ?? .thirty }
        set { workoutDurationRaw = newValue.rawValue }
    }

    var selectedDays: Set<Weekday> {
        get { Set(selectedDaysRaw.compactMap { Weekday(rawValue: $0) }) }
        set { selectedDaysRaw = newValue.map(\.rawValue).sorted() }
    }

    var selectedInjuries: Set<Injury> {
        get { Set(selectedInjuriesRaw.compactMap { Injury(rawValue: $0) }) }
        set { selectedInjuriesRaw = newValue.map(\.rawValue).sorted() }
    }

    // MARK: - Unit Conversion Helpers

    var heightFeet: Int { Int(heightCm / 2.54) / 12 }
    var heightRemainderInches: Int { Int(heightCm / 2.54) % 12 }
    func setHeightImperial(feet: Int, inches: Int) {
        heightCm = Double(feet * 12 + inches) * 2.54
    }

    var heightUnit: String { unitSystem == .metric ? "cm" : "ft / in" }
    var weightUnit: String { unitSystem == .metric ? "kg" : "lbs" }

    // MARK: - Persistence (no-op, SwiftData auto-persists)

    func save() {
        // No-op: SwiftData auto-persists changes.
        // Kept for backward compatibility with existing view code.
    }

    // MARK: - Selected Days Display

    var selectedDaysLabel: String {
        let ordered = Weekday.allCases.filter { selectedDays.contains($0) }
        if ordered.isEmpty { return "None" }
        return ordered.map(\.rawValue).joined(separator: ", ")
    }
}

// MARK: - Backward compatibility typealias

typealias OnboardingModel = UserProfile

extension Notification.Name {
    static let onboardingStatusChanged = Notification.Name("onboardingStatusChanged")
}
