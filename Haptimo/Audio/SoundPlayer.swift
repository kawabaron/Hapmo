import AVFoundation
import Foundation

final class SoundPlayer {
    private var engine: AVAudioEngine?
    private var oneShotNodes: [AVAudioSourceNode] = []
    private var loopNode: AVAudioSourceNode?
    private var loopMixer: AVAudioMixerNode?

    // Legacy single-loop state (Bubble/Pulse backward compat)
    private var loopPhase: Float = 0
    private var loopFrequency: Float = 440
    private var loopWaveform: SoundWaveform = .sine
    private var loopVolume: Float = 0
    private var targetLoopVolume: Float = 0
    private var isLooping: Bool = false

    // Multi-loop state (Voice-based, for Water layered playback)
    private var loopVoices: [LoopID: (voice: Voice, node: AVAudioSourceNode)] = [:]

    let sampleRate: Float = 44100
    private let volumeRampSpeed: Float = 0.005

    private var activeSoundCount: Int = 0
    private let maxSounds = AppConstants.Audio.maxSimultaneousSounds

    func prepare() {
        guard engine == nil else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            LoggerService.log("AudioSession setup failed: \(error)", level: .error)
        }

        let eng = AVAudioEngine()
        engine = eng

        let mixer = AVAudioMixerNode()
        loopMixer = mixer
        eng.attach(mixer)
        eng.connect(mixer, to: eng.mainMixerNode, format: nil)

