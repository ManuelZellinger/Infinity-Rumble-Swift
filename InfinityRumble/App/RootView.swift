import SwiftUI

enum AppScreen: Hashable {
    case home, friends, settings, playSetup, game, ballCustomizer, qrScanner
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
                    case .qrScanner: QRScannerView { name in
                        appState.addFriend(name: name)
                    }
                    }
                }
        }
        .tint(appState.accent)
        .onAppear { consumeDeepLink() }
        .onChange(of: IRDeepLink.pending != nil) { _, _ in consumeDeepLink() }
    }

    private func consumeDeepLink() {
        guard let t = IRDeepLink.pending else { return }
        IRDeepLink.pending = nil
        switch t {
        case .playSetup: path.append(AppScreen.playSetup)
        case .friends: path.append(AppScreen.friends)
        case .settings: path.append(AppScreen.settings)
        }
    }
}
