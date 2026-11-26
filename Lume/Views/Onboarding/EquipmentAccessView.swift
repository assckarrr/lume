import SwiftUI

struct EquipmentAccessView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What equipment do you have?")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Select all that apply.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(Equipment.allCases) { equipment in
                            SelectionCard(
                                icon: equipment.icon,
                                title: equipment.rawValue,
                                isSelected: model.selectedEquipment.contains(equipment)
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    toggle(equipment)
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
                isEnabled: !model.selectedEquipment.isEmpty
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }

    private func toggle(_ equipment: Equipment) {
        if equipment == .noEquipment {
            if model.selectedEquipment.contains(.noEquipment) {
                model.selectedEquipment.remove(.noEquipment)
            } else {
                model.selectedEquipment = [.noEquipment]
            }
        } else {
            model.selectedEquipment.remove(.noEquipment)
            if model.selectedEquipment.contains(equipment) {
                model.selectedEquipment.remove(equipment)
            } else {
                model.selectedEquipment.insert(equipment)
            }
        }
    }
}

#Preview {
    EquipmentAccessView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
