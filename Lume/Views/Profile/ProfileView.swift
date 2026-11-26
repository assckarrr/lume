import SwiftUI
import Combine
import UserNotifications

struct ProfileView: View {
    @Environment(AppState.self) private var workoutAppState
    @Environment(OnboardingModel.self) private var model
    @EnvironmentObject private var authViewModel: AuthViewModel
    
    @StateObject private var viewModel: FoodAnalysisViewModel
    @ObservedObject var userVM: UserViewModel
    @State private var showCacheClearedAlert = false
    
    private let openAIService: OpenAIService
    private let foodHistoryService: FoodHistoryService
    
    let backgroundColor = Color(.systemGroupedBackground)
    let accentColor = Color.green
    
    init(openAIService: OpenAIService, foodHistoryService: FoodHistoryService, userVM: UserViewModel) {
        self.openAIService = openAIService
        self.foodHistoryService = foodHistoryService
        self.userVM = userVM
        
        _viewModel = StateObject(wrappedValue: FoodAnalysisViewModel(
            openAIService: openAIService,
            foodHistoryService: foodHistoryService
        ))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        headerSection
                        
                        HStack(spacing: 12) {
                            ProfileStatCard(
                                title: "Logged",
                                value: viewModel.totalMealsCount,
                                unit: "meals"
                            )
                            
                            ProfileStatCard(
                                title: "Workout Streak",
                                value: "\(workoutAppState.streak)",
                                unit: "days"
                            )
                        }
                        .padding(.horizontal)
                        
                        VStack(spacing: 24) {
                            VStack(alignment: .leading, spacing: 12) {
                                sectionLabel("Body & Training")
                                
                                VStack(spacing: 0) {
                                    NavigationLink(destination: EditProfileView(userVM: userVM)) {
                                        navigationLabel(icon: "figure.strengthtraining.traditional", title: "Edit Fitness Profile", color: .orange)
                                    }
                                    
                                    Divider().background(Color.white.opacity(0.05)).padding(.leading, 56)
                                    
                                    NavigationLink(destination: ProgressTabView()) {
                                        navigationLabel(icon: "chart.line.uptrend.xyaxis", title: "Activity & Progress", color: Color("DL"))
                                    }
                                }
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(16)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                sectionLabel("App History")
                                
                                VStack(spacing: 0) {
                                    NavigationLink(destination: FoodHistoryView(openAIService: openAIService, foodHistoryService: foodHistoryService)) {
                                        navigationLabel(icon: "clock.arrow.circlepath", title: "Food history", color: .blue)
                                    }
                                    
                                    Divider().background(Color.white.opacity(0.05)).padding(.leading, 56)
                                    
                                    NavigationLink(destination: SettingsView(userVM: userVM)) {
                                        navigationLabel(icon: "gearshape", title: "App Settings", color: .gray)
                                    }
                                }
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(16)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                sectionLabel("More")
                                
                                VStack(spacing: 0) {
                                    NavigationLink(destination: SupportView()) {
                                        navigationLabel(icon: "questionmark.circle", title: "Support", color: accentColor)
                                    }
                                    
                                    Divider().background(Color.white.opacity(0.05)).padding(.leading, 56)
                                    
                                    Button(role: .destructive) {
                                        MediaCache.clearAll()
                                        showCacheClearedAlert = true
                                    } label: {
                                        navigationLabel(icon: "trash", title: "Clear Cache", color: .red)
                                    }
                                    
                                    Divider().background(Color.white.opacity(0.05)).padding(.leading, 56)
                                    
                                    Button(role: .destructive) {
                                        authViewModel.logout()
                                    } label: {
                                        navigationLabel(icon: "rectangle.portrait.and.arrow.right", title: "Log Out", color: .red)
                                    }
                                }
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal)
                        
                        Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.5))
                            .padding(.top, 10)
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                userVM.reloadForCurrentUser()
            }
            .alert("Cache Cleared", isPresented: $showCacheClearedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Temporary app cache has been cleared successfully.")
            }
        }
    }
    
    private var heightValue: String {
        if model.unitSystem == .metric {
            return "\(Int(model.heightCm)) cm"
        } else {
            return "\(model.heightFeet)'\(model.heightRemainderInches)\""
        }
    }

    private var weightValue: String {
        if model.unitSystem == .metric {
            return String(format: "%.1f kg", model.currentWeightKg)
        } else {
            return String(format: "%.1f lbs", model.currentWeightKg * 2.20462)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                if let image = userVM.profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(accentColor.gradient.opacity(0.2))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(model.gender == .female ? "F" : "M")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(accentColor)
                        )
                }
            }
            .overlay(Circle().stroke(accentColor.opacity(0.3), lineWidth: 2))
            
            VStack(spacing: 6) {
                Text(userVM.fullName)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text(model.fitnessLevel?.rawValue ?? "Beginner")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                if let email = authViewModel.emailForProfile {
                    HStack(spacing: 6) {
                        Image(systemName: "envelope.fill")
                            .font(.caption)
                        
                        Text(email)
                            .font(.caption)
                            .lineLimit(1)
                    }
                    .foregroundColor(.gray.opacity(0.9))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Capsule())
                    .padding(.top, 4)
                }
            }
        }
        .padding(.vertical, 10)
    }
    
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(.subheadline, design: .rounded))
            .foregroundColor(.gray)
            .padding(.leading, 8)
    }
    
    private func navigationLabel(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 16, weight: .semibold))
            }
            
            Text(title)
                .font(.body)
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.gray.opacity(0.3))
        }
        .padding()
    }
    
    private func bodyInfoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
                .padding(.leading, 56)
            Spacer()
            Text(value)
                .foregroundColor(.white)
                .fontWeight(.medium)
        }
        .padding()
    }
}

struct ProfileStatCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.gray)
                .textCase(.uppercase)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct NavigationRow: View {
    let destination: AnyView
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.15))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 16, weight: .semibold))
                }
                
                Text(title)
                    .font(.body)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.gray.opacity(0.4))
            }
            .padding()
        }
        .buttonStyle(PlainButtonStyle())
    }
}
