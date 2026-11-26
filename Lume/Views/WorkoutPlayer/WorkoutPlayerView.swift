import SwiftUI

struct WorkoutPlayerView: View {
    let template: WorkoutTemplate
    var config: WorkoutCircuitConfig = .default
    var isResuming: Bool = false

    @Environment(AppState.self) private var appState
    @Environment(WorkoutPlayerService.self) private var playerService
    @Environment(\.dismiss) private var dismiss

    @State private var showEndConfirm = false
    @State private var completedSession: WorkoutSession? = nil

    // Interval timer mode
    @State private var intervalTimerActive = false
    @State private var intervalSets = 3
    @State private var intervalWork = 30
    @State private var intervalRest = 10
    @State private var intervalRounds = 1
    @State private var intervalReps = 5

    var body: some View {
        ZStack {
            if intervalTimerActive {
                IntervalTimerView(
                    workoutName: template.name,
                    totalSets: intervalSets * intervalRounds,
                    repsPerSet: intervalReps,
                    workDuration: intervalWork,
                    restDuration: intervalRest,
                    onEnd: { session in
                        if let session {
                            appState.completeSession(session)
                        }
                        dismiss()
                    },
                    onMinimize: {
                        dismiss()
                    }
                )
                .transition(.move(edge: .bottom))
            } else {
                WorkoutSetupView(workout: template, allExercises: appState.allExercises) { sets, work, rest, rounds, reps, startIndex in
                    intervalSets = sets
                    intervalWork = work
                    intervalRest = rest
                    intervalRounds = rounds
                    intervalReps = reps
                    playerService.allExercises = appState.allExercises
                    playerService.startIntervalWorkout(template, sets: sets, workDuration: work, restDuration: rest, rounds: rounds, repsPerSet: reps, startingExerciseIndex: startIndex)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { intervalTimerActive = true }
                }
            }
        }
        .sheet(item: $completedSession, onDismiss: {
            dismiss()
        }) { session in
            WorkoutSummaryView(session: session) {
                completedSession = nil
            }
        }
        .onChange(of: playerService.justCompletedSession) { _, session in
            if let session, completedSession == nil {
                appState.completeSession(session)
                completedSession = session
                playerService.justCompletedSession = nil
            }
        }
        .onAppear {
            if isResuming, let session = playerService.activeSession {
                intervalSets = session.totalRounds
                intervalRounds = 1
                intervalWork = session.workDuration
                intervalRest = session.intervalRestDuration
                intervalTimerActive = true
            }
        }
        .onDisappear {
            // Don't auto-end the workout on dismiss — let it continue
            // so the mini-player on the home view can show it.
            // The workout is only ended explicitly via "End Workout" or completion.
        }
    }
}
