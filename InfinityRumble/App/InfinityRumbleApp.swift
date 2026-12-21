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
                .onAppear {
                    appState.resealIfNeeded()
                    if appState.soundEffects {
                        SpatialAudioEngine.shared.start()
                    }
                }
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
    }
}
