import SwiftUI

struct WorkoutSummaryView: View {
    let session: WorkoutSession
    let onDone: () -> Void

    @Environment(AppState.self) private var appState
    @State private var rating: Int = 0
    @State private var isSavingHealth = false
    @State private var savedToHealth = false

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    // Completion badge
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color("DL").opacity(0.15))
                                .frame(width: 100, height: 100)
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(Color("DL"))
                        }
                        Text("Workout Complete!")
                            .font(.title2).bold()
                        Text(session.workoutName)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 32)

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        SummaryTile(value: session.durationFormatted, label: "Duration", icon: "clock.fill", color: Color("DL"))
                        SummaryTile(value: "\(Int(session.estimatedCalories))", label: "Calories", icon: "flame.fill", color: .orange)
                        SummaryTile(value: "\(session.exercisesCompleted)", label: "Exercises", icon: "dumbbell.fill", color: .blue)
                        SummaryTile(value: "\(session.completedSets.count)", label: "Sets Done", icon: "checkmark.circle.fill", color: .green)
                    }
                    .padding(.horizontal, 20)

                    // Rating
                    VStack(spacing: 12) {
                        Text("How was the workout?")
                            .font(.headline)
                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundStyle(star <= rating ? .yellow : Color(.systemGray4))
                                    .onTapGesture { rating = star }
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Apple Health save
                    Button {
                        Task { await saveToHealth() }
                    } label: {
                        HStack {
                            if isSavingHealth {
                                ProgressView().tint(Color("LD"))
                            } else if savedToHealth {
                                Image(systemName: "checkmark")
                            } else {
                                Image(systemName: "heart.fill")
                            }
                            Text(savedToHealth ? "Saved to Health" : "Save to Apple Health")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(savedToHealth ? Color.green : Color.red.opacity(0.85))
                        .foregroundStyle(Color("LD"))
                        .clipShape(Capsule())
                    }
                    .disabled(isSavingHealth || savedToHealth)
                    .padding(.horizontal, 20)

                    // Done button
                    Button {
                        if rating > 0 {
                            appState.updateSessionRating(session.id, rating: rating)
                        }
                        onDone()
                    } label: {
                        Text("Done")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("DL"))
                            .foregroundStyle(Color("LD"))
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
        }
    }

    private func saveToHealth() async {
        isSavingHealth = true
        do {
            try await HealthKitService.shared.saveWorkout(session)
            savedToHealth = true
        } catch {
            // Silently fail — HealthKit may not be authorized
        }
        isSavingHealth = false
    }
}

private struct SummaryTile: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3).bold()
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
