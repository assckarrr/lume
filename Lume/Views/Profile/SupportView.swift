//
//  SupportView.swift
//  Lume
//
//  Created by Askar Turaliyev on 07.06.2026.
//

import SwiftUI

struct SupportView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image("lume_photo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 110, height: 110)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .padding(.top, 30)
                
                VStack(spacing: 8) {
                    Text("About Lume")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                    
                    Text("Lume is an iOS fitness and nutrition tracking app with AI-powered food image analysis, workout planning, progress tracking, and HealthKit integration.")
                        .font(.body)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                VStack(spacing: 0) {
                    aboutRow(icon: "camera.fill", title: "AI Food Scanner", subtitle: "Analyze meals from photos")
                    Divider().background(Color.white.opacity(0.08)).padding(.leading, 56)
                    aboutRow(icon: "figure.strengthtraining.traditional", title: "Workout Plans", subtitle: "Personalized weekly training")
                    Divider().background(Color.white.opacity(0.08)).padding(.leading, 56)
                    aboutRow(icon: "heart.fill", title: "HealthKit", subtitle: "Steps, calories, and heart rate")
                }
                .background(Color(.secondarySystemBackground))
                .cornerRadius(18)
                .padding(.horizontal)
                
                VStack(spacing: 0) {
                    aboutRow(icon: "envelope.fill", title: "Support Email", subtitle: "support@lume.app")
                    Divider().background(Color.white.opacity(0.08)).padding(.leading, 56)
                    aboutRow(icon: "info.circle.fill", title: "Version", subtitle: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                }
                .background(Color(.secondarySystemBackground))
                .cornerRadius(18)
                .padding(.horizontal)
            }
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Support")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func aboutRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .foregroundColor(.green)
                    .font(.system(size: 16, weight: .semibold))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundStyle(.white)
                    .font(.body)
                
                Text(subtitle)
                    .foregroundStyle(.gray)
                    .font(.caption)
            }
            
            Spacer()
        }
        .padding()
    }
}
