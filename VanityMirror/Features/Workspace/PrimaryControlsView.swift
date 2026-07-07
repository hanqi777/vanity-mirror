import SwiftUI

struct PrimaryControlsView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach(ZoomPreset.allCases, id: \.rawValue) { preset in
                    Button(preset.label) {
                        viewModel.selectZoom(preset)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(viewModel.workspaceState.zoomPreset == preset ? .white : .white.opacity(0.18))
                    .foregroundStyle(viewModel.workspaceState.zoomPreset == preset ? .black : .white)
                    .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))
                }
            }

            HStack(spacing: 12) {
                Button("补光") {
                    viewModel.toggleLightingPanel()
                }
                .buttonStyle(.bordered)
                .tint(viewModel.isLightingPanelVisible || viewModel.workspaceState.lightingIntensity > 0 ? .yellow : .white)
                .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))

                Button(viewModel.workspaceState.isFrozen ? "解冻" : "冻结") {
                    Task {
                        await viewModel.toggleFreeze()
                    }
                }
                .accessibilityLabel("冻结")
                .buttonStyle(.borderedProminent)
                .tint(viewModel.workspaceState.isFrozen ? .red : .white)
                .foregroundStyle(viewModel.workspaceState.isFrozen ? .white : .black)
                .frame(maxWidth: .infinity, minHeight: CGFloat(Theme.primaryControlHeight))
            }
        }
    }
}
