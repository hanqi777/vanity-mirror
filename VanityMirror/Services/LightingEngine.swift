import Foundation

struct LightingAppearance: Equatable {
    let edgeTintHex: String
    let edgeOpacity: Double
}

protocol LightingEngineType {
    var activePreset: LightingPreset? { get }
    var intensity: Double { get }
    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance
    func deactivate()
}

final class LightingEngine: LightingEngineType {
    private(set) var activePreset: LightingPreset?
    private(set) var intensity = 0.0

    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance {
        self.activePreset = preset
        self.intensity = intensity
        return LightingAppearance(edgeTintHex: preset.tintHex, edgeOpacity: intensity)
    }

    func deactivate() {
        activePreset = nil
        intensity = 0
    }
}
