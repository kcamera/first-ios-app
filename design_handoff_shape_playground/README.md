# Handoff: Shape Playground — iOS App

## Overview

A tactile, fun SwiftUI app that lets users drag, pinch, twist, and tap geometric shapes on a dark space-themed canvas. Users can import a photo from their Photos Library to use as the fill texture of the shapes, then manipulate the shapes freely. A Share button exports the canvas as an image via the native iOS Share Sheet.

This is a first iOS project aimed at learning touch gesture handling, animation, and SwiftUI fundamentals through a fun, interactive experiment.

---

## About the Design Files

The files in this bundle (`Shape Playground.html`, `ios-frame.jsx`) are **design references created in HTML/React** — interactive prototypes showing intended look, feel, and behavior. They are **not production code to copy**. Your task is to **recreate these designs in SwiftUI** using Xcode. All gestures, animations, and interactions should be implemented natively using SwiftUI's gesture system and animation APIs — which will feel significantly better on real hardware than the web prototype.

---

## Fidelity

**High-fidelity.** This is a pixel-level reference. Colors, typography, blur effects, shape geometry, and interaction behavior should all be matched as closely as SwiftUI allows. The spring animation feel in particular should be tuned to match the bouncy-settle behavior visible in the prototype.

---

## Target Platform

- **Framework:** SwiftUI (not UIKit)
- **Minimum iOS:** iOS 16+ (for `PhotosPicker` from `PhotosUI`)
- **Xcode:** 15+
- **Orientation:** Portrait only

---

## Screens / Views

### 1. Main Playground Canvas

The entire app is one screen. No navigation.

**Layout:**
- Full-bleed dark background filling the safe area and beyond
- Three shapes freely positioned on the canvas (no grid, no snap)
- Toolbar pills anchored to the top, overlaid on the canvas
- Gesture hint bar near the bottom, auto-dismisses after 5 seconds

**Background:**
- Base color: `#060610` (near-black with blue tint)
- Radial gradient overlay: deep purple `#1a0a2e` at top-left fading to transparent
- Second radial gradient: dark blue `#0a0a1a` bottom-right
- 60 randomly placed small white dots (stars) with a gentle breathing opacity animation (`0.15` → `0.4`, period 2–5s, staggered delays)
- Two large soft radial "nebula" blobs — one purple-tinted top-left, one blue-tinted bottom-right — purely decorative, no interaction

**Colors:**
- Background base: `#060610`
- Purple nebula: `rgba(100, 20, 180, 0.18)`
- Blue nebula: `rgba(0, 100, 180, 0.15)`
- Star color: `white` at low opacity

---

### 2. Shapes

Three shapes are always present. Each has independent position, scale, and rotation state.

#### Shape 1 — Circle
- **Initial position:** roughly upper-left quadrant of canvas
- **Initial scale:** 1.1×
- **Initial rotation:** 0°
- **Size:** 130×130pt bounding box; circle radius 54pt
- **Default fill:** Linear gradient `#8b5cf6` → `#c4b5fd` (violet), top-left to bottom-right
- **Photo fill:** When a photo is imported, the circle clips the photo using `clipShape(Circle())`
- **Rim:** 1.5pt white stroke at 25% opacity
- **Shine:** Small white ellipse highlight at top-left interior, ~25% opacity

#### Shape 2 — Rounded Rectangle
- **Initial position:** roughly center of canvas
- **Initial scale:** 1.0×
- **Initial rotation:** 12°
- **Size:** 130×130pt bounding box; inset 10pt on all sides, corner radius 20pt
- **Default fill:** Linear gradient `#06b6d4` → `#67e8f9` (cyan)
- **Photo fill:** Photo clipped to `RoundedRectangle(cornerRadius: 20)`
- **Rim:** 1.5pt white stroke at 20% opacity
- **Shine:** Small white ellipse highlight top-left, ~15% opacity

#### Shape 3 — Organic Blob
- **Initial position:** roughly lower-left quadrant
- **Initial scale:** 1.15×
- **Initial rotation:** -8°
- **Size:** 130×130pt bounding box
- **Shape:** A closed bezier curve with 7 control points arranged in a circle at varying radii (organic, non-uniform). See `blobPath()` function in `Shape Playground.html` for exact math — the seed value `2.3` produces this specific blob outline.
- **Default fill:** Linear gradient `#f97316` → `#fed7aa` (orange)
- **Photo fill:** Photo clipped to the blob path
- **Rim / shine:** Same treatment as above

