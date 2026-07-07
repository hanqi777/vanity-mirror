import SwiftUI

struct FrozenMarkupPanelView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Frozen Markup")
                .font(.headline)

            Text("Markup count: \(viewModel.workspaceState.markup.count)")
                .font(.subheadline)

            HStack(spacing: 12) {
                Button("Add Point") {
                    viewModel.addPointMarkup(x: 0.5, y: 0.5)
                }

                Button("Add Label") {
                    viewModel.addShortLabelMarkup(text: "Note", x: 0.5, y: 0.5)
                }
            }
            .buttonStyle(.bordered)
        }
    }
}
