import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .system: return "System"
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

    @Published var profile: PlayerProfile?
    @Published var friends: [FriendEntry]

    @Published var lastMode: String
    @Published var teamCount: Int
    @Published var perTeam: Int

    /// Paint buckets (Kübel) — chests derived in Economy extension
    @Published var paintBuckets: Int {
        didSet { UserDefaults.standard.set(paintBuckets, forKey: "paintBuckets") }
    }

    var playerID: String {
        profile?.playerId ?? UserDefaults.standard.string(forKey: "anonPlayerId") ?? {
            let id = UUID().uuidString
            UserDefaults.standard.set(id, forKey: "anonPlayerId")
            return id
        }()
    }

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
        teamCount = max(1, ud.object(forKey: "teamCount") as? Int ?? 2)
        perTeam = max(1, ud.object(forKey: "perTeam") as? Int ?? 1)
        paintBuckets = ud.object(forKey: "paintBuckets") as? Int ?? 0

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
        if let profile, let data = try? JSONEncoder().encode(profile) {
            ud.set(data, forKey: "profile")
        }
        if let data = try? JSONEncoder().encode(friends) {
            ud.set(data, forKey: "friends")
        }
        reseal()
        objectWillChange.send()
    }

    func saveProfile(_ p: PlayerProfile) {
        profile = p
        persistSettings()
    }

    func addFriend(name: String) {
        friends.append(FriendEntry(id: UUID().uuidString, name: name, selected: false))
        persistSettings()
    }

    func applyPaintReward(_ delta: Int) {
        paintBuckets = max(0, paintBuckets + delta)
        afterBucketsChanged()
        persistSettings()
    }

    func resealIfNeeded() {
        if !integrityOK() { reseal() }
    }
}
