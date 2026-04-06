import Foundation
import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case turkish

    var id: String { rawValue }

    var locale: Locale? {
        switch self {
        case .system:
            return nil
        case .english:
            return Locale(identifier: "en")
        case .turkish:
            return Locale(identifier: "tr")
        }
    }
}

@MainActor
final class SettingsStore: ObservableObject {
    @Published var theme: AppTheme {
        didSet { saveTheme() }
    }

    @Published var language: AppLanguage {
        didSet { saveLanguage() }
    }

    private let userDefaults: UserDefaults
    private let themeKey = "app_theme"
    private let languageKey = "app_language"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.theme = AppTheme(rawValue: userDefaults.string(forKey: themeKey) ?? "system") ?? .system
        self.language = AppLanguage(rawValue: userDefaults.string(forKey: languageKey) ?? "system") ?? .system
    }

    private func saveTheme() {
        userDefaults.set(theme.rawValue, forKey: themeKey)
    }

    private func saveLanguage() {
        userDefaults.set(language.rawValue, forKey: languageKey)
    }
}
