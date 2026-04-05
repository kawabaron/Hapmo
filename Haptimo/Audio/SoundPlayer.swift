import AVFoundation
import Foundation

final class SoundPlayer {
    private var engine: AVAudioEngine?
    private var oneShotNodes: [AVAudioSourceNode] = []
    private var loopNode: AVAudioSourceNode?
    private var loopMixer: AVAudioMixerNode?

    private var loopPhase: Float = 0
    private var loopFrequency: Float = 440
    private var loopWaveform: SoundWaveform = .sine
    private var loopVolume: Float = 0
    private var targetLoopVolume: Float = 0
    private var isLooping: Bool = false

    private let sampleRate: Float = 44100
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
    }

    func shutdown() {
        stopAll()
        engine?.stop()
        engine = nil
        loopMixer = nil
    }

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
}
