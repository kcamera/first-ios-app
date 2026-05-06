import SwiftUI

private struct Star: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let animDelay: Double
    let animDuration: Double
}

private func makeStars(count: Int, seed: UInt64 = 42) -> [Star] {
    var rng = SeededRNG(seed: seed)
    return (0..<count).map { i in
        Star(
            id: i,
            x: rng.next(),
            y: rng.next(),
            size: CGFloat(rng.next()) * 1.5 + 0.8,
            animDelay: Double(rng.next()) * 4,
            animDuration: Double(rng.next()) * 3 + 2
        )
    }
}

private struct SeededRNG {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> CGFloat {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat((state >> 33)) / CGFloat(UInt32.max)
    }
}

private let stars = makeStars(count: 60)

struct OuterSpaceBackground: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(hex: "#060610")

                RadialGradient(
                    colors: [Color(hex: "#1a0a2e").opacity(0.7), .clear],
                    center: UnitPoint(x: 0.1, y: 0.05),
                    startRadius: 0,
                    endRadius: geo.size.width * 0.9
                )

                RadialGradient(
                    colors: [Color(hex: "#0a0a1a").opacity(0.6), .clear],
                    center: UnitPoint(x: 0.95, y: 0.92),
                    startRadius: 0,
                    endRadius: geo.size.width * 0.8
                )

                ForEach(stars) { star in
                    StarView(star: star, canvasSize: geo.size)
                }
            }
        }
        .ignoresSafeArea()
    }
}

private struct StarView: View {
    let star: Star
    let canvasSize: CGSize
    @State private var opacity: Double = 0.15

    var body: some View {
        Circle()
            .fill(Color.white.opacity(opacity))
            .frame(width: star.size, height: star.size)
            .position(
                x: star.x * canvasSize.width,
                y: star.y * canvasSize.height
            )
            .onAppear {
                withAnimation(
                    Animation
                        .easeInOut(duration: star.animDuration)
                        .repeatForever(autoreverses: true)
                        .delay(star.animDelay)
                ) {
                    opacity = 0.4
                }
            }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
