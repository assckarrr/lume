import SwiftUI

struct PlanPreviewView: View {
    @Environment(OnboardingModel.self) private var model
    @EnvironmentObject private var coordinator: OnboardingCoordinator
    @State private var appeared = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.DL)
                            .scaleEffect(appeared ? 1 : 0.5)
                            .opacity(appeared ? 1 : 0)

                        Text("Your personalized training plan")
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .opacity(appeared ? 1 : 0)
                    }

                    VStack(spacing: 0) {
                        if let goal = model.selectedGoal {
                            PlanRow(icon: goal.icon, label: "Goal", value: goal.rawValue)
                            Divider().padding(.leading, 48)
                        }
                        if let level = model.fitnessLevel {
                            PlanRow(icon: level.icon, label: "Level", value: level.rawValue)
                            Divider().padding(.leading, 48)
                        }
                        PlanRow(
                            icon: "calendar",
                            label: "Training days",
                            value: model.selectedDaysLabel
                        )
                        Divider().padding(.leading, 48)
                        PlanRow(
                            icon: "clock.fill",
                            label: "Session length",
                            value: "\(model.workoutDuration.rawValue) min"
                        )
                        if let location = model.workoutLocation {
                            Divider().padding(.leading, 48)
                            PlanRow(icon: location.icon, label: "Location", value: location.rawValue)
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                }
                .padding(.horizontal, 20)

                Spacer()

                ContinueButton(title: "Start Training") {
                    coordinator.advance()
                }
                .safeAreaPadding(.bottom)
                .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Plan Row

private struct PlanRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.DL)
                .frame(width: 24)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    PlanPreviewView()
        .environment(OnboardingModel())
}
