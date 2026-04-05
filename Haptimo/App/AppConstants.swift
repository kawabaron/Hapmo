import Foundation

enum AppConstants {
    // MARK: - AppStorage Keys
    enum Keys {
        static let soundEnabled = "app.soundEnabled"
        static let hapticsEnabled = "app.hapticsEnabled"
        static let hapticStrength = "app.hapticStrength"
        static let theme = "app.theme"
        static let lastMode = "app.lastMode"
        static let hasSeenOnboarding = "app.hasSeenOnboarding"
    }

    // MARK: - Timing
    enum Timing {
        static let swipeThrottleInterval: TimeInterval = 1.0 / 25.0
        static let effectCleanupInterval: TimeInterval = 0.3
        static let longPressMinDuration: TimeInterval = 0.2
        static let loopFadeOutDuration: TimeInterval = 0.3
    }

    // MARK: - Effects
    enum Effects {
        static let maxActiveEffects: Int = 30
        static let rippleLifetime: Double = 0.8
        static let bubbleLifetime: Double = 0.5
        static let pulseLifetime: Double = 1.0
        static let trailLifetime: Double = 0.6
    }

    // MARK: - Audio
    enum Audio {
        static let defaultVolume: Float = 0.35
        static let loopVolume: Float = 0.25
        static let maxSimultaneousSounds: Int = 6
    }

    // MARK: - UI
    enum UI {
        static let cardCornerRadius: CGFloat = 20
        static let controlBarHeight: CGFloat = 50
        static let controlBarPadding: CGFloat = 16
        static let cardSpacing: CGFloat = 16
        static let screenPadding: CGFloat = 24
    }
}
