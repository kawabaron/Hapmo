import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    private var viewModel: SettingsViewModel {
        SettingsViewModel(settings: settings)
    }

    var body: some View {
        ZStack {
            AppBackgroundView(theme: settings.theme)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    Spacer().frame(height: 8)

                    // Sound section
                    settingsSection("Sound") {
                        ToggleRowView(title: "Sound", isOn: $settings.soundEnabled)
                    }

                    // Haptics section
                    settingsSection("Haptics") {
                        ToggleRowView(title: "Haptics Enabled", isOn: $settings.hapticsEnabled)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Haptic Strength")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundStyle(.white.opacity(0.85))

                            HStack(spacing: 8) {
                                ForEach(HapticStrength.allCases) { strength in
                                    strengthButton(strength)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    // Theme section
                    settingsSection("Theme") {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                ForEach(ThemeStyle.allCases) { theme in
                                    themeButton(theme)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    // Other section
                    settingsSection("Other") {
                        Button {
                            settings.resetOnboarding()
                        } label: {
                            HStack {
                                Text("Reset Onboarding")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundStyle(.white.opacity(0.85))
                                Spacer()
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                        }
                        .padding(.vertical, 4)

                        HStack {
                            Text("App Version")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundStyle(.white.opacity(0.85))
                            Spacer()
                            Text(viewModel.appVersion)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        .padding(.vertical, 4)
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, AppConstants.UI.screenPadding)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    // MARK: - Section Builder

    private func settingsSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: title)
            content()
        }
    }

    // MARK: - Strength Button

    private func strengthButton(_ strength: HapticStrength) -> some View {
        Button {
            settings.hapticStrength = strength
        } label: {
            Text(strength.displayName)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(settings.hapticStrength == strength ? .white : .white.opacity(0.5))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(settings.hapticStrength == strength
                              ? settings.theme.accent.opacity(0.3)
                              : Color.white.opacity(0.05))
                )
                .overlay(
                    Capsule()
                        .stroke(settings.hapticStrength == strength
                                ? settings.theme.accent.opacity(0.4)
                                : Color.white.opacity(0.08),
                                lineWidth: 0.5)
                )
        }
    }

    // MARK: - Theme Button

    private func themeButton(_ theme: ThemeStyle) -> some View {
        Button {
            settings.theme = theme
        } label: {
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: theme.backgroundGradient,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 56, height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(settings.theme == theme
                                    ? theme.accent.opacity(0.6)
                                    : Color.white.opacity(0.1),
                                    lineWidth: settings.theme == theme ? 1.5 : 0.5)
                    )

                Text(theme.displayName)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(settings.theme == theme ? .white.opacity(0.9) : .white.opacity(0.4))
            }
        }
    }
}
