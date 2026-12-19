import SwiftUI
import TipKit

@main
struct InfinityRumbleApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    init() {
        IRTips.configure()
    }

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
        #if os(macOS)
        .defaultSize(width: 1100, height: 720)
        #endif

        #if os(macOS)
        Settings {
            SettingsView()
                .environmentObject(appState)
                .frame(width: 420, height: 520)
        }
        #endif
    }
}
