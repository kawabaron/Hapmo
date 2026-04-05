import Foundation

/// High-level orchestrator that maps Water gesture events to layered sound playback.
///
/// Each gesture (tap, swipe, hold) triggers multiple concurrent synthesis voices
/// through `SoundPlayer`, selected and humanized per-playback so no two sounds
/// are identical. This class owns the *artistic intent* of Water mode —
/// SoundPlayer owns the *synthesis engine* underneath.
///
/// Usage:
/// - Created and owned by `AudioService`.
/// - Called from `FeedbackCoordinator` (via AudioService) on the main thread.
final class WaterLayerMixer {

    private let player: SoundPlayer
    private let selector = SoundVariationSelector()

    // Swipe state
    private var isSwipeActive = false
    private var lastSwipeTime: CFAbsoluteTime = 0

    // Hold state
    private var isHoldActive = false

    init(player: SoundPlayer) {
        self.player = player
    }

    // MARK: - Tap (layered: drop + surface + tail)

    /// Play a natural Water tap — up to three layered one-shot voices
    /// each with independent variation selection and humanization.
    func playTap() {
        // Layer 1: Core droplet body (always present)
        if let dropVariation = selector.next(for: .waterTapDrop) {
            let h = SoundHumanizer.waterTapDrop()
            player.playVariationOneShot(
                variation: dropVariation,
                humanized: h,
                categoryGain: 1.0
            )
        }

        // Layer 2: Surface splash detail (always present, tiny offset)
        if let surfaceVariation = selector.next(for: .waterTapSurface) {
            var h = SoundHumanizer.waterTapSurface()
            // Override offset to use the surface-specific delay range
            let surfaceDelay = Float.random(in: AudioEnvelope.waterTapSurfaceDelayRange)
            h = HumanizedParams(
                pitchMultiplier: h.pitchMultiplier,
                gainMultiplier: h.gainMultiplier,
                startOffsetSeconds: surfaceDelay,
                pan: h.pan
            )
            player.playVariationOneShot(
                variation: surfaceVariation,
                humanized: h,
                categoryGain: 1.0
            )
        }

        // Layer 3: Tail plink (always present, delayed further for echo feel)
        if let tailVariation = selector.next(for: .waterTapTail) {
            var h = SoundHumanizer.waterTapTail()
            let tailDelay = Float.random(in: AudioEnvelope.waterTapTailDelayRange)
            h = HumanizedParams(
                pitchMultiplier: h.pitchMultiplier,
                gainMultiplier: h.gainMultiplier,
                startOffsetSeconds: tailDelay,
                pan: h.pan
            )
            player.playVariationOneShot(
                variation: tailVariation,
                humanized: h,
                categoryGain: 1.0
            )
        }
    }

    // MARK: - Swipe (layered loops: soft base + velocity-driven texture)

    /// Begin or continue a water swipe. Called repeatedly while the user drags.
    /// `speed` is in points/sec.
    func updateSwipe(speed: Float) {
        let now = CFAbsoluteTimeGetCurrent()

        if !isSwipeActive {
            // First call: start both loop layers + a starter drop to mask fade-in
            isSwipeActive = true
            lastSwipeTime = now

            // Starter one-shot to bridge the loop fade-in
            if let starter = selector.next(for: .waterSwipeStarter) {
                let h = SoundHumanizer.waterSwipeTrigger()
                player.playVariationOneShot(variation: starter, humanized: h, categoryGain: 1.0)
            }

            // Base soft ripple loop
            if let softVar = selector.next(for: .waterSwipeSoft) {
                player.startLoopVoice(
                    id: .waterSwipeSoft,
                    variation: softVar,
                    fadeInSeconds: AudioEnvelope.waterSwipeSoftFadeIn
                )
            }

            // Texture loop (gain driven by velocity)
            if let texVar = selector.next(for: .waterSwipeTexture) {
                player.startLoopVoice(
                    id: .waterSwipeTexture,
                    variation: texVar,
                    fadeInSeconds: AudioEnvelope.waterSwipeTextureFadeIn
                )
            }
        }

        lastSwipeTime = now

        // Map velocity to texture layer gain (0...1)
        let minSpeed = AudioEnvelope.waterSwipeTextureMinSpeed
        let fullSpeed = AudioEnvelope.waterSwipeTextureFullSpeed
        let normalized = AudioEnvelope.normalize(speed, from: minSpeed...fullSpeed)
        let textureGain = AudioEnvelope.smoothstep(normalized)
        player.updateLoopVoice(id: .waterSwipeTexture, targetGain: textureGain, rampSeconds: 0.06)

        // Also gently modulate the soft layer gain based on speed (subtle)
        let softGain = 0.7 + 0.3 * AudioEnvelope.smoothstep(normalized)
        player.updateLoopVoice(id: .waterSwipeSoft, targetGain: softGain, rampSeconds: 0.08)
    }

    /// End the water swipe — fade out both loop layers.
    func stopSwipe() {
        guard isSwipeActive else { return }
        isSwipeActive = false

        player.stopLoopVoice(id: .waterSwipeSoft, fadeOutSeconds: AudioEnvelope.waterSwipeSoftFadeOut)
        player.stopLoopVoice(id: .waterSwipeTexture, fadeOutSeconds: AudioEnvelope.waterSwipeTextureFadeOut)
    }

    // MARK: - Hold (bed + slow pulse, with onset drop)

    /// Begin a water hold — starts bed + pulse layers with slow fade-in,
    /// plus an onset drop to bridge the silence.
    func startHold() {
        guard !isHoldActive else { return }
        isHoldActive = true

        // Onset drop to bridge bed fade-in
        if let starter = selector.next(for: .waterHoldStart) {
            let h = SoundHumanizer.waterHoldStart()
            player.playVariationOneShot(variation: starter, humanized: h, categoryGain: 1.0)
        }

        // Bed loop (quiet ambient noise)
        if let bedVar = selector.next(for: .waterHoldBed) {
            player.startLoopVoice(
                id: .waterHoldBed,
                variation: bedVar,
                fadeInSeconds: AudioEnvelope.waterHoldBedFadeIn
            )
        }

        // Slow pulse loop (very subtle sub-bass breathing)
        if let pulseVar = selector.next(for: .waterHoldPulse) {
            player.startLoopVoice(
                id: .waterHoldPulse,
                variation: pulseVar,
                fadeInSeconds: AudioEnvelope.waterHoldPulseFadeIn
            )
        }
    }

    /// End the water hold — fade out all hold layers.
    func stopHold() {
        guard isHoldActive else { return }
        isHoldActive = false

        player.stopLoopVoice(id: .waterHoldBed, fadeOutSeconds: AudioEnvelope.waterHoldBedFadeOut)
        player.stopLoopVoice(id: .waterHoldPulse, fadeOutSeconds: AudioEnvelope.waterHoldPulseFadeOut)
    }

    // MARK: - Lifecycle

    /// Stop everything immediately (e.g., scene going to background).
    func stopAll() {
        isSwipeActive = false
        isHoldActive = false
        player.stopAllLoopVoices(fadeOutSeconds: 0)
    }

    /// Reset variation selection history (e.g., when re-entering Water mode).
    func resetSelectors() {
        selector.resetHistory()
    }
}
