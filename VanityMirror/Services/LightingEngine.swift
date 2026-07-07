import Foundation

struct LightingAppearance: Equatable {
    let edgeTintHex: String
    let edgeOpacity: Double
    let centerGlowOpacity: Double
    let showsLighting: Bool

    init(
        edgeTintHex: String,
        edgeOpacity: Double,
        centerGlowOpacity: Double = 0,
        showsLighting: Bool = false
    ) {
        self.edgeTintHex = edgeTintHex
        self.edgeOpacity = edgeOpacity
        self.centerGlowOpacity = centerGlowOpacity
        self.showsLighting = showsLighting
    }

    static let inactive = LightingAppearance(
        edgeTintHex: LightingPreset.releaseOneCatalog[0].tintHex,
        edgeOpacity: 0,
        centerGlowOpacity: 0,
        showsLighting: false
    )
}

protocol LightingEngineType {
    var activePreset: LightingPreset? { get }
    var intensity: Double { get }
    var currentAppearance: LightingAppearance { get }
    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance
    func deactivate()
}

final class LightingEngine: LightingEngineType {
    private(set) var activePreset: LightingPreset?
    private(set) var intensity = 0.0
    private(set) var currentAppearance = LightingAppearance.inactive

    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance {
        let clampedIntensity = min(max(intensity, 0), 1)
        self.activePreset = preset
        self.intensity = clampedIntensity
        currentAppearance = LightingAppearance(
            edgeTintHex: preset.tintHex,
            edgeOpacity: clampedIntensity * 0.72,
            centerGlowOpacity: clampedIntensity * 0.26,
            showsLighting: clampedIntensity > 0.01
        )
        return currentAppearance
    }

    func deactivate() {
        activePreset = nil
        intensity = 0
        currentAppearance = .inactive
    }
}
