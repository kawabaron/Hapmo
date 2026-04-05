import CoreHaptics
import UIKit

final class HapticService: HapticPlayable {
    private var engine: CHHapticEngine?
    private var continuousPlayer: CHHapticAdvancedPatternPlayer?
    private var strengthMultiplier: Float = 1.0

    var supportsHaptics: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    func setStrength(_ strength: HapticStrength) {
        strengthMultiplier = strength.multiplier
    }

    func prepareIfNeeded() {
        guard supportsHaptics else { return }
        guard engine == nil else { return }

        do {
            let eng = try CHHapticEngine()
            eng.playsHapticsOnly = true
            eng.isAutoShutdownEnabled = true

            eng.stoppedHandler = { [weak self] reason in
                LoggerService.log("Haptic engine stopped: \(reason.rawValue)", level: .warning)
                self?.engine = nil
            }
            eng.resetHandler = { [weak self] in
                LoggerService.log("Haptic engine reset", level: .info)
                do {
                    try self?.engine?.start()
                } catch {
                    LoggerService.log("Haptic engine restart failed: \(error)", level: .error)
                    self?.engine = nil
                }
            }

            try eng.start()
            engine = eng
        } catch {
            LoggerService.log("Haptic engine init failed: \(error)", level: .error)
            engine = nil
        }
    }

    func playTransient(intensity: Float, sharpness: Float) {
        guard supportsHaptics else { return }
        prepareIfNeeded()
        guard let engine = engine else { return }

        let scaledIntensity = min(1.0, intensity * strengthMultiplier)
        let scaledSharpness = min(1.0, sharpness)

        do {
            let pattern = try HapticPatternBuilder.transientPattern(
                intensity: scaledIntensity,
                sharpness: scaledSharpness
            )
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            LoggerService.log("Transient haptic failed: \(error)", level: .error)
        }
    }

    func startContinuous(intensity: Float, sharpness: Float) {
        guard supportsHaptics else { return }
        prepareIfNeeded()
        guard let engine = engine else { return }

        stopContinuous()

        let scaledIntensity = min(1.0, intensity * strengthMultiplier)

        do {
            let pattern = try HapticPatternBuilder.continuousPattern(
                intensity: scaledIntensity,
                sharpness: sharpness,
                duration: 30
            )
            let player = try engine.makeAdvancedPlayer(with: pattern)
            continuousPlayer = player
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            LoggerService.log("Continuous haptic start failed: \(error)", level: .error)
        }
    }

    func updateContinuous(intensity: Float, sharpness: Float) {
        guard let player = continuousPlayer else { return }

        let scaledIntensity = min(1.0, intensity * strengthMultiplier)

        let intensityParam = CHHapticDynamicParameter(
            parameterID: .hapticIntensityControl,
            value: scaledIntensity,
            relativeTime: 0
        )
        let sharpnessParam = CHHapticDynamicParameter(
            parameterID: .hapticSharpnessControl,
            value: sharpness,
            relativeTime: 0
        )

        do {
            try player.sendParameters([intensityParam, sharpnessParam], atTime: CHHapticTimeImmediate)
        } catch {
            LoggerService.log("Continuous haptic update failed: \(error)", level: .error)
        }
    }

    func stopContinuous() {
        guard let player = continuousPlayer else { return }
        do {
            try player.stop(atTime: CHHapticTimeImmediate)
        } catch {
            LoggerService.log("Continuous haptic stop failed: \(error)", level: .error)
        }
        continuousPlayer = nil
    }

    func stopAll() {
        stopContinuous()
    }

    func shutdown() {
        stopAll()
        engine?.stop()
        engine = nil
    }
}
