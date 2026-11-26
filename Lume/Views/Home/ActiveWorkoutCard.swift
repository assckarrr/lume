import SwiftUI

struct ActiveWorkoutCard: View {
    @Environment(WorkoutPlayerService.self) private var playerService
    let onTap: () -> Void

    private var timerSeconds: Int {
        if playerService.isIntervalActive {
            return playerService.phaseSecondsRemaining
        } else if playerService.isResting {
            return playerService.restSecondsRemaining
        } else {
            return playerService.exerciseSecondsRemaining
        }
    }

    private var timerText: String {
        let mins = timerSeconds / 60
        let secs = timerSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    private var ringProgress: CGFloat {
        guard let session = playerService.activeSession else { return 0 }
        let total: Int
        if playerService.isIntervalActive {
            total = playerService.intervalPhase == .work ? session.workDuration : session.intervalRestDuration
        } else if playerService.isResting {
            total = session.restBetweenSets
        } else {
            total = session.currentExercise?.durationSeconds ?? 1
        }
        guard total > 0 else { return 0 }
        return CGFloat(timerSeconds) / CGFloat(total)
    }

    private var phaseLabel: String? {
        guard playerService.isIntervalActive else { return nil }
        return playerService.intervalPhase == .work ? "GO!" : "REST"
    }

    private var ringColor: Color {
        if playerService.isIntervalActive && playerService.intervalPhase == .rest {
            return .green
        }
        return Color("LD")
    }

    private var progressText: String {
        guard let session = playerService.activeSession else { return "" }
        if session.isIntervalMode {
            return "Set \(session.currentRound) of \(session.totalRounds)"
        }
        return "\(session.currentExerciseIndex + 1) of \(session.plannedExercises.count)"
    }

    private var exerciseName: String {
        playerService.currentExercise?.name ?? playerService.activeSession?.workoutName ?? "Workout"
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Circular progress countdown
                ZStack {
                    Circle()
                        .stroke(Color("LD").opacity(0.2), lineWidth: 4)
                        .frame(width: 52, height: 52)

                    Circle()
                        .trim(from: 0, to: ringProgress)
                        .stroke(ringColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 52, height: 52)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: timerSeconds)

                    VStack(spacing: 0) {
                        if let label = phaseLabel {
                            Text(label)
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(ringColor)
                        }
                        Text(timerText)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(Color("LD"))
                            .monospacedDigit()
                    }
                }

                // Info column
                VStack(alignment: .leading, spacing: 3) {
                    Text(exerciseName)
                        .font(.subheadline).bold()
                        .foregroundStyle(Color("LD"))
                        .lineLimit(1)

                    Text(progressText)
                        .font(.caption)
                        .foregroundStyle(Color("LD").opacity(0.7))
                }

                Spacer()

                // Pause/Play button only
                Button {
                    if playerService.isPaused {
                        playerService.resume()
                    } else {
                        playerService.pause()
                    }
                } label: {
                    Image(systemName: playerService.isPaused ? "play.fill" : "pause.fill")
                        .font(.body)
                        .foregroundStyle(Color("LD"))
                        .frame(width: 36, height: 36)
                        .background(Color("LD").opacity(0.2))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [Color("DL"), Color("DL").opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
}
