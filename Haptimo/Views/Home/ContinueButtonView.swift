import SwiftUI

struct ContinueButtonView: View {
    let mode: InteractionMode
    let theme: ThemeStyle
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                    .font(.system(size: 12))

                Text("Continue \(mode.title)")
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(theme.textPrimary)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(theme.accent.opacity(0.15))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(theme.accent.opacity(0.2), lineWidth: 0.5)
            )
        }
    }
}