        do {
            try eng.start()
        } catch {
            LoggerService.log("AVAudioEngine start failed: \(error)", level: .error)
            engine = nil
        }
    }

    func playOneShot(asset: SoundAsset, volume: Float) {
        guard let engine = engine, engine.isRunning else { return }
        guard activeSoundCount < maxSounds else { return }

        let freq = asset.baseFrequency
        let decay = asset.decayTime
        let waveform = asset.waveform
        var phase: Float = 0
        var elapsed: Float = 0
        let sr = sampleRate
        let vol = volume
        var finished = false

        activeSoundCount += 1

        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sr), channels: 1)!
        let sourceNode = AVAudioSourceNode { [weak self] _, _, frameCount, bufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(bufferList)
            let buf = ablPointer[0]
            let frames = Int(frameCount)
            guard let data = buf.mData?.assumingMemoryBound(to: Float.self) else { return noErr }

            for i in 0..<frames {
                if finished {
                    data[i] = 0
                    continue
                }
                let envelope = max(0, 1.0 - elapsed / decay)
                if envelope <= 0 {
                    finished = true
                    data[i] = 0
                    continue
                }
                let sample = Self.generateSample(phase: phase, waveform: waveform)
                data[i] = sample * envelope * vol
                phase += freq / sr
                if phase >= 1.0 { phase -= 1.0 }
                elapsed += 1.0 / sr
            }
            return noErr
        }

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)

        DispatchQueue.main.asyncAfter(deadline: .now() + Double(decay) + 0.05) { [weak self, weak engine] in
            guard let engine = engine else { return }
            engine.detach(sourceNode)
            self?.activeSoundCount -= 1
        }
    }

    func startLoop(asset: SoundAsset, volume: Float) {
        guard let engine = engine, engine.isRunning else { return }
        stopLoop(fadeOut: false)

        loopFrequency = asset.baseFrequency
        loopWaveform = asset.waveform
        loopVolume = 0
        targetLoopVolume = volume
        loopPhase = 0
        isLooping = true

        let sr = sampleRate
        let rampSpeed = volumeRampSpeed

        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sr), channels: 1)!
        let node = AVAudioSourceNode { [weak self] _, _, frameCount, bufferList -> OSStatus in
            guard let self = self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(bufferList)
            let buf = ablPointer[0]
            let frames = Int(frameCount)
            guard let data = buf.mData?.assumingMemoryBound(to: Float.self) else { return noErr }

            for i in 0..<frames {
                if self.loopVolume < self.targetLoopVolume {
                    self.loopVolume = min(self.loopVolume + rampSpeed, self.targetLoopVolume)
                } else if self.loopVolume > self.targetLoopVolume {
                    self.loopVolume = max(self.loopVolume - rampSpeed, self.targetLoopVolume)
                }

                let sample = Self.generateSample(phase: self.loopPhase, waveform: self.loopWaveform)

                // Add gentle modulation for organic feel
                let mod = 1.0 + 0.1 * sin(self.loopPhase * 0.01)
                data[i] = sample * self.loopVolume * Float(mod)

                self.loopPhase += self.loopFrequency / sr
                if self.loopPhase >= 1.0 { self.loopPhase -= 1.0 }
            }
            return noErr
        }

        loopNode = node
        engine.attach(node)
        if let mixer = loopMixer {
            engine.connect(node, to: mixer, format: format)
        } else {
            engine.connect(node, to: engine.mainMixerNode, format: format)
        }
    }

    func updateLoop(volume: Float) {
        targetLoopVolume = volume
    }

    func stopLoop(fadeOut: Bool) {
        guard isLooping else { return }

        if fadeOut {
            targetLoopVolume = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + AppConstants.Timing.loopFadeOutDuration) { [weak self] in
                self?.removeLoopNode()
            }
        } else {
            removeLoopNode()
        }
    }

    private func removeLoopNode() {
        isLooping = false
        if let node = loopNode, let engine = engine {
            engine.detach(node)
        }
        loopNode = nil
        loopVolume = 0
        targetLoopVolume = 0
    }

    func stopAll() {
        stopLoop(fadeOut: false)
        stopAllLoopVoices(fadeOutSeconds: 0)
    }

    func shutdown() {
        stopAll()
        engine?.stop()
        engine = nil
        loopMixer = nil
    }

    // MARK: - Legacy waveform generator (Bubble/Pulse)

    static func generateSample(phase: Float, waveform: SoundWaveform) -> Float {
        let twoPi = Float.pi * 2
        let p = phase * twoPi

        switch waveform {
        case .sine:
            return sin(p)
        case .triangle:
            let normalized = phase.truncatingRemainder(dividingBy: 1.0)
            return normalized < 0.5 ? (4 * normalized - 1) : (3 - 4 * normalized)
        case .softSquare:
            return tanh(2.0 * sin(p))
        case .sineWithNoise:
            let noise = Float.random(in: -0.15...0.15)
            return sin(p) * 0.85 + noise
        }
    }

    // MARK: - Voice-based one-shot (Water tap layers)

    /// Play a single one-shot voice from a SoundVariation.
    /// The voice auto-detaches when its envelope finishes.
    func playVariationOneShot(
        variation: SoundVariation,
        humanized: HumanizedParams = .identity,
        categoryGain: Float = 1.0
    ) {
        guard let engine = engine, engine.isRunning else { return }
        guard activeSoundCount < maxSounds else { return }

        let voice = Voice(
            variation: variation,
            humanized: humanized,
            categoryGainMultiplier: categoryGain,
            sampleRate: sampleRate,
            initialGain: 1.0,
            targetGain: 1.0,
            globalLowpassCutoffHz: AppConstants.Audio.Water.globalLowpassCutoffHz,
            rampInSeconds: 0
        )

        activeSoundCount += 1

        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 1)!
        let sourceNode = AVAudioSourceNode { _, _, frameCount, bufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(bufferList)
            let buf = ablPointer[0]
            let frames = Int(frameCount)
            guard let data = buf.mData?.assumingMemoryBound(to: Float.self) else { return noErr }
            voice.render(into: data, frames: frames)
            return noErr
        }

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)

        // Schedule cleanup based on nominal duration + delay + safety margin
        let cleanupDelay = Double(variation.nominalDuration + humanized.startOffsetSeconds) + 0.1
        DispatchQueue.main.asyncAfter(deadline: .now() + cleanupDelay) { [weak self, weak engine] in
            guard let engine = engine else { return }
            engine.detach(sourceNode)
            self?.activeSoundCount -= 1
        }
    }

    // MARK: - Voice-based multi-loop (Water swipe/hold layers)

    /// Start a loop voice identified by `id`. If a voice with the same ID is already
    /// running, it will be stopped immediately before starting the new one.
    func startLoopVoice(
        id: LoopID,
        variation: SoundVariation,
        humanized: HumanizedParams = .identity,
        categoryGain: Float = 1.0,
        fadeInSeconds: Float
    ) {
        guard let engine = engine, engine.isRunning else { return }

        // Stop existing voice for this ID without fade (replaced immediately)
        if loopVoices[id] != nil {
            stopLoopVoice(id: id, fadeOutSeconds: 0)
        }

        let voice = Voice(
            variation: variation,
            humanized: humanized,
            categoryGainMultiplier: categoryGain,
            sampleRate: sampleRate,
            initialGain: 0,
            targetGain: 1.0,
            globalLowpassCutoffHz: AppConstants.Audio.Water.globalLowpassCutoffHz,
            rampInSeconds: fadeInSeconds
        )

        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 1)!
        let sourceNode = AVAudioSourceNode { _, _, frameCount, bufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(bufferList)
            let buf = ablPointer[0]
            let frames = Int(frameCount)
            guard let data = buf.mData?.assumingMemoryBound(to: Float.self) else { return noErr }
            voice.render(into: data, frames: frames)
            return noErr
        }

        engine.attach(sourceNode)
        if let mixer = loopMixer {
            engine.connect(sourceNode, to: mixer, format: format)
        } else {
            engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        }

        loopVoices[id] = (voice: voice, node: sourceNode)
    }

    /// Update the target gain of a running loop voice.
    func updateLoopVoice(id: LoopID, targetGain: Float, rampSeconds: Float = 0.05) {
        guard let entry = loopVoices[id] else { return }
        entry.voice.setTargetGain(targetGain, rampSeconds: rampSeconds)
    }

    /// Stop a running loop voice with a fade-out, then detach its node.
    func stopLoopVoice(id: LoopID, fadeOutSeconds: Float) {
        guard let entry = loopVoices[id] else { return }

        if fadeOutSeconds <= 0 {
            // Immediate stop
            entry.voice.finished = true
            if let engine = engine {
                engine.detach(entry.node)
            }
            loopVoices.removeValue(forKey: id)
        } else {
            entry.voice.beginStop(fadeOutSeconds: fadeOutSeconds)
            // Schedule cleanup after fade completes
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(fadeOutSeconds) + 0.05) { [weak self, weak engine] in
                guard let engine = engine else { return }
                // Only detach if it's still the same voice (not replaced in the meantime)
                if let current = self?.loopVoices[id], current.voice === entry.voice {
                    engine.detach(entry.node)
                    self?.loopVoices.removeValue(forKey: id)
                }
            }
        }
    }

    /// Whether a loop voice with the given ID is currently running.
    func isLoopVoiceActive(_ id: LoopID) -> Bool {
        loopVoices[id] != nil
    }

    /// Stop all Voice-based loop voices.
    func stopAllLoopVoices(fadeOutSeconds: Float) {
        let ids = Array(loopVoices.keys)
        for id in ids {
            stopLoopVoice(id: id, fadeOutSeconds: fadeOutSeconds)
        }
    }
}
