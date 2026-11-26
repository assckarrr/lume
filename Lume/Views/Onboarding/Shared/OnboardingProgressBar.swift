import SwiftUI

struct OnboardingProgressBar: View {
    let fraction: Double
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                    Capsule()
                        .fill(Color("DL"))
                        .frame(width: geo.size.width * max(0, min(fraction, 1)))
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: fraction)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 10)
    }
}
