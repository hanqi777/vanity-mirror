import SwiftUI

struct MirrorViewportView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        ZStack {
            CameraPreviewView(previewLayer: viewModel.previewLayer)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            if viewModel.workspaceState.isFrozen {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(.white.opacity(0.6), lineWidth: 1)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3 / 4, contentMode: .fit)
        .background(Color.black.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}
