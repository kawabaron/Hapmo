import SwiftUI

struct BottomControlBarView: View {
    let isSoundEnabled: Bool
    let hapticStrength: HapticStrength
    let theme: ThemeStyle
    let onToggleSound: () -> Void
    let onCycleHaptics: () -> Void
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Sound toggle
            Button(action: onToggleSound) {
                Image(systemName: isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
            }

            // Haptic strength
            Button(action: onCycleHaptics) {
                HStack(spacing: 4) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 12, weight: .regular))
                    Text(hapticStrength.displayName)
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(height: 36)
            }

            Spacer()

            // Back button
            Button(action: onBack) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
            }
        }
        .padding(.horizontal, 20)
        .frame(height: AppConstants.UI.controlBarHeight)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
        .padding(.horizontal, AppConstants.UI.controlBarPadding)
    }
}
