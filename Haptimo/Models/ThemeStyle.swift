import SwiftUI

enum ThemeStyle: String, CaseIterable, Identifiable, Codable {
    case dark
    case deepBlue
    case softPurple

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dark: return "Dark"
        case .deepBlue: return "Deep Blue"
        case .softPurple: return "Soft Purple"
        }
    }

    var backgroundGradient: [Color] {
        switch self {
        case .dark:
            return [Color(red: 0.05, green: 0.05, blue: 0.07), Color(red: 0.1, green: 0.1, blue: 0.12)]
        case .deepBlue:
            return [Color(red: 0.03, green: 0.05, blue: 0.15), Color(red: 0.07, green: 0.1, blue: 0.22)]
        case .softPurple:
            return [Color(red: 0.08, green: 0.04, blue: 0.14), Color(red: 0.15, green: 0.08, blue: 0.22)]
        }
    }

    var accent: Color {
        switch self {
        case .dark: return Color(red: 0.6, green: 0.7, blue: 0.85)
        case .deepBlue: return Color(red: 0.4, green: 0.65, blue: 0.95)
        case .softPurple: return Color(red: 0.7, green: 0.5, blue: 0.9)
        }
    }

    var highlight: Color {
        switch self {
        case .dark: return Color(red: 0.85, green: 0.9, blue: 1.0)
        case .deepBlue: return Color(red: 0.7, green: 0.85, blue: 1.0)
        case .softPurple: return Color(red: 0.85, green: 0.7, blue: 1.0)
        }
    }

    var subtleGlow: Color {
        switch self {
        case .dark: return Color(red: 0.4, green: 0.5, blue: 0.65).opacity(0.3)
        case .deepBlue: return Color(red: 0.3, green: 0.5, blue: 0.8).opacity(0.3)
        case .softPurple: return Color(red: 0.55, green: 0.35, blue: 0.75).opacity(0.3)
        }
    }

    var textPrimary: Color {
        Color.white.opacity(0.92)
    }

    var textSecondary: Color {
        Color.white.opacity(0.55)
    }
}
