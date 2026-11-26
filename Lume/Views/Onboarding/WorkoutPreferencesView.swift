import SwiftUI

struct WorkoutPreferencesView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your training preferences")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("We'll design sessions that fit your schedule.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // ── Workout Duration ────────────────────────────────
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Workout duration")
                            .font(.headline)

                        Picker("Duration", selection: $model.workoutDuration) {
                            ForEach(WorkoutDuration.allCases) { d in
                                Text(d.label).tag(d)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 130)
                        .clipped()
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }

                    // ── Training Days ───────────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Training days")
                            .font(.headline)

                        HStack(spacing: 8) {
                            ForEach(Weekday.allCases) { day in
                                let isSelected = model.selectedDays.contains(day)
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        if isSelected {
                                            model.selectedDays.remove(day)
                                        } else {
                                            model.selectedDays.insert(day)
                                        }
                                    }
                                } label: {
                                    Text(day.rawValue)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(isSelected ? Color.DL : Color(.secondarySystemBackground))
                                        )
                                        .foregroundStyle(isSelected ? .LD : .primary)
                                        .animation(.easeInOut(duration: 0.2), value: isSelected)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if !model.selectedDays.isEmpty {
                            Text(model.selectedDaysLabel)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .transition(.opacity)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }

            ContinueButton(
                title: "Continue",
                isEnabled: !model.selectedDays.isEmpty
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }
}

#Preview {
    WorkoutPreferencesView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
