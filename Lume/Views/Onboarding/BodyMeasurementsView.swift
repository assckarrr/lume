import SwiftUI

struct BodyMeasurementsView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    // Metric pickers
    @State private var heightCmPicker: Int = 170
    @State private var currentKgPicker: Int = 70
    @State private var targetKgPicker: Int = 65

    // Imperial pickers
    @State private var heightFeetPicker: Int = 5
    @State private var heightInchesPicker: Int = 7
    @State private var currentLbsPicker: Int = 154
    @State private var targetLbsPicker: Int = 143

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tell us about your body")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Used to calculate your ideal training plan.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Unit toggle
                    Picker("Units", selection: $model.unitSystem) {
                        ForEach(UnitSystem.allCases) { unit in
                            Text(unit.rawValue).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: model.unitSystem) { _, _ in
                        syncFromModel()
                    }

                    if model.unitSystem == .metric {
                        // ── Metric pickers ──────────────────────────────
                        MeasurementPickerRow(label: "Height", unit: "cm") {
                            Picker("Height", selection: $heightCmPicker) {
                                ForEach(100...250, id: \.self) { v in
                                    Text("\(v)").tag(v)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .clipped()
                            .onChange(of: heightCmPicker) { _, v in model.heightCm = Double(v) }
                        }

                        MeasurementPickerRow(label: "Current Weight", unit: "kg") {
                            Picker("Current Weight", selection: $currentKgPicker) {
                                ForEach(30...300, id: \.self) { v in
                                    Text("\(v)").tag(v)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .clipped()
                            .onChange(of: currentKgPicker) { _, v in model.currentWeightKg = Double(v) }
                        }

                        MeasurementPickerRow(label: "Target Weight", unit: "kg") {
                            Picker("Target Weight", selection: $targetKgPicker) {
                                ForEach(30...300, id: \.self) { v in
                                    Text("\(v)").tag(v)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .clipped()
                            .onChange(of: targetKgPicker) { _, v in model.targetWeightKg = Double(v) }
                        }
                    } else {
                        // ── Imperial pickers ────────────────────────────
                        MeasurementPickerRow(label: "Height", unit: "ft / in") {
                            HStack(spacing: 0) {
                                Picker("Feet", selection: $heightFeetPicker) {
                                    ForEach(4...7, id: \.self) { v in
                                        Text("\(v) ft").tag(v)
                                    }
                                }
                                .pickerStyle(.wheel)
                                .frame(maxWidth: .infinity)
                                .clipped()

                                Picker("Inches", selection: $heightInchesPicker) {
                                    ForEach(0...11, id: \.self) { v in
                                        Text("\(v) in").tag(v)
                                    }
                                }
                                .pickerStyle(.wheel)
                                .frame(maxWidth: .infinity)
                                .clipped()
                            }
                            .frame(height: 120)
                            .onChange(of: heightFeetPicker) { _, _ in
                                model.setHeightImperial(feet: heightFeetPicker, inches: heightInchesPicker)
                            }
                            .onChange(of: heightInchesPicker) { _, _ in
                                model.setHeightImperial(feet: heightFeetPicker, inches: heightInchesPicker)
                            }
                        }

                        MeasurementPickerRow(label: "Current Weight", unit: "lbs") {
                            Picker("Current Weight", selection: $currentLbsPicker) {
                                ForEach(66...550, id: \.self) { v in
                                    Text("\(v)").tag(v)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .clipped()
                            .onChange(of: currentLbsPicker) { _, v in
                                model.currentWeightKg = Double(v) / 2.20462
                            }
                        }

                        MeasurementPickerRow(label: "Target Weight", unit: "lbs") {
                            Picker("Target Weight", selection: $targetLbsPicker) {
                                ForEach(66...550, id: \.self) { v in
                                    Text("\(v)").tag(v)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .clipped()
                            .onChange(of: targetLbsPicker) { _, v in
                                model.targetWeightKg = Double(v) / 2.20462
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }

            ContinueButton(title: "Continue") {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
        .onAppear { syncFromModel() }
    }

    private func syncFromModel() {
        heightCmPicker = max(100, min(250, Int(model.heightCm)))
        currentKgPicker = max(30, min(300, Int(model.currentWeightKg)))
        targetKgPicker = max(30, min(300, Int(model.targetWeightKg)))

        let totalInches = Int(model.heightCm / 2.54)
        heightFeetPicker = max(4, min(7, totalInches / 12))
        heightInchesPicker = max(0, min(11, totalInches % 12))

        currentLbsPicker = max(66, min(550, Int(model.currentWeightKg * 2.20462)))
        targetLbsPicker = max(66, min(550, Int(model.targetWeightKg * 2.20462)))
    }
}

// MARK: - Measurement Picker Row

private struct MeasurementPickerRow<Content: View>: View {
    let label: String
    let unit: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.headline)
                Spacer()
                Text(unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            content
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(.secondarySystemBackground))
                )
        }
    }
}

#Preview {
    BodyMeasurementsView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
