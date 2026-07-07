import CoreGraphics

enum ZoomPreset: CGFloat, CaseIterable, Codable {
    case twoX = 2.0
    case fiveX = 5.0
    case tenX = 10.0

    var label: String {
        switch self {
        case .twoX:
            return "2x"
        case .fiveX:
            return "5x"
        case .tenX:
            return "10x"
        }
    }
}
