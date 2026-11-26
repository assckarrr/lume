import SwiftUI

struct ContinueButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .foregroundStyle(.LD)
                .background(
                    Capsule()
                        .foregroundStyle(isEnabled ? .DL :.DL.opacity(0.5) )
                )
        }
        .disabled(!isEnabled)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}
