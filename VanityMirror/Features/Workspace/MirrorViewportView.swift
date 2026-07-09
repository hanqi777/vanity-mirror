import SwiftUI

struct MirrorViewportView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(spacing: 8) {
            cameraViewport

            HStack(spacing: 12) {
                Text("\(L10n.brightnessLevel) \(Int(viewModel.workspaceState.lightingIntensity * 100))%")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.82))

                Spacer(minLength: 0)

                Text(viewModel.workspaceState.isFrozen ? L10n.frozenBadge : L10n.mirrorMode)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 6)
        .accessibilityIdentifier("workspace.viewport")
    }

    private var cameraViewport: some View {
        GeometryReader { geometry in
            ZStack {
                CameraPreviewView(previewLayer: viewModel.previewLayer)
                    .opacity(viewModel.workspaceState.isFrozen ? 0.22 : 1)

                if let frozenFrameImage = viewModel.frozenFrameImage {
                    Image(decorative: frozenFrameImage, scale: 1, orientation: .up)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius), style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius), style: .continuous)
                .strokeBorder(
                    viewModel.workspaceState.isFrozen
                        ? .white.opacity(0.5)
                        : Color(hex: viewModel.workspaceState.activeLightingPreset.tintHex).opacity(max(0.24, viewModel.workspaceState.lightingIntensity * 0.9)),
                    lineWidth: viewModel.workspaceState.lightingIntensity > 0.02 ? 2 : 1
                )
        )
        .background(
            RoundedRectangle(cornerRadius: CGFloat(Theme.workspaceCornerRadius), style: .continuous)
                .fill(Color.black)
        )
        .shadow(color: Color(hex: viewModel.workspaceState.activeLightingPreset.tintHex).opacity(viewModel.workspaceState.lightingIntensity * 0.52), radius: 28, x: 0, y: 0)
        .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 8)
    }
}
