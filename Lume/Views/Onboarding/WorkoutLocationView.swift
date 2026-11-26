import SwiftUI

struct WorkoutLocationView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Where do you usually work out?")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("This determines the exercises available to you.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(WorkoutLocation.allCases) { location in
                            SelectionCard(
                                icon: location.icon,
                                title: location.rawValue,
                                subtitle: location.subtitle,
                                isSelected: model.workoutLocation == location
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    model.workoutLocation = location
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
                isEnabled: model.workoutLocation != nil
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }
}

#Preview {
    WorkoutLocationView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
