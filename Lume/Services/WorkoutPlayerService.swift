import Foundation
import Observation
import UserNotifications
import AudioToolbox

@Observable
final class WorkoutPlayerService {
    static let shared = WorkoutPlayerService()
    private init() {}

    // MARK: - State

    var activeSession: WorkoutSession? = nil
    var justCompletedSession: WorkoutSession? = nil
    var allExercises: [Exercise] = []      // Set from AppState before starting
    var isResting: Bool = false
    var restSecondsRemaining: Int = 0
    var isPaused: Bool = false
    var isExerciseTimerRunning: Bool = false
    var exerciseSecondsRemaining: Int = 0
    var exerciseJustCompleted: Bool = false

    // Interval timer state
    var intervalPhase: IntervalTimerPhase = .work
    var phaseSecondsRemaining: Int = 0
    var isIntervalActive: Bool = false
    var isMuted: Bool = false
    var notificationsEnabled: Bool = true

    private var restTimer: Timer? = nil
    private var exerciseTimer: Timer? = nil
    private var completionWorkItem: DispatchWorkItem? = nil
    private var phaseTimer: Timer? = nil
    private static let sessionKey = "activeWorkoutSession"
    private static let notificationID = "rest_timer_end"
    private static let phaseNotificationID = "interval_phase_end"

    // MARK: - Computed

    var currentExercise: Exercise? {
        guard let session = activeSession,
              let planned = session.currentExercise else { return nil }
        return allExercises.first { $0.id == planned.exerciseId }
    }

    var nextExercise: Exercise? {
        guard let session = activeSession else { return nil }
        let nextIdx = session.currentExerciseIndex + 1
        guard nextIdx < session.plannedExercises.count else { return nil }
        let nextPlanned = session.plannedExercises[nextIdx]
        return allExercises.first { $0.id == nextPlanned.exerciseId }
    }

    var isActive: Bool { activeSession != nil }

    // MARK: - Start Workout

    func startWorkout(_ template: WorkoutTemplate, exercises: [Exercise], config: WorkoutCircuitConfig = .default) {
        allExercises = exercises
        activeSession = WorkoutSession(template: template, config: config)
        isResting = false
        restSecondsRemaining = 0
        isPaused = false
        isExerciseTimerRunning = false
        exerciseSecondsRemaining = 0
        stopExerciseTimer()
        persistSession()
    }

    // MARK: - Exercise Timer

