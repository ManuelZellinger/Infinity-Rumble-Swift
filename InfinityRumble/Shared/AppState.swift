import SwiftUI
import Combine

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var faceId: Int
    var patternId: Int
    var displayName: String {
        "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
    func label(_ de: Bool) -> String {
        switch self {
        case .system: return de ? "System" : "System"
        case .light: return de ? "Hell" : "Light"
        case .dark: return de ? "Dunkel" : "Dark"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var profile: PlayerProfile?
    @Published var playerID: String
    @Published var paintBuckets: Int
    @Published var friends: [String] = []
    @Published var selectedFriends: [String] = []
    @Published var language: String = "de"
    @Published var theme: AppTheme = .dark
    @Published var autoFocus = true
    @Published var autoShoot = false
    @Published var particles = true
    @Published var tracers = true
    @Published var soundEffects = true
    @Published var backgroundMusic = true
    @Published var joystickSize: CGFloat = 1
    @Published var cameraMode: Int = 0
    @Published var lastMode: String = "box"
    @Published var lastLobby: String = "onlineOnly"
    @Published var teamCount: Int = 2
    @Published var perTeam: Int = 3
    @Published var reduceMotion = false
    @Published var reduceTransparency = false
    @Published var glassVariant: Int = 0
    @Published var serverURL: String = "wss://example.com/rumble"

    var accent: Color { .cyan }
    private let defaults = UserDefaults.standard

    init() {
        if let id = defaults.string(forKey: "playerID"), !id.isEmpty {
            playerID = id
        } else {
            playerID = Self.generateID()
            defaults.set(playerID, forKey: "playerID")
        }
        paintBuckets = defaults.object(forKey: "paintBuckets") as? Int ?? 0
        if let data = defaults.data(forKey: "profile"),
           let p = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            profile = p
        }
        friends = defaults.stringArray(forKey: "friends") ?? []
        selectedFriends = defaults.stringArray(forKey: "selectedFriends") ?? []
        language = defaults.string(forKey: "language") ?? "de"
        autoFocus = defaults.object(forKey: "autoFocus") as? Bool ?? true
        autoShoot = defaults.bool(forKey: "autoShoot")
        particles = defaults.object(forKey: "particles") as? Bool ?? true
        tracers = defaults.object(forKey: "tracers") as? Bool ?? true
        soundEffects = defaults.object(forKey: "soundEffects") as? Bool ?? true
        backgroundMusic = defaults.object(forKey: "backgroundMusic") as? Bool ?? true
        lastMode = defaults.string(forKey: "lastMode") ?? "box"
        lastLobby = defaults.string(forKey: "lastLobby") ?? "onlineOnly"
        teamCount = defaults.object(forKey: "teamCount") as? Int ?? 2
        perTeam = defaults.object(forKey: "perTeam") as? Int ?? 3
        serverURL = defaults.string(forKey: "serverURL") ?? serverURL
        joystickSize = defaults.object(forKey: "joystickSize") as? Double.map { CGFloat($0) } ?? 1
        if let raw = defaults.object(forKey: "joystickSize") as? Double {
            joystickSize = CGFloat(raw)
        }
        cameraMode = defaults.object(forKey: "cameraMode") as? Int ?? 0
        glassVariant = defaults.object(forKey: "glassVariant") as? Int ?? 0
        if let t = defaults.string(forKey: "theme"), let th = AppTheme(rawValue: t) {
            theme = th
        }
    }

    private static func generateID() -> String {
        let chars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<8).map { _ in chars.randomElement()! })
    }

    func t(_ de: String, _ en: String) -> String {
        language == "de" ? de : en
    }

    func saveProfile(_ p: PlayerProfile) {
        profile = p
        if let data = try? JSONEncoder().encode(p) {
            defaults.set(data, forKey: "profile")
        }
    }

    func addFriend(name: String) {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty, !friends.contains(n) else { return }
        friends.append(n)
        defaults.set(friends, forKey: "friends")
    }

    func toggleSelectedFriend(_ name: String) {
        if let i = selectedFriends.firstIndex(of: name) {
            selectedFriends.remove(at: i)
        } else {
            selectedFriends.append(name)
        }
        defaults.set(selectedFriends, forKey: "selectedFriends")
    }

    func applyPaintReward(_ delta: Int) {
        paintBuckets += delta
        defaults.set(paintBuckets, forKey: "paintBuckets")
    }

    func persistSettings() {
        defaults.set(language, forKey: "language")
        defaults.set(autoFocus, forKey: "autoFocus")
        defaults.set(autoShoot, forKey: "autoShoot")
        defaults.set(particles, forKey: "particles")
        defaults.set(tracers, forKey: "tracers")
        defaults.set(soundEffects, forKey: "soundEffects")
        defaults.set(backgroundMusic, forKey: "backgroundMusic")
        defaults.set(lastMode, forKey: "lastMode")
        defaults.set(lastLobby, forKey: "lastLobby")
        defaults.set(teamCount, forKey: "teamCount")
        defaults.set(perTeam, forKey: "perTeam")
        defaults.set(serverURL, forKey: "serverURL")
        defaults.set(Double(joystickSize), forKey: "joystickSize")
        defaults.set(cameraMode, forKey: "cameraMode")
        defaults.set(glassVariant, forKey: "glassVariant")
        defaults.set(theme.rawValue, forKey: "theme")
        defaults.set(selectedFriends, forKey: "selectedFriends")
    }
}
