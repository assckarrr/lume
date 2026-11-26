import SwiftUI
import UserNotifications

struct NotificationsPermissionView: View {
    @Environment(OnboardingModel.self) private var model
    @State private var appeared = false

    private let benefits: [(icon: String, text: String)] = [
        ("bell.badge.fill", "Workout reminders on your training days"),
        ("trophy.fill", "Celebrate streaks and milestones"),
        ("moon.zzz.fill", "Rest day tips to help you recover"),
        ("chart.line.uptrend.xyaxis", "Weekly progress summaries")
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
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.DL)
                    }
                    .scaleEffect(appeared ? 1 : 0.6)
                    .opacity(appeared ? 1 : 0)

                    // Title + subtitle
                    VStack(spacing: 10) {
                        Text("Stay on Track")
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text("Get timely nudges that keep you consistent and help you build a lasting fitness habit.")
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
                ContinueButton(title: "Allow Notifications") {
                    requestNotifications()
                }

                Button("Skip for now") {
                    completeOnboarding()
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

    private func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in
            DispatchQueue.main.async {
                completeOnboarding()
            }
        }
    }

    private func completeOnboarding() {
        withAnimation {
            model.hasCompletedOnboarding = true
        }
    }
}

#Preview {
    NotificationsPermissionView()
        .environment(OnboardingModel())
}
