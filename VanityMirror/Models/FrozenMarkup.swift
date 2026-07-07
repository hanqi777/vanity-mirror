import CoreGraphics
import Foundation

enum FrozenMarkupTool: Equatable, Codable {
    case point
    case shortLabel(text: String)
}

struct FrozenMarkup: Identifiable, Equatable, Codable {
    let id: UUID
    let normalizedX: CGFloat
    let normalizedY: CGFloat
    let tool: FrozenMarkupTool
}
