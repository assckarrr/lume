import Foundation
import FirebaseAuth

final class AuthService {
    static let shared = AuthService()
    
    private init() {}
    
    var isLoggedIn: Bool {
        Auth.auth().currentUser != nil
    }
    
    var currentUserEmail: String? {
        Auth.auth().currentUser?.email
    }
    
    var currentUserId: String? {
        Auth.auth().currentUser?.uid
    }
    
    func register(email: String, password: String) async throws {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard !normalizedEmail.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard isValidEmail(normalizedEmail) else {
            throw AuthError.invalidEmail
        }
        
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        
        _ = try await Auth.auth().createUser(withEmail: normalizedEmail, password: password)
    }
    
    func login(email: String, password: String) async throws {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard !normalizedEmail.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard !password.isEmpty else {
            throw AuthError.emptyPassword
        }
        
        _ = try await Auth.auth().signIn(withEmail: normalizedEmail, password: password)
    }
    
    func resetPassword(email: String) async throws {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard !normalizedEmail.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard isValidEmail(normalizedEmail) else {
            throw AuthError.invalidEmail
        }
        
        try await Auth.auth().sendPasswordReset(withEmail: normalizedEmail)
    }
    
    func logout() throws {
        try Auth.auth().signOut()
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = #"^\S+@\S+\.\S+$"#
        return email.range(of: emailRegex, options: .regularExpression) != nil
    }
}

enum AuthError: LocalizedError {
    case emptyEmail
    case emptyPassword
    case invalidEmail
    case weakPassword
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .emptyEmail:
            return "Enter your email."
        case .emptyPassword:
            return "Enter your password."
        case .invalidEmail:
            return "Enter a valid email address."
        case .weakPassword:
            return "Password must contain at least 6 characters."
        case .unknown:
            return "Something went wrong."
        }
    }
}
