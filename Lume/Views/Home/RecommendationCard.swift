import SwiftUI

struct RecommendationCard: View {
    let heartRate: Double?
    let steps: Int
    let streak: Int

    private var recommendation: (icon: String, title: String, body: String, color: Color) {
        if let hr = heartRate, hr > 100 {
            return ("heart.fill", "Recovery Tip", "Your heart rate is elevated. Consider light stretching or a walk today.", .red)
        }
        if steps < 2000 {
            return ("figure.walk", "Stay Active", "You've been mostly still today. Even a short 10-minute walk helps!", .blue)
        }
        if streak >= 3 {
            return ("bolt.fill", "On a Roll!", "You're on a \(streak)-day streak. Keep the momentum going!", Color("DL"))
        }
        if steps > 8000 {
            return ("star.fill", "Great Movement!", "You've hit \(steps.formatted()) steps today. Excellent work!", .orange)
        }
        return ("lightbulb.fill", "Tip of the Day", "Consistency beats intensity. Showing up every day is what creates lasting results.", .purple)
    }

    var body: some View {
        let rec = recommendation
        HStack(spacing: 14) {
            Image(systemName: rec.icon)
                .font(.title2)
                .foregroundStyle(rec.color)
                .frame(width: 44, height: 44)
                .background(rec.color.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(rec.title)
                    .font(.subheadline).bold()
                Text(rec.body)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
