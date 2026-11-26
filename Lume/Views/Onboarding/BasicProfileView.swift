import SwiftUI

struct BasicProfileView: View {
    @EnvironmentObject var coordinator: OnboardingCoordinator
    @Environment(OnboardingModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tell us about yourself")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("This helps us personalize your experience.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Gender
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Gender")
                            .font(.headline)

                        HStack(spacing: 10) {
                            ForEach(Gender.allCases) { gender in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        model.gender = gender
                                    }
                                } label: {
                                    VStack(spacing: 8) {
                                        Image(systemName: gender.icon)
                                            .font(.title2)
                                            .foregroundStyle(model.gender == gender ? Color("DL") : .secondary)
                                        Text(gender.rawValue)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundStyle(model.gender == gender ? Color("DL") : .primary)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(model.gender == gender ? Color("DL").opacity(0.08) : Color(.secondarySystemBackground))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(model.gender == gender ? Color("DL").opacity(0.6) : Color.clear, lineWidth: 1.5)
                                    )
                                    .animation(.easeInOut(duration: 0.2), value: model.gender == gender)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Age
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Age")
                            .font(.headline)

                        Picker("Age", selection: $model.age) {
                            ForEach(13...99, id: \.self) { age in
                                Text("\(age)").tag(age)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 150)
                        .clipped()
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }

            ContinueButton(
                title: "Continue",
                isEnabled: model.gender != nil
            ) {
                coordinator.advance()
            }
            .safeAreaPadding(.bottom)
        }
    }
}

#Preview {
    BasicProfileView()
        .environmentObject(OnboardingCoordinator())
        .environment(OnboardingModel())
}
