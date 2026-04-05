import SwiftUI

enum EffectFactory {
    static func create(for mode: InteractionMode, phase: TouchPhase, at position: CGPoint) -> VisualEffectItem {
        switch (mode, phase) {
        // Water
        case (.water, .tap):
            return VisualEffectItem(
                type: .ripple,
                position: position,
                lifetime: AppConstants.Effects.rippleLifetime
            )
        case (.water, .longPressBegan), (.water, .longPressChanged):
            return VisualEffectItem(
                type: .ripple,
                position: position,
                lifetime: AppConstants.Effects.rippleLifetime * 1.3,
                extra: .rippleRadius(80)
            )
        case (.water, .dragChanged):
            return VisualEffectItem(
                type: .ripple,
                position: position,
                lifetime: AppConstants.Effects.trailLifetime,
                extra: .rippleRadius(30)
            )

        // Bubble
        case (.bubble, .tap):
            return VisualEffectItem(
                type: .bubble,
                position: position,
                lifetime: AppConstants.Effects.bubbleLifetime,
                extra: .bubbleCount(3)
            )
        case (.bubble, .longPressBegan), (.bubble, .longPressChanged):
            return VisualEffectItem(
                type: .bubble,
                position: position,
                lifetime: AppConstants.Effects.bubbleLifetime * 1.5,
                extra: .bubbleCount(5)
            )
        case (.bubble, .longPressEnded):
            return VisualEffectItem(
                type: .bubble,
                position: position,
                lifetime: AppConstants.Effects.bubbleLifetime * 1.2,
                extra: .bubbleCount(8)
            )
        case (.bubble, .dragChanged):
            return VisualEffectItem(
                type: .bubble,
                position: position,
                lifetime: AppConstants.Effects.bubbleLifetime * 0.8,
                extra: .bubbleCount(2)
            )

        // Pulse
        case (.pulse, .tap):
            return VisualEffectItem(
                type: .pulse,
                position: position,
                lifetime: AppConstants.Effects.pulseLifetime
            )
        case (.pulse, .longPressBegan), (.pulse, .longPressChanged):
            return VisualEffectItem(
                type: .pulse,
                position: position,
                lifetime: AppConstants.Effects.pulseLifetime * 1.2,
                extra: .pulseCount(2)
            )
        case (.pulse, .dragChanged):
            return VisualEffectItem(
                type: .pulse,
                position: position,
                lifetime: AppConstants.Effects.pulseLifetime * 0.7
            )

        default:
            return VisualEffectItem(
                type: .ripple,
                position: position,
                lifetime: 0.5
            )
        }
    }
}
