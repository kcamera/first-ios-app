import SwiftUI

struct GestureHintView: View {
    let visible: Bool

    var body: some View {
        HStack(spacing: 18) {
            hintItem(emoji: "✌️", label: "Pinch & Twist")
            hintItem(emoji: "👆", label: "Tap to pulse")
            hintItem(emoji: "👆👆", label: "Double-tap to flip")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
        .opacity(visible ? 1 : 0)
        .animation(.easeOut(duration: 1), value: visible)
    }

    private func hintItem(emoji: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(emoji).font(.system(size: 18))
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.55))
        }
    }
}
