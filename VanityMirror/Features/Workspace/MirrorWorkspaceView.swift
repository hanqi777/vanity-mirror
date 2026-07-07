import SwiftUI

struct MirrorWorkspaceView: View {
    @StateObject private var viewModel: MirrorWorkspaceViewModel

    init(viewModel: MirrorWorkspaceViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.cameraAuthorizationState == .denied || viewModel.cameraAuthorizationState == .restricted {
                CameraPermissionView()
            } else {
                MirrorViewportView(viewModel: viewModel)
                PrimaryControlsView(viewModel: viewModel)
                if viewModel.workspaceState.isFrozen {
                    FrozenMarkupPanelView(viewModel: viewModel)
                } else {
                    LightingPanelView(viewModel: viewModel)
                }
            }
        }
        .padding()
        .task {
            viewModel.onAppear()
        }
    }
}
