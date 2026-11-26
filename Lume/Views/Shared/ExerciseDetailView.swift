import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise
    let gender: Gender
    var onAddToWorkout: ((Exercise) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // GIF Section
                    AnimatedGIFView(frames: exercise.animationFrames, exerciseId: exercise.id)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 0))

                    VStack(alignment: .leading, spacing: 20) {
                        // Title & Meta
                        VStack(alignment: .leading, spacing: 6) {
                            Text(exercise.name)
                                .font(.title2).bold()
                            HStack(spacing: 8) {
                                TagChip(text: exercise.bodyPart, color: Color("DL"))
                                TagChip(text: exercise.target, color: .secondary)
                                TagChip(text: exercise.equipment, color: .secondary)
                            }
                        }

                        // Stats Row
                        HStack(spacing: 0) {
                            StatTile(value: "\(exercise.defaultSets)", label: "Sets")
                            Divider().frame(height: 40)
                            if let reps = exercise.defaultReps {
                                StatTile(value: "\(reps)", label: "Reps")
                            } else if let dur = exercise.defaultDurationSeconds {
                                StatTile(value: "\(dur)s", label: "Duration")
                            }
                            Divider().frame(height: 40)
                            StatTile(value: "\(exercise.defaultRestSeconds)s", label: "Rest")
                            Divider().frame(height: 40)
                            LevelStatTile(difficulty: exercise.difficulty)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                        // Secondary muscles
                        if !exercise.secondaryMuscles.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Also works")
                                    .font(.caption).bold().foregroundStyle(.secondary)
                                    .textCase(.uppercase)
                                    .tracking(0.5)
                                HStack(spacing: 6) {
                                    ForEach(exercise.secondaryMuscles, id: \.self) { muscle in
                                        TagChip(text: muscle.capitalized, color: .secondary)
                                    }
                                }
                            }
                        }

                        // Instructions
                        VStack(alignment: .leading, spacing: 12) {
                            Text("How to do it")
                                .font(.headline)
                            ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { i, step in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(i + 1)")
                                        .font(.caption).bold()
                                        .foregroundStyle(Color("LD"))
                                        .frame(width: 24, height: 24)
                                        .background(Color("DL"))
                                        .clipShape(Circle())
                                    Text(step)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }

                        // Add to workout button
                        if let addAction = onAddToWorkout {
                            Button {
                                addAction(exercise)
                                dismiss()
                            } label: {
                                Label("Add to Workout", systemImage: "plus.circle.fill")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color("DL"))
                                    .foregroundStyle(Color("LD"))
                                    .clipShape(Capsule())
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(Color("LD"), Color("DL"))
                            .font(.title3)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

private struct TagChip: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption).fontWeight(.medium)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.12))
            .foregroundStyle(color == .secondary ? .secondary : color)
            .clipShape(Capsule())
    }
}

private struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline).bold()
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LevelStatTile: View {
    let difficulty: FitnessLevel

    var body: some View {
        let activeBars: Int = switch difficulty {
        case .beginner: 1
        case .intermediate: 2
        case .advanced: 3
        }
        VStack(spacing: 2) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(1...3, id: \.self) { bar in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(bar <= activeBars ? Color("DL") : Color("DL").opacity(0.2))
                        .frame(width: 6, height: CGFloat(bar) * 7)
                }
            }
            Text("Level")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
