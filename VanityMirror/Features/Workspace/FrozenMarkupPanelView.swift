import SwiftUI

struct FrozenMarkupPanelView: View {
    @ObservedObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("冻结标记")
                .font(.headline)

            Text("当前标记 \(viewModel.workspaceState.markup.count) 个")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button("添加点位") {
                    viewModel.addPointMarkup(x: 0.5, y: 0.44)
                }

                Button("添加标签") {
                    viewModel.addShortLabelMarkup(text: "重点", x: 0.5, y: 0.62)
                }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
