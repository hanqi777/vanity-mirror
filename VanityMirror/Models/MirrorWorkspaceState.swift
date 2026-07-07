struct MirrorWorkspaceState: Equatable {
    var zoomPreset: ZoomPreset = .twoX
    var activeLightingPreset: LightingPreset = LightingPreset.releaseOneCatalog[0]
    var lightingIntensity: Double = 0
    var isFrozen: Bool = false
    var markup: [FrozenMarkup] = []
}
