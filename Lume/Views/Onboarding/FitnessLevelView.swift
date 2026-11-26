import SwiftUI

struct FitnessLevelView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What is your current fitness level?")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Be honest — we'll design the right intensity for you.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(FitnessLevel.allCases) { level in
                            SelectionCard(
                                icon: level.icon,
                                title: level.rawValue,
                                subtitle: level.subtitle,
                                isSelected: model.fitnessLevel == level
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    model.fitnessLevel = level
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
                isEnabled: model.fitnessLevel != nil
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }
}

#Preview {
    FitnessLevelView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
