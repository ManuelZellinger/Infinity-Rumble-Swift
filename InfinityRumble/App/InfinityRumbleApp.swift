import SwiftUI

@main
struct InfinityRumbleApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.theme.colorScheme)
                .irVisionChrome()
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 720)
        #endif

        #if os(macOS)
        Settings {
            SettingsView()
                .environmentObject(appState)
                .frame(width: 440, height: 560)
        }
        #endif

        #if os(visionOS)
        // Optional immersive space later — WindowGroup is the supported starting point
        WindowGroup(id: "arena-vol") {
            Text("Infinity Rumble Arena")
                .font(.extraLargeTitle)
        }
        .defaultSize(width: 1.2, height: 0.9, depth: 0.8, in: .meters)
        #endif
    }
}
