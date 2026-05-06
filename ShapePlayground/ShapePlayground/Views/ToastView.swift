import SwiftUI

struct ToastView: View {
    let message: String?

    var body: some View {
        if let message {
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(red: 30/255, green: 30/255, blue: 40/255).opacity(0.92))
                .background(.ultraThinMaterial, in: Capsule())
                .clipShape(Capsule())
                .transition(.asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity),
                    removal: .move(edge: .bottom).combined(with: .opacity)
                ))
        }
    }
}
