import SwiftUI
import Combine

// MARK: - Coordinator

final class OnboardingCoordinator: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var goingForward: Bool = true
    let totalSteps: Int = 12

    func advance() {
        goingForward = true
        withAnimation(.easeInOut(duration: 0.35)) {
            currentStep += 1
        }
    }

    func goBack() {
        goingForward = false
        withAnimation(.easeInOut(duration: 0.35)) {
            currentStep -= 1
        }
    }

    var progressFraction: Double {
        guard currentStep > 0 else { return 0 }
        return Double(currentStep) / Double(totalSteps)
    }

    var stepLabel: String {
        guard currentStep > 0 else { return "" }
        return "Step \(currentStep) of \(totalSteps)"
    }

    var slideTransition: AnyTransition {
        .asymmetric(
            insertion: goingForward ? .move(edge: .trailing) : .move(edge: .leading),
            removal:   goingForward ? .move(edge: .leading)  : .move(edge: .trailing)
        )
    }
}

// MARK: - Container View

struct OnboardingContainerView: View {
    @StateObject private var coordinator = OnboardingCoordinator()
    @Environment(OnboardingModel.self) private var model

    private var showHeader: Bool {
        coordinator.currentStep >= 1 && coordinator.currentStep <= 8
    }

    var body: some View {
        let transition = coordinator.slideTransition
        VStack(spacing: 0) {
            // ── Fixed header (never slides) ──────────────────────────────
            if showHeader {
                VStack(spacing: 0) {
                    HStack {
                        Button(action: coordinator.goBack) {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 12)

                    OnboardingProgressBar(
                        fraction: coordinator.progressFraction,
                        label: coordinator.stepLabel
                    )
                }
            }

            // ── Sliding screen content ───────────────────────────────────
            ZStack {
                switch coordinator.currentStep {
                case 0:
                    WelcomeView().transition(transition)
                case 1:
                    GoalSelectionView().transition(transition)
                case 2:
                    BasicProfileView().transition(transition)
                case 3:
                    BodyMeasurementsView().transition(transition)
                case 4:
                    FitnessLevelView().transition(transition)
                case 5:
                    WorkoutLocationView().transition(transition)
                case 6:
                    EquipmentAccessView().transition(transition)
                case 7:
                    WorkoutPreferencesView().transition(transition)
                case 8:
                    InjuriesView().transition(transition)
                case 9:
                    PlanGenerationView().transition(.opacity)
                case 10:
                    PlanPreviewView().transition(transition)
                case 11:
                    HealthKitPermissionView().transition(transition)
                default:
                    NotificationsPermissionView().transition(transition)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            .environmentObject(coordinator)
        }
    }
}
