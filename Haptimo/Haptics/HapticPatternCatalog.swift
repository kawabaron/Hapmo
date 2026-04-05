import Foundation

struct HapticPresetValues {
    let intensity: Float
    let sharpness: Float
}

enum HapticPatternCatalog {
    static func preset(for mode: InteractionMode, phase: TouchPhase) -> HapticPresetValues {
        switch (mode, phase) {
        // Water - soft, low sharpness
        case (.water, .tap):
            return HapticPresetValues(intensity: 0.45, sharpness: 0.25)
        case (.water, .longPressBegan), (.water, .longPressChanged):
            return HapticPresetValues(intensity: 0.55, sharpness: 0.2)
        case (.water, .dragChanged):
            return HapticPresetValues(intensity: 0.35, sharpness: 0.2)

        // Bubble - medium, higher sharpness
        case (.bubble, .tap):
            return HapticPresetValues(intensity: 0.55, sharpness: 0.6)
        case (.bubble, .longPressBegan), (.bubble, .longPressChanged):
            return HapticPresetValues(intensity: 0.5, sharpness: 0.5)
        case (.bubble, .longPressEnded):
            return HapticPresetValues(intensity: 0.7, sharpness: 0.7)
        case (.bubble, .dragChanged):
            return HapticPresetValues(intensity: 0.45, sharpness: 0.55)

        // Pulse - medium-high intensity, low-mid sharpness
        case (.pulse, .tap):
            return HapticPresetValues(intensity: 0.65, sharpness: 0.3)
        case (.pulse, .longPressBegan), (.pulse, .longPressChanged):
            return HapticPresetValues(intensity: 0.7, sharpness: 0.25)
        case (.pulse, .dragChanged):
            return HapticPresetValues(intensity: 0.5, sharpness: 0.3)

        default:
            return HapticPresetValues(intensity: 0.4, sharpness: 0.3)
        }
    }
}
