struct MirrorWorkspaceState: Equatable, Codable {
    var zoomPreset: ZoomPreset = .minusTwo
    var zoomValue: Double = Double(ZoomPreset.minusTwo.rawValue)
    var activeLightingPreset: LightingPreset = LightingPreset.releaseOneCatalog[0]
    var lightingIntensity: Double = 0
    var isFrozen: Bool = false
    var markup: [FrozenMarkup] = []

    init() {}

    private enum CodingKeys: String, CodingKey {
        case zoomPreset
        case zoomValue
        case activeLightingPreset
        case lightingIntensity
        case isFrozen
        case markup
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        zoomPreset = try container.decodeIfPresent(ZoomPreset.self, forKey: .zoomPreset) ?? .minusTwo
        zoomValue = try container.decodeIfPresent(Double.self, forKey: .zoomValue) ?? Double(zoomPreset.rawValue)
        activeLightingPreset = try container.decodeIfPresent(LightingPreset.self, forKey: .activeLightingPreset) ?? LightingPreset.releaseOneCatalog[0]
        lightingIntensity = try container.decodeIfPresent(Double.self, forKey: .lightingIntensity) ?? 0
        isFrozen = try container.decodeIfPresent(Bool.self, forKey: .isFrozen) ?? false
        markup = try container.decodeIfPresent([FrozenMarkup].self, forKey: .markup) ?? []
    }
}
