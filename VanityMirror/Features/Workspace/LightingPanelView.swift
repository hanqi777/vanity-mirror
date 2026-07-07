import SwiftUI

struct LightingPanelView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Lighting")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LightingPreset.releaseOneCatalog) { preset in
                        Button(preset.name) {
                            viewModel.selectLightingPreset(preset)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }

            Slider(
                value: Binding(
                    get: { viewModel.workspaceState.lightingIntensity },
                    set: { viewModel.updateLightingIntensity($0) }
                ),
                in: 0...1
            )
        }
    }
}
