struct AppDependencies {
    let settingsStore: SettingsStoreType
    let cameraSessionController: CameraSessionControlling

    init(
        settingsStore: SettingsStoreType = SettingsStore(),
        cameraSessionController: CameraSessionControlling = CameraSessionController()
    ) {
        self.settingsStore = settingsStore
        self.cameraSessionController = cameraSessionController
    }
}
