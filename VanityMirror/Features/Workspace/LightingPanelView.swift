import SwiftUI

struct LightingPanelView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("补光预设")
                    .font(.headline)
                Spacer()
                if viewModel.workspaceState.lightingIntensity > 0 {
                    Button("关闭") {
                        viewModel.clearLighting()
                    }
                    .buttonStyle(.bordered)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(LightingPreset.releaseOneCatalog) { preset in
                        LightingPresetButton(
                            preset: preset,
                            isSelected: viewModel.workspaceState.activeLightingPreset.id == preset.id,
                            action: { viewModel.applyLightingPreset(preset) }
                        )
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("亮度")
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(viewModel.workspaceState.lightingIntensity * 100))%")
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.secondary)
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
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct LightingPresetButton: View {
    let preset: LightingPreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Circle()
                    .fill(swatchColor)
                    .frame(width: 18, height: 18)

                Text(preset.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
            }
            .frame(width: 116, height: 74, alignment: .leading)
            .padding(10)
            .background(cardFill)
            .overlay(cardStroke)
        }
        .buttonStyle(.plain)
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(isSelected ? Color.primary.opacity(0.1) : Color.secondary.opacity(0.08))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .stroke(isSelected ? Color.primary.opacity(0.3) : Color.clear, lineWidth: 1)
    }

    private var swatchColor: Color {
        let sanitized = preset.tintHex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        return Color(red: red, green: green, blue: blue)
    }
}
