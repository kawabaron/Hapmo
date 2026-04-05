import SwiftUI

final class SettingsViewModel: ObservableObject {
    let settings: SettingsStore

    init(settings: SettingsStore) {
        self.settings = settings
    }

    var soundEnabled: Binding<Bool> {
        Binding(
            get: { self.settings.soundEnabled },
            set: { self.settings.soundEnabled = $0 }
        )
    }

    var hapticsEnabled: Binding<Bool> {
        Binding(
            get: { self.settings.hapticsEnabled },
            set: { self.settings.hapticsEnabled = $0 }
        )
    }

    var hapticStrength: HapticStrength {
        get { settings.hapticStrength }
        set { settings.hapticStrength = newValue }
    }

    var theme: ThemeStyle {
        get { settings.theme }
        set { settings.theme = newValue }
    }

    func resetOnboarding() {
        settings.resetOnboarding()
    }

    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
}
