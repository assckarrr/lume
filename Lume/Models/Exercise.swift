import Foundation

// MARK: - Supporting Enums

enum ExerciseCategory: String, Codable, CaseIterable {
    case strength = "strength"
    case cardio = "cardio"
    case flexibility = "flexibility"
    case core = "core"

    var displayName: String {
        switch self {
        case .strength: return "Strength"
        case .cardio: return "Cardio"
        case .flexibility: return "Flexibility"
        case .core: return "Core"
        }
    }

    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "figure.run"
        case .flexibility: return "figure.cooldown"
        case .core: return "circle.grid.cross.fill"
        }
    }
}

enum ProgramType: String, Codable {
    case fatLoss = "fatLoss"
    case muscleGain = "muscleGain"
    case generalFitness = "generalFitness"
}

enum WorkoutFocus: String, Codable, CaseIterable {
    case upperBody = "upperBody"
    case lowerBody = "lowerBody"
    case fullBody = "fullBody"
    case cardio = "cardio"
    case core = "core"
    case flexibility = "flexibility"

    var displayName: String {
        switch self {
        case .upperBody: return "Upper Body"
        case .lowerBody: return "Lower Body"
        case .fullBody: return "Full Body"
        case .cardio: return "Cardio"
        case .core: return "Core"
        case .flexibility: return "Flexibility"
        }
    }
}

// MARK: - Kaggle Raw Exercise (from API)

struct KaggleExercise: Codable {
    let id: String
    let name: String
    let target: String
    let bodyPart: String
    let equipment: String
    let gifUrl: String
    let imageFrames: [String]        // all animation frame URLs
    let instructions: [String]
    let secondaryMuscles: [String]?
    let level: String?
}

// MARK: - Local Enrichment (from exercises.json)

struct ExerciseEnrichment: Codable {
    let kaggleId: String
    let category: ExerciseCategory
    let equipmentTypes: [Equipment]
    let difficulty: FitnessLevel
    let defaultSets: Int
    let defaultReps: Int?
    let defaultDurationSeconds: Int?
    let defaultRestSeconds: Int
    let unsafeForInjuries: [Injury]
    let tags: [String]
}

// MARK: - Merged Exercise Model

struct Exercise: Identifiable, Codable, Hashable {
    // From Kaggle dataset
    let id: String
    let name: String
    let bodyPart: String
    let target: String
    let equipment: String
    let gifUrl: URL                  // first frame (used in cards)
    let animationFrames: [URL]       // all frames for animated detail view
    let instructions: [String]
    let secondaryMuscles: [String]

    // Locally enriched
    let category: ExerciseCategory
    let equipmentTypes: [Equipment]
    let difficulty: FitnessLevel
    let defaultSets: Int
    let defaultReps: Int?
    let defaultDurationSeconds: Int?
    let defaultRestSeconds: Int
    let unsafeForInjuries: [Injury]
    let tags: [String]

    // MARK: Computed helpers
    var isRepBased: Bool { defaultReps != nil }

    var cachedGIFURL: URL? {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ExerciseGIFs")
        for ext in ["jpg", "gif"] {
            let file = cacheDir.appendingPathComponent("\(id).\(ext)")
            if FileManager.default.fileExists(atPath: file.path) { return file }
        }
        return nil
    }

    var cachedPhotoURL: URL? {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ExercisePhotos")
        // Try both genders
        for suffix in ["male", "female", "any"] {
            let file = cacheDir.appendingPathComponent("\(id)_\(suffix).jpg")
            if FileManager.default.fileExists(atPath: file.path) { return file }
        }
        return nil
    }
}

// MARK: - Exercise Loader

struct ExerciseLoader {
    /// Merges Kaggle exercises with local enrichment data from exercises.json
    static func merge(kaggle: [KaggleExercise], enrichments: [ExerciseEnrichment]) -> [Exercise] {
        var result: [Exercise] = []
        for (index, raw) in kaggle.enumerated() {
            guard let url = URL(string: raw.gifUrl) else { continue }
            let frames = raw.imageFrames.compactMap { URL(string: $0) }
            let enrichment = enrichments.first { $0.kaggleId == raw.id }
                ?? defaultEnrichment(for: raw, index: index)
            let exercise = Exercise(
                id: raw.id,
                name: raw.name.capitalized,
                bodyPart: raw.bodyPart.capitalized,
                target: raw.target.capitalized,
                equipment: raw.equipment.capitalized,
                gifUrl: url,
                animationFrames: frames.isEmpty ? [url] : frames,
                instructions: raw.instructions,
                secondaryMuscles: raw.secondaryMuscles ?? [],
                category: enrichment.category,
                equipmentTypes: enrichment.equipmentTypes,
                difficulty: enrichment.difficulty,
                defaultSets: enrichment.defaultSets,
                defaultReps: enrichment.defaultReps,
                defaultDurationSeconds: enrichment.defaultDurationSeconds,
                defaultRestSeconds: enrichment.defaultRestSeconds,
                unsafeForInjuries: enrichment.unsafeForInjuries,
                tags: enrichment.tags
            )
            result.append(exercise)
        }
        return result
    }

    static func loadLocalEnrichments() -> [ExerciseEnrichment] {
        guard let url = Bundle.main.url(forResource: "exercises", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let enrichments = try? JSONDecoder().decode([ExerciseEnrichment].self, from: data)
        else { return [] }
        return enrichments
    }

    private static func defaultEnrichment(for raw: KaggleExercise, index: Int) -> ExerciseEnrichment {
        let equipmentTypes: [Equipment] = {
            switch raw.equipment.lowercased() {
            case "body weight", "body only", "band", "bands", "none": return [.noEquipment]
            case "dumbbell", "dumbbells": return [.dumbbells]
            case "resistance band", "resistance bands": return [.resistanceBands]
            case "barbell", "cable", "ez barbell", "ez-curl bar", "e-z curl bar": return [.basicGym, .fullGym]
            case "kettlebells", "kettlebell": return [.basicGym]
            default: return [.fullGym]
            }
        }()
        let category: ExerciseCategory = {
            switch raw.bodyPart.lowercased() {
            case "cardio", "plyometrics": return .cardio
            case "stretching": return .flexibility
            default:
                if ["abdominals", "obliques"].contains(raw.target.lowercased()) { return .core }
                return .strength
            }
        }()
        let level: FitnessLevel = {
            switch raw.level?.lowercased() {
            case "beginner": return .beginner
            case "advanced", "expert": return .advanced
            default: return .intermediate
            }
        }()
        return ExerciseEnrichment(
            kaggleId: raw.id,
            category: category,
            equipmentTypes: equipmentTypes,
            difficulty: level,
            defaultSets: 3,
            defaultReps: category == .cardio ? nil : 12,
            defaultDurationSeconds: category == .cardio ? 30 : nil,
            defaultRestSeconds: 60,
            unsafeForInjuries: [],
            tags: ["general-fitness"]
        )
    }
}
