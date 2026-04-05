import Foundation

final class AudioService {
    private let soundPlayer = SoundPlayer()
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

    func stopAll() {
        isLoopActive = false
        soundPlayer.stopAll()
    }

    func shutdown() {
        isLoopActive = false
        soundPlayer.shutdown()
    }
}
