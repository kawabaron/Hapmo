import Foundation

final class AudioService {
    private let soundPlayer = SoundPlayer()
    private lazy var waterMixer = WaterLayerMixer(player: soundPlayer)
    private var isEnabled: Bool = true
    private var isLoopActive: Bool = false

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        if !enabled {
            stopAll()
        }
    }

    func prepareIfNeeded() {
        soundPlayer.prepare()
    }

    // MARK: - Legacy API (Bubble/Pulse)

    func playOneShot(_ asset: SoundAsset) {
        guard isEnabled else { return }
        soundPlayer.playOneShot(asset: asset, volume: AppConstants.Audio.defaultVolume)
    }

    func startLoop(_ asset: SoundAsset) {
        guard isEnabled else { return }
        isLoopActive = true
        soundPlayer.startLoop(asset: asset, volume: AppConstants.Audio.loopVolume)
    }

    func updateLoop(volume: Float) {
        guard isEnabled, isLoopActive else { return }
        soundPlayer.updateLoop(volume: volume)
    }

    func stopLoop(fadeOut: Bool = true) {
        guard isLoopActive else { return }
        isLoopActive = false
        soundPlayer.stopLoop(fadeOut: fadeOut)
    }

    // MARK: - Water API (layered, natural)

    func playWaterTap() {
        guard isEnabled else { return }
        waterMixer.playTap()
    }

    func startWaterSwipe(speed: Float) {
        guard isEnabled else { return }
        waterMixer.updateSwipe(speed: speed)
    }

    func updateWaterSwipe(speed: Float) {
        guard isEnabled else { return }
        waterMixer.updateSwipe(speed: speed)
    }

    func stopWaterSwipe() {
        waterMixer.stopSwipe()
    }

    func startWaterHold() {
        guard isEnabled else { return }
        waterMixer.startHold()
    }

    func stopWaterHold() {
        waterMixer.stopHold()
    }

    // MARK: - Lifecycle

    func stopAll() {
        isLoopActive = false
        soundPlayer.stopAll()
        waterMixer.stopAll()
    }

    func shutdown() {
        isLoopActive = false
        waterMixer.stopAll()
        soundPlayer.shutdown()
    }
}
