struct AppDependencies {
    let settingsStore: SettingsStoreType
    let cameraSessionController: CameraSessionControlling
    let brightnessController: BrightnessControlling
    let lightingEngine: LightingEngineType

    init(
        settingsStore: SettingsStoreType = SettingsStore(),
        cameraSessionController: CameraSessionControlling = CameraSessionController(),
        brightnessController: BrightnessControlling = BrightnessController(),
        lightingEngine: LightingEngineType = LightingEngine()
    ) {
        self.settingsStore = settingsStore
        self.cameraSessionController = cameraSessionController
        self.brightnessController = brightnessController
        self.lightingEngine = lightingEngine
    }

    @MainActor
    func makeWorkspaceViewModel() -> MirrorWorkspaceViewModel {
        MirrorWorkspaceViewModel(
            camera: cameraSessionController,
            lighting: lightingEngine,
            brightness: brightnessController,
            settings: settingsStore
        )
    }

    var preferredAppLanguage: AppLanguage {
        settingsStore.preferredAppLanguage
    }
}
