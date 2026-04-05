import SwiftUI

final class FeedbackCoordinator: ObservableObject {
    private let hapticService = HapticService()
    private let audioService = AudioService()
    private let dragThrottle: Throttle

    var onEffect: ((VisualEffectItem) -> Void)?

    init() {
        self.dragThrottle = Throttle(interval: AppConstants.Timing.swipeThrottleInterval)
    }

    func configure(settings: SettingsStore) {
        audioService.setEnabled(settings.soundEnabled)
        hapticService.setStrength(settings.hapticStrength)
        if !settings.hapticsEnabled {
            hapticService.stopAll()
        }
    }

    func prepare() {
        hapticService.prepareIfNeeded()
        audioService.prepareIfNeeded()
    }

    // MARK: - Tap

    func handleTap(mode: InteractionMode, location: CGPoint, settings: SettingsStore) {
        let hapticPreset = HapticPatternCatalog.preset(for: mode, phase: .tap)

        if settings.hapticsEnabled {
            hapticService.setStrength(settings.hapticStrength)
            hapticService.playTransient(
                intensity: hapticPreset.intensity,
                sharpness: hapticPreset.sharpness
            )
        }

        if settings.soundEnabled {
            if mode == .water {
                audioService.playWaterTap()
            } else if let asset = SoundRouting.oneShotAsset(for: mode, phase: .tap) {
                audioService.playOneShot(asset)
            }
        }

        let effect = EffectFactory.create(for: mode, phase: .tap, at: location)
        onEffect?(effect)
    }

    // MARK: - Long Press

    func handleLongPressBegan(mode: InteractionMode, location: CGPoint, settings: SettingsStore) {
        let hapticPreset = HapticPatternCatalog.preset(for: mode, phase: .longPressBegan)

        if settings.hapticsEnabled {
            hapticService.setStrength(settings.hapticStrength)
            hapticService.startContinuous(
                intensity: hapticPreset.intensity,
                sharpness: hapticPreset.sharpness
            )
        }

        if settings.soundEnabled {
            if mode == .water {
                audioService.startWaterHold()
            } else if let asset = SoundRouting.loopAsset(for: mode, phase: .longPressBegan) {
                audioService.startLoop(asset)
            }
        }

        let effect = EffectFactory.create(for: mode, phase: .longPressBegan, at: location)
        onEffect?(effect)
    }

    func handleLongPressChanged(mode: InteractionMode, location: CGPoint, settings: SettingsStore) {
        let hapticPreset = HapticPatternCatalog.preset(for: mode, phase: .longPressChanged)

        if settings.hapticsEnabled {
            hapticService.updateContinuous(
                intensity: hapticPreset.intensity,
                sharpness: hapticPreset.sharpness
            )
        }

        let effect = EffectFactory.create(for: mode, phase: .longPressChanged, at: location)
        onEffect?(effect)
    }

    func handleLongPressEnded(mode: InteractionMode, settings: SettingsStore) {
        hapticService.stopContinuous()

        if mode == .water {
            audioService.stopWaterHold()
        } else {
            audioService.stopLoop(fadeOut: true)
        }

        if mode == .bubble {
            if settings.hapticsEnabled {
                let hapticPreset = HapticPatternCatalog.preset(for: mode, phase: .longPressEnded)
                hapticService.playTransient(
                    intensity: hapticPreset.intensity,
                    sharpness: hapticPreset.sharpness
                )
            }
            if settings.soundEnabled, let asset = SoundRouting.oneShotAsset(for: mode, phase: .longPressEnded) {
                audioService.playOneShot(asset)
            }
        }
    }

    // MARK: - Drag

    func handleDragChanged(mode: InteractionMode, location: CGPoint, velocity: CGSize, settings: SettingsStore) {
        dragThrottle.execute { [weak self] in
            guard let self = self else { return }

            let hapticPreset = HapticPatternCatalog.preset(for: mode, phase: .dragChanged)

            if settings.hapticsEnabled {
                self.hapticService.setStrength(settings.hapticStrength)
                self.hapticService.playTransient(
                    intensity: hapticPreset.intensity * 0.7,
                    sharpness: hapticPreset.sharpness
                )
            }

            if settings.soundEnabled {
                let speed = sqrt(velocity.width * velocity.width + velocity.height * velocity.height)

                if mode == .water {
                    self.audioService.updateWaterSwipe(speed: Float(speed))
                } else if let asset = SoundRouting.loopAsset(for: mode, phase: .dragChanged) {
                    let normalizedSpeed = min(Float(speed) / 1000.0, 1.0)
                    let vol = AppConstants.Audio.loopVolume * (0.5 + 0.5 * normalizedSpeed)
                    self.audioService.startLoop(asset)
                    self.audioService.updateLoop(volume: vol)
                }
            }

            let effect = EffectFactory.create(for: mode, phase: .dragChanged, at: location)
            self.onEffect?(effect)
        }
    }

    func handleDragEnded(mode: InteractionMode) {
        hapticService.stopContinuous()

        if mode == .water {
            audioService.stopWaterSwipe()
        } else {
            audioService.stopLoop(fadeOut: true)
        }
    }

    // MARK: - Stop

    func stopAll() {
        hapticService.stopAll()
        audioService.stopAll()
    }

    func shutdown() {
        hapticService.shutdown()
        audioService.shutdown()
    }
}
