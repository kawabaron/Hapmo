import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @StateObject private var viewModel: HomeViewModel

    init(settings: SettingsStore) {
        _viewModel = StateObject(wrappedValue: HomeViewModel(settings: settings))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView(theme: settings.theme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        headerSection
                        modeCardsSection
                        continueSection
                        onboardingHint
                    }
                    .padding(.horizontal, AppConstants.UI.screenPadding)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: SettingsView(settings: settings)) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
            .navigationDestination(item: $viewModel.selectedMode) { mode in
                ExperienceView(mode: mode, settings: settings)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Spacer().frame(height: 50)

            Text("Haptimo")
                .font(.system(size: 34, weight: .thin, design: .default))
                .foregroundStyle(settings.theme.textPrimary)

            Text("触って、少し落ち着く")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(settings.theme.textSecondary)

            Spacer().frame(height: 36)
        }
    }

    // MARK: - Mode Cards

    private var modeCardsSection: some View {
        VStack(spacing: AppConstants.UI.cardSpacing) {
            ForEach(viewModel.modes) { mode in
                Button {
                    viewModel.selectMode(mode)
                } label: {
                    ModeCardView(mode: mode, theme: settings.theme)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Continue

    @ViewBuilder
    private var continueSection: some View {
        if let lastMode = viewModel.lastMode {
            VStack(spacing: 0) {
                Spacer().frame(height: 24)
                ContinueButtonView(mode: lastMode, theme: settings.theme) {
                    viewModel.continueLastMode()
                }
            }
        }
    }

    // MARK: - Onboarding Hint

    @ViewBuilder
    private var onboardingHint: some View {
        if viewModel.showOnboardingHint {
            VStack(spacing: 0) {
                Spacer().frame(height: 32)
                Text("タップ、長押し、スワイプで反応します")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(settings.theme.textSecondary.opacity(0.7))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                            viewModel.dismissOnboarding()
                        }
                    }
            }
        }
    }
}
