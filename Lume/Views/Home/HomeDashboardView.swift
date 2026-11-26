import SwiftUI

struct HomeDashboardView: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model
    @Environment(WorkoutPlayerService.self) private var playerService

    @State private var selectedWorkout: WorkoutTemplateEntity? = nil
    @State private var activePlayerTemplate: WorkoutTemplate? = nil
    
    @ObservedObject var userVM: UserViewModel

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    headerSection

                    // Active workout mini-player
                    if let session = playerService.activeSession, !session.isCompleted {
                        ActiveWorkoutCard {
                            if let plan = appState.trainingPlan,
                               let entity = plan.workoutTemplates.first(where: { $0.id == session.workoutTemplateId }) {
                                activePlayerTemplate = entity.toStruct()
                            }
                        }
                    }

                    // Today's workout card
                    TodayWorkoutCard(
                        workout: appState.trainingPlan?.todaysWorkout,
                        exercises: appState.allExercises,
                        onStart: { workout in
                            selectedWorkout = workout
                        }
                    )

                    // Health stats
                    HealthStatsRow(
                        steps: appState.todaySteps,
                        calories: appState.todayCalories,
                        heartRate: appState.latestHeartRate,
                        streak: appState.streak
                    )

                    // Weekly overview
                    if let plan = appState.trainingPlan {
                        WeeklyOverviewView(
                            plan: plan,
                            completedSessions: appState.completedSessions
                        )
                    }

                    // Recommendation
                    RecommendationCard(
                        heartRate: appState.latestHeartRate,
                        steps: appState.todaySteps,
                        streak: appState.streak
                    )

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { Color.clear } }
            .sheet(item: $selectedWorkout) { workout in
                WorkoutPlayerView(template: workout.toStruct())
            }
            .sheet(item: $activePlayerTemplate) { template in
                WorkoutPlayerView(template: template, isResuming: true)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greeting)
                .font(.title2)
                .foregroundStyle(.secondary)
            HStack {
                if let day = appState.trainingPlan.map({ "Day \($0.currentDay)" }) {
                    Text(day)
                        .font(.title).bold()
                } else {
                    Text("Start your journey")
                        .font(.title).bold()
                }
                Spacer()
                // Avatar
                ZStack {
                    if let image = userVM.profileImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color("DL").opacity(0.15))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Text(model.gender == .female ? "F" : "M")
                                    .font(.headline)
                                    .foregroundStyle(Color("DL"))
                            )
                    }
                }
                .overlay(Circle().stroke(Color("DL").opacity(0.3), lineWidth: 1))
            }
        }
    }
}
