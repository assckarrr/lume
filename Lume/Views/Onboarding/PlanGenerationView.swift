import SwiftUI
import Combine

struct PlanGenerationView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    private let messages = [
        "Analyzing your goals...",
        "Building your workout plan...",
        "Selecting exercises for you...",
        "Almost ready..."
    ]

    @State private var messageIndex = 0
    @State private var rotationDegrees = 0.0

    let timer = Timer.publish(every: 0.7, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.DL.opacity(0.1))
                        .frame(width: 120, height: 120)

                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.DL)
                        .rotationEffect(.degrees(rotationDegrees))
                        .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: rotationDegrees)
                }

                VStack(spacing: 12) {
                    Text("Creating your personalized plan")
                        .font(.title3)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text(messages[messageIndex])
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .animation(.easeInOut(duration: 0.3), value: messageIndex)
                        .id(messageIndex)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

         

                Spacer()
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            rotationDegrees = 360
            Task {
                try? await Task.sleep(for: .seconds(2.8))
                coordinator.advance()
            }
        }
        .onReceive(timer) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                messageIndex = (messageIndex + 1) % messages.count
            }
        }
    }
}

#Preview {
    PlanGenerationView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
