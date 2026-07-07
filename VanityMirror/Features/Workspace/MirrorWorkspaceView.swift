import SwiftUI

struct MirrorWorkspaceView: View {
    @StateObject private var viewModel: MirrorWorkspaceViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var isShowingSettings = false

    init(viewModel: MirrorWorkspaceViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if showsCameraPermissionRecovery {
                        CameraPermissionView(openSystemSettings: viewModel.openSystemSettings)
                            .frame(minHeight: 320)
                    } else {
                        MirrorViewportView(viewModel: viewModel)
                        PrimaryControlsView(viewModel: viewModel)
                        if viewModel.isLightingPanelVisible {
                            LightingPanelView(viewModel: viewModel)
                        }
                        if viewModel.workspaceState.isFrozen {
                            FrozenMarkupPanelView(viewModel: viewModel)
                        }
                    }
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
                .padding()
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle("Vanity Mirror")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("设置") {
                        isShowingSettings = true
                    }
                    .accessibilityIdentifier("workspace.settings.button")
                }
            }
        }
        .task {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.handleScenePhaseChange(.background)
        }
        .onChange(of: scenePhase) { _, newPhase in
            viewModel.handleScenePhaseChange(newPhase)
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsSheetView(
                defaultZoomPreset: Binding(
                    get: { viewModel.defaultZoomPreset },
                    set: { viewModel.setDefaultZoomPreset($0) }
                ),
                defaultLightingPreset: Binding(
                    get: { viewModel.defaultLightingPreset },
                    set: { viewModel.setDefaultLightingPreset($0) }
                ),
                remembersLastWorkspaceState: Binding(
                    get: { viewModel.remembersLastWorkspaceState },
                    set: { viewModel.setRemembersLastWorkspaceState($0) }
                )
            )
        }
    }

    private var showsCameraPermissionRecovery: Bool {
        ProcessInfo.processInfo.arguments.contains("-cameraPermissionDenied")
            || viewModel.cameraAuthorizationState == .denied
            || viewModel.cameraAuthorizationState == .restricted
    }
}
