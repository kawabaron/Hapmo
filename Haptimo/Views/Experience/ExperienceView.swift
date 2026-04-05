import SwiftUI

struct ExperienceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: ExperienceViewModel

    private let mode: InteractionMode

    init(mode: InteractionMode, settings: SettingsStore) {
        self.mode = mode
        let coordinator = FeedbackCoordinator()
        _viewModel = StateObject(wrappedValue: ExperienceViewModel(
            mode: mode,
            settings: settings,
            coordinator: coordinator
        ))
    }

    var body: some View {
        ZStack {
            // Background
            AppBackgroundView(theme: viewModel.theme)

            // Canvas
            ExperienceCanvasView(viewModel: viewModel)

            // UI overlay
            VStack {
                // Mode name
                Text(mode.title)
                    .font(.system(size: 14, weight: .light, design: .default))
                    .foregroundStyle(.white.opacity(0.35))
                    .padding(.top, 16)

                Spacer()

                // Bottom control bar
                BottomControlBarView(
                    isSoundEnabled: viewModel.isSoundEnabled,
                    hapticStrength: viewModel.hapticStrength,
                    theme: viewModel.theme,
                    onToggleSound: { viewModel.toggleSound() },
                    onCycleHaptics: { viewModel.cycleHapticStrength() },
                    onBack: { dismiss() }
                )
                .padding(.bottom, 16)
            }
        }
        .navigationBarHidden(true)
        .statusBarHidden(true)
        .onDisappear {
            viewModel.onDisappear()
        }
        .onChange(of: scenePhase) { _, newPhase in
            viewModel.handleScenePhase(newPhase)
        }
    }
}
