//
//  UserViewModel.swift
//  NutriMeal
//
//  Created by Adil Maxutov on 27.03.2026.
//

import SwiftUI
import Combine

class UserViewModel: ObservableObject {
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var profileImage: UIImage? = nil
    
    private var userId: String {
        AuthService.shared.currentUserId ?? "guest"
    }
    
    private var firstNameKey: String {
        "firstName_\(userId)"
    }
    
    private var lastNameKey: String {
        "lastName_\(userId)"
    }
    
    private var profileImageKey: String {
        "profileImageData_\(userId)"
    }
    
    init() {
        reloadForCurrentUser()
    }
    
    var fullName: String {
        let trimmedFirstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = "\(trimmedFirstName) \(trimmedLastName)"
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        return name.isEmpty ? "Your Name" : name
    }
    
    func saveUserData() {
        UserDefaults.standard.set(firstName, forKey: firstNameKey)
        UserDefaults.standard.set(lastName, forKey: lastNameKey)
    }
    
    func updateFirstName(_ value: String) {
        firstName = value
        saveUserData()
    }
    
    func updateLastName(_ value: String) {
        lastName = value
        saveUserData()
    }
    
    func saveProfileImage(_ image: UIImage) {
        profileImage = image
        
        if let data = image.jpegData(compressionQuality: 0.8) {
            UserDefaults.standard.set(data, forKey: profileImageKey)
            print("Profile image saved for user:", userId)
        }
    }
    
    func removeProfileImage() {
        profileImage = nil
        UserDefaults.standard.removeObject(forKey: profileImageKey)
    }
    
    func reloadForCurrentUser() {
        firstName = UserDefaults.standard.string(forKey: firstNameKey) ?? ""
        lastName = UserDefaults.standard.string(forKey: lastNameKey) ?? ""
        loadSavedImage()
    }
    
    private func loadSavedImage() {
        if let data = UserDefaults.standard.data(forKey: profileImageKey),
           let image = UIImage(data: data) {
            profileImage = image
            print("Profile image loaded for user:", userId)
        } else {
            profileImage = nil
            print("No profile image for user:", userId)
        }
    }
}
