import SwiftUI

struct HealthStatsRow: View {
    let steps: Int
    let calories: Double
    let heartRate: Double?
    let streak: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                StatChip(value: stepsFormatted, label: "Steps", icon: "figure.walk", color: .blue)
                StatChip(value: caloriesFormatted, label: "Calories", icon: "flame.fill", color: .orange)
                if let hr = heartRate {
                    StatChip(value: "\(Int(hr))", label: "BPM", icon: "heart.fill", color: .red)
                }
                StatChip(value: "\(streak)", label: "Streak", icon: "bolt.fill", color: Color("DL"))
            }
            .padding(.horizontal, 2)
        }
    }

    private var stepsFormatted: String {
        steps >= 1000 ? String(format: "%.1fk", Double(steps) / 1000) : "\(steps)"
    }

    private var caloriesFormatted: String {
        "\(Int(calories))"
    }
}

private struct StatChip: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline).bold()
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
