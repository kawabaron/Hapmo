import SwiftUI
import Combine

final class SettingsStore: ObservableObject {
    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: AppConstants.Keys.soundEnabled) }
    }
    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: AppConstants.Keys.hapticsEnabled) }
    }
    @Published var hapticStrength: HapticStrength {
        didSet { UserDefaults.standard.set(hapticStrength.rawValue, forKey: AppConstants.Keys.hapticStrength) }
    }
    @Published var theme: ThemeStyle {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: AppConstants.Keys.theme) }
    }
    @Published var lastMode: InteractionMode? {
        didSet {
            if let mode = lastMode {
                UserDefaults.standard.set(mode.rawValue, forKey: AppConstants.Keys.lastMode)
            } else {
                UserDefaults.standard.removeObject(forKey: AppConstants.Keys.lastMode)
            }
        }
    }
    @Published var hasSeenOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasSeenOnboarding, forKey: AppConstants.Keys.hasSeenOnboarding) }
    }

    init() {
        let defaults = UserDefaults.standard
        self.soundEnabled = defaults.object(forKey: AppConstants.Keys.soundEnabled) as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: AppConstants.Keys.hapticsEnabled) as? Bool ?? true

        if let raw = defaults.string(forKey: AppConstants.Keys.hapticStrength),
           let strength = HapticStrength(rawValue: raw) {
            self.hapticStrength = strength
        } else {
            self.hapticStrength = .medium
        }

        if let raw = defaults.string(forKey: AppConstants.Keys.theme),
           let t = ThemeStyle(rawValue: raw) {
            self.theme = t
        } else {
            self.theme = .dark
        }

        if let raw = defaults.string(forKey: AppConstants.Keys.lastMode),
           let mode = InteractionMode(rawValue: raw) {
            self.lastMode = mode
        } else {
            self.lastMode = nil
        }

        self.hasSeenOnboarding = defaults.bool(forKey: AppConstants.Keys.hasSeenOnboarding)
    }

    func updateLastMode(_ mode: InteractionMode) {
        lastMode = mode
    }

    func resetOnboarding() {
        hasSeenOnboarding = false
    }
}
