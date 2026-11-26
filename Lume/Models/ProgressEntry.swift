import Foundation

struct ProgressEntry: Identifiable, Codable {
    var id: UUID
    var date: Date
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
