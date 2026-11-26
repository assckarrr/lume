import SwiftUI

struct TodayWorkoutCard: View {
    let workout: WorkoutTemplateEntity?
    let exercises: [Exercise]
    let onStart: (WorkoutTemplateEntity) -> Void

    var body: some View {
        if let workout {
            activeCard(workout)
        } else {
            restDayCard
        }
    }

    private func activeCard(_ workout: WorkoutTemplateEntity) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Workout")
                        .font(.caption).bold()
                        .foregroundStyle(Color("LD").opacity(0.75))
                        .textCase(.uppercase)
                        .tracking(0.5)
                    Text(workout.name)
                        .font(.title3).bold()
                        .foregroundStyle(Color("LD"))
                }
                Spacer()
                Image(systemName: workout.focus.icon)
                    .font(.title)
                    .foregroundStyle(Color("LD").opacity(0.6))
            }

            HStack(spacing: 16) {
                Label("\(workout.estimatedMinutes) min", systemImage: "clock")
                Label("\(workout.exerciseCount) exercises", systemImage: "list.bullet")
                Label(workout.difficulty.rawValue, systemImage: "bolt.fill")
            }
            .font(.caption)
            .foregroundStyle(Color("LD").opacity(0.85))

            Button {
                onStart(workout)
            } label: {
                Text("Start Workout")
                    .font(.subheadline).bold()
                    .foregroundStyle(Color("DL"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color("LD"))
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color("DL"), Color("DL").opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var restDayCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "moon.zzz.fill")
                .font(.largeTitle)
                .foregroundStyle(Color("DL"))
            VStack(alignment: .leading, spacing: 4) {
                Text("Rest Day")
                    .font(.headline).bold()
                Text("Recovery is part of the plan. Stay hydrated and stretch!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("DL").opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

extension WorkoutFocus {
    var icon: String {
        switch self {
        case .upperBody: return "figure.strengthtraining.traditional"
        case .lowerBody: return "figure.walk"
        case .fullBody: return "figure.highintensity.intervaltraining"
        case .cardio: return "figure.run"
        case .core: return "figure.core.training"
        case .flexibility: return "figure.cooldown"
        }
    }
}
