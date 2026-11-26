import SwiftUI

struct AuthRootView<Content: View>: View {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var isShowingRegister = false
    
    private let content: () -> Content
    
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }
    
    var body: some View {
        Group {
            if authViewModel.isLoggedIn {
                content()
                    .environmentObject(authViewModel)
            } else {
                if isShowingRegister {
                    RegisterView(
                        authViewModel: authViewModel,
                        isShowingRegister: $isShowingRegister
                    )
                } else {
                    LoginView(
                        authViewModel: authViewModel,
                        isShowingRegister: $isShowingRegister
                    )
                }
            }
        }
    }
}

#Preview {
    AuthRootView {
        Text("Main App")
    }
}
