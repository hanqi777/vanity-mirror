import Foundation

enum AppLanguage: String, CaseIterable, Codable {
    case system
    case chinese
    case english

    var localeCode: String? {
        switch self {
        case .system:
            return nil
        case .chinese:
            return "zh-Hans"
        case .english:
            return "en"
        }
    }
}
