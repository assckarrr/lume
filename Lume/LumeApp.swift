//
//  LumeApp.swift
//  Lume
//
//  Created by Adil Maxutov on 26.04.2026.
//

import SwiftUI
import SwiftData
import FirebaseCore

@main
struct LumeApp: App {
    let modelContainer: ModelContainer
    @State private var model: UserProfile
    @State private var appState: AppState
    @State private var playerService = WorkoutPlayerService.shared
    @Environment(\.scenePhase) private var scenePhase

    init() {
        FirebaseApp.configure()
        
        let container = try! ModelContainer(for:
            UserProfile.self,
            TrainingPlanEntity.self,
            WorkoutTemplateEntity.self,
            WorkoutSessionEntity.self,
            ProgressEntryEntity.self
        )
        self.modelContainer = container
        let context = container.mainContext

        // Migrate old UserDefaults data once
        DataMigrator.migrateIfNeeded(context: context)

        // Load or create UserProfile
        let profiles = (try? context.fetch(FetchDescriptor<UserProfile>())) ?? []
        let profile: UserProfile
        if let existing = profiles.first {
            profile = existing
        } else {
            profile = UserProfile()
            context.insert(profile)
            try? context.save()
        }

        _model = State(initialValue: profile)
        _appState = State(initialValue: AppState(modelContext: context))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(model)
                .environment(appState)
                .environment(playerService)
                .modelContainer(modelContainer)
                .onAppear {
                    playerService.notificationsEnabled = appState.notificationsEnabled
                    playerService.restoreIfNeeded()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        playerService.handleForegroundReturn()
                        // Save session that completed while app was in background
                        if let session = playerService.justCompletedSession {
                            appState.completeSession(session)
                            playerService.justCompletedSession = nil
                        }
                    }
                }
        }
    }
}