**All shapes share:**
- `drop-shadow` equivalent: `shadow(color: .black.opacity(0.5), radius: 18, x: 0, y: 6)`
- `willChange: transform` equivalent: use `.drawingGroup()` or ensure the shape view is isolated for performance
- Frosted glass overlay when no photo: semi-transparent white fill at 8% opacity layered over the gradient

---

## Gestures & Interactions

All three gestures must work **simultaneously** on each shape. Use `.simultaneousGesture()` in SwiftUI.

### Drag
- **Gesture:** `DragGesture(minimumDistance: 0)`
- **Behavior:** Shape follows finger. On release, apply spring settle animation.
- **Spring:** `Animation.spring(response: 0.45, dampingFraction: 0.72)` — bouncy but settles within ~0.8s
- **Constraint:** None — shapes can be dragged anywhere on canvas including off-screen edges

### Pinch to Scale
- **Gesture:** `MagnificationGesture()`
- **Behavior:** Shape scales from its center. Min scale `0.3×`, max scale `3.5×`.
- **Spring settle:** On gesture end, animate to final scale with same spring

### Rotate / Twist
- **Gesture:** `RotationGesture()`
- **Behavior:** Shape rotates around its center. No min/max constraint.
- **Spring settle:** On gesture end, animate to final rotation with same spring

### Tap — Ripple + Shadow Pop
- **Gesture:** `.onTapGesture(count: 1)`
- **Ripple effect:** A circle stroke that expands from tap location and fades out. Start radius ~15pt, end radius ~120pt. Duration 0.8s, ease-out. Border color matches the shape's lighter gradient color (e.g. `#c4b5fd` for circle).
- **Shadow pop:** On tap, briefly increase drop shadow to a large colored glow matching the shape's accent color. Return to normal shadow over 0.5s.
- **Implementation tip:** The ripple can be a `Circle()` with a `scaleEffect` and `opacity` animation triggered by a state boolean.

### Double-Tap — Flip
- **Gesture:** `.onTapGesture(count: 2)` — must be listed before the single-tap gesture in SwiftUI
- **Behavior:** Rotate the shape by 180° with a spring animation. The shape appears to flip.
- **Implementation:** Add 180° to the current rotation state variable, animate with `.spring()`

---

## Toolbar (Top Overlay)

Positioned at the top of the screen, overlaid on the canvas. Uses `ZStack` or `.overlay`.

**Title label:**
- Text: "Playground"
- Font: SF Pro Display, Bold, 20pt
- Color: white
- Position: top-left, aligned with safe area leading edge + 20pt padding
- Text shadow: `shadow(color: .black.opacity(0.7), radius: 8)`

**Photo Import Button:**
- Position: top-right, 20pt from safe area edge
- Size: 40×40pt circle
- Background: `rgba(255,255,255,0.12)` with `ultraThinMaterial` blur
- Border: 0.5pt white at 20% opacity
- Icon: SF Symbol `camera.fill` or `photo.fill`, white, 18pt
- Action: Opens `PhotosPicker` (from `PhotosUI` framework). On selection, decode the image and store as the shared photo fill applied to all shapes.

**Share Button:**
- Position: top-right, immediately left of photo button, 10pt gap
- Size: 40×40pt circle  
- Background: `rgba(120, 80, 255, 0.55)` with blur
- Border: 0.5pt `rgba(180,140,255,0.35)`
- Icon: SF Symbol `square.and.arrow.up`, white, 18pt
- Action: Renders the canvas to a `UIImage` using `ImageRenderer` (iOS 16+), then presents `ShareLink` or `UIActivityViewController`

---

## Gesture Hint Overlay

- Appears for the first 5 seconds after launch, then fades out with a 1s opacity animation
- Positioned near the bottom of the canvas (above home indicator safe area)
- Dark pill shape: `RoundedRectangle(cornerRadius: 18)`, `ultraThinMaterial` background, 0.5pt white border at 12% opacity
- Contains 3 labeled hint items side by side with 18pt gaps:
  - "✌️  Pinch & Twist"
  - "👆  Tap to pulse"  
  - "👆👆  Double-tap to flip"
- Label font: SF Pro, Regular, 10pt, white at 55% opacity
- Emoji: 18pt

---

## Toast Notifications

Short-lived feedback messages that appear, hold, then fade:
- Pill shape, centered horizontally, 60pt from bottom
- Background: `rgba(30,30,40,0.92)` + blur
- Font: SF Pro, Regular, 13pt, white
- Animation: slide up + fade in (0.15s), hold, slide up + fade out
- Triggers:
  - Photo imported → "📸 Photo applied to all shapes!"
  - Share tapped → "Capturing screenshot…" then "Shared! ✨" or "Saved to photos ✓"

---

## Photo Fill

