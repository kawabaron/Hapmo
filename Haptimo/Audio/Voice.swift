import Foundation

// MARK: - LoopID

/// Identifier for an active loop voice. Multiple loops with distinct IDs can play
/// concurrently so Water can layer bed + pulse, swipe can layer soft + texture, etc.
enum LoopID: Hashable {
    case waterSwipeSoft
    case waterSwipeTexture
    case waterHoldBed
    case waterHoldPulse

    // Reserved for future Bubble/Pulse migration
    case bubbleHoldLoop
    case bubbleSwipeLoop
    case pulseHoldLoop
    case pulseSwipeLoop

    // Backward-compat: the single loop slot used by the legacy SoundAsset API
    case legacy
}

// MARK: - Voice

/// A single synthesized voice rendering one `SoundVariation` into mono PCM.
///
/// One Voice per `AVAudioSourceNode`. The render block captures the Voice by
/// reference and mutates its state on the audio thread.
///
/// Voices are never reused — allocated for one playback, then dropped.
final class Voice {

    // MARK: Config (immutable after init)

    let synthesis: SynthesisType
    let sampleRate: Float
    let isLoop: Bool
    let totalGain: Float            // peakGain * categoryGain * humanized.gain
    let effectiveStartFreq: Float   // startFreq * humanized.pitch
    let effectiveEndFreq: Float     // endFreq * humanized.pitch
    let pitchDecayRate: Float
    let attackTime: Float
    let decayTime: Float
    let releaseTime: Float
    let sustainLevel: Float
    let noiseMix: Float
    let modulationRateHz: Float
    let modulationDepth: Float
    let nominalDuration: Float
    let lpCoeff: Float              // precomputed one-pole LP coefficient

    // MARK: Audio-thread mutable state

    var phase: Float = 0
    var lfoPhase: Float = 0
    var elapsed: Float = 0
    var pendingDelayFrames: Int
    var finished: Bool = false
    var isStopping: Bool = false

    // Gain envelope (for loops: fade-in/out; for one-shots: stays at 1)
    var currentGain: Float
    var targetGain: Float
    var gainRampPerSample: Float = 0

    // Filter state
    var lpState: Float = 0
    // Smoothed noise for bed/ripple synthesis
    var noiseState: Float = 0

    // Per-voice LCG RNG state so we don't contend on the system RNG on the audio thread.
    var rngState: UInt32

    // MARK: Init

    init(
        variation: SoundVariation,
        humanized: HumanizedParams,
        categoryGainMultiplier: Float,
        sampleRate: Float,
        initialGain: Float,         // 0 for loops (ramped up), 1 for one-shots
        targetGain: Float,          // 1 for one-shots, final target for loops
        globalLowpassCutoffHz: Float,
        rampInSeconds: Float
    ) {
        self.synthesis = variation.synthesis
        self.sampleRate = sampleRate
        self.isLoop = variation.isLoop
        self.totalGain = variation.peakGain * categoryGainMultiplier * humanized.gainMultiplier
        self.effectiveStartFreq = variation.startFreq * humanized.pitchMultiplier
        self.effectiveEndFreq = variation.endFreq * humanized.pitchMultiplier
        self.pitchDecayRate = variation.pitchDecayRate
        self.attackTime = variation.attackTime
        self.decayTime = variation.decayTime
        self.releaseTime = variation.releaseTime
        self.sustainLevel = variation.sustainLevel
        self.noiseMix = variation.noiseMix
        self.modulationRateHz = variation.modulationRateHz
        self.modulationDepth = variation.modulationDepth
        self.nominalDuration = variation.nominalDuration
        self.pendingDelayFrames = max(0, Int(humanized.startOffsetSeconds * sampleRate))
        self.currentGain = initialGain
        self.targetGain = targetGain
        self.rngState = UInt32.random(in: 1...UInt32.max)

        // Precompute one-pole lowpass coefficient using the tighter of variation and global cutoff
        let variationCutoff = variation.lowpassCutoffHz > 0 ? variation.lowpassCutoffHz : globalLowpassCutoffHz
        let cutoff = min(variationCutoff, globalLowpassCutoffHz)
        let rc = 1.0 / (2 * Float.pi * cutoff)
        let dt = 1.0 / sampleRate
        self.lpCoeff = dt / (rc + dt)

        // Initialize gain ramp if we have a fade-in
        if rampInSeconds > 0 && initialGain != targetGain {
            let frames = max(1, rampInSeconds * sampleRate)
            self.gainRampPerSample = (targetGain - initialGain) / frames
        }
    }

    // MARK: Main-thread control

