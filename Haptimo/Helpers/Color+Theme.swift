import SwiftUI

extension Color {
    static func modeAccent(for mode: InteractionMode, theme: ThemeStyle) -> Color {
        switch mode {
        case .water:
            return Color(red: 0.4, green: 0.7, blue: 0.95).opacity(0.8)
        case .bubble:
            return Color(red: 0.5, green: 0.85, blue: 0.75).opacity(0.8)
        case .pulse:
            return Color(red: 0.75, green: 0.45, blue: 0.65).opacity(0.8)
        }
    }

    static func effectColor(for mode: InteractionMode) -> Color {
        switch mode {
        case .water:
            return Color(red: 0.55, green: 0.78, blue: 1.0)
        case .bubble:
            return Color(red: 0.55, green: 0.92, blue: 0.82)
        case .pulse:
            return Color(red: 0.82, green: 0.5, blue: 0.72)
        }
    }
}
