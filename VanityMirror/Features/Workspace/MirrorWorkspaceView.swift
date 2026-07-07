import SwiftUI

struct MirrorWorkspaceView: View {
    @StateObject private var viewModel: MirrorWorkspaceViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var isShowingSettings = false

    init(viewModel: MirrorWorkspaceViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.cameraAuthorizationState == .denied || viewModel.cameraAuthorizationState == .restricted {
                CameraPermissionView(openSystemSettings: viewModel.openSystemSettings)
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
        .onChange(of: scenePhase) { _, newPhase in
            viewModel.handleScenePhaseChange(newPhase)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("设置") {
                    isShowingSettings = true
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsSheetView(
                defaultZoomPreset: Binding(
                    get: { viewModel.workspaceState.zoomPreset },
                    set: { viewModel.selectZoom($0) }
                ),
                defaultLightingPreset: Binding(
                    get: { viewModel.workspaceState.activeLightingPreset },
                    set: { viewModel.selectLightingPreset($0) }
                ),
                remembersLastWorkspaceState: Binding(
                    get: { viewModel.remembersLastWorkspaceState },
                    set: { viewModel.setRemembersLastWorkspaceState($0) }
                )
            )
        }
    }
}
