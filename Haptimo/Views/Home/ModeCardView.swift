import SwiftUI

struct ModeCardView: View {
    let mode: InteractionMode
    let theme: ThemeStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: mode.iconName)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(Color.modeAccent(for: mode, theme: theme))

                Spacer()
            }

            Text(mode.title)
                .font(.system(size: 20, weight: .medium, design: .default))
                .foregroundStyle(theme.textPrimary)

            Text(mode.shortDescription)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(theme.textSecondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppConstants.UI.cardCornerRadius)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppConstants.UI.cardCornerRadius)
                .stroke(
                    Color.modeAccent(for: mode, theme: theme).opacity(0.15),
                    lineWidth: 0.5
                )
        )
        .shadow(color: Color.modeAccent(for: mode, theme: theme).opacity(0.08), radius: 12, y: 4)
    }
}
