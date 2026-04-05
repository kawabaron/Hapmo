import SwiftUI

struct VisualEffectItem: Identifiable {
    let id: UUID
    let type: VisualEffectType
    let position: CGPoint
    let createdAt: Date
    let lifetime: Double
    var scale: CGFloat
    var opacity: Double
    var extra: EffectExtra

    var isExpired: Bool {
        Date().timeIntervalSince(createdAt) >= lifetime
    }

    var progress: Double {
        min(1.0, Date().timeIntervalSince(createdAt) / lifetime)
    }

    init(type: VisualEffectType, position: CGPoint, lifetime: Double, extra: EffectExtra = .none) {
        self.id = UUID()
        self.type = type
        self.position = position
        self.createdAt = Date()
        self.lifetime = lifetime
        self.scale = 1.0
        self.opacity = 1.0
        self.extra = extra
    }
}

enum EffectExtra {
    case none
    case rippleRadius(CGFloat)
    case bubbleCount(Int)
    case pulseCount(Int)
    case trailWidth(CGFloat)
}
