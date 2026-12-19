import SwiftUI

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

/// Official Apple Liquid Glass variants only.
enum LiquidGlassStyle: String, CaseIterable, Identifiable {
    case regular, clear, off
    var id: String { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .regular: return "Regular"
        case .clear: return "Clear"
        case .off: return de ? "Aus" : "Off"
        }
    }
}

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var faceId: Int
    var patternId: Int
    var displayName: String {
        "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }
}

struct FriendEntry: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var selected: Bool = false
}

@MainActor
final class AppState: ObservableObject {
    @Published var theme: AppTheme = .system
    @Published var language: String = "de"
    @Published var glassStyle: LiquidGlassStyle = .regular
    @Published var glassInteractive = true
    @Published var glassTintEnabled = false
    @Published var reduceMotion = false
    @Published var reduceTransparency = false

    @Published var autoFocus = true
    @Published var autoShoot = false
    @Published var soundEffects = true
    @Published var backgroundMusic = true
    @Published var particles = true
    @Published var tracers = true
    @Published var joystickSize: Double = 1.0
    @Published var cameraMode = 0
    @Published var serverURL = "wss://example.com/rumble"

    @Published var profile: PlayerProfile?
    @Published var friends: [FriendEntry] = []

    @Published var lastMode = "box"
    @Published var lastTeamCount = 2
    @Published var lastPerTeam = 3
    @Published var lastLobby = "onlineOnly"

    let accent = Color.cyan
    let faceCount = 8
    let patternCount = 8

    private let defaults = UserDefaults.standard

    init() { load() }

    func t(_ de: String, _ en: String) -> String { language == "de" ? de : en }

    func load() {
        if let v = defaults.string(forKey: "theme"), let t = AppTheme(rawValue: v) { theme = t }
        if let v = defaults.string(forKey: "glassStyle"), let g = LiquidGlassStyle(rawValue: v) { glassStyle = g }
        glassInteractive = defaults.object(forKey: "glassInteractive") as? Bool ?? true
        glassTintEnabled = defaults.bool(forKey: "glassTintEnabled")
        language = defaults.string(forKey: "language") ?? "de"
        autoFocus = defaults.object(forKey: "autoFocus") as? Bool ?? true
        autoShoot = defaults.bool(forKey: "autoShoot")
        soundEffects = defaults.object(forKey: "soundEffects") as? Bool ?? true
        backgroundMusic = defaults.object(forKey: "backgroundMusic") as? Bool ?? true
        particles = defaults.object(forKey: "particles") as? Bool ?? true
        tracers = defaults.object(forKey: "tracers") as? Bool ?? true
        joystickSize = defaults.object(forKey: "joystickSize") as? Double ?? 1.0
        cameraMode = defaults.integer(forKey: "cameraMode")
        serverURL = defaults.string(forKey: "serverURL") ?? serverURL
        lastMode = defaults.string(forKey: "lastMode") ?? "box"
        lastLobby = defaults.string(forKey: "lastLobby") ?? "onlineOnly"
        let tc = defaults.integer(forKey: "lastTeamCount"); lastTeamCount = tc == 0 ? 2 : tc
        let pt = defaults.integer(forKey: "lastPerTeam"); lastPerTeam = pt == 0 ? 3 : pt
        if let d = defaults.data(forKey: "profile"), let p = try? JSONDecoder().decode(PlayerProfile.self, from: d) { profile = p }
        if let d = defaults.data(forKey: "friends"), let f = try? JSONDecoder().decode([FriendEntry].self, from: d) { friends = f }
    }

    func save() {
        defaults.set(theme.rawValue, forKey: "theme")
        defaults.set(glassStyle.rawValue, forKey: "glassStyle")
        defaults.set(glassInteractive, forKey: "glassInteractive")
        defaults.set(glassTintEnabled, forKey: "glassTintEnabled")
        defaults.set(language, forKey: "language")
        defaults.set(autoFocus, forKey: "autoFocus")
        defaults.set(autoShoot, forKey: "autoShoot")
        defaults.set(soundEffects, forKey: "soundEffects")
        defaults.set(backgroundMusic, forKey: "backgroundMusic")
        defaults.set(particles, forKey: "particles")
        defaults.set(tracers, forKey: "tracers")
        defaults.set(joystickSize, forKey: "joystickSize")
        defaults.set(cameraMode, forKey: "cameraMode")
        defaults.set(serverURL, forKey: "serverURL")
        defaults.set(lastMode, forKey: "lastMode")
        defaults.set(lastLobby, forKey: "lastLobby")
        defaults.set(lastTeamCount, forKey: "lastTeamCount")
        defaults.set(lastPerTeam, forKey: "lastPerTeam")
        if let p = profile, let d = try? JSONEncoder().encode(p) { defaults.set(d, forKey: "profile") }
        if let d = try? JSONEncoder().encode(friends) { defaults.set(d, forKey: "friends") }
    }

    func addFriend(name: String) {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        guard !friends.contains(where: { $0.name.caseInsensitiveCompare(n) == .orderedSame }) else { return }
        friends.append(FriendEntry(id: UUID().uuidString, name: n))
        save()
        Haptics.success()
    }

    func friendPayload() -> String {
        guard let p = profile else { return "" }
        let enc = p.displayName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? p.displayName
        return "infinity-rumble://friend?name=\(enc)"
    }

    static func parseFriendPayload(_ raw: String) -> String? {
        guard let url = URL(string: raw), url.scheme == "infinity-rumble" else {
            // plain name fallback
            let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return t.isEmpty ? nil : t
        }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        return items?.first(where: { $0.name == "name" })?.value?.removingPercentEncoding
    }
}

enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
