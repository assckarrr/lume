import SwiftUI
import Charts

struct ProgressTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Summary tiles
                    summaryTiles

                    // Weight chart
                    weightSection

                    // Weekly steps chart
                    StepsChartView()

                    // Workout history
                    if !appState.completedSessions.isEmpty {
                        workoutHistory
                    }

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .navigationTitle("Progress")
        }
    }

    private var summaryTiles: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MiniTile(value: "\(appState.totalWorkoutsCompleted)", label: "Workouts", icon: "dumbbell.fill", color: Color("DL"))
            MiniTile(value: "\(appState.totalMinutesTraining)", label: "Minutes", icon: "clock.fill", color: .orange)
            MiniTile(value: "\(Int(appState.totalCaloriesBurned))", label: "Calories", icon: "flame.fill", color: .red)
        }
    }

    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weight")
                .font(.headline)

            if appState.progressEntries.isEmpty {
                Text("No weight entries yet. Tap + to log your weight.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 30)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                Chart {
                    ForEach(appState.progressEntries.prefix(30).reversed()) { entry in
                        if let weight = entry.weightKg {
                            LineMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", model.unitSystem == .metric ? weight : weight * 2.20462)
                            )
                            .foregroundStyle(Color("DL"))

                            PointMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", model.unitSystem == .metric ? weight : weight * 2.20462)
                            )
                            .foregroundStyle(Color("DL"))
                        }
                    }
                }
                .chartYAxisLabel(model.weightUnit)
                .frame(height: 160)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var workoutHistory: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Workouts")
                .font(.headline)

            ForEach(appState.completedSessions.suffix(5).reversed()) { session in
                SessionRow(session: session)
            }
        }
    }
}

// MARK: - Steps Chart

private struct StepsChartView: View {
    @State private var weeklySteps: [Date: Int] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Steps This Week")
                .font(.headline)
            if weeklySteps.isEmpty {
                ProgressView().frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
            } else {
                Chart {
                    ForEach(weeklySteps.sorted(by: { $0.key < $1.key }), id: \.key) { date, steps in
                        BarMark(
                            x: .value("Day", date, unit: .day),
                            y: .value("Steps", steps)
                        )
                        .foregroundStyle(Color("DL").gradient)
                        .cornerRadius(6)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
                .frame(height: 140)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .task {
            weeklySteps = await HealthKitService.shared.fetchWeeklySteps()
        }
    }
}

// MARK: - Supporting Views

private struct MiniTile: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(color)
            Text(value).font(.headline).bold()
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct SessionRow: View {
    let session: WorkoutSessionEntity

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.workoutName).font(.subheadline).bold()
                Text(session.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(session.durationFormatted).font(.caption).bold()
                Text("\(Int(session.estimatedCalories)) kcal").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Log Weight Sheet

struct LogWeightSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var weight = ""
    @State private var bodyFat = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Measurements") {
                    HStack {
                        TextField("Weight", text: $weight)
                            .keyboardType(.decimalPad)
                        Text(model.weightUnit)
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        TextField("Body Fat % (optional)", text: $bodyFat)
                            .keyboardType(.decimalPad)
                        Text("%").foregroundStyle(.secondary)
                    }
                }
                Section("Notes") {
                    TextField("Optional note…", text: $notes, axis: .vertical)
                        .lineLimit(3)
                }
            }
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(weight.isEmpty)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let kg: Double? = {
            guard let w = Double(weight) else { return nil }
            return model.unitSystem == .metric ? w : w / 2.20462
        }()
        let bf = Double(bodyFat)
        let entry = ProgressEntryEntity(weightKg: kg, bodyFatPercent: bf, notes: notes.isEmpty ? nil : notes)
        appState.logProgress(entry)
        dismiss()
    }
}
