import SwiftUI

enum AppScreen: Hashable {
    case home, friends, settings, playSetup, game, ballCustomizer, qrScanner
    case shop, chests, quests, rankings, premium, passQuests, emotes
}

struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage("tutorialDone") private var tutorialDone = false
    @State private var path = NavigationPath()
    @State private var showTutorial = false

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
                    case .qrScanner: QRScannerView { name in appState.addFriend(name: name) }
                    case .shop: ShopView()
                    case .chests: ChestView()
                    case .quests, .passQuests: PassQuestsView()
                    case .rankings: RankingsView()
                    case .premium: PremiumShopView()
                    case .emotes: EmoteShopView()
                    }
                }
        }
        .tint(appState.accent)
        .onAppear {
            if !appState.integrityOK() { appState.reseal() }
            if !tutorialDone { showTutorial = true }
        }
        .sheet(isPresented: $showTutorial) {
            TutorialView {
                showTutorial = false
            }
            .environmentObject(appState)
            .presentationDetents([.medium, .large])
        }
    }
}
