import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var errorMessage: String?
    @Published var isLoggedIn: Bool
    @Published var isLoading: Bool = false
    
    private let authService = AuthService.shared
    
    var emailForProfile: String? {
        authService.currentUserEmail
    }
    
    init() {
        self.isLoggedIn = authService.isLoggedIn
    }
    
    func register() {
        errorMessage = nil
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }
        
        isLoading = true
        
        Task {
            do {
                try await authService.register(email: email, password: password)
                isLoggedIn = true
                clearFields()
            } catch {
                printFirebaseError(error, action: "register")
                errorMessage = firebaseErrorMessage(from: error)
            }
            
            isLoading = false
        }
    }
    
    func login() {
        errorMessage = nil
        isLoading = true
        
        Task {
            do {
                try await authService.login(email: email, password: password)
                isLoggedIn = true
                clearFields()
            } catch {
                printFirebaseError(error, action: "login")
                errorMessage = firebaseErrorMessage(from: error)
            }
            
            isLoading = false
        }
    }
    
    func resetPassword() {
        errorMessage = nil
        
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Enter your email first."
            return
        }
        
        isLoading = true
        
        Task {
            do {
                try await authService.resetPassword(email: email)
                errorMessage = "Password reset email has been sent."
            } catch {
                printFirebaseError(error, action: "reset password")
                errorMessage = firebaseErrorMessage(from: error)
            }
            
            isLoading = false
        }
    }
    
    func logout() {
        do {
            try authService.logout()
            isLoggedIn = false
            clearFields()
        } catch {
            printFirebaseError(error, action: "logout")
            errorMessage = "Could not log out. Please try again."
        }
    }
    
    private func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
    }
    
    private func printFirebaseError(_ error: Error, action: String) {
        let nsError = error as NSError
        
        print("🔥 Firebase \(action) error:")
        print("Code:", nsError.code)
        print("Domain:", nsError.domain)
        print("Description:", nsError.localizedDescription)
        print("UserInfo:", nsError.userInfo)
    }
    
    private func firebaseErrorMessage(from error: Error) -> String {
        let nsError = error as NSError
        
        switch AuthErrorCode(rawValue: nsError.code) {
        case .emailAlreadyInUse:
            return "This email is already registered."
        case .invalidEmail:
            return "Enter a valid email address."
        case .weakPassword:
            return "Password is too weak. Use at least 6 characters."
        case .wrongPassword:
            return "Wrong password."
        case .userNotFound:
            return "User not found. Please register first."
        case .networkError:
            return "Network error. Check your internet connection."
        default:
            return error.localizedDescription
        }
    }
}
