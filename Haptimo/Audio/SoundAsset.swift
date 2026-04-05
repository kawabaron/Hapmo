import Foundation

enum SoundAsset: String, CaseIterable {
    case waterTap
    case waterHoldLoop
    case waterDragLoop
    case bubbleTap
    case bubbleHoldBuild
    case bubbleReleasePop
    case bubbleDragLoop
    case pulseTap
    case pulseHoldLoop
    case pulseDragLoop

    var isLoop: Bool {
        switch self {
        case .waterHoldLoop, .waterDragLoop,
             .bubbleHoldBuild, .bubbleDragLoop,
             .pulseHoldLoop, .pulseDragLoop:
            return true
        default:
            return false
        }
    }

    var baseFrequency: Float {
        switch self {
        case .waterTap: return 800
        case .waterHoldLoop: return 400
        case .waterDragLoop: return 600
        case .bubbleTap: return 1200
        case .bubbleHoldBuild: return 900
        case .bubbleReleasePop: return 1400
        case .bubbleDragLoop: return 1000
        case .pulseTap: return 180
        case .pulseHoldLoop: return 120
        case .pulseDragLoop: return 200
        }
    }

    var decayTime: Float {
        switch self {
        case .waterTap: return 0.3
        case .waterHoldLoop: return 0
        case .waterDragLoop: return 0
        case .bubbleTap: return 0.15
        case .bubbleHoldBuild: return 0
        case .bubbleReleasePop: return 0.2
        case .bubbleDragLoop: return 0
        case .pulseTap: return 0.4
        case .pulseHoldLoop: return 0
        case .pulseDragLoop: return 0
        }
    }

    var waveform: SoundWaveform {
        switch self {
        case .waterTap, .waterHoldLoop, .waterDragLoop:
            return .sine
        case .bubbleTap, .bubbleReleasePop:
            return .sineWithNoise
        case .bubbleHoldBuild, .bubbleDragLoop:
            return .softSquare
        case .pulseTap, .pulseHoldLoop, .pulseDragLoop:
            return .triangle
        }
    }
}

enum SoundWaveform {
    case sine
    case triangle
    case softSquare
    case sineWithNoise
}
