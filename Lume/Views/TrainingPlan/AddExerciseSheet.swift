import SwiftUI

struct AddExerciseSheet: View {
    let workout: WorkoutTemplateEntity

    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var selectedBodyPart: String? = nil
    @State private var addedIds: Set<String> = []

    private var filtered: [Exercise] {
        var exercises = appState.allExercises
        // Filter by equipment + injury safety
        exercises = exercises.filter { ex in
            let equipment = ex.equipmentTypes.contains(.noEquipment) ||
                !Set(ex.equipmentTypes).isDisjoint(with: model.selectedEquipment)
            let safe = Set(ex.unsafeForInjuries).isDisjoint(with: model.selectedInjuries)
            return equipment && safe
        }
        // Body part filter
        if let bp = selectedBodyPart {
            exercises = exercises.filter { $0.bodyPart.lowercased() == bp.lowercased() }
        }
        // Search
        if !appState.exerciseSearchText.isEmpty {
            exercises = exercises.filter {
                $0.name.localizedCaseInsensitiveContains(appState.exerciseSearchText) ||
                $0.target.localizedCaseInsensitiveContains(appState.exerciseSearchText) ||
                $0.bodyPart.localizedCaseInsensitiveContains(appState.exerciseSearchText)
            }
        }
        return exercises
    }

    private var bodyParts: [String] {
        Array(Set(appState.allExercises.map(\.bodyPart))).sorted()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Body part filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All", isSelected: selectedBodyPart == nil) {
                            selectedBodyPart = nil
                        }
                        ForEach(bodyParts, id: \.self) { part in
                            FilterChip(label: part, isSelected: selectedBodyPart == part) {
                                selectedBodyPart = selectedBodyPart == part ? nil : part
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(.secondarySystemBackground))

                Divider()

                if filtered.isEmpty {
                    ContentUnavailableView("No Exercises Found", systemImage: "magnifyingglass", description: Text("Try a different search or filter."))
                } else {
                    List(filtered) { exercise in
                        let isAdded = addedIds.contains(exercise.id)
                        Button {
                            if isAdded {
                                removeExercise(exercise)
                            } else {
                                addExercise(exercise)
                            }
                        } label: {
                            HStack {
                                ExerciseRow(exercise: exercise, planned: defaultPlanned(for: exercise))
                                Spacer()
                                Image(systemName: isAdded ? "checkmark.circle.fill" : "plus.circle")
                                    .foregroundStyle(isAdded ? Color.green : Color("DL"))
                            }
                            .contentShape(Rectangle())
                            .padding(5)
                            .background(isAdded ? .DL.opacity(0.1) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .animation(.spring(response: 0.3), value: isAdded)
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: Binding(get: { appState.exerciseSearchText }, set: { appState.exerciseSearchText = $0 }), prompt: "Search exercises…")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .keyboard) {
                    HStack {
                        Spacer()
                        Button("Done") { dismiss() }
                            .fontWeight(.semibold)
                    }
                }
            }
        }
    }

    private func removeExercise(_ exercise: Exercise) {
        var list = workout.exercises
        list.removeAll { $0.exerciseId == exercise.id }
        workout.exercises = list
        withAnimation(.spring(response: 0.3)) {
            addedIds.remove(exercise.id)
        }
    }

    private func addExercise(_ exercise: Exercise) {
        let nextOrder = (workout.exercises.map(\.order).max() ?? -1) + 1
        let planned = PlannedExercise(
            exerciseId: exercise.id,
            sets: exercise.defaultSets,
            reps: exercise.defaultReps,
            durationSeconds: exercise.defaultDurationSeconds,
            restSeconds: exercise.defaultRestSeconds,
            order: nextOrder
        )
        var list = workout.exercises
        list.append(planned)
        workout.exercises = list
        withAnimation(.spring(response: 0.3)) {
            addedIds.insert(exercise.id)
        }
    }

    private func defaultPlanned(for exercise: Exercise) -> PlannedExercise {
        PlannedExercise(
            exerciseId: exercise.id,
            sets: exercise.defaultSets,
            reps: exercise.defaultReps,
            durationSeconds: exercise.defaultDurationSeconds,
            restSeconds: exercise.defaultRestSeconds,
            order: 0
        )
    }
}

private struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption).fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color("DL") : Color(.systemGray5))
                .foregroundStyle(isSelected ? .LD : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
