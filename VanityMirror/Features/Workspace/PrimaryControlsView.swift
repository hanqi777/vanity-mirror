import SwiftUI

struct PrimaryControlsView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    zoomButtons
                }

                VStack(spacing: 10) {
                    zoomButtons
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    utilityButtons
                }

                VStack(spacing: 10) {
                    utilityButtons
                }
            }
        }
    }

    @ViewBuilder
    private var zoomButtons: some View {
        ForEach(ZoomPreset.allCases, id: \.rawValue) { preset in
            Button(preset.label) {
                viewModel.selectZoom(preset)
            }
            .accessibilityIdentifier("workspace.zoom.\(preset.label)")
            .buttonStyle(.borderedProminent)
            .tint(viewModel.workspaceState.zoomPreset == preset ? .white : .white.opacity(0.18))
            .foregroundStyle(viewModel.workspaceState.zoomPreset == preset ? .black : .white)
            .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))
        }
    }

    @ViewBuilder
    private var utilityButtons: some View {
        Button("补光") {
            viewModel.toggleLightingPanel()
        }
        .accessibilityIdentifier("workspace.lighting.button")
        .buttonStyle(.bordered)
        .tint(viewModel.isLightingPanelVisible || viewModel.workspaceState.lightingIntensity > 0 ? .yellow : .white)
        .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))

        Button(viewModel.workspaceState.isFrozen ? "解冻" : "冻结") {
            Task {
                await viewModel.toggleFreeze()
            }
        }
        .accessibilityIdentifier("workspace.freeze.button")
        .accessibilityLabel("冻结")
        .buttonStyle(.borderedProminent)
        .tint(viewModel.workspaceState.isFrozen ? .red : .white)
        .foregroundStyle(viewModel.workspaceState.isFrozen ? .white : .black)
        .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))
    }
}
