import SwiftUI
import PhotosUI

struct ToolbarView: View {
    @Binding var photoItem: PhotosPickerItem?
    @Binding var backgroundStyle: BackgroundStyle
    let onShare: () -> Void

    var body: some View {
        HStack {
            Text("Playground")
                .font(.system(size: 20, weight: .bold, design: .default))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.7), radius: 8)

            Spacer()

            HStack(spacing: 10) {
                backgroundMenu
                photoButton
                shareButton
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var backgroundMenu: some View {
        Menu {
            ForEach(BackgroundStyle.allCases) { style in
                Button {
                    backgroundStyle = style
                } label: {
                    if backgroundStyle == style {
                        Label(style.rawValue, systemImage: "checkmark")
                    } else {
                        Text(style.rawValue)
                    }
                }
            }
        } label: {
            toolbarButton(systemImage: "sparkles")
        }
    }

    private var photoButton: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            toolbarButton(systemImage: "photo.fill")
        }
    }

    private var shareButton: some View {
        Button(action: onShare) {
            toolbarButton(systemImage: "square.and.arrow.up", tint: Color(hex: "#7850ff").opacity(0.55))
        }
    }

    private func toolbarButton(systemImage: String, tint: Color = Color.white.opacity(0.12)) -> some View {
        ZStack {
            Circle()
                .fill(tint)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 0.5))
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(width: 40, height: 40)
    }
}
