import AppIntents
import SwiftUI

// MARK: - Siri / Shortcuts / Spotlight (App Intents)
// Docs: https://developer.apple.com/documentation/AppIntents

enum IRRoute: String, AppEnum {
    case play, friends, settings

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Screen")
    static var caseDisplayRepresentations: [IRRoute: DisplayRepresentation] = [
        .play: "Play",
        .friends: "Friends",
        .settings: "Settings"
    ]
}

/// "Start a match in Infinity Rumble"
struct StartPlayIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Play"
    static var description = IntentDescription("Open Infinity Rumble play setup.")

    @MainActor
    func perform() async throws -> some IntentResult & OpensIntent {
        IRDeepLink.pending = .playSetup
        return .result()
    }
}

struct OpenFriendsIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Friends"
    static var description = IntentDescription("Open the friends list.")

    @MainActor
    func perform() async throws -> some IntentResult {
        IRDeepLink.pending = .friends
        return .result()
    }
}

struct OpenSettingsIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Settings"

    @MainActor
    func perform() async throws -> some IntentResult {
        IRDeepLink.pending = .settings
        return .result()
    }
}

struct InfinityRumbleShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartPlayIntent(),
            phrases: [
                "Start play in \(.applicationName)",
                "Play \(.applicationName)",
                "Spiel starten in \(.applicationName)"
            ],
            shortTitle: "Play",
            systemImageName: "play.fill"
        )
        AppShortcut(
            intent: OpenFriendsIntent(),
            phrases: [
                "Open friends in \(.applicationName)",
                "Freunde in \(.applicationName)"
            ],
            shortTitle: "Friends",
            systemImageName: "person.2.fill"
        )
        AppShortcut(
            intent: OpenSettingsIntent(),
            phrases: [
                "Open settings in \(.applicationName)",
                "Einstellungen in \(.applicationName)"
            ],
            shortTitle: "Settings",
            systemImageName: "gearshape.fill"
        )
    }
}

/// Bridge from App Intents → NavigationStack
enum IRDeepLink {
    enum Target { case playSetup, friends, settings }
    static var pending: Target?
}
