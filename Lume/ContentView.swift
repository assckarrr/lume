//
//  ContentView.swift
//  Lume
//
//  Created by Adil Maxutov on 26.04.2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(OnboardingModel.self) private var model
    @Environment(AppState.self) private var appState
    
    @State private var hasCompletedOnboardingForCurrentUser = false

    var body: some View {
        AuthRootView {
            Group {
                if hasCompletedOnboardingForCurrentUser {
                    MainTabView()
                        .task {
                            await appState.loadExercises()
                            
                            if appState.trainingPlan == nil && !appState.allExercises.isEmpty {
                                appState.generatePlan(from: model)
                            }
                            
                            async let steps = HealthKitService.shared.fetchTodaySteps()
                            async let cals = HealthKitService.shared.fetchTodayCalories()
                            async let hr = HealthKitService.shared.fetchLatestHeartRate()
                            
                            let (s, c, h) = await (steps, cals, hr)
                            appState.todaySteps = s
                            appState.todayCalories = c
                            appState.latestHeartRate = h
                        }
                        .onChange(of: appState.allExercises.count) { _, count in
                            if appState.trainingPlan == nil && count > 0 {
                                appState.generatePlan(from: model)
                            }
                        }
                } else {
                    OnboardingContainerView()
                }
            }
            .onAppear {
                refreshOnboardingStatus()
            }
            .onReceive(NotificationCenter.default.publisher(for: .onboardingStatusChanged)) { _ in
                refreshOnboardingStatus()
            }
        }
    }
    
    private func refreshOnboardingStatus() {
        hasCompletedOnboardingForCurrentUser = model.hasCompletedOnboarding
    }
}
