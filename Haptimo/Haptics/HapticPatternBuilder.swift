import CoreHaptics

struct HapticPatternBuilder {
    static func transientEvent(intensity: Float, sharpness: Float, time: TimeInterval = 0) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: time
        )
    }

    static func continuousEvent(intensity: Float, sharpness: Float, duration: TimeInterval = 30) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: 0,
            duration: duration
        )
    }

    static func transientPattern(intensity: Float, sharpness: Float) throws -> CHHapticPattern {
        let event = transientEvent(intensity: intensity, sharpness: sharpness)
        return try CHHapticPattern(events: [event], parameters: [])
    }

    static func continuousPattern(intensity: Float, sharpness: Float, duration: TimeInterval = 30) throws -> CHHapticPattern {
        let event = continuousEvent(intensity: intensity, sharpness: sharpness, duration: duration)
        return try CHHapticPattern(events: [event], parameters: [])
    }
}
