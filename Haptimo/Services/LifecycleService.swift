import SwiftUI

final class LifecycleService {
    private let coordinator: FeedbackCoordinator

    init(coordinator: FeedbackCoordinator) {
        self.coordinator = coordinator
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            coordinator.prepare()
            LoggerService.log("App became active", level: .info)
        case .inactive:
            coordinator.stopAll()
            LoggerService.log("App became inactive", level: .info)
        case .background:
            coordinator.stopAll()
            LoggerService.log("App entered background", level: .info)
        @unknown default:
            break
        }
    }
}
