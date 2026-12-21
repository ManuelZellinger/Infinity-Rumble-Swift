import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .system: return de ? "System" : "System"
        case .light: return de ? "Hell" : "Light"
        case .dark: return de ? "Dunkel" : "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var displayName: String
    var playerId: String
    var faceId: Int
    var patternId: Int
    var avatarData: Data?
}

struct FriendEntry: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var selected: Bool
}

@MainActor
final class AppState: ObservableObject {
    // Settings
    @Published var language: String
    @Published var theme: AppTheme
    @Published var glassVariant: String
    @Published var reduceMotion: Bool
    @Published var particles: Bool
    @Published var autoFocus: Bool
    @Published var autoShoot: Bool
    @Published var tracers: Bool
    @Published var joystickSize: CGFloat
    @Published var cameraMode: Int
    @Published var soundEffects: Bool
    @Published var backgroundMusic: Bool
    @Published var serverURL: String
    @Published var accent: Color = .cyan

    // Profile / social
    @Published var profile: PlayerProfile?
    @Published var friends: [FriendEntry]

    // Match setup
    @Published var lastMode: String
    @Published var teamCount: Int
    @Published var perTeam: Int

    // Economy (persisted via UserDefaults keys in extensions)
    @Published var paintBuckets: Int
    @Published var coins: Int

    private let ud = UserDefaults.standard

    init() {
        language = ud.string(forKey: "language") ?? "de"
        theme = AppTheme(rawValue: ud.string(forKey: "theme") ?? "system") ?? .system
        glassVariant = ud.string(forKey: "glassVariant") ?? IRGlassPreset.regular.rawValue
        reduceMotion = ud.object(forKey: "reduceMotion") as? Bool ?? false
        particles = ud.object(forKey: "particles") as? Bool ?? true
        autoFocus = ud.object(forKey: "autoFocus") as? Bool ?? true
        autoShoot = ud.object(forKey: "autoShoot") as? Bool ?? false
        tracers = ud.object(forKey: "tracers") as? Bool ?? true
        joystickSize = ud.object(forKey: "joystickSize") as? CGFloat ?? 1.0
        cameraMode = ud.object(forKey: "cameraMode") as? Int ?? 0
        soundEffects = ud.object(forKey: "soundEffects") as? Bool ?? true
        backgroundMusic = ud.object(forKey: "backgroundMusic") as? Bool ?? false
        serverURL = ud.string(forKey: "serverURL") ?? "ws://127.0.0.1:8765"
        lastMode = ud.string(forKey: "lastMode") ?? GameModeID.box.rawValue
        teamCount = ud.object(forKey: "teamCount") as? Int ?? 2
        perTeam = ud.object(forKey: "perTeam") as? Int ?? 1
        paintBuckets = ud.object(forKey: "paintBuckets") as? Int ?? 0
        coins = ud.object(forKey: "coins") as? Int ?? 100

        if let data = ud.data(forKey: "profile"),
           let p = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            profile = p
        } else {
            profile = nil
        }
        if let data = ud.data(forKey: "friends"),
           let f = try? JSONDecoder().decode([FriendEntry].self, from: data) {
            friends = f
        } else {
            friends = []
        }
    }

    func persistSettings() {
        ud.set(language, forKey: "language")
        ud.set(theme.rawValue, forKey: "theme")
        ud.set(glassVariant, forKey: "glassVariant")
        ud.set(reduceMotion, forKey: "reduceMotion")
        ud.set(particles, forKey: "particles")
        ud.set(autoFocus, forKey: "autoFocus")
        ud.set(autoShoot, forKey: "autoShoot")
        ud.set(tracers, forKey: "tracers")
        ud.set(joystickSize, forKey: "joystickSize")
        ud.set(cameraMode, forKey: "cameraMode")
        ud.set(soundEffects, forKey: "soundEffects")
        ud.set(backgroundMusic, forKey: "backgroundMusic")
        ud.set(serverURL, forKey: "serverURL")
        ud.set(lastMode, forKey: "lastMode")
        ud.set(teamCount, forKey: "teamCount")
        ud.set(perTeam, forKey: "perTeam")
        ud.set(paintBuckets, forKey: "paintBuckets")
        ud.set(coins, forKey: "coins")
        if let profile, let data = try? JSONEncoder().encode(profile) {
            ud.set(data, forKey: "profile")
        }
        if let data = try? JSONEncoder().encode(friends) {
            ud.set(data, forKey: "friends")
        }
        reseal()
    }

    func saveProfile(_ p: PlayerProfile) {
        profile = p
        persistSettings()
    }

    func addFriend(name: String) {
        let id = UUID().uuidString
        friends.append(FriendEntry(id: id, name: name, selected: false))
        persistSettings()
    }

    func applyPaintReward(_ delta: Int) {
        paintBuckets = max(0, paintBuckets + delta)
        // Chests every 10 / 100
        if delta > 0 {
            let before = paintBuckets - delta
            let stars = paintBuckets / 10 - before / 10
            let bigs = paintBuckets / 100 - before / 100
            if stars > 0 { starChests += stars }
            if bigs > 0 { bigChests += bigs }
        }
        persistSettings()
    }

    func resealIfNeeded() {
        if !integrityOK() { reseal() }
    }
}
