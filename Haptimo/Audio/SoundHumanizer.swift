import Foundation

/// Micro-randomizations applied to a variation at the moment of playback.
/// Applied on top of `SoundVariation` so two consecutive triggers of the same
/// variation never sound like identical copies.
///
/// Typical usage: selector picks a variation, humanizer produces a per-voice
/// parameter jitter, the mixer applies both to a synthesized voice.
struct HumanizedParams {
    /// Multiplier applied to both `startFreq` and `endFreq`.
    let pitchMultiplier: Float
    /// Linear multiplier applied to `peakGain` (derived from a dB jitter).
    let gainMultiplier: Float
    /// Positive delay added before the voice starts playing, in seconds.
    /// Used to offset layered voices so they don't all fire on the exact same sample frame.
    let startOffsetSeconds: Float
    /// Pan in -1...1 (-1 = left, +1 = right). Currently mono output,
    /// but kept as a field so stereo upgrades don't need a new type.
    let pan: Float

    static let identity = HumanizedParams(
        pitchMultiplier: 1,
        gainMultiplier: 1,
        startOffsetSeconds: 0,
        pan: 0
    )
}

/// Stateless helpers that produce a `HumanizedParams` instance with the
/// randomization ranges configured per layer.
enum SoundHumanizer {

    // MARK: - Generic humanizer

    /// Generic humanizer with configurable ranges.
    /// All ranges default to gentle values suitable for water tap layers.
    static func humanize(
        pitchRange: ClosedRange<Float> = 0.97...1.03,
        gainDbRange: ClosedRange<Float> = -1.5...1.5,
        offsetRange: ClosedRange<Float> = 0...0.018,
        panRange: ClosedRange<Float> = -0.08...0.08
    ) -> HumanizedParams {
        let pitch = Float.random(in: pitchRange)
        let gainDb = Float.random(in: gainDbRange)
        let gainLinear = powf(10, gainDb / 20)
        let offset = Float.random(in: offsetRange)
        let pan = Float.random(in: panRange)
        return HumanizedParams(
            pitchMultiplier: pitch,
            gainMultiplier: gainLinear,
            startOffsetSeconds: offset,
            pan: pan
        )
    }

    // MARK: - Water-specific presets

    /// Humanization for the core droplet body of a Water tap.
    /// Slightly wider pitch/gain range so variations are clearly distinct.
    static func waterTapDrop() -> HumanizedParams {
        humanize(
            pitchRange: AppConstants.Audio.Water.tapPitchRandomRange,
            gainDbRange: AppConstants.Audio.Water.tapGainDbRandomRange,
            offsetRange: 0...0.004,
            panRange: -0.06...0.06
        )
    }

    /// Humanization for the surface detail layer of a Water tap.
    /// Must start *very* close to the drop (or slightly before) so it feels fused.
    static func waterTapSurface() -> HumanizedParams {
        humanize(
            pitchRange: 0.96...1.04,
            gainDbRange: -2.0...1.0,
            offsetRange: 0...0.012,
            panRange: -0.1...0.1
        )
    }

    /// Humanization for the tail plink of a Water tap.
    /// Delayed further so it feels like a small echo trailing the drop.
    static func waterTapTail() -> HumanizedParams {
        humanize(
            pitchRange: 0.96...1.04,
            gainDbRange: -2.5...1.0,
            offsetRange: 0.035...0.08,
            panRange: -0.12...0.12
        )
    }

    /// Humanization for swipe-triggered drop retriggers (quieter, more variation).
    static func waterSwipeTrigger() -> HumanizedParams {
        humanize(
            pitchRange: 0.93...1.07,
            gainDbRange: -3.0...0.5,
            offsetRange: 0...0.008,
            panRange: -0.15...0.15
        )
    }

    /// Humanization for hold-onset starter drop (very gentle).
    static func waterHoldStart() -> HumanizedParams {
        humanize(
            pitchRange: 0.97...1.03,
            gainDbRange: -2.0...0.5,
            offsetRange: 0...0.004,
            panRange: -0.05...0.05
        )
    }
}
