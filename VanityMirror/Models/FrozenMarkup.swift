import CoreGraphics
import Foundation

enum FrozenMarkupTool: Equatable {
    case point
    case shortLabel(text: String)
}

struct FrozenMarkup: Identifiable, Equatable {
    let id: UUID
    let normalizedX: CGFloat
    let normalizedY: CGFloat
    let tool: FrozenMarkupTool
}
