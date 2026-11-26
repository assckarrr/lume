//
//  SettingsView.swift
//  NutriMeal
//
//  Created by Adil Maxutov on 27.03.2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var userVM: UserViewModel
    @State private var showingImagePicker = false
    @State private var inputImage: UIImage?
    
    let backgroundColor = Color(.systemGroupedBackground)
    let accentColor = Color.green
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // MARK: - Photo Edit
                VStack(spacing: 15) {
                    ZStack {
                        if let image = userVM.profileImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color.white.opacity(0.05))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray)
                                )
                        }
                    }
                    .overlay(Circle().stroke(accentColor.opacity(0.3), lineWidth: 2))
                    
                    Button("Change Photo") {
                        showingImagePicker = true
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(accentColor)
                }
                .padding(.top, 20)
                
                // MARK: - Input Fields
                VStack(spacing: 20) {
                    CustomTextField(label: "First Name", text: $userVM.firstName)
                    CustomTextField(label: "Last Name", text: $userVM.lastName)
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(
                sourceType: .photoLibrary,
                selectedImage: Binding(
                    get: { inputImage ?? UIImage() },
                    set: { inputImage = $0 }
                ),
                selectedImageURL: .constant(""),
                imageURL: .constant("")
            )
        }
        .onChange(of: inputImage) { _, newValue in
            if let image = newValue {
                userVM.saveProfileImage(image)
            }
        }
        .onDisappear {
            userVM.saveUserData()
        }
    }
}

struct CustomTextField: View {
    let label: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.leading, 4)
            
            TextField("", text: $text)
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
                .foregroundColor(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
}
