import SwiftUI

struct EditProfileView: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var userVM: UserViewModel

    // Local editable copies
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var goal: FitnessGoal?
    @State private var fitnessLevel: FitnessLevel?
    @State private var workoutDuration: WorkoutDuration = .thirty
    @State private var selectedDays: Set<Weekday> = []
    @State private var selectedEquipment: Set<Equipment> = []
    @State private var currentWeightKg: Double = 70
    @State private var showRegenConfirm = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Information") {
                    TextField("First name", text: $firstName)
                        .textInputAutocapitalization(.words)

                    TextField("Last name", text: $lastName)
                        .textInputAutocapitalization(.words)
                }

                Section("Goal") {
                    Picker("Fitness Goal", selection: $goal) {
                        Text("None").tag(FitnessGoal?.none)
                        ForEach(FitnessGoal.allCases) { g in
                            Text(g.rawValue).tag(FitnessGoal?.some(g))
                        }
                    }
                }

                Section("Fitness Level") {
                    Picker("Level", selection: $fitnessLevel) {
                        Text("None").tag(FitnessLevel?.none)
                        ForEach(FitnessLevel.allCases) { l in
                            Text(l.rawValue).tag(FitnessLevel?.some(l))
                        }
                    }
                }

                Section("Session Duration") {
                    Picker("Duration", selection: $workoutDuration) {
                        ForEach(WorkoutDuration.allCases) { d in
                            Text(d.label).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Training Days") {
                    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 7), spacing: 8) {
                        ForEach(Weekday.allCases) { day in
                            DayToggle(day: day, isSelected: selectedDays.contains(day)) {
                                if selectedDays.contains(day) {
                                    selectedDays.remove(day)
                                } else {
                                    selectedDays.insert(day)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Equipment") {
                    ForEach(Equipment.allCases) { eq in
                        Toggle(eq.rawValue, isOn: Binding(
                            get: { selectedEquipment.contains(eq) },
                            set: { on in
                                if on { selectedEquipment.insert(eq) }
                                else { selectedEquipment.remove(eq) }
                            }
                        ))
                    }
                }

                Section("Current Weight") {
                    HStack {
                        Slider(value: $currentWeightKg, in: 30...200, step: 0.5)
                        Text(model.unitSystem == .metric
                             ? "\(String(format: "%.1f", currentWeightKg)) kg"
                             : "\(String(format: "%.1f", currentWeightKg * 2.20462)) lbs")
                        .font(.subheadline).bold()
                        .frame(width: 72, alignment: .trailing)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveChanges() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear { loadCurrentValues() }
            .confirmationDialog("Regenerate Plan?", isPresented: $showRegenConfirm, titleVisibility: .visible) {
                Button("Regenerate", role: .destructive) {
                    appState.generatePlan(from: model)
                    dismiss()
                }
                Button("Keep Current Plan", role: .cancel) { dismiss() }
            } message: {
                Text("Your training settings changed significantly. Regenerate your plan?")
            }
        }
    }

    private func loadCurrentValues() {
        firstName = userVM.firstName
        lastName = userVM.lastName
        goal = model.selectedGoal
        fitnessLevel = model.fitnessLevel
        workoutDuration = model.workoutDuration
        selectedDays = model.selectedDays
        selectedEquipment = model.selectedEquipment
        currentWeightKg = model.currentWeightKg
    }

    private func saveChanges() {
        let significantChange = goal != model.selectedGoal ||
            selectedDays != model.selectedDays ||
            selectedEquipment != model.selectedEquipment

        userVM.firstName = firstName
        userVM.lastName = lastName
        userVM.saveUserData()

        // Update model
        model.selectedGoal = goal
        model.fitnessLevel = fitnessLevel
        model.workoutDuration = workoutDuration
        model.selectedDays = selectedDays
        model.selectedEquipment = selectedEquipment
        model.currentWeightKg = currentWeightKg

        // Log weight change as progress entry
        let entry = ProgressEntryEntity(weightKg: currentWeightKg)
        appState.logProgress(entry)

        if significantChange && appState.trainingPlan != nil && !appState.allExercises.isEmpty {
            showRegenConfirm = true
        } else {
            dismiss()
        }
    }
}

private struct DayToggle: View {
    let day: Weekday
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(day.rawValue)
                .font(.caption2).bold()
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isSelected ? Color("DL") : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}
