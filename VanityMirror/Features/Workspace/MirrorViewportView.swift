import SwiftUI

struct MirrorViewportView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                CameraPreviewView(previewLayer: viewModel.previewLayer)
                    .opacity(viewModel.workspaceState.isFrozen ? 0.25 : 1)

                if let frozenFrameImage = viewModel.frozenFrameImage {
                    Image(decorative: frozenFrameImage, scale: 1, orientation: .upMirrored)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }

                if viewModel.lightingAppearance.showsLighting {
                    LightingOverlayView(appearance: viewModel.lightingAppearance)
                }

                FrozenMarkupOverlayView(markup: viewModel.workspaceState.markup)

                if viewModel.workspaceState.isFrozen {
                    RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius))
                        .strokeBorder(.white.opacity(0.65), lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { location in
                guard viewModel.workspaceState.isFrozen else { return }
                let width = max(geometry.size.width, 1)
                let height = max(geometry.size.height, 1)
                let normalizedX = min(max(location.x / width, 0), 1)
                let normalizedY = min(max(location.y / height, 0), 1)
                viewModel.addPointMarkup(x: normalizedX, y: normalizedY)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3 / 4, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius), style: .continuous))
        .background(Color.black, in: RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius), style: .continuous))
        .accessibilityIdentifier("workspace.viewport")
        .overlay(alignment: .topLeading) {
            if viewModel.workspaceState.isFrozen {
                Text("已冻结")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.5), in: Capsule())
                    .padding(14)
                    .accessibilityIdentifier("workspace.frozen.badge")
            }
        }
    }
}

private struct LightingOverlayView: View {
    let appearance: LightingAppearance

    var body: some View {
        GeometryReader { geometry in
            let tint = Color(hex: appearance.edgeTintHex)

            ZStack {
                LinearGradient(
                    colors: [tint.opacity(appearance.edgeOpacity), .clear, tint.opacity(appearance.edgeOpacity)],
                    startPoint: .leading,
                    endPoint: .trailing
                )

                RadialGradient(
                    colors: [tint.opacity(appearance.centerGlowOpacity), .clear],
                    center: .center,
                    startRadius: 12,
                    endRadius: min(geometry.size.width, geometry.size.height) * 0.55
                )
            }
        }
        .allowsHitTesting(false)
        .blendMode(.screen)
    }
}

private struct FrozenMarkupOverlayView: View {
    let markup: [FrozenMarkup]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(markup) { item in
                    switch item.tool {
                    case .point:
                        Circle()
                            .fill(.white)
                            .frame(width: 12, height: 12)
                            .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 1)
                            .position(position(for: item, in: geometry.size))
                    case .shortLabel(let text):
                        Text(text)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.92), in: Capsule())
                            .position(position(for: item, in: geometry.size))
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func position(for item: FrozenMarkup, in size: CGSize) -> CGPoint {
        CGPoint(x: item.normalizedX * size.width, y: item.normalizedY * size.height)
    }
}

private extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        self.init(red: red, green: green, blue: blue)
    }
}
