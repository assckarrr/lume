import Foundation

// MARK: - Pexels Response Models

private struct PexelsSearchResponse: Codable {
    let photos: [PexelsPhoto]
    let totalResults: Int
    enum CodingKeys: String, CodingKey {
        case photos
        case totalResults = "total_results"
    }
}

private struct PexelsPhoto: Codable {
    let id: Int
    let src: PexelsPhotoSrc
}

private struct PexelsPhotoSrc: Codable {
    let medium: String
    let large: String
    let portrait: String
}

// MARK: - Pexels Service

final class PexelsService {
    static let shared = PexelsService()
    private init() {}

    private let baseURL = "https://api.pexels.com/v1"

    // MARK: - Fetch Photo

    /// Returns a local cached URL for a gender-appropriate exercise photo.
    func fetchPhoto(for exerciseName: String, exerciseId: String, gender: Gender) async throws -> URL {
        let genderSuffix = genderWord(for: gender)
        let cacheKey = "\(exerciseId)_\(genderSuffix)"

        // Cache hit
        if let cached = MediaCache.cachedURL(for: cacheKey, ext: "jpg") {
            return cached
        }

        // Build query
        let query = genderSuffix.isEmpty
            ? "\(exerciseName) fitness exercise"
            : "\(exerciseName) \(genderSuffix) fitness"

        let urlString = "\(baseURL)/search?query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query)&per_page=3&orientation=portrait"
        guard let url = URL(string: urlString) else { throw PexelsError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw PexelsError.invalidResponse }
        guard http.statusCode == 200 else {
            throw PexelsError.httpError(http.statusCode)
        }

        let result = try JSONDecoder().decode(PexelsSearchResponse.self, from: data)
        guard let photo = result.photos.first,
              let photoURL = URL(string: photo.src.portrait) else {
            throw PexelsError.noResults
        }

        // Download and cache the image
        let (imageData, _) = try await URLSession.shared.data(from: photoURL)
        return try MediaCache.save(data: imageData, key: cacheKey, ext: "jpg")
    }

    // MARK: - Private

    private func genderWord(for gender: Gender) -> String {
        switch gender {
        case .male: return "man"
        case .female: return "woman"
        case .preferNotToSay: return ""
        }
    }
}

enum PexelsError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noResults
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid Pexels URL."
        case .invalidResponse: return "Invalid response from Pexels."
        case .noResults: return "No photos found for this exercise."
        case .httpError(let code): return "Pexels error (HTTP \(code))."
        }
    }
}
