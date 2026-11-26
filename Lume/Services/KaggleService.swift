import Foundation

// MARK: - Free Exercise DB (GitHub raw content, no API key required)

final class KaggleService {
    static let shared = KaggleService()
    private init() {}

    // yuhonas/free-exercise-db — open source, hosted on GitHub, no auth needed
    private let dataURL = "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json"
    private let imageBase = "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/"

    // MARK: - Raw JSON shape from free-exercise-db

    private struct FreeExerciseItem: Codable {
        let id: String
        let name: String
        let primaryMuscles: [String]
        let secondaryMuscles: [String]
        let level: String?
        let equipment: String?
        let category: String
        let instructions: [String]
        let images: [String]
    }

    // MARK: - Fetch Exercise List

    func fetchExercises() async throws -> [KaggleExercise] {
        guard let url = URL(string: dataURL) else {
            throw KaggleError.invalidResponse("Bad URL")
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw KaggleError.invalidResponse("No HTTP response")
        }
        guard http.statusCode == 200 else {
            throw KaggleError.httpError(http.statusCode)
        }

        guard let items = try? JSONDecoder().decode([FreeExerciseItem].self, from: data) else {
            throw KaggleError.invalidResponse("Unexpected JSON format")
        }

        return items.map { item in
            // Construct full GitHub raw URLs for every animation frame
            let framePaths = item.images.isEmpty ? ["\(item.id)/0.jpg"] : item.images
            let frameURLs = framePaths.map { imageBase + $0 }
            let firstURL = frameURLs[0]

            return KaggleExercise(
                id: item.id,
                name: item.name,
                target: item.primaryMuscles.first ?? "general",
                bodyPart: item.category,
                equipment: item.equipment ?? "body only",
                gifUrl: firstURL,
                imageFrames: frameURLs,
                instructions: item.instructions,
                secondaryMuscles: item.secondaryMuscles,
                level: item.level
            )
        }
    }

    // MARK: - Download & cache exercise image

    func fetchGIF(from gifURL: URL, exerciseId: String) async throws -> URL {
        let cacheDir = try imageCacheDirectory()
        let cachedFile = cacheDir.appendingPathComponent("\(exerciseId).jpg")
        if FileManager.default.fileExists(atPath: cachedFile.path) {
            return cachedFile
        }

        let (tempURL, response) = try await URLSession.shared.download(from: gifURL)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw KaggleError.httpError((response as? HTTPURLResponse)?.statusCode ?? 0)
        }
        try FileManager.default.moveItem(at: tempURL, to: cachedFile)
        return cachedFile
    }

    // MARK: - Private

    private func imageCacheDirectory() throws -> URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let dir = caches.appendingPathComponent("ExerciseGIFs")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
}

// MARK: - Errors

enum KaggleError: LocalizedError {
    case notFound
    case httpError(Int)
    case invalidResponse(String)

    var errorDescription: String? {
        switch self {
        case .notFound: return "Exercise data not found."
        case .httpError(let code): return "Server error (HTTP \(code)). Check your internet connection."
        case .invalidResponse(let msg): return "Invalid response: \(msg)"
        }
    }
}
