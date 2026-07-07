struct AppDependencies {
    let settingsStore: SettingsStoreType

    init(settingsStore: SettingsStoreType = SettingsStore()) {
        self.settingsStore = settingsStore
    }
}
