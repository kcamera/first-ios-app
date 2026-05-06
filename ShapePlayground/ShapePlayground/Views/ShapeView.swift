import SwiftUI

private let baseSize: CGFloat = 130
private let minScale: CGFloat = 0.5
private let maxScale: CGFloat = 3.5
private let settleSpring = Animation.spring(response: 0.45, dampingFraction: 0.72)

struct ShapeView: View {
    @Binding var item: ShapeItem
    let photoImage: UIImage?

    @GestureState private var dragOffset: CGSize = .zero
    @State private var liveScale: CGFloat = 1.0
    @State private var liveRotation: Angle = .zero

    @State private var rippleID = 0
    @State private var shadowGlow = false

    private var clampedScale: CGFloat {
        let s = item.scale * liveScale
        guard s.isFinite else { return minScale }
        return min(maxScale, max(minScale, s))
    }

    private var displaySize: CGFloat {
        baseSize * clampedScale
    }

    private var accentColor: Color {
        switch item.type {
        case .circle: return Color(hex: "#c4b5fd")
        case .rect:   return Color(hex: "#67e8f9")
        case .blob:   return Color(hex: "#fed7aa")
        }
    }

    var body: some View {
        ZStack {
            RippleEffect(color: accentColor, size: displaySize)
                .id(rippleID)

            shapeContent
                .frame(width: displaySize, height: displaySize)
                .shadow(
                    color: shadowGlow ? accentColor.opacity(0.7) : .black.opacity(0.5),
                    radius: shadowGlow ? 30 : 18,
                    x: 0, y: shadowGlow ? 0 : 6
                )
        }
        .rotationEffect(item.rotation + liveRotation)
        .position(
            x: item.position.width + dragOffset.width,
            y: item.position.height + dragOffset.height
        )
        .onTapGesture(count: 2) {
            withAnimation(settleSpring) {
                item.rotation += .degrees(180)
            }
        }
        .onTapGesture(count: 1) {
            rippleID += 1
            withAnimation(.easeOut(duration: 0.5)) {
                shadowGlow = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.15)) {
                shadowGlow = false
            }
        }
        .simultaneousGesture(dragGesture)
        .simultaneousGesture(magnifyGesture)
        .simultaneousGesture(rotateGesture)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 3)
            .updating($dragOffset) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                let predicted = value.predictedEndTranslation
                item.position.width += value.translation.width
                item.position.height += value.translation.height
                let momentumX = predicted.width - value.translation.width
                let momentumY = predicted.height - value.translation.height
                withAnimation(settleSpring) {
                    item.position.width += momentumX
                    item.position.height += momentumY
                }
            }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                guard value.magnification.isFinite, value.magnification > 0 else { return }
                let floor = minScale / max(item.scale, 0.01)
                let ceiling = maxScale / max(item.scale, 0.01)
                liveScale = min(ceiling, max(floor, value.magnification))
            }
            .onEnded { _ in
                item.scale = clampedScale
                liveScale = 1.0
            }
    }

    private var rotateGesture: some Gesture {
        RotateGesture()
            .onChanged { value in
                guard value.rotation.radians.isFinite else {
                    if liveRotation != .zero {
                        item.rotation += liveRotation
                        liveRotation = .zero
                    }
                    return
                }
                liveRotation = value.rotation
            }
            .onEnded { _ in
                if liveRotation.radians.isFinite {
                    item.rotation += liveRotation
                }
                liveRotation = .zero
            }
    }

    @ViewBuilder
    private var shapeContent: some View {
        if let photo = photoImage {
            photoFill(photo)
        } else {
            gradientFill
        }
    }

    @ViewBuilder
    private func photoFill(_ photo: UIImage) -> some View {
        switch item.type {
        case .circle:
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: displaySize, height: displaySize)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.5))

        case .rect:
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: displaySize, height: displaySize)
                .clipShape(RoundedRectangle(cornerRadius: 20 * clampedScale))
                .overlay(RoundedRectangle(cornerRadius: 20 * clampedScale).stroke(Color.white.opacity(0.20), lineWidth: 1.5))

        case .blob:
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: displaySize, height: displaySize)
                .clipShape(BlobShape(seed: item.blobSeed))
                .overlay(BlobShape(seed: item.blobSeed).stroke(Color.white.opacity(0.20), lineWidth: 1.5))
        }
    }

    @ViewBuilder
    private var gradientFill: some View {
        let gradient = LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let shineOffset = -20 * clampedScale
        let shineW = 30 * clampedScale
        let shineH = 18 * clampedScale

        switch item.type {
        case .circle:
            ZStack {
                Circle().fill(gradient)
                Circle().fill(Color.white.opacity(0.08))
                Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.5)
                Ellipse()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: shineW, height: shineH)
                    .offset(x: shineOffset, y: shineOffset)
            }

        case .rect:
            let cr = 20 * clampedScale
            ZStack {
                RoundedRectangle(cornerRadius: cr).fill(gradient)
                RoundedRectangle(cornerRadius: cr).fill(Color.white.opacity(0.08))
                RoundedRectangle(cornerRadius: cr).stroke(Color.white.opacity(0.20), lineWidth: 1.5)
                Ellipse()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: shineW, height: shineH)
                    .offset(x: shineOffset, y: shineOffset)
            }

        case .blob:
            ZStack {
                BlobShape(seed: item.blobSeed).fill(gradient)
                BlobShape(seed: item.blobSeed).fill(Color.white.opacity(0.08))
                BlobShape(seed: item.blobSeed).stroke(Color.white.opacity(0.20), lineWidth: 1.5)
                Ellipse()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: shineW, height: shineH)
                    .offset(x: shineOffset, y: shineOffset)
            }
        }
    }

    private var gradientColors: [Color] {
        switch item.type {
        case .circle: return [Color(hex: "#8b5cf6"), Color(hex: "#c4b5fd")]
        case .rect:   return [Color(hex: "#06b6d4"), Color(hex: "#67e8f9")]
        case .blob:   return [Color(hex: "#f97316"), Color(hex: "#fed7aa")]
        }
    }
}

private struct RippleEffect: View {
    let color: Color
    let size: CGFloat
    @State private var animate = false

    var body: some View {
        Circle()
            .stroke(color, lineWidth: 1.5)
            .frame(width: size, height: size)
            .scaleEffect(animate ? 2.4 : 0.3)
            .opacity(animate ? 0 : 0.8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) {
                    animate = true
                }
            }
    }
}
