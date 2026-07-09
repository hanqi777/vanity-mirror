import SwiftUI

@main
struct VanityMirrorApp: App {
    private let dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            MirrorWorkspaceView(viewModel: dependencies.makeWorkspaceViewModel())
                .environment(\.locale, Locale(identifier: dependencies.preferredAppLanguage.localeCode ?? Locale.preferredLanguages.first ?? "en"))
        }
    }
}
