import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    var body: some View {
        ZStack {
         
            VStack(alignment: .leading){
                VStack(alignment: .leading){
                    Text("Track achieve and\nshare your fitness\njourney!")
                }.font(.largeTitle.bold())
                    .foregroundStyle(.white)
                    .padding()
                Spacer()
                ContinueButton(title: "Get Started") {
                    coordinator.advance()
                }
                .padding(.bottom, 16)
            }
        }
        .background{
            LoopingPlayerView(videoName: "v3", videoType: "mp4")
                .ignoresSafeArea()
        }
        
        
    }
}

#Preview {
    WelcomeView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
