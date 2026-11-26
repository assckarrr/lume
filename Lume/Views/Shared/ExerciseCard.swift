import SwiftUI

// MARK: - Exercise Card

struct ExerciseCard: View {
    let exercise: Exercise
    let gender: Gender
    var onTap: (() -> Void)? = nil
    @State private var showDetail = false
    var body: some View {
        Button {
            if let onTap { onTap() } else { showDetail = true }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Photo area — loads exercise image (no API key needed)
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: exercise.gifUrl) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                                .frame(width: 100, height: 200)
                        case .failure:
                            placeholderImage
                        default:
                            ShimmerView()
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 160, maxHeight: 160)
                    .clipped()

                    // Difficulty badge
                    Text(exercise.difficulty.rawValue.uppercased())
                        .font(.caption2).bold()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(difficultyColor.opacity(0.85))
                        .clipShape(Capsule())
                        .padding(10)
                }
                .frame(maxWidth: .infinity)
                // Info area
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.subheadline).bold()
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text("\(exercise.bodyPart) · \(exercise.equipment)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
        }
        .buttonStyle(.plain)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .sheet(isPresented: $showDetail) {
            ExerciseDetailView(exercise: exercise, gender: gender)
        }
    }

    // MARK: - Helpers

    private var difficultyColor: Color {
        switch exercise.difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }

    private var placeholderImage: some View {
        ZStack {
            Color(.systemGray5)
            Image(systemName: exercise.category.icon)
                .font(.system(size: 40))
                .foregroundStyle(Color("DL").opacity(0.5))
        }
    }

}

// MARK: - Compact Row variant (used in workout detail)

struct ExerciseRow: View {
    let exercise: Exercise
    let planned: PlannedExercise

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color("DL").opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: exercise.category.icon)
                    .foregroundStyle(Color("DL"))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.subheadline).bold()
                    .lineLimit(1)
                Text(planned.setsRepsLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(planned.restSeconds)s rest")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}
