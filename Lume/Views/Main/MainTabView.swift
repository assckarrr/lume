import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @StateObject var userVM = UserViewModel()
    private let openAIService: OpenAIService
    private let foodHistoryService: FoodHistoryService
    
    init() {
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
        self.openAIService = OpenAIService(apiKey: apiKey)
        self.foodHistoryService = FoodHistoryService()
    }


    var body: some View {
        TabView(selection: $selectedTab) {
            HomeDashboardView(userVM: userVM)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            TrainingPlanView()
                .tabItem { Label("Plan", systemImage: "calendar") }
                .tag(1)

            ExerciseLibraryView()
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
                .tag(2)

            FoodAnalysisView(openAIService: openAIService, foodHistoryService: foodHistoryService)
                .tabItem { Label("Nutrition", systemImage: "fork.knife") }
                .tag(3)

            ProfileView(openAIService: openAIService, foodHistoryService: foodHistoryService, userVM: userVM)
                .tabItem { Label("Profile", systemImage: "person.fill") }
                .tag(4)
        }
        .tint(Color("DL"))
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
        .environment(OnboardingModel())
        .environment(WorkoutPlayerService.shared)
}
