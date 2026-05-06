import SwiftUI
import PhotosUI

struct ContentView: View {
    @State private var shapes: [ShapeItem] = []
    @State private var photoImage: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var backgroundStyle: BackgroundStyle = .outerSpace
    @State private var toastMessage: String?
    @State private var showGestureHint = true
    @State private var canvasSize: CGSize = .zero
    @State private var showShareSheet = false
    @State private var shareImage: UIImage?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                BackgroundView(style: backgroundStyle)
                    .ignoresSafeArea()

                ForEach($shapes) { $shape in
                    ShapeView(item: $shape, photoImage: photoImage)
                }
                .ignoresSafeArea()

                VStack {
                    ToolbarView(
                        photoItem: $photoItem,
                        backgroundStyle: $backgroundStyle,
                        onShare: { captureAndShare(size: geo.size) }
                    )
                    Spacer()
                    GestureHintView(visible: showGestureHint)
                        .padding(.bottom, 20)
                }

                VStack {
                    Spacer()
                    ToastView(message: toastMessage)
                        .padding(.bottom, 60)
                        .animation(.spring(response: 0.3), value: toastMessage)
                }
            }
            .onAppear {
                canvasSize = geo.size
                if shapes.isEmpty {
                    shapes = ShapeItem.initialItems(in: geo.size)
                }
                Task {
                    try? await Task.sleep(for: .seconds(5))
                    showGestureHint = false
                }
            }
            .onChange(of: geo.size) { _, newSize in
                canvasSize = newSize
            }
        }
        .onChange(of: photoItem) { _, newItem in
            Task {
                guard let newItem,
                      let data = try? await newItem.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else { return }
                photoImage = image
                showToast("📸 Photo applied to all shapes!")
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareImage {
                ShareSheet(image: shareImage)
            }
        }
    }

    private func captureAndShare(size: CGSize) {
        showToast("Capturing screenshot…")

        let renderer = ImageRenderer(content:
            ZStack {
                BackgroundView(style: backgroundStyle)
                    .frame(width: size.width, height: size.height)
                ForEach(shapes) { shape in
                    ShapeView(item: .constant(shape), photoImage: photoImage)
                }
            }
            .frame(width: size.width, height: size.height)
        )
        renderer.scale = 3.0

        guard let image = renderer.uiImage else { return }
        shareImage = image
        showShareSheet = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showToast("Shared! ✨")
        }
    }

    private func showToast(_ message: String) {
        withAnimation { toastMessage = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { toastMessage = nil }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let image: UIImage

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView()
}
