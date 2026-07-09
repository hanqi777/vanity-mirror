import SwiftUI

enum Theme {
    static let workspaceCornerRadius = 28
    static let primaryControlHeight = 52
    static let stageCornerRadius = 30
    static let panelCornerRadius = 22
    static let shellColor = Color(hex: "#0E1017")
    static let elevatedShellColor = Color(hex: "#171A23")
    static let strokeColor = Color.white.opacity(0.08)
    static let subduedTextColor = Color.white.opacity(0.64)
    static let trackColor = Color.white.opacity(0.12)
    static let deepShellColor = Color.black.opacity(0.34)
}

enum L10n {
    private static var currentLanguage: AppLanguage {
        if
            let rawValue = UserDefaults.standard.string(forKey: "preferredAppLanguage"),
            let language = AppLanguage(rawValue: rawValue)
        {
            return language
        }
        return .system
    }

    private static var prefersChinese: Bool {
        switch currentLanguage {
        case .chinese:
            return true
        case .english:
            return false
        case .system:
            break
        }

        let identifier = Locale.autoupdatingCurrent.identifier.lowercased()
        let languageCode = Locale.autoupdatingCurrent.language.languageCode?.identifier.lowercased()
        return identifier.hasPrefix("zh") || languageCode == "zh"
    }

    static var appName: String { "Vanity Mirror" }
    static var appSubtitle: String { prefersChinese ? "电子梳妆镜" : "Electronic Mirror" }
    static var settings: String { prefersChinese ? "设置" : "Settings" }
    static var done: String { prefersChinese ? "完成" : "Done" }
    static var defaultZoom: String { prefersChinese ? "默认缩放" : "Default Zoom" }
    static var defaultLighting: String { prefersChinese ? "默认补光" : "Default Lighting" }
    static var appLanguage: String { prefersChinese ? "界面语言" : "App Language" }
    static var languageSystem: String { prefersChinese ? "跟随系统" : "Follow System" }
    static var languageChinese: String { prefersChinese ? "中文" : "Chinese" }
    static var languageEnglish: String { prefersChinese ? "English" : "English" }
    static var rememberLastState: String { prefersChinese ? "记住上次设置" : "Remember Last Setup" }
    static var rememberLastStateFooter: String {
        prefersChinese
            ? "开启后会恢复上次使用的缩放、补光预设和亮度强度；保存的静态画面仍只保留在当前会话。"
            : "When enabled, the app restores the last zoom, lighting preset, and brightness level. Saved still frames remain only in the current session."
    }
    static var privacySupport: String { prefersChinese ? "隐私与支持" : "Privacy & Support" }
    static var privacyNote: String {
        prefersChinese
            ? "Vanity Mirror 仅在本机使用前置镜像画面，不会上传或保存实时预览。"
            : "Vanity Mirror uses the mirrored front camera feed only on this device and does not upload or save the live preview."
    }
    static var feedback: String { prefersChinese ? "评分与反馈" : "Rate & Feedback" }
    static var feedbackFooter: String {
        prefersChinese
            ? "评分入口占位，后续可接入 App Store 原生评分流程。"
            : "This is a placeholder for the native App Store rating flow."
    }
    static var feedbackAlertTitle: String { prefersChinese ? "评分与反馈" : "Rate & Feedback" }
    static var feedbackAlertMessage: String {
        prefersChinese
            ? "这里预留给系统评分或反馈入口。"
            : "This space is reserved for the system rating or feedback entry."
    }
    static var understood: String { prefersChinese ? "知道了" : "OK" }
    static var zoom: String { prefersChinese ? "放大" : "Zoom" }
    static var lightingColor: String { prefersChinese ? "补光颜色" : "Light Color" }
    static var lightingBrightness: String { prefersChinese ? "补光强度" : "Light Intensity" }
    static var brightnessLevel: String { prefersChinese ? "亮度" : "Brightness" }
    static var soft: String { prefersChinese ? "柔和" : "Soft" }
    static var crisp: String { prefersChinese ? "明显" : "Bold" }
    static var lightMode: String { prefersChinese ? "光色" : "Tone" }
    static var freeze: String { prefersChinese ? "冻结" : "Freeze" }
    static var live: String { prefersChinese ? "实时" : "Live" }
    static var restoreLivePreview: String { prefersChinese ? "恢复实时镜像" : "Return to Live Mirror" }
    static var freezePreview: String { prefersChinese ? "冻结当前画面" : "Freeze Current Frame" }
    static var frozenBadge: String { prefersChinese ? "已冻结" : "Frozen" }
    static var mirrorMode: String { prefersChinese ? "电子镜" : "Mirror" }
    static var mirrorValueSummary: String {
        prefersChinese
            ? "镜像预览、细节放大、稳定补光、冻结查看"
            : "Mirrored preview, detail zoom, stable lighting, freeze to inspect"
    }
    static var lightingPresetNatural: String { prefersChinese ? "原生自然" : "Natural" }
    static var lightingPresetWarmApricot: String { prefersChinese ? "柔肤暖杏" : "Warm Apricot" }
    static var lightingPresetCoolPorcelain: String { prefersChinese ? "冷瓷净白" : "Cool Porcelain" }
    static var lightingPresetPinkMist: String { prefersChinese ? "晨雾柔粉" : "Pink Mist" }
    static var lightingPresetNightBright: String { prefersChinese ? "夜间高亮" : "Night Bright" }
}

extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        self.init(red: red, green: green, blue: blue)
    }
}
