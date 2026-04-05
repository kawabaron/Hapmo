import Foundation

enum InteractionMode: String, CaseIterable, Identifiable, Codable {
    case water
    case bubble
    case pulse

    var id: String { rawValue }

    var title: String {
        switch self {
        case .water: return "Water"
        case .bubble: return "Bubble"
        case .pulse: return "Pulse"
        }
    }

    var shortDescription: String {
        switch self {
        case .water: return "Calm ripples"
        case .bubble: return "Playful pops"
        case .pulse: return "Deep rhythm"
        }
    }

    var displaySubtitle: String {
        switch self {
        case .water: return "透明感のある水面"
        case .bubble: return "軽快な泡の感触"
        case .pulse: return "深く落ち着く鼓動"
        }
    }

    var iconName: String {
        switch self {
        case .water: return "drop.fill"
        case .bubble: return "bubble.left.and.bubble.right.fill"
        case .pulse: return "heart.fill"
        }
    }
}
