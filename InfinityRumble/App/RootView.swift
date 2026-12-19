import SwiftUI

enum AppScreen: Hashable {
    case home, friends, settings, playSetup, game, ballCustomizer
}

struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(path: $path)
                .navigationDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .home: HomeView(path: $path)
                    case .friends: FriendsView(path: $path)
                    case .settings: SettingsView()
                    case .playSetup: PlaySetupView(path: $path)
                    case .game: GameContainerView()
                    case .ballCustomizer: BallCustomizerView()
                    }
                }
        }
        .tint(appState.accent)
    }
}
