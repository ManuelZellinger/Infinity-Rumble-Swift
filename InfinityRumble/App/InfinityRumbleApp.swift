import SwiftUI

@main
struct InfinityRumbleApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.theme.colorScheme)
                .onAppear {
                    appState.reduceMotion = reduceMotion
                }
        }
    }
}
