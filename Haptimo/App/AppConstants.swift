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

        // MARK: - Water-specific tuning
        // Single source of truth for Water layer gains, humanization ranges,
        // fade timings, and tone-shaping controls. SoundPlayer, SoundHumanizer,
        // AudioEnvelope, and WaterLayerMixer all read from here.
        enum Water {
            // Per-layer peak gains (linear 0...1)
            static let tapDropGain: Float = 0.42
            static let tapSurfaceGain: Float = 0.12
            static let tapTailGain: Float = 0.08
            static let swipeSoftGain: Float = 0.18
            static let swipeTextureGain: Float = 0.14
            static let holdBedGain: Float = 0.12
            static let holdPulseGain: Float = 0.08

            // Tap humanization ranges
            static let tapPitchRandomRange: ClosedRange<Float> = 0.97...1.03
            static let tapGainDbRandomRange: ClosedRange<Float> = -1.5...1.5
            static let tapStartOffsetRange: ClosedRange<Float> = 0...0.018

            // Swipe behavior
            static let swipeMinRetriggerInterval: Float = 0.06
            static let swipeFadeIn: Float = 0.12
            static let swipeFadeOut: Float = 0.28
            static let swipeTextureFadeIn: Float = 0.08
            static let swipeTextureFadeOut: Float = 0.22
            static let swipeTextureMinSpeedPtPerSec: Float = 200
            static let swipeTextureFullSpeedPtPerSec: Float = 1400

            // Hold behavior
            static let holdBedFadeIn: Float = 0.45
            static let holdBedFadeOut: Float = 0.65
            static let holdPulseFadeIn: Float = 0.80
            static let holdPulseFadeOut: Float = 1.00
            static let holdPulseIntervalHz: Float = 0.30

            // Global tone dampening (applied by SoundPlayer voices)
            static let globalLowpassCutoffHz: Float = 5200
            static let highShelfReductionDb: Float = -2.5
        }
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