- User taps camera button → `PhotosPicker` sheet appears
- User selects one photo
- Photo is decoded to `UIImage` / `Image`
- Applied as fill to **all three shapes simultaneously** using `ImagePaint` or by clipping an `Image` view to each shape's clip path
- Photo should be `.scaledToFill()` so it always covers the shape completely, cropping as needed
- Persists for the session (no need for on-disk persistence unless desired)

---

## Share / Export

- Tap share button → render the canvas `View` to a `UIImage` using `ImageRenderer`
- Present via `ShareLink(item: image)` for SwiftUI-native share sheet, or wrap `UIActivityViewController` in a `UIViewControllerRepresentable`
- Share sheet will offer AirDrop, Messages, Save to Photos, etc. — standard iOS behavior
- The canvas render should be at `@2x` or `@3x` scale for a crisp export

---

## Design Tokens

| Token | Value |
|---|---|
| Background | `#060610` |
| Violet gradient start | `#8b5cf6` |
| Violet gradient end | `#c4b5fd` |
| Cyan gradient start | `#06b6d4` |
| Cyan gradient end | `#67e8f9` |
| Orange gradient start | `#f97316` |
| Orange gradient end | `#fed7aa` |
| Share button bg | `rgba(120, 80, 255, 0.55)` |
| Shape size | 130×130pt |
| Shape drop shadow radius | 18pt |
| Shape drop shadow y-offset | 6pt |
| Corner radius (rect shape) | 20pt |
| Toolbar button size | 40×40pt |
| Toolbar button corner radius | 20pt (circle) |
| Spring response | 0.45s |
| Spring damping fraction | 0.72 |
| Gesture hint dismiss delay | 5 seconds |
| Toast display duration | 2.5 seconds |

---

## State Variables Needed

```swift
// Per-shape state (use a struct + array, or individual @State per shape)
struct ShapeItem: Identifiable {
    let id: Int
    let type: ShapeType  // .circle, .rect, .blob
    var position: CGSize
    var scale: CGFloat
    var rotation: Angle
    var blobSeed: Double  // for blob path generation, fixed per shape
}

enum ShapeType { case circle, rect, blob }

// App-level state
@State var shapes: [ShapeItem]
@State var photoImage: UIImage?       // nil = no photo, use gradient fill
@State var showingPhotoPicker: Bool
@State var isSharing: Bool
@State var toastMessage: String?
@State var showGestureHint: Bool      // true on launch, false after 5s

// Per-shape gesture state (track in gesture callbacks)
// dragOffset, currentScale, currentRotation — these feed into .offset(), .scaleEffect(), .rotationEffect()
```

---

## Blob Shape Math

The organic blob is a closed bezier path with 7 points. Implement as a custom SwiftUI `Shape`:

```swift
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
```

Use `seed: 2.3` for the blob shape shown in the design.

---

## Assets

No external image or icon assets are required. All icons use **SF Symbols** (built into iOS):
- Camera / photo import: `camera.fill`
- Share: `square.and.arrow.up`

Star field and nebula glows are drawn in code (no images needed).

---

## Key SwiftUI APIs to Use

| Feature | API |
|---|---|
| Simultaneous gestures | `.simultaneousGesture()` |
| Spring animation | `Animation.spring(response:dampingFraction:)` |
| Photo picker | `PhotosPicker` from `import PhotosUI` |
| Canvas export | `ImageRenderer` from SwiftUI (iOS 16+) |
| Share sheet | `ShareLink` or `UIActivityViewController` |
| Blur / material | `.background(.ultraThinMaterial)` |
| Custom shape | `struct MyShape: Shape { func path(in:) }` |
| Clip to shape | `.clipShape(Circle())` / `.clipShape(BlobShape(...))` |
| Drop shadow | `.shadow(color:radius:x:y:)` |

---

## Files in This Bundle

| File | Purpose |
|---|---|
| `Shape Playground.html` | Full interactive prototype — open in any browser to see and interact with the design |
| `ios-frame.jsx` | React component used by the prototype to render the iOS device frame (reference only) |
| `screenshots/playground_overview.png` | Screenshot of the design for quick visual reference |

---

## Suggested Build Order

1. Get a single `Circle()` dragging with `DragGesture` + spring animation
2. Add `MagnificationGesture` and `RotationGesture` simultaneously
3. Add tap → ripple effect
4. Add double-tap → 180° flip
5. Add the starfield background
6. Build `BlobShape` and `RoundedRectangle` variants
7. Wire up `PhotosPicker` → photo fill on all shapes
8. Add `ImageRenderer` export + `ShareLink`
9. Polish: toolbar glass pills, toast messages, gesture hint overlay
