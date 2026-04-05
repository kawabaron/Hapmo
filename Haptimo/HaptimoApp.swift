import SwiftUI

@main
struct HaptimoApp: App {
    @StateObject private var settings = SettingsStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            HomeView(settings: settings)
                .environmentObject(settings)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background || newPhase == .inactive {
                LoggerService.log("App scenePhase: \(newPhase)", level: .info)
            }
        }
    }
}
