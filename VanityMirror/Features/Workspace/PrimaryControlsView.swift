import SwiftUI

struct PrimaryControlsView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel
    private let orderedPresets = ZoomPreset.allCases

    var body: some View {
        VStack(spacing: 6) {
            zoomRail

            HStack(spacing: 12) {
                lightingToggleButton
                freezeButton
            }
        }
    }

    private var zoomRail: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(L10n.zoom)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)

                Spacer()

                Text(formattedZoomValue)
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.white.opacity(0.82))
            }

            GeometryReader { geometry in
                let width = max(geometry.size.width, 1)
                let knobSize: CGFloat = 14
                let minX = knobSize / 2
                let maxX = width - knobSize / 2
                let selectedX = positionX(width: width, knobSize: knobSize)
                let railY: CGFloat = 12

                ZStack {
                    Capsule()
                        .fill(Color.white.opacity(0.14))
                        .frame(height: 6)
                        .position(x: width / 2, y: railY)

                    HStack {
                        Capsule()
                            .fill(.white.opacity(0.92))
                            .frame(width: max(selectedX, minX), height: 6)
                        Spacer(minLength: 0)
                    }
                    .position(x: width / 2, y: railY)

                    Circle()
                        .fill(.white)
                        .frame(width: knobSize, height: knobSize)
                        .shadow(color: .black.opacity(0.16), radius: 8, x: 0, y: 4)
                        .overlay(
                            Circle()
                                .strokeBorder(.black.opacity(0.08), lineWidth: 1)
                        )
                        .position(x: selectedX, y: railY)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let clamped = min(max(value.location.x, minX), maxX)
                                    viewModel.updateZoomSlider(sliderValue(for: clamped, width: width, knobSize: knobSize))
                                }
                                .onEnded { _ in
                                    viewModel.finalizeZoomSlider()
                                }
                        )
                }
            }
            .frame(height: 24)
            .accessibilityIdentifier("workspace.zoom.rail")

            HStack {
                Text("1x")
                Spacer()
                Text("10x")
            }
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white.opacity(0.74))
        }
        .padding(.horizontal, 4)
    }

    private var lightingToggleButton: some View {
        Button {
            viewModel.toggleLightingPanel()
        } label: {
            HStack(spacing: 10) {
                Circle()
                    .fill(Color(hex: viewModel.workspaceState.activeLightingPreset.tintHex))
                    .frame(width: 10, height: 10)

                Text(L10n.lightMode)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(viewModel.isLightingPanelVisible ? 0.18 : 0.10))
            )
        }
        .accessibilityIdentifier("workspace.lighting.button")
        .buttonStyle(.plain)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var freezeButton: some View {
        Button(viewModel.workspaceState.isFrozen ? L10n.live : L10n.freeze) {
            Task {
                await viewModel.toggleFreeze()
            }
        }
        .accessibilityIdentifier("workspace.freeze.button")
        .accessibilityLabel(viewModel.workspaceState.isFrozen ? L10n.restoreLivePreview : L10n.freezePreview)
        .buttonStyle(.plain)
        .font(.caption.weight(.semibold))
        .foregroundStyle(viewModel.workspaceState.isFrozen ? .white : .black)
        .frame(maxWidth: .infinity, minHeight: 40)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(viewModel.workspaceState.isFrozen ? Color(hex: "#FF698D") : .white)
        )
    }

    private func positionX(width: CGFloat, knobSize: CGFloat) -> CGFloat {
        let progress = CGFloat(viewModel.zoomSliderValue - Double(ZoomPreset.minusTwo.rawValue)) / CGFloat(ZoomPreset.two.rawValue - ZoomPreset.minusTwo.rawValue)
        return knobSize / 2 + progress * (width - knobSize)
    }

    private func sliderValue(for x: CGFloat, width: CGFloat, knobSize: CGFloat) -> Double {
        let usableWidth = max(width - knobSize, 1)
        let progress = min(max((x - knobSize / 2) / usableWidth, 0), 1)
        return Double(ZoomPreset.minusTwo.rawValue) + Double(progress) * Double(ZoomPreset.two.rawValue - ZoomPreset.minusTwo.rawValue)
    }

    private var formattedZoomValue: String {
        let display = ZoomPreset.displayZoom(forSliderValue: viewModel.zoomSliderValue)
        let rounded = (display * 10).rounded() / 10
        return rounded == floor(rounded) ? String(format: "%.0fx", rounded) : String(format: "%.1fx", rounded)
    }
}
