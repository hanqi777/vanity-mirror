import SwiftUI

@main
struct VanityMirrorApp: App {
    private let dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            MirrorWorkspaceView(viewModel: dependencies.makeWorkspaceViewModel())
        }
    }
}
