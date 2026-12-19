import SwiftUI

@main
struct InfinityRumbleApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.theme.colorScheme)
                .onAppear {
                    appState.reduceMotion = reduceMotion
                    appState.reduceTransparency = reduceTransparency
                }
                .onChange(of: reduceMotion) { _, v in appState.reduceMotion = v }
                .onChange(of: reduceTransparency) { _, v in appState.reduceTransparency = v }
        }
    }
}
