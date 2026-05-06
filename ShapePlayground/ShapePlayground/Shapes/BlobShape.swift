import SwiftUI

struct BlobShape: Shape {
    var seed: Double

    func path(in rect: CGRect) -> Path {
        let cx = rect.midX, cy = rect.midY
        let r = min(rect.width, rect.height) / 2 - 2
        let pts = 7
        var coords: [(CGFloat, CGFloat)] = []

        for i in 0..<pts {
            let angle = (Double(i) / Double(pts)) * .pi * 2 - .pi / 2
            let rs = r * (0.72 + 0.28 * sin(seed * 3.7 + Double(i) * 2.1))
            coords.append((cx + cos(angle) * rs, cy + sin(angle) * rs))
        }

        var path = Path()
        path.move(to: CGPoint(x: coords[0].0, y: coords[0].1))
        for i in 0..<pts {
            let c = coords[i], n = coords[(i + 1) % pts]
            let mx = (c.0 + n.0) / 2, my = (c.1 + n.1) / 2
            path.addQuadCurve(
                to: CGPoint(x: mx, y: my),
                control: CGPoint(x: c.0, y: c.1)
            )
        }
        path.closeSubpath()
        return path
    }
}
