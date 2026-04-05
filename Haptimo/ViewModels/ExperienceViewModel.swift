import SwiftUI
import Combine

final class ExperienceViewModel: ObservableObject {
    @Published var effects: [VisualEffectItem] = []

    let mode: InteractionMode
    let settings: SettingsStore
    let coordinator: FeedbackCoordinator

    private var cleanupTimer: Timer?
    private var isLongPressing = false
    private var isDragging = false
    private var longPressTimer: Timer?

    var theme: ThemeStyle { settings.theme }
    var isSoundEnabled: Bool { settings.soundEnabled }
    var isHapticsEnabled: Bool { settings.hapticsEnabled }
    var hapticStrength: HapticStrength { settings.hapticStrength }

    init(mode: InteractionMode, settings: SettingsStore, coordinator: FeedbackCoordinator) {
        self.mode = mode
        self.settings = settings
        self.coordinator = coordinator

        coordinator.onEffect = { [weak self] effect in
            self?.addEffect(effect)
        }

        coordinator.prepare()
        startCleanupTimer()
    }

    // MARK: - Gesture Handlers

    func onTap(at location: CGPoint) {
        guard !isLongPressing, !isDragging else { return }
        coordinator.handleTap(mode: mode, location: location, settings: settings)
    }

    func onLongPressBegan(at location: CGPoint) {
        isLongPressing = true
        coordinator.handleLongPressBegan(mode: mode, location: location, settings: settings)

        // For pulse mode, add periodic effects during long press
        if mode == .pulse {
            longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
                guard let self = self, self.isLongPressing else { return }
                self.coordinator.handleLongPressChanged(mode: self.mode, location: location, settings: self.settings)
            }
        }
    }

    func onLongPressChanged(at location: CGPoint) {
        guard isLongPressing else { return }
        coordinator.handleLongPressChanged(mode: mode, location: location, settings: settings)
    }

    func onLongPressEnded() {
        guard isLongPressing else { return }
        isLongPressing = false
        longPressTimer?.invalidate()
        longPressTimer = nil
        coordinator.handleLongPressEnded(mode: mode, settings: settings)
    }

    func onDragChanged(at location: CGPoint, velocity: CGSize) {
        isDragging = true
        coordinator.handleDragChanged(mode: mode, location: location, velocity: velocity, settings: settings)
    }

    func onDragEnded() {
        isDragging = false
        coordinator.handleDragEnded(mode: mode)
    }

    func onDisappear() {
        isLongPressing = false
        isDragging = false
        longPressTimer?.invalidate()
        longPressTimer = nil
        cleanupTimer?.invalidate()
        cleanupTimer = nil
        coordinator.stopAll()
        coordinator.onEffect = nil
        effects.removeAll()
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            coordinator.prepare()
        case .inactive, .background:
            isLongPressing = false
            isDragging = false
            longPressTimer?.invalidate()
            longPressTimer = nil
            coordinator.stopAll()
        @unknown default:
            break
        }
    }

    // MARK: - Settings Toggles

    func toggleSound() {
        settings.soundEnabled.toggle()
        coordinator.configure(settings: settings)
    }

    func cycleHapticStrength() {
        let allCases = HapticStrength.allCases
        guard let currentIndex = allCases.firstIndex(of: settings.hapticStrength) else { return }
        let nextIndex = (currentIndex + 1) % allCases.count
        settings.hapticStrength = allCases[nextIndex]
        coordinator.configure(settings: settings)
    }

    // MARK: - Effects Management

    private func addEffect(_ effect: VisualEffectItem) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.effects.append(effect)
            if self.effects.count > AppConstants.Effects.maxActiveEffects {
                self.effects.removeFirst(self.effects.count - AppConstants.Effects.maxActiveEffects)
            }
        }
    }

    func cleanupExpiredEffects() {
        effects.removeAll { $0.isExpired }
    }

    private func startCleanupTimer() {
        cleanupTimer = Timer.scheduledTimer(
            withTimeInterval: AppConstants.Timing.effectCleanupInterval,
            repeats: true
        ) { [weak self] _ in
            self?.cleanupExpiredEffects()
        }
    }
}
