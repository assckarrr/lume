import SwiftUI

struct WorkoutSetupView: View {
    let workout: WorkoutTemplate
    let allExercises: [Exercise]
    let onStart: (Int, Int, Int, Int, Int, Int) -> Void   // (sets, workDuration, restDuration, rounds, reps, startingExerciseIndex)

    @Environment(\.dismiss) private var dismiss

    @State private var sets: Int
    @State private var workDuration: Int    // seconds
    @State private var restDuration: Int    // seconds
    @State private var rounds: Int = 1
    @State private var reps: Int
    @State private var selectedExerciseIndex: Int = 0

    private var sortedExercises: [PlannedExercise] {
        workout.exercises.sorted { $0.order < $1.order }
    }

    init(workout: WorkoutTemplate, allExercises: [Exercise] = [], onStart: @escaping (Int, Int, Int, Int, Int, Int) -> Void) {
        self.workout = workout
        self.allExercises = allExercises
        self.onStart = onStart
        let firstExercise = workout.exercises.sorted(by: { $0.order < $1.order }).first
        _sets = State(initialValue: firstExercise?.sets ?? 3)
        _workDuration = State(initialValue: firstExercise?.durationSeconds ?? 30)
        _restDuration = State(initialValue: firstExercise?.restSeconds ?? 30)
        _reps = State(initialValue: firstExercise?.reps ?? 5)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Text(workout.name)
                    .font(.title).bold()
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .padding(8)
                        .background(Color(.systemGray5))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 20) {
                    // Exercise list
                    if !sortedExercises.isEmpty {
                        exerciseListSection
                    }

                    // Config cards
                    configSection
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }

            // Start Button
            Button {
                onStart(sets, workDuration, restDuration, rounds, reps, selectedExerciseIndex)
            } label: {
                Label("Start Workout", systemImage: "play.fill")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color("DL"))
                    .foregroundStyle(Color("LD"))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color(.systemBackground).ignoresSafeArea())
    }

    // MARK: - Exercise List

    private var exerciseListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("EXERCISES")
                .font(.caption).fontWeight(.semibold)
                .tracking(1.5)
                .foregroundStyle(.secondary)

            VStack(spacing: 0) {
                ForEach(Array(sortedExercises.enumerated()), id: \.element.id) { index, planned in
                    let exercise = allExercises.first { $0.id == planned.exerciseId }
                    let isSelected = index == selectedExerciseIndex

                    Button {
                        selectedExerciseIndex = index
                    } label: {
                        HStack(spacing: 12) {
                            // Thumbnail
                            if let url = exercise?.gifUrl {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Color(.systemGray5)
                                }
                                .frame(width: 40, height: 40)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(.systemGray5))
                                    .frame(width: 40, height: 40)
                            }

                            // Name + details
                            VStack(alignment: .leading, spacing: 2) {
                                Text(exercise?.name ?? planned.exerciseId)
                                    .font(.subheadline).fontWeight(.medium)
                                    .lineLimit(1)
                                Text(planned.setsRepsLabel)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            // Selection indicator
                            if isSelected {
                                Image(systemName: "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(Color("DL"))
                            }
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(isSelected ? Color("DL").opacity(0.1) : Color.clear)
                    }
                    .buttonStyle(.plain)

                    if index < sortedExercises.count - 1 {
                        Divider().padding(.leading, 66)
                    }
                }
            }
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Config Section

    private var configSection: some View {
        VStack(spacing: 20) {
            // Number of Sets
            setupCard(label: "NUMBER OF SETS") {
                HStack(spacing: 24) {
                    stepperButton(systemName: "minus", enabled: sets > 1) {
                        if sets > 1 { sets -= 1 }
                    }
                    Text("\(sets)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .frame(minWidth: 60, alignment: .center)
                    stepperButton(systemName: "plus", enabled: sets < 20) {
                        if sets < 20 { sets += 1 }
                    }
                }
            }

            // Reps per Set
            setupCard(label: "REPS PER SET", labelColor: Color("DL")) {
                HStack(spacing: 24) {
                    stepperButton(systemName: "minus", enabled: reps > 1) {
                        if reps > 1 { reps -= 1 }
                    }
                    Text("\(reps)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .frame(minWidth: 60, alignment: .center)
                    stepperButton(systemName: "plus", enabled: reps < 50) {
                        if reps < 50 { reps += 1 }
                    }
                }
            }

            // Work Duration
            setupCard(label: "WORK", labelColor: .green) {
                HStack(spacing: 24) {
                    stepperButton(systemName: "minus", enabled: workDuration > 5) {
                        if workDuration > 5 { workDuration -= 5 }
                    }
                    Text(formatDuration(workDuration))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .frame(minWidth: 120, alignment: .center)
                    stepperButton(systemName: "plus", enabled: workDuration < 300) {
                        if workDuration < 300 { workDuration += 5 }
                    }
                }
            }

            // Rest Duration
            setupCard(label: "REST", labelColor: .red) {
                HStack(spacing: 24) {
                    stepperButton(systemName: "minus", enabled: restDuration > 0) {
                        if restDuration >= 5 { restDuration -= 5 }
                    }
                    Text(formatDuration(restDuration))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .frame(minWidth: 120, alignment: .center)
                    stepperButton(systemName: "plus", enabled: restDuration < 300) {
                        if restDuration < 300 { restDuration += 5 }
                    }
                }
            }
        }
    }

    // MARK: - Components

    private func setupCard<Content: View>(label: String, labelColor: Color = .primary, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.caption).fontWeight(.semibold)
                .tracking(1.5)
                .foregroundStyle(labelColor)

            HStack {
                Spacer()
                content()
                Spacer()
            }
            .padding(.vertical, 16)
            .background(.gray.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func stepperButton(systemName: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        StepperHoldButton(systemName: systemName, enabled: enabled, action: action)
    }

    private func formatDuration(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

private struct StepperHoldButton: View {
    let systemName: String
    let enabled: Bool
    let action: () -> Void

    @State private var holdTimer: Timer?
    @State private var isHolding = false

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(enabled ? .primary : Color(.systemGray4))
            .frame(width: 44, height: 44)
            .background(isHolding ? Color(.systemGray3) : Color(.systemGray5))
            .clipShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard enabled, !isHolding else { return }
                        isHolding = true
                        action()
                        holdTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { _ in
                            DispatchQueue.main.async { action() }
                        }
                    }
                    .onEnded { _ in
                        isHolding = false
                        holdTimer?.invalidate()
                        holdTimer = nil
                    }
            )
    }
}
