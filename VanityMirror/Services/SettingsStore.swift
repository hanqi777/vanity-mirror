import Foundation

protocol SettingsStoreType {
    var defaultZoomPreset: ZoomPreset { get set }
    var defaultLightingPreset: LightingPreset { get set }
    var remembersLastWorkspaceState: Bool { get set }
    var lastWorkspaceState: MirrorWorkspaceState? { get set }
}

final class SettingsStore: SettingsStoreType {
    private let defaults: UserDefaults

    private enum Keys {
        static let zoom = "defaultZoomPreset"
        static let lighting = "defaultLightingPreset"
        static let rememberState = "remembersLastWorkspaceState"
        static let lastWorkspaceState = "lastWorkspaceStateData"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var defaultZoomPreset: ZoomPreset {
        get {
            ZoomPreset(rawValue: defaults.double(forKey: Keys.zoom)) ?? .twoX
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.zoom)
        }
    }

    var defaultLightingPreset: LightingPreset {
        get {
            guard
                let storedID = defaults.string(forKey: Keys.lighting),
                let preset = LightingPreset.releaseOneCatalog.first(where: { $0.id == storedID })
            else {
                return LightingPreset.releaseOneCatalog[0]
            }

            return preset
        }
        set {
            defaults.set(newValue.id, forKey: Keys.lighting)
        }
    }

    var remembersLastWorkspaceState: Bool {
        get {
            defaults.bool(forKey: Keys.rememberState)
        }
        set {
            defaults.set(newValue, forKey: Keys.rememberState)
        }
    }

    var lastWorkspaceState: MirrorWorkspaceState? {
        get {
            guard let data = defaults.data(forKey: Keys.lastWorkspaceState) else {
                return nil
            }

            return try? JSONDecoder().decode(MirrorWorkspaceState.self, from: data)
        }
        set {
            if let newValue, let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Keys.lastWorkspaceState)
            } else {
                defaults.removeObject(forKey: Keys.lastWorkspaceState)
            }
        }
    }
}