    func startExerciseTimer() {
        guard let planned = activeSession?.currentExercise,
              let duration = planned.durationSeconds, duration > 0 else { return }
        exerciseSecondsRemaining = duration
        isExerciseTimerRunning = true
        exerciseJustCompleted = false
        completionWorkItem?.cancel()
        completionWorkItem = nil
        stopExerciseTimer()
        if var session = activeSession {
            session.exerciseEndDate = Date().addingTimeInterval(TimeInterval(duration))
            activeSession = session
            persistSession()
        }
        exerciseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.exerciseSecondsRemaining > 0 {
                self.exerciseSecondsRemaining -= 1
            } else {
                self.isExerciseTimerRunning = false
                self.stopExerciseTimer()
                self.exerciseJustCompleted = true
                let work = DispatchWorkItem { [weak self] in
                    self?.exerciseJustCompleted = false
                    self?.completeSet()
                }
                self.completionWorkItem = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: work)
            }
        }
        RunLoop.main.add(exerciseTimer!, forMode: .common)
    }

    private func stopExerciseTimer() {
        exerciseTimer?.invalidate()
        exerciseTimer = nil
    }

    private func resetExerciseTimer() {
        completionWorkItem?.cancel()
        completionWorkItem = nil
        isExerciseTimerRunning = false
        exerciseSecondsRemaining = 0
        exerciseJustCompleted = false
        stopExerciseTimer()
        if var session = activeSession {
            session.exerciseEndDate = nil
            activeSession = session
            persistSession()
        }
    }

    // MARK: - Live Adjustments

    func adjustCurrentSets(by delta: Int) {
        guard var session = activeSession,
              session.currentExerciseIndex < session.plannedExercises.count else { return }
        let new = max(1, min(20, session.plannedExercises[session.currentExerciseIndex].sets + delta))
        session.plannedExercises[session.currentExerciseIndex].sets = new
        activeSession = session
        persistSession()
    }

    func adjustCurrentReps(by delta: Int) {
        guard var session = activeSession,
              session.currentExerciseIndex < session.plannedExercises.count else { return }
        let current = session.plannedExercises[session.currentExerciseIndex].reps ?? 10
        session.plannedExercises[session.currentExerciseIndex].reps = max(1, min(100, current + delta))
        activeSession = session
        persistSession()
    }

    func adjustCurrentDuration(by delta: Int) {
        guard var session = activeSession,
              session.currentExerciseIndex < session.plannedExercises.count else { return }
        let current = session.plannedExercises[session.currentExerciseIndex].durationSeconds ?? 30
        session.plannedExercises[session.currentExerciseIndex].durationSeconds = max(5, min(300, current + delta))
        activeSession = session
        persistSession()
    }

    func adjustRestBetweenSets(by delta: Int) {
        guard var session = activeSession else { return }
        session.restBetweenSets = max(0, min(300, session.restBetweenSets + delta))
        activeSession = session
        persistSession()
    }

    // MARK: - Complete Set

    func completeSet() {
        resetExerciseTimer()
        guard var session = activeSession,
              let planned = session.currentExercise else { return }

        let set = CompletedSet(
            exerciseId: planned.exerciseId,
            setNumber: session.currentSetIndex,
            completedReps: planned.reps,
            completedDuration: planned.durationSeconds
        )
        session.completedSets.append(set)

        let restSeconds: Int

        if session.isLastSet {
            if session.isLastExercise {
                // End of current round
                if session.currentRound < session.totalRounds {
                    // Start next round
                    session.currentRound += 1
                    session.currentExerciseIndex = 0
                    session.currentSetIndex = 0
                    restSeconds = session.restEnabled ? session.restBetweenExercises : 0
                } else {
                    // Workout complete
                    session.isCompleted = true
                    session.endDate = Date()
                    activeSession = session
                    persistSession()
                    return
                }
            } else {
                // Move to next exercise
                session.currentExerciseIndex += 1
                session.currentSetIndex = 0
                restSeconds = session.restEnabled ? session.restBetweenExercises : 0
            }
        } else {
            // Next set of same exercise
            session.currentSetIndex += 1
            restSeconds = session.restEnabled ? session.restBetweenSets : 0
        }

        if restSeconds > 0 {
            session.restEndDate = Date().addingTimeInterval(TimeInterval(restSeconds))
            activeSession = session
            persistSession()
            startRestTimer(seconds: restSeconds)
        } else {
            session.restEndDate = nil
            activeSession = session
            persistSession()
        }
    }

    // MARK: - Skip Exercise

    func skipExercise() {
        resetExerciseTimer()
        guard var session = activeSession else { return }
        guard !session.isLastExercise else {
            if session.currentRound < session.totalRounds {
                session.currentRound += 1
                session.currentExerciseIndex = 0
                session.currentSetIndex = 0
                session.restEndDate = nil
                activeSession = session
                isResting = false
                stopRestTimer()
                persistSession()
            } else {
                session.isCompleted = true
                session.endDate = Date()
                activeSession = session
                stopRestTimer()
                persistSession()
            }
            return
        }
        session.currentExerciseIndex += 1
        session.currentSetIndex = 0
        session.restEndDate = nil
        activeSession = session
        isResting = false
        stopRestTimer()
        persistSession()
    }

    // MARK: - Previous Exercise

    func previousExercise() {
        resetExerciseTimer()
        guard var session = activeSession, session.currentExerciseIndex > 0 else { return }
        session.currentExerciseIndex -= 1
        session.currentSetIndex = 0
        session.restEndDate = nil
        activeSession = session
        isResting = false
        stopRestTimer()
        persistSession()
    }

    // MARK: - End Workout

    func endWorkout() -> WorkoutSession? {
        guard var session = activeSession else { return nil }
        session.endDate = Date()
        session.isCompleted = true
        activeSession = nil
        isResting = false
        isIntervalActive = false
        stopRestTimer()
        resetExerciseTimer()
        stopPhaseTimer()
        clearPersistedSession()
        cancelRestNotification()
        cancelPhaseNotification()
        return session
    }

    func skipRest() {
        guard var session = activeSession else { return }
        session.restEndDate = nil
        activeSession = session
        isResting = false
        restSecondsRemaining = 0
        stopRestTimer()
        cancelRestNotification()
        persistSession()
    }

    // MARK: - Interval Timer

    func startIntervalWorkout(_ template: WorkoutTemplate, sets: Int, workDuration: Int, restDuration: Int, rounds: Int = 1, repsPerSet: Int = 0, startingExerciseIndex: Int = 0) {
        var session = WorkoutSession(template: template, sets: sets, workDuration: workDuration, restDuration: restDuration, repsPerSet: repsPerSet)
        session.currentExerciseIndex = startingExerciseIndex
        session.totalRounds = sets * rounds
        activeSession = session
        isPaused = false
        isIntervalActive = true
        intervalPhase = .work
        startPhase(.work)
        persistSession()
    }

    func startPhase(_ phase: IntervalTimerPhase) {
        guard var session = activeSession else { return }
        stopPhaseTimer()
        intervalPhase = phase
        session.currentPhase = phase

        let duration: Int
        switch phase {
        case .work:
            duration = session.workDuration
        case .rest:
            duration = session.intervalRestDuration
        }

        phaseSecondsRemaining = duration
        session.phaseEndDate = Date().addingTimeInterval(TimeInterval(duration))
        activeSession = session
        persistSession()
        schedulePhaseNotification(in: duration, phase: phase)

        phaseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.phaseSecondsRemaining > 0 {
                self.phaseSecondsRemaining -= 1
            } else {
                self.stopPhaseTimer()
                self.onPhaseComplete()
            }
        }
        RunLoop.main.add(phaseTimer!, forMode: .common)
    }

    private func onPhaseComplete() {
        guard var session = activeSession else { return }
        playPhaseTransitionFeedback()

        switch intervalPhase {
        case .work:
            // Record completed set
            let exerciseId = session.plannedExercises.first?.exerciseId ?? session.workoutTemplateId.uuidString
            let set = CompletedSet(
                exerciseId: exerciseId,
                setNumber: session.currentRound,
                completedDuration: session.workDuration
            )
            session.completedSets.append(set)
            activeSession = session

            if session.currentRound >= session.totalRounds {
                // All sets done
                session.isCompleted = true
                session.endDate = Date()
                session.phaseEndDate = nil
                session.currentPhase = nil
                activeSession = session
                persistSession()
                justCompletedSession = endWorkout()   // clears activeSession, timers, persistence atomically
            } else if session.intervalRestDuration > 0 {
                startPhase(.rest)
            } else {
                // No rest, go straight to next set
                session.currentRound += 1
                activeSession = session
                startPhase(.work)
            }

        case .rest:
            session.currentRound += 1
            activeSession = session
            startPhase(.work)
        }
    }

    /// Same as onPhaseComplete but without sound — used when catching up expired phases on foreground return
    private func onPhaseCompleteQuietly() {
        guard var session = activeSession else { return }

        switch intervalPhase {
        case .work:
            let exerciseId = session.plannedExercises.first?.exerciseId ?? session.workoutTemplateId.uuidString
            let set = CompletedSet(
                exerciseId: exerciseId,
                setNumber: session.currentRound,
                completedDuration: session.workDuration
            )
            session.completedSets.append(set)
            activeSession = session

            if session.currentRound >= session.totalRounds {
                session.isCompleted = true
                session.endDate = Date()
                session.phaseEndDate = nil
                session.currentPhase = nil
                activeSession = session
                persistSession()
                justCompletedSession = endWorkout()
            } else if session.intervalRestDuration > 0 {
                startPhaseQuietly(.rest)
            } else {
                session.currentRound += 1
                activeSession = session
                startPhaseQuietly(.work)
            }

        case .rest:
            session.currentRound += 1
            activeSession = session
            startPhaseQuietly(.work)
        }
    }

    /// Sets up phase state without starting a timer or scheduling notifications — used during background catch-up.
    /// Computes phaseEndDate from the previous phase's end so elapsed time is properly accounted for.
    private func startPhaseQuietly(_ phase: IntervalTimerPhase) {
        guard var session = activeSession else { return }
        let previousEnd = session.phaseEndDate ?? Date()
        intervalPhase = phase
        session.currentPhase = phase

        let duration: Int
        switch phase {
        case .work: duration = session.workDuration
        case .rest: duration = session.intervalRestDuration
        }

        phaseSecondsRemaining = duration
        session.phaseEndDate = previousEnd.addingTimeInterval(TimeInterval(duration))
        activeSession = session
        persistSession()
    }

    func skipPhase() {
        stopPhaseTimer()
        cancelPhaseNotification()
        onPhaseComplete()
    }

    func restartPhase() {
        stopPhaseTimer()
        cancelPhaseNotification()
        startPhase(intervalPhase)
    }

    private func stopPhaseTimer() {
        phaseTimer?.invalidate()
        phaseTimer = nil
    }

    private func playPhaseTransitionFeedback() {
        guard !isMuted else { return }
        AudioServicesPlaySystemSound(1007) // short beep
    }

    private func schedulePhaseNotification(in seconds: Int, phase: IntervalTimerPhase) {
        cancelPhaseNotification()
        guard notificationsEnabled else { return }
        let content = UNMutableNotificationContent()
        switch phase {
        case .work:
            content.title = "Work Complete!"
            content.body = "Time to rest"
        case .rest:
            content.title = "Rest Over!"
            content.body = "Get ready for the next set"
        }
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
        let request = UNNotificationRequest(identifier: Self.phaseNotificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelPhaseNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.phaseNotificationID])
    }

    // MARK: - Restore on App Launch

    func restoreIfNeeded() {
        // When the app is terminated and relaunched, don't auto-resume workouts.
        // Clear any stale session and cancel pending notifications.
        clearPersistedSession()
        cancelRestNotification()
        cancelPhaseNotification()
        activeSession = nil
        justCompletedSession = nil
        isIntervalActive = false
        isResting = false
        isPaused = false
    }

    // MARK: - Foreground Return

    func handleForegroundReturn() {
        guard let session = activeSession, !session.isCompleted, !isPaused else { return }

        // Interval mode: catch up all expired phases
        if isIntervalActive {
            stopPhaseTimer()

            // Loop through all phases that expired while backgrounded
            while let s = activeSession, !s.isCompleted, isIntervalActive,
                  let phaseEnd = s.phaseEndDate, phaseEnd.timeIntervalSinceNow <= 0 {
                phaseSecondsRemaining = 0
                onPhaseCompleteQuietly()
            }

            // If workout is still active, resume timer for the current phase
            if let s = activeSession, !s.isCompleted, isIntervalActive,
               let phaseEnd = s.phaseEndDate {
                let remaining = Int(phaseEnd.timeIntervalSinceNow)
                if remaining > 0 {
                    phaseSecondsRemaining = remaining
                    phaseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                        guard let self else { return }
                        if self.phaseSecondsRemaining > 0 {
                            self.phaseSecondsRemaining -= 1
                        } else {
                            self.stopPhaseTimer()
                            self.onPhaseComplete()
                        }
                    }
                    RunLoop.main.add(phaseTimer!, forMode: .common)
                } else {
                    phaseSecondsRemaining = 0
                    onPhaseComplete()
                }
            }
            return
        }

        // Rest timer: recalculate restSecondsRemaining
        if isResting, let restEnd = session.restEndDate {
            stopRestTimer()
            let remaining = Int(restEnd.timeIntervalSinceNow)
            if remaining > 0 {
                restSecondsRemaining = remaining
                startRestTimer(seconds: remaining)
            } else {
                restSecondsRemaining = 0
                isResting = false
                var s = session
                s.restEndDate = nil
                activeSession = s
                persistSession()
            }
        }

        // Exercise timer: recalculate exerciseSecondsRemaining
        if isExerciseTimerRunning, let exEnd = session.exerciseEndDate {
            stopExerciseTimer()
            let remaining = Int(exEnd.timeIntervalSinceNow)
            if remaining > 0 {
                exerciseSecondsRemaining = remaining
                exerciseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                    guard let self else { return }
                    if self.exerciseSecondsRemaining > 0 {
                        self.exerciseSecondsRemaining -= 1
                    } else {
                        self.isExerciseTimerRunning = false
                        self.stopExerciseTimer()
                        self.exerciseJustCompleted = true
                        let work = DispatchWorkItem { [weak self] in
                            self?.exerciseJustCompleted = false
                            self?.completeSet()
                        }
                        self.completionWorkItem = work
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: work)
                    }
                }
                RunLoop.main.add(exerciseTimer!, forMode: .common)
            } else {
                exerciseSecondsRemaining = 0
                isExerciseTimerRunning = false
                exerciseJustCompleted = true
                let work = DispatchWorkItem { [weak self] in
                    self?.exerciseJustCompleted = false
                    self?.completeSet()
                }
                completionWorkItem = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: work)
            }
        }
    }

    // MARK: - Pause / Resume

    func pause() {
        isPaused = true
        stopRestTimer()
        stopExerciseTimer()
        stopPhaseTimer()
        cancelPhaseNotification()
    }

    func resume() {
        isPaused = false
        // Interval timer mode
        if isIntervalActive, phaseSecondsRemaining > 0 {
            // Update phaseEndDate for accurate background restore
            if var session = activeSession {
                session.phaseEndDate = Date().addingTimeInterval(TimeInterval(phaseSecondsRemaining))
                activeSession = session
                persistSession()
            }
            schedulePhaseNotification(in: phaseSecondsRemaining, phase: intervalPhase)
            phaseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                if self.phaseSecondsRemaining > 0 {
                    self.phaseSecondsRemaining -= 1
                } else {
                    self.stopPhaseTimer()
                    self.onPhaseComplete()
                }
            }
            RunLoop.main.add(phaseTimer!, forMode: .common)
            return
        }
        // Guided mode
        if isResting, restSecondsRemaining > 0 {
            startRestTimer(seconds: restSecondsRemaining)
        } else if isExerciseTimerRunning, exerciseSecondsRemaining > 0 {
            exerciseTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                if self.exerciseSecondsRemaining > 0 {
                    self.exerciseSecondsRemaining -= 1
                } else {
                    self.isExerciseTimerRunning = false
                    self.stopExerciseTimer()
                    self.completeSet()
                }
            }
            RunLoop.main.add(exerciseTimer!, forMode: .common)
        }
    }

    // MARK: - Rest Timer

    private func startRestTimer(seconds: Int) {
        isResting = true
        restSecondsRemaining = seconds
        stopRestTimer()
        scheduleRestNotification(in: seconds)
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.restSecondsRemaining > 0 {
                self.restSecondsRemaining -= 1
            } else {
                self.isResting = false
                self.stopRestTimer()
                self.activeSession?.restEndDate = nil
                self.persistSession()
            }
        }
        RunLoop.main.add(restTimer!, forMode: .common)
    }

    private func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
    }

    // MARK: - Persistence

    private func persistSession() {
        guard let session = activeSession,
              let data = try? JSONEncoder().encode(session) else { return }
        UserDefaults.standard.set(data, forKey: Self.sessionKey)
    }

    private func clearPersistedSession() {
        UserDefaults.standard.removeObject(forKey: Self.sessionKey)
    }

    // MARK: - Notifications

    private func scheduleRestNotification(in seconds: Int) {
        cancelRestNotification()
        guard notificationsEnabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "Rest Complete!"
        if let next = nextExercise {
            content.body = "Time for \(next.name)"
        } else {
            content.body = "Get ready for your next set"
        }
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: Self.notificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelRestNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.notificationID])
    }
}