    /// Set a new target gain with a linear ramp over `rampSeconds`.
    /// Called from main thread; `currentGain`/`targetGain`/`gainRampPerSample`
    /// are read on the audio thread. Writes here are individually atomic for
    /// 32-bit fields on iOS so we accept a small inconsistency window between
    /// the three writes — inaudible in practice.
    func setTargetGain(_ newTarget: Float, rampSeconds: Float) {
        targetGain = newTarget
        if rampSeconds <= 0 {
            currentGain = newTarget
            gainRampPerSample = 0
        } else {
            let frames = max(1, rampSeconds * sampleRate)
            gainRampPerSample = (newTarget - currentGain) / frames
        }
    }

    /// Request a fade-out; `finished` is set once currentGain reaches 0.
    func beginStop(fadeOutSeconds: Float) {
        isStopping = true
        setTargetGain(0, rampSeconds: fadeOutSeconds)
    }

    // MARK: Audio thread

    /// Render `frames` samples into `data`, writing mono output.
    func render(into data: UnsafeMutablePointer<Float>, frames: Int) {
        let sr = sampleRate
        let twoPi: Float = 2 * .pi

        for i in 0..<frames {
            // Respect start delay (for layered drops)
            if pendingDelayFrames > 0 {
                data[i] = 0
                pendingDelayFrames -= 1
                continue
            }
            if finished {
                data[i] = 0
                continue
            }

            // Time-varying pitch (exponential decay for drops)
            let pitch: Float
            if pitchDecayRate > 0 {
                let decayFactor = expf(-elapsed * pitchDecayRate)
                pitch = effectiveEndFreq + (effectiveStartFreq - effectiveEndFreq) * decayFactor
            } else {
                pitch = effectiveStartFreq
            }

            // LFO update
            var lfo: Float = 0
            if modulationRateHz > 0 {
                lfoPhase += modulationRateHz / sr
                if lfoPhase >= 1 { lfoPhase -= 1 }
                lfo = sinf(lfoPhase * twoPi)
            }

            // Amplitude envelope
            var env: Float = 1
            if !isLoop {
                if elapsed < attackTime {
                    env = elapsed / max(0.0005, attackTime)
                } else {
                    let decayElapsed = elapsed - attackTime
                    // Sharpen the decay so drops feel like drops and not sine beeps
                    let tau = max(0.001, decayTime * 0.35)
                    env = expf(-decayElapsed / tau)
                }
                if env < 0.001 && elapsed > attackTime {
                    finished = true
                }
            }

            // Base signal
            var sample: Float = 0
            switch synthesis {
            case .dropletBody, .starterDrop:
                let tone = sinf(phase * twoPi)
                if noiseMix > 0 {
                    sample = tone * (1 - noiseMix) + nextNoise() * noiseMix
                } else {
                    sample = tone
                }
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .dropletTail:
                sample = sinf(phase * twoPi)
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .surfaceSplash:
                let noise = nextNoise()
                let tone = sinf(phase * twoPi)
                sample = noise * noiseMix + tone * (1 - noiseMix)
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .softBed:
                let noise = nextNoise()
                noiseState += 0.015 * (noise - noiseState)
                let tone = sinf(phase * twoPi) * (1 - noiseMix)
                sample = noiseState * noiseMix + tone
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .slowPulse:
                let base = sinf(phase * twoPi)
                let breath = 0.5 + 0.5 * sinf(lfoPhase * twoPi)
                sample = base * breath
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .rippleSoft:
                let noise = nextNoise()
                noiseState += 0.04 * (noise - noiseState)
                let tone = sinf(phase * twoPi)
                sample = noiseState * noiseMix + tone * (1 - noiseMix)
                sample *= (1 + modulationDepth * lfo)
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }

            case .rippleTexture:
                let noise = nextNoise()
                noiseState += 0.10 * (noise - noiseState)
                let tone = sinf(phase * twoPi)
                sample = noiseState * noiseMix + tone * (1 - noiseMix)
                sample *= (1 + modulationDepth * lfo)
                phase += pitch / sr
                if phase >= 1 { phase -= 1 }
            }

            // One-pole lowpass
            lpState += lpCoeff * (sample - lpState)
            sample = lpState

            // Gain ramp toward target
            if gainRampPerSample != 0 {
                currentGain += gainRampPerSample
                let reached = (gainRampPerSample > 0 && currentGain >= targetGain)
                    || (gainRampPerSample < 0 && currentGain <= targetGain)
                if reached {
                    currentGain = targetGain
                    gainRampPerSample = 0
                    if isStopping && targetGain == 0 {
                        finished = true
                    }
                }
            }

            data[i] = sample * env * totalGain * currentGain
            elapsed += 1 / sr
        }
    }

    // MARK: - RNG

    /// LCG-based white noise in -1...1. Safe on audio thread (no locks/syscalls).
    @inline(__always)
    private func nextNoise() -> Float {
        rngState = rngState &* 1_664_525 &+ 1_013_904_223
        // Map high bits to -1...1
        let s = Int32(bitPattern: rngState)
        return Float(s) / Float(Int32.max)
    }
}
