import SwiftUI

struct InjuriesView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Any injuries or limitations?")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("This helps us filter out exercises that could be unsafe for you. You can skip this step.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(Injury.allCases) { injury in
                            SelectionCard(
                                icon: injury.icon,
                                title: injury.rawValue,
                                isSelected: model.selectedInjuries.contains(injury)
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    toggle(injury)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }

            ContinueButton(title: "Continue") {
                if model.selectedInjuries.isEmpty {
                    model.selectedInjuries = [.none]
                }
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }

    private func toggle(_ injury: Injury) {
        if injury == .none {
            if model.selectedInjuries.contains(.none) {
                model.selectedInjuries.remove(.none)
            } else {
                model.selectedInjuries = [.none]
            }
        } else {
            model.selectedInjuries.remove(.none)
            if model.selectedInjuries.contains(injury) {
                model.selectedInjuries.remove(injury)
            } else {
                model.selectedInjuries.insert(injury)
            }
        }
    }
}

#Preview {
    InjuriesView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
