import Foundation

enum SoundRouting {
    static func oneShotAsset(for mode: InteractionMode, phase: TouchPhase) -> SoundAsset? {
        switch (mode, phase) {
        case (.water, .tap): return .waterTap
        case (.bubble, .tap): return .bubbleTap
        case (.bubble, .longPressEnded): return .bubbleReleasePop
        case (.pulse, .tap): return .pulseTap
        default: return nil
        }
    }

    static func loopAsset(for mode: InteractionMode, phase: TouchPhase) -> SoundAsset? {
        switch (mode, phase) {
        case (.water, .longPressBegan): return .waterHoldLoop
        case (.water, .dragChanged): return .waterDragLoop
        case (.bubble, .longPressBegan): return .bubbleHoldBuild
        case (.bubble, .dragChanged): return .bubbleDragLoop
        case (.pulse, .longPressBegan): return .pulseHoldLoop
        case (.pulse, .dragChanged): return .pulseDragLoop
        default: return nil
        }
    }
}
