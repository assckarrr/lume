import SwiftUI

struct GoalSelectionView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What is your main fitness goal?")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("This will shape your entire training plan.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(FitnessGoal.allCases) { goal in
                            SelectionCard(
                                icon: goal.icon,
                                title: goal.rawValue,
                                isSelected: model.selectedGoal == goal
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    model.selectedGoal = goal
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }

            ContinueButton(
                title: "Continue",
                isEnabled: model.selectedGoal != nil
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }
}

#Preview {
    GoalSelectionView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
