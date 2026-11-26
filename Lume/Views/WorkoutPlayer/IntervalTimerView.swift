import SwiftUI

struct IntervalTimerView: View {
    let workoutName: String
    let totalSets: Int
    let repsPerSet: Int
    let workDuration: Int
    let restDuration: Int
    var onEnd: ((WorkoutSession?) -> Void)? = nil
    var onMinimize: (() -> Void)? = nil

    @Environment(WorkoutPlayerService.self) private var playerService
    @State private var showEndConfirm = false

    // On a black background, use explicit white — Color("LD") is black in dark mode
    private let accent: Color = .DL

    private var phaseDuration: Int {
        playerService.intervalPhase == .work ? workDuration : restDuration
    }

    private var ringProgress: CGFloat {
        guard phaseDuration > 0 else { return 0 }
        return CGFloat(playerService.phaseSecondsRemaining) / CGFloat(phaseDuration)
    }

    private var isWorkPhase: Bool {
        playerService.intervalPhase == .work
    }

    private var ringColor: Color {
        isWorkPhase ? accent : .green
    }

    private var currentSet: Int {
        playerService.activeSession?.currentRound ?? 1
    }

    private var setsCompleted: Int {
        if !isWorkPhase {
            return currentSet
        }
        return currentSet - 1
    }

    var body: some View {
        ZStack {

            VStack(spacing: 0) {
                topBar
                setProgressBar
                    .padding(.top, 16)

                Spacer()

                timerRing

                if repsPerSet > 0 {
                    repsIndicator
                        .padding(.top, 24)
                }

                Spacer()

                bottomControls
                    .padding(.bottom, 40)
            }
        }
        .confirmationDialog("End Workout?", isPresented: $showEndConfirm, titleVisibility: .visible) {
            Button("End Workout", role: .destructive) {
                let session = playerService.endWorkout()
                onEnd?(session)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your progress will be saved.")
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                onMinimize?()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.title3).bold()
                    .foregroundStyle(accent)
                    .padding(10)
            }
            Spacer()
            Text(workoutName)
                .font(.title3).bold()
                .foregroundStyle(accent)
            Spacer()
            Button { showEndConfirm = true } label: {
                Text("End")
                    .font(.subheadline).bold()
                    .foregroundStyle(.red)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.red.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Set Progress Bar

    private var setProgressBar: some View {
        VStack(spacing: 8) {
            Text("\(totalSets) SETS")
                .font(.caption).fontWeight(.semibold)
                .tracking(1.5)
                .foregroundStyle(accent.opacity(0.6))

            HStack(spacing: 4) {
                ForEach(0..<totalSets, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(segmentColor(for: index))
                        .frame(height: 6)
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func segmentColor(for index: Int) -> Color {
        if index < setsCompleted {
            return .green
        } else if index == setsCompleted && isWorkPhase {
            return accent
        } else if index == setsCompleted && !isWorkPhase {
            return .green.opacity(0.5)
        } else {
            return accent.opacity(0.15)
        }
    }

    // MARK: - Timer Ring

    private var timerRing: some View {
        ZStack {
            // Track
            Circle()
                .stroke(accent.opacity(0.15), lineWidth: 14)
                .frame(width: 250, height: 250)

            // Progress ring
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .frame(width: 250, height: 250)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: playerService.phaseSecondsRemaining)

            // Dot at end of ring
            Circle()
                .foregroundStyle(.LD)
                .frame(width: 18, height: 18)
                .overlay {
                    Circle().stroke(lineWidth: 2)
                        .foregroundStyle(.DL)
                }
                .offset(y: -125)
                .rotationEffect(.degrees(360 * Double(ringProgress)))
                .animation(.linear(duration: 1), value: playerService.phaseSecondsRemaining)
               

            // Center content
            VStack(spacing: 6) {
                Text(isWorkPhase ? "GO!" : "REST")
                    .font(.title3).fontWeight(.bold)
                    .foregroundStyle(ringColor)

                Text(formatTime(playerService.phaseSecondsRemaining))
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(accent)
                    .monospacedDigit()

                // Mute toggle
                Button {
                    playerService.isMuted.toggle()
                } label: {
                    Image(systemName: playerService.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.body)
                        .foregroundStyle(accent.opacity(0.5))
                }
            }
        }
    }

    // MARK: - Reps Indicator

    private var repsIndicator: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.trianglehead.2.counterclockwise")
                .font(.subheadline)
                .foregroundStyle(accent.opacity(0.6))
            Text("×\(repsPerSet) REPS")
                .font(.headline).fontWeight(.bold)
                .foregroundStyle(accent)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(accent.opacity(0.1))
        .clipShape(Capsule())
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        HStack(spacing: 20) {
            Button { playerService.restartPhase() } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2)
                    .foregroundStyle(accent)
                    .frame(width: 56, height: 56)
                    .background(accent.opacity(0.15))
                    .clipShape(Circle())
            }

            Button {
                if playerService.isPaused {
                    playerService.resume()
                } else {
                    playerService.pause()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: playerService.isPaused ? "play.fill" : "pause.fill")
                        .font(.title3)
                    Text(playerService.isPaused ? "RESUME" : "PAUSE")
                        .font(.headline).fontWeight(.bold)
                }
                .foregroundStyle(accent)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(accent.opacity(0.15))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(accent.opacity(0.3), lineWidth: 1))
            }

            Button { playerService.skipPhase() } label: {
                Image(systemName: "forward.fill")
                    .font(.title2)
                    .foregroundStyle(accent)
                    .frame(width: 56, height: 56)
                    .background(accent.opacity(0.15))
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Helpers

    private func formatTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
