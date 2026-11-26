import SwiftUI

struct ExerciseLibraryView: View {
    @Environment(AppState.self) private var appState
    @Environment(OnboardingModel.self) private var model

    @State private var selectedBodyPart: String? = nil
    @State private var selectedDifficulty: FitnessLevel? = nil

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var filtered: [Exercise] {
        var ex = appState.allExercises
        if let bp = selectedBodyPart {
            ex = ex.filter { $0.bodyPart.lowercased() == bp.lowercased() }
        }
        if let diff = selectedDifficulty {
            ex = ex.filter { $0.difficulty == diff }
        }
        if !appState.exerciseSearchText.isEmpty {
            ex = ex.filter {
                $0.name.localizedCaseInsensitiveContains(appState.exerciseSearchText) ||
                $0.target.localizedCaseInsensitiveContains(appState.exerciseSearchText) ||
                $0.bodyPart.localizedCaseInsensitiveContains(appState.exerciseSearchText)
            }
        }
        return ex
    }

    private var bodyParts: [String] {
        Array(Set(appState.allExercises.map(\.bodyPart))).sorted()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filters
                filterBar

                Divider()

                if appState.isLoadingExercises {
                    loadingView
                } else if let error = appState.exerciseLoadError {
                    errorState(message: error)
                } else if appState.allExercises.isEmpty {
                    emptyState
                } else if filtered.isEmpty {
                    ContentUnavailableView.search(text: appState.exerciseSearchText)
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filtered) { exercise in
                                ExerciseCard(exercise: exercise, gender: model.gender ?? .preferNotToSay)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Exercise Library")
            .searchable(text: Binding(get: { appState.exerciseSearchText }, set: { appState.exerciseSearchText = $0 }), prompt: "Search by name, muscle…")
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Difficulty chips
                ForEach(FitnessLevel.allCases) { level in
                    FilterPill(
                        label: level.rawValue,
                        isSelected: selectedDifficulty == level
                    ) {
                        selectedDifficulty = selectedDifficulty == level ? nil : level
                    }
                }
                Divider().frame(height: 20)
                // Body part chips
                ForEach(bodyParts, id: \.self) { part in
                    FilterPill(
                        label: part,
                        isSelected: selectedBodyPart == part
                    ) {
                        selectedBodyPart = selectedBodyPart == part ? nil : part
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color(.secondarySystemBackground))
    }

    private var loadingView: some View {
        VStack(spacing: 20) {
            Spacer()
            ProgressView("Loading exercises…")
                .tint(Color("DL"))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "books.vertical")
                .font(.system(size: 56))
                .foregroundStyle(Color("DL").opacity(0.3))
            Text("No Exercises Loaded")
                .font(.title3).bold()
            Text("Exercises are loading. Please wait a moment.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            Spacer()
        }
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 56))
                .foregroundStyle(Color("DL").opacity(0.4))
            Text("Couldn't Load Exercises")
                .font(.title3).bold()
            Text(message)
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            Button {
                Task { await appState.loadExercises() }
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(Color("DL"))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            Spacer()
        }
    }
}

private struct FilterPill: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption).fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color("DL") : Color(.systemGray5))
                .foregroundStyle(isSelected ? .LD : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
