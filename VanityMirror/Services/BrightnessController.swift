import CoreGraphics
import UIKit

protocol BrightnessScreenType: AnyObject {
    var brightness: CGFloat { get set }
}

private final class MainBrightnessScreen: BrightnessScreenType {
    var brightness: CGFloat {
        get { UIScreen.main.brightness }
        set { UIScreen.main.brightness = newValue }
    }
}

protocol BrightnessControlling {
    var currentBrightness: CGFloat { get }
    var hasTemporaryOverride: Bool { get }
    func applyTemporaryBrightness(_ value: CGFloat)
    func restoreIfNeeded()
}

final class BrightnessController: BrightnessControlling {
    private let screen: BrightnessScreenType
    private var originalBrightness: CGFloat?

    convenience init() {
        self.init(screen: MainBrightnessScreen())
    }

    init(screen: BrightnessScreenType) {
        self.screen = screen
    }

    var currentBrightness: CGFloat {
        screen.brightness
    }

    var hasTemporaryOverride: Bool {
        originalBrightness != nil
    }

    func applyTemporaryBrightness(_ value: CGFloat) {
        if originalBrightness == nil {
            originalBrightness = screen.brightness
        }
        let clamped = min(max(value, 0), 1)
        screen.brightness = max(screen.brightness, clamped)
    }

    func restoreIfNeeded() {
        guard let originalBrightness else { return }
        screen.brightness = originalBrightness
        self.originalBrightness = nil
    }
}
