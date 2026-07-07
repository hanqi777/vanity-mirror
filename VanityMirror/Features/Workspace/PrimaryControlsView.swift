import SwiftUI

struct PrimaryControlsView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        HStack(spacing: 12) {
            ForEach(ZoomPreset.allCases, id: \.rawValue) { preset in
                Button(preset.label) {
                    viewModel.selectZoom(preset)
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel.workspaceState.zoomPreset == preset ? .accentColor : .gray)
            }

            Spacer()

            Button(viewModel.workspaceState.isFrozen ? "Unfreeze" : "Freeze") {
                Task {
                    await viewModel.toggleFreeze()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
