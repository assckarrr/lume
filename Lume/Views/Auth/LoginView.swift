import SwiftUI

struct LoginView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @Binding var isShowingRegister: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 8) {
                Text("Welcome Back")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Login to continue using Lume")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 14) {
                TextField("Email", text: $authViewModel.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                
                SecureField("Password", text: $authViewModel.password)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            if let errorMessage = authViewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                authViewModel.login()
            } label: {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Login")
                            .font(.headline)
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(authViewModel.isLoading ? Color.gray : Color.orange)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(authViewModel.isLoading)
            
            
            Button {
                authViewModel.resetPassword()
            } label: {
                Text("Forgot password?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .disabled(authViewModel.isLoading)
            
            Button {
                authViewModel.errorMessage = nil
                isShowingRegister = true
            } label: {
                Text("Don't have an account? Register")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            }
            
            Spacer()
        }
        .padding(24)
    }
}

#Preview {
    LoginView(
        authViewModel: AuthViewModel(),
        isShowingRegister: .constant(false)
    )
}
