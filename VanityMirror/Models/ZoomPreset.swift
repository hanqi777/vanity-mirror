import CoreGraphics
import Foundation

enum ZoomPreset: Int, CaseIterable, Codable {
    case minusTwo = -2
    case minusOne = -1
    case zero = 0
    case one = 1
    case two = 2

    var label: String {
        switch self {
        case .minusTwo:
            return "1x"
        case .minusOne:
            return "3x"
        case .zero:
            return "5x"
        case .one:
            return "8x"
        case .two:
            return "10x"
        }
    }

    var cameraZoomFactor: CGFloat {
        switch self {
        case .minusTwo:
            return 1.0
        case .minusOne:
            return 3.0
        case .zero:
            return 5.0
        case .one:
            return 8.0
        case .two:
            return 10.0
        }
    }

    static func closest(to sliderValue: Double) -> ZoomPreset {
        allCases.min {
            abs(Double($0.rawValue) - sliderValue) < abs(Double($1.rawValue) - sliderValue)
        } ?? .zero
    }

    static func zoomFactor(forSliderValue sliderValue: Double) -> CGFloat {
        let clampedValue = min(max(sliderValue, Double(minusTwo.rawValue)), Double(two.rawValue))
        let presets = allCases.sorted { $0.rawValue < $1.rawValue }

        for index in 0..<(presets.count - 1) {
            let lower = presets[index]
            let upper = presets[index + 1]
            let lowerValue = Double(lower.rawValue)
            let upperValue = Double(upper.rawValue)

            guard clampedValue >= lowerValue, clampedValue <= upperValue else { continue }

            let progress = (clampedValue - lowerValue) / (upperValue - lowerValue)
            let easedProgress = pow(progress, 1.35)
            let lowerFactor = Double(lower.cameraZoomFactor)
            let upperFactor = Double(upper.cameraZoomFactor)
            return CGFloat(lowerFactor + (upperFactor - lowerFactor) * easedProgress)
        }

        return clampedValue <= Double(minusTwo.rawValue) ? minusTwo.cameraZoomFactor : two.cameraZoomFactor
    }

    static func displayZoom(forSliderValue sliderValue: Double) -> Double {
        Double(zoomFactor(forSliderValue: sliderValue))
    }

    static func fromStoredValue(_ value: Any?) -> ZoomPreset {
        if let number = value as? NSNumber {
            let intValue = number.intValue
            if let preset = ZoomPreset(rawValue: intValue) {
                return preset
            }

            let legacyValue = number.doubleValue
            switch legacyValue {
            case ..<2:
                return .minusTwo
            case ..<4:
                return .minusOne
            case ..<6.5:
                return .zero
            case ..<9:
                return .one
            default:
                return .two
            }
        }

        return .minusTwo
    }
}
