import Foundation

struct GestureFeedbackPreset {
    let soundAsset: SoundAsset
    let visualEffectType: VisualEffectType
    let baseIntensity: Float
    let baseSharpness: Float
    let lifetime: Double

    static func preset(for mode: InteractionMode, phase: TouchPhase) -> GestureFeedbackPreset {
        switch (mode, phase) {
        case (.water, .tap):
            return GestureFeedbackPreset(soundAsset: .waterTap, visualEffectType: .ripple, baseIntensity: 0.5, baseSharpness: 0.3, lifetime: 0.8)
        case (.water, .longPressBegan), (.water, .longPressChanged):
            return GestureFeedbackPreset(soundAsset: .waterHoldLoop, visualEffectType: .ripple, baseIntensity: 0.6, baseSharpness: 0.25, lifetime: 1.0)
        case (.water, .dragChanged):
            return GestureFeedbackPreset(soundAsset: .waterDragLoop, visualEffectType: .trail, baseIntensity: 0.4, baseSharpness: 0.2, lifetime: 0.6)

        case (.bubble, .tap):
            return GestureFeedbackPreset(soundAsset: .bubbleTap, visualEffectType: .bubble, baseIntensity: 0.6, baseSharpness: 0.6, lifetime: 0.5)
        case (.bubble, .longPressBegan), (.bubble, .longPressChanged):
            return GestureFeedbackPreset(soundAsset: .bubbleHoldBuild, visualEffectType: .bubble, baseIntensity: 0.5, baseSharpness: 0.5, lifetime: 0.8)
        case (.bubble, .dragChanged):
            return GestureFeedbackPreset(soundAsset: .bubbleDragLoop, visualEffectType: .bubble, baseIntensity: 0.5, baseSharpness: 0.55, lifetime: 0.4)

        case (.pulse, .tap):
            return GestureFeedbackPreset(soundAsset: .pulseTap, visualEffectType: .pulse, baseIntensity: 0.7, baseSharpness: 0.35, lifetime: 1.0)
        case (.pulse, .longPressBegan), (.pulse, .longPressChanged):
            return GestureFeedbackPreset(soundAsset: .pulseHoldLoop, visualEffectType: .pulse, baseIntensity: 0.75, baseSharpness: 0.3, lifetime: 1.2)
        case (.pulse, .dragChanged):
            return GestureFeedbackPreset(soundAsset: .pulseDragLoop, visualEffectType: .pulse, baseIntensity: 0.55, baseSharpness: 0.3, lifetime: 0.8)

        default:
            return GestureFeedbackPreset(soundAsset: .waterTap, visualEffectType: .ripple, baseIntensity: 0.3, baseSharpness: 0.3, lifetime: 0.5)
        }
    }
}
