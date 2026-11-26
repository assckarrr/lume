import SwiftUI
import HealthKit

struct HealthKitPermissionView: View {
    @EnvironmentObject private var coordinator: OnboardingCoordinator
    @State private var appeared = false

    private let benefits: [(icon: String, text: String)] = [
        ("figure.walk", "Track your daily steps and activity"),
        ("heart.fill", "Monitor heart rate during workouts"),
        ("flame.fill", "Measure calories burned each session"),
        ("bed.double.fill", "Factor in recovery and sleep quality")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 24)

                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color.DL.opacity(0.12))
                            .frame(width: 100, height: 100)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.DL)
                    }
                    .scaleEffect(appeared ? 1 : 0.6)
                    .opacity(appeared ? 1 : 0)

                    // Title + subtitle
                    VStack(spacing: 10) {
                        Text("Connect Apple Health")
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text("Sync your health data to get more accurate training insights and track your real progress.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)

                    // Benefits list
                    VStack(spacing: 0) {
                        ForEach(Array(benefits.enumerated()), id: \.offset) { index, benefit in
                            HStack(spacing: 14) {
                                Image(systemName: benefit.icon)
                                    .font(.body)
                                    .foregroundStyle(.DL)
                                    .frame(width: 24)

                                Text(benefit.text)
                                    .font(.subheadline)

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            if index < benefits.count - 1 {
                                Divider().padding(.leading, 54)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)
                }
                .padding(.horizontal, 20)
            }

            // Buttons
            VStack(spacing: 12) {
                ContinueButton(title: "Allow Access") {
                    requestHealthKit()
                }

                Button("Skip for now") {
                    coordinator.advance()
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(height: 44)
            }
            .safeAreaPadding(.bottom)
            .padding(.horizontal, 20)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }

    private func requestHealthKit() {
        guard HKHealthStore.isHealthDataAvailable() else {
            coordinator.advance()
            return
        }

        let store = HKHealthStore()
        let readTypes: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.workoutType()
        ]

        store.requestAuthorization(toShare: [], read: readTypes) { _, _ in
            DispatchQueue.main.async {
                coordinator.advance()
            }
        }
    }
}

#Preview {
    HealthKitPermissionView()
        .environmentObject(OnboardingCoordinator())
}
