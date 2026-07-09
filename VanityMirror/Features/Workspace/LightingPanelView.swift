import SwiftUI

struct LightingPanelView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(L10n.lightingColor)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)

                Spacer()

                Text(viewModel.workspaceState.activeLightingPreset.name)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.78))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LightingPreset.releaseOneCatalog) { preset in
                        LightingSwatchButton(
                            preset: preset,
                            isSelected: viewModel.workspaceState.activeLightingPreset.id == preset.id,
                            action: { viewModel.applyLightingPreset(preset) }
                        )
                    }
                }
                .padding(.horizontal, 2)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(L10n.lightingBrightness)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.92))

                    Spacer()

                    Text("\(Int(viewModel.workspaceState.lightingIntensity * 100))%")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Theme.subduedTextColor)
                }

                Slider(
                    value: Binding(
                        get: { viewModel.workspaceState.lightingIntensity },
                        set: { viewModel.updateLightingIntensity($0) }
                    ),
                    in: 0...1
                )
                .tint(Color(hex: viewModel.workspaceState.activeLightingPreset.tintHex))

                HStack {
                    Text(L10n.soft)
                    Spacer()
                    Text(L10n.crisp)
                }
                .font(.caption2)
                .foregroundStyle(Theme.subduedTextColor)
            }
        }
        .padding(.horizontal, 2)
        .scaleEffect(0.9, anchor: .bottom)
    }
}

private struct LightingSwatchButton: View {
    let preset: LightingPreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: preset.tintHex))
                    .frame(width: 28, height: 28)
                    .overlay(
                        Circle()
                            .strokeBorder(.white.opacity(0.18), lineWidth: 1)
                    )

                if isSelected {
                    Circle()
                        .strokeBorder(.white, lineWidth: 2.5)
                        .frame(width: 36, height: 36)
                }
            }
            .frame(width: 40, height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(preset.name)
    }
}
