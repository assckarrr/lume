import SwiftUI

struct RestTimerView: View {
    @Environment(WorkoutPlayerService.self) private var playerService

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("Rest")
                .font(.title2).bold()
                .foregroundStyle(.green.opacity(0.9))

            // Circular green countdown
            ZStack {
                Circle()
                    .stroke(Color.green.opacity(0.15), lineWidth: 10)
                    .frame(width: 200, height: 200)

                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: playerService.restSecondsRemaining)

                VStack(spacing: 4) {
                    Text("\(playerService.restSecondsRemaining)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(.green)
                    Text("seconds")
                        .font(.caption)
                        .foregroundStyle(.green.opacity(0.6))
                }
            }

            // Next exercise preview
            if let next = playerService.nextExercise {
                HStack(spacing: 12) {
                    Image(systemName: next.category.icon)
                        .foregroundStyle(.green.opacity(0.8))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next Up")
                            .font(.caption)
                            .foregroundStyle(Color("LD").opacity(0.5))
                        Text(next.name)
                            .font(.subheadline).bold()
                            .foregroundStyle(Color("LD"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color.green.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 40)
            }

            Spacer()

            Button {
                playerService.skipRest()
            } label: {
                Text("Skip Rest")
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Color.green.opacity(0.15))
                    .clipShape(Capsule())
            }
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("DL").ignoresSafeArea())
    }

    private var ringProgress: CGFloat {
        guard playerService.restSecondsRemaining > 0 else { return 0 }
        let ref = playerService.activeSession?.currentExercise?.restSeconds ?? 90
        return CGFloat(playerService.restSecondsRemaining) / CGFloat(max(1, ref))
    }
}
