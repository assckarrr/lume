import Foundation

struct MediaCache {

    // MARK: - Lookup

    static func cachedURL(for key: String, ext: String) -> URL? {
        let file = cacheURL(for: key, ext: ext)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    // MARK: - Save

    @discardableResult
    static func save(data: Data, key: String, ext: String) throws -> URL {
        let dir = cacheDirectory(subdirectory: subdirectory(for: ext))
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("\(key).\(ext)")
        try data.write(to: file)
        return file
    }

    // MARK: - Clear

    static func clearAll() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        for sub in ["ExerciseGIFs", "ExercisePhotos"] {
            let dir = caches.appendingPathComponent(sub)
            try? FileManager.default.removeItem(at: dir)
        }
    }

    static func cacheSize() -> Int64 {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        var total: Int64 = 0
        for sub in ["ExerciseGIFs", "ExercisePhotos"] {
            let dir = caches.appendingPathComponent(sub)
            guard let enumerator = FileManager.default.enumerator(at: dir, includingPropertiesForKeys: [.fileSizeKey]) else { continue }
            for case let fileURL as URL in enumerator {
                let size = (try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                total += Int64(size)
            }
        }
        return total
    }

    // MARK: - Private

    private static func cacheURL(for key: String, ext: String) -> URL {
        cacheDirectory(subdirectory: subdirectory(for: ext)).appendingPathComponent("\(key).\(ext)")
    }

    private static func cacheDirectory(subdirectory: String) -> URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(subdirectory)
    }

    private static func subdirectory(for ext: String) -> String {
        switch ext.lowercased() {
        case "gif": return "ExerciseGIFs"
        case "jpg", "jpeg", "png": return "ExercisePhotos"
        default: return "ExerciseMedia"
        }
    }
}
