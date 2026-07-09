struct LightingPreset: Identifiable, Equatable, Codable {
    let id: String
    let tintHex: String

    var name: String {
        switch id {
        case "natural":
            return L10n.lightingPresetNatural
        case "warm-apricot":
            return L10n.lightingPresetWarmApricot
        case "cool-porcelain":
            return L10n.lightingPresetCoolPorcelain
        case "pink-mist":
            return L10n.lightingPresetPinkMist
        case "night-bright":
            return L10n.lightingPresetNightBright
        default:
            return id
        }
    }

    static let releaseOneCatalog: [LightingPreset] = [
        .init(id: "natural", tintHex: "#F6F8FF"),
        .init(id: "warm-apricot", tintHex: "#FFD7B8"),
        .init(id: "cool-porcelain", tintHex: "#EAF4FF"),
        .init(id: "pink-mist", tintHex: "#F7D2E0"),
        .init(id: "night-bright", tintHex: "#FFF4CC")
    ]
}
