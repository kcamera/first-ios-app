import SwiftUI

enum ShapeType {
    case circle, rect, blob
}

struct ShapeItem: Identifiable {
    let id: Int
    let type: ShapeType
    var position: CGSize
    var scale: CGFloat
    var rotation: Angle
    let blobSeed: Double

    static func initialItems(in size: CGSize) -> [ShapeItem] {
        let w = size.width, h = size.height
        return [
            ShapeItem(id: 0, type: .circle,
                      position: CGSize(width: w * 0.25, height: h * 0.22),
                      scale: 1.1, rotation: .zero, blobSeed: 0),
            ShapeItem(id: 1, type: .rect,
                      position: CGSize(width: w * 0.62, height: h * 0.40),
                      scale: 1.0, rotation: .degrees(12), blobSeed: 0),
            ShapeItem(id: 2, type: .blob,
                      position: CGSize(width: w * 0.28, height: h * 0.56),
                      scale: 1.15, rotation: .degrees(-8), blobSeed: 2.3),
        ]
    }
}
