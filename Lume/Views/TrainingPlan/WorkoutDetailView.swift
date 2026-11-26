import SwiftUI

struct WorkoutDetailView: View {
    let workout: WorkoutTemplateEntity
    let day: Weekday

    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @Environment(WorkoutPlayerService.self) private var playerService

    @State private var showAddExercise = false
    @State private var showPlayer = false

    var body: some View {
        List {
            // Workout summary header
            Section {
                workoutHeader
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            // Exercise list
            Section {
                ForEach(workout.exercises.sorted { $0.order < $1.order }) { planned in
                    if let exercise = appState.exercise(for: planned.exerciseId) {
                        ExerciseRow(exercise: exercise, planned: planned)
                    }
                }
                .onDelete(perform: deleteExercise)
                .onMove(perform: moveExercise)

                // Add exercise button
                Button {
                    showAddExercise = true
                } label: {
                    Label("Add Exercise", systemImage: "plus.circle.fill")
                        .foregroundStyle(Color("DL"))
                }
            } header: {
                Text("Exercises (\(workout.exercises.count))")
            }
        }
        .tint(Color("DL"))
        .listStyle(.insetGrouped)
        .navigationTitle(workout.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .safeAreaInset(edge: .bottom) {
            startButton
        }
        .sheet(isPresented: $showAddExercise) {
            AddExerciseSheet(workout: workout)
        }
        .sheet(isPresented: $showPlayer) {
            WorkoutPlayerView(template: workout.toStruct())
        }
    }

    // MARK: - Header

    private var workoutHeader: some View {
        HStack(spacing: 0) {
            headerStat(value: "\(workout.estimatedMinutes)", label: "Minutes")
            Divider().frame(height: 36)
            headerStat(value: "\(workout.exercises.count)", label: "Exercises")
            Divider().frame(height: 36)
            levelStat
            Divider().frame(height: 36)
            headerStat(value: day.rawValue, label: "Day")
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(Color("DL").opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var levelStat: some View {
        let activeBars: Int = switch workout.difficulty {
        case .beginner: 1
        case .intermediate: 2
        case .advanced: 3
        }
        return VStack(spacing: 2) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(1...3, id: \.self) { bar in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(bar <= activeBars ? Color("DL") : Color("DL").opacity(0.2))
                        .frame(width: 6, height: CGFloat(bar) * 7)
                }
            }
            Text("Level").font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func headerStat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline).bold()
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Start Button

    private var startButton: some View {
        Button {
            showPlayer = true
        } label: {
            Label("Start Workout", systemImage: "play.fill")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color("DL"))
                .foregroundStyle(.LD)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .disabled(workout.exercises.isEmpty)
    }

    // MARK: - Edit Actions

    private func deleteExercise(at offsets: IndexSet) {
        let sorted = workout.exercises.sorted { $0.order < $1.order }
        var updated = workout.exercises
        for index in offsets {
            let planned = sorted[index]
            updated.removeAll { $0.id == planned.id }
        }
        workout.exercises = updated
    }

    private func moveExercise(from: IndexSet, to: Int) {
        var ordered = workout.exercises.sorted { $0.order < $1.order }
        ordered.move(fromOffsets: from, toOffset: to)
        for (i, var ex) in ordered.enumerated() {
            ex.order = i
            ordered[i] = ex
        }
        workout.exercises = ordered
    }
}
