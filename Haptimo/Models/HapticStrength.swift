import Foundation

enum HapticStrength: String, CaseIterable, Identifiable, Codable {
    case weak
    case medium
    case strong

    var id: String { rawValue }

    var multiplier: Float {
        switch self {
        case .weak: return 0.65
        case .medium: return 1.0
        case .strong: return 1.35
        }
    }

    var displayName: String {
        switch self {
        case .weak: return "Weak"
        case .medium: return "Medium"
        case .strong: return "Strong"
        }
    }
}
