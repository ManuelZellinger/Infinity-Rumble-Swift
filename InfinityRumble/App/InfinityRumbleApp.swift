import SwiftUI

@main
struct InfinityRumbleApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            #if os(tvOS)
            // Lightweight TV entry — expand with GCController for full arena
            RootView()
                .environmentObject(appState)
            #elseif os(visionOS)
            RootView()
                .environmentObject(appState)
            #else
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.theme.colorScheme)
            #endif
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

        #if os(visionOS)
        // Optional second window style later: ImmersiveSpace
        #endif
    }
}
