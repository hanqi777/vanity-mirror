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

    func applyTemporaryBrightness(_ value: CGFloat) {
        if originalBrightness == nil {
            originalBrightness = screen.brightness
        }
        screen.brightness = value
    }

    func restoreIfNeeded() {
        guard let originalBrightness else { return }
        screen.brightness = originalBrightness
        self.originalBrightness = nil
    }
}
