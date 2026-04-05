import Foundation

struct AppSettings {
    var soundEnabled: Bool = true
    var hapticsEnabled: Bool = true
    var hapticStrength: HapticStrength = .medium
    var theme: ThemeStyle = .dark
    var lastMode: InteractionMode? = nil
    var hasSeenOnboarding: Bool = false
}
