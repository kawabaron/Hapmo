import Foundation

/// Centralized envelope and fade timing presets for loop layers and soft transitions.
///
/// This file is the single source of truth for "how long should X take to fade in/out?"
/// and "what's the inter-layer delay for Y?". SoundPlayer voices and WaterLayerMixer
/// consume these values so tuning is localized to two places (here for timing, and
/// AppConstants.Audio.Water for per-layer gains / humanization ranges).
///
/// Where a value is already tunable through AppConstants, this enum forwards to it.
/// Where a value is a small internal artistic choice, it lives here directly.
enum AudioEnvelope {

    // MARK: - Water tap layer delays

    /// Range of random delay applied to the tail layer so it feels like a small echo
    /// rather than a third voice firing simultaneously.
    static let waterTapTailDelayRange: ClosedRange<Float> = 0.035...0.080

    /// Range of random delay applied to the surface splash layer.
    /// Small so it still feels fused with the drop body.
    static let waterTapSurfaceDelayRange: ClosedRange<Float> = 0.000...0.012

    // MARK: - Water swipe timings (forward to AppConstants)

    static var waterSwipeMinRetriggerInterval: Float {
        AppConstants.Audio.Water.swipeMinRetriggerInterval
    }
    static var waterSwipeSoftFadeIn: Float {
        AppConstants.Audio.Water.swipeFadeIn
    }
    static var waterSwipeSoftFadeOut: Float {
        AppConstants.Audio.Water.swipeFadeOut
    }
    static var waterSwipeTextureFadeIn: Float {
        AppConstants.Audio.Water.swipeTextureFadeIn
    }
    static var waterSwipeTextureFadeOut: Float {
        AppConstants.Audio.Water.swipeTextureFadeOut
    }

    /// Velocity in pt/sec below which the texture layer is effectively silent.
    static var waterSwipeTextureMinSpeed: Float {
        AppConstants.Audio.Water.swipeTextureMinSpeedPtPerSec
    }
    /// Velocity in pt/sec at which the texture layer reaches full gain.
    static var waterSwipeTextureFullSpeed: Float {
        AppConstants.Audio.Water.swipeTextureFullSpeedPtPerSec
    }

    // MARK: - Water hold timings (forward to AppConstants)

    static var waterHoldBedFadeIn: Float {
        AppConstants.Audio.Water.holdBedFadeIn
    }
    static var waterHoldBedFadeOut: Float {
        AppConstants.Audio.Water.holdBedFadeOut
    }
    static var waterHoldPulseFadeIn: Float {
        AppConstants.Audio.Water.holdPulseFadeIn
    }
    static var waterHoldPulseFadeOut: Float {
        AppConstants.Audio.Water.holdPulseFadeOut
    }

    // MARK: - Tone shaping (forward to AppConstants)

    /// Global lowpass cutoff to tame any "mechanical" high-frequency artifacts.
    static var waterGlobalLowpassCutoff: Float {
        AppConstants.Audio.Water.globalLowpassCutoffHz
    }
    /// dB reduction applied to the high shelf to keep sibilance out.
    static var waterHighShelfReductionDb: Float {
        AppConstants.Audio.Water.highShelfReductionDb
    }

    // MARK: - Utility: linear interpolation for velocity → gain curves

    /// Map a value from `source` to 0...1, linearly, clamped.
    static func normalize(_ value: Float, from source: ClosedRange<Float>) -> Float {
        let span = source.upperBound - source.lowerBound
        guard span > 0 else { return 0 }
        return max(0, min(1, (value - source.lowerBound) / span))
    }

    /// Smoothstep curve 0...1 → 0...1 for softer velocity mappings.
    static func smoothstep(_ t: Float) -> Float {
        let c = max(0, min(1, t))
        return c * c * (3 - 2 * c)
    }
}
