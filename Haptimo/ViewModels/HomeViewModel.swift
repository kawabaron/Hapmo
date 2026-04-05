import SwiftUI

final class HomeViewModel: ObservableObject {
    @Published var selectedMode: InteractionMode?

    let modes: [InteractionMode] = InteractionMode.allCases

    private let settings: SettingsStore

    var lastMode: InteractionMode? {
        settings.lastMode
    }

    var showOnboardingHint: Bool {
        !settings.hasSeenOnboarding
    }

    init(settings: SettingsStore) {
        self.settings = settings
    }

    func dismissOnboarding() {
        settings.hasSeenOnboarding = true
    }

    func selectMode(_ mode: InteractionMode) {
        settings.updateLastMode(mode)
        selectedMode = mode
    }

    func continueLastMode() {
        guard let mode = lastMode else { return }
        selectMode(mode)
    }
}
