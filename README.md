# Lume — AI Fitness & Nutrition for iOS

Lume is an iOS app that builds a personal training plan, guides you through workouts and tracks nutrition. You take a photo of your meal and the app estimates its calories and macros with AI.

Graduation project, Software Engineering, Astana IT University (2026).

## Features

- **Personal onboarding.** Goal, fitness level, equipment, workout location, injuries and body measurements. A training plan is generated from these answers.
- **Training plan and workout player.** Weekly schedule, exercise library with images and instructions, interval and rest timers, workout summary.
- **AI food analysis.** Photo of a meal → `gpt-4o-mini` vision → dish name, calories, proteins, fats, carbs. Results are saved to food history.
- **Apple Health.** Steps, activity and other stats through HealthKit on the home dashboard.
- **Progress tracking.** Weekly overview and progress entries stored locally with SwiftData.
- **Accounts.** Email sign-up and login with Firebase Authentication.

## Tech stack

| Area | Technology |
|---|---|
| Language / UI | Swift, SwiftUI |
| Architecture | MVVM, service layer |
| Storage | SwiftData |
| Backend | Firebase Auth |
| AI | OpenAI API (vision) |
| Health | HealthKit |
| Content | Free Exercise DB, Pexels |

## Project structure

```
Lume/
├── Models/            SwiftData models, training plan, workout session
├── Services/          Auth, HealthKit, plan generation, workout player, media cache
└── Views/
    ├── Onboarding/    13-step onboarding flow
    ├── Home/          dashboard, today's workout, health stats
    ├── TrainingPlan/  weekly plan, workout details
    ├── WorkoutPlayer/ timers and summary
    ├── Nutrition/     camera, AI analysis, food history
    ├── Progress/      progress tab
    └── Profile/       profile, settings, support
```

## Running locally

1. Open `Lume.xcodeproj` in Xcode.
2. Copy `Lume/Config.example.xcconfig` to `Lume/Config.xcconfig` and add your OpenAI API key.
3. Add your own `GoogleService-Info.plist` from Firebase to the `Lume/` folder.
4. Build and run on a simulator or an iPhone.
