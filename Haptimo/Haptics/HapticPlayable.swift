import Foundation

protocol HapticPlayable {
    func playTransient(intensity: Float, sharpness: Float)
    func startContinuous(intensity: Float, sharpness: Float)
    func updateContinuous(intensity: Float, sharpness: Float)
    func stopContinuous()
    func stopAll()
}
