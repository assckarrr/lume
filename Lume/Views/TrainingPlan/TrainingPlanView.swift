import SwiftUI

struct TrainingPlanView: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @State private var showRegenConfirm = false

    var body: some View {
        NavigationStack {
            Group {
                if let plan = appState.trainingPlan {
                    planContent(plan)
                } else {
                    emptyState
                }
            }
            .navigationTitle("Training Plan")
            .toolbar {
                if appState.trainingPlan != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showRegenConfirm = true
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
            }
            .confirmationDialog("Regenerate Plan", isPresented: $showRegenConfirm, titleVisibility: .visible) {
                Button("Regenerate", role: .destructive) {
                    appState.generatePlan(from: model)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will create a new training plan based on your current profile.")
            }
        }
    }

    private func planContent(_ plan: TrainingPlanEntity) -> some View {
        List {
            Section {
                PlanSummaryBanner(plan: plan)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section("Weekly Schedule") {
                ForEach(Weekday.allCases) { day in
                    if let workout = plan.workout(for: day) {
                        NavigationLink {
                            WorkoutDetailView(workout: workout, day: day)
                        } label: {
                            WorkoutRowCard(day: day, workout: workout)
                        }
                    } else {
                        RestDayRow(day: day)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundStyle(Color("DL").opacity(0.4))
            Text("No Training Plan Yet")
                .font(.title3).bold()
            Text("Exercises are loading. Your plan will appear shortly.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            Button {
                Task {
                    await appState.loadExercises()
                    if appState.trainingPlan == nil && !appState.allExercises.isEmpty {
                        appState.generatePlan(from: model)
                    }
                }
            } label: {
                Text("Generate Plan")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color("DL"))
                    .foregroundStyle(Color("LD"))
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Plan Summary Banner

private struct PlanSummaryBanner: View {
    let plan: TrainingPlanEntity

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(programLabel)
                    .font(.headline)
                Text("Since \(plan.generatedDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(plan.workoutTemplates.count)")
                    .font(.title2).bold()
                    .foregroundStyle(Color("DL"))
                Text("days/week")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color("DL").opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.vertical, 8)
    }

    private var programLabel: String {
        switch plan.programType {
        case .fatLoss: return "Fat Loss Program"
        case .muscleGain: return "Muscle Gain Program"
        case .generalFitness: return "General Fitness Program"
        }
    }
}

// MARK: - Workout Row Card

private struct WorkoutRowCard: View {
    let day: Weekday
    let workout: WorkoutTemplateEntity

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color("DL").opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: workout.focus.icon)
                    .foregroundStyle(Color("DL"))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(workout.name)
                    .font(.subheadline).bold()
                HStack(spacing: 8) {
                    Text(day.fullName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text("\(workout.estimatedMinutes) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text("\(workout.exerciseCount) exercises")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Rest Day Row

private struct RestDayRow: View {
    let day: Weekday

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(.systemGray5))
                    .frame(width: 44, height: 44)
                Image(systemName: "moon.zzz")
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Rest Day")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(day.fullName)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

extension Weekday {
    var fullName: String {
        switch self {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        }
    }
}
