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

            Text("点按画面添加点位，或补一个简短标签。")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button("添加标签") {
                    let anchor = viewModel.workspaceState.markup.last.map {
                        CGPoint(x: $0.normalizedX, y: min($0.normalizedY + 0.08, 0.94))
                    } ?? CGPoint(x: 0.5, y: 0.62)
                    viewModel.addShortLabelMarkup(text: "标记", x: anchor.x, y: anchor.y)
                }
                .accessibilityIdentifier("frozenMarkup.addLabel.button")
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
