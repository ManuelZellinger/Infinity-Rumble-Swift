import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var labelDE: String {
        switch self { case .system: return "System"; case .light: return "Hell"; case .dark: return "Dunkel" }
    }
    var labelEN: String {
        switch self { case .system: return "System"; case .light: return "Light"; case .dark: return "Dark" }
    }
    var colorScheme: ColorScheme? {
        switch self { case .system: return nil; case .light: return .light; case .dark: return .dark }
    }
}

enum LiquidGlassStyle: String, CaseIterable, Identifiable {
    case regular, clear, off
    var id: String { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .regular: return de ? "Regular" : "Regular"
        case .clear: return de ? "Clear" : "Clear"
        case .off: return de ? "Aus" : "Off"
        }
    }
}

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var faceId: Int
    var patternId: Int
    var avatarData: Data?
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
    @Published var glassInteractive: Bool = true
    @Published var glassTintEnabled: Bool = false
    @Published var reduceMotion: Bool = false
    @Published var reduceTransparency: Bool = false

    @Published var autoFocus: Bool = true
    @Published var autoShoot: Bool = false
    @Published var soundEffects: Bool = true
    @Published var backgroundMusic: Bool = true
    @Published var particles: Bool = true
    @Published var tracers: Bool = true
    @Published var joystickSize: Double = 1.0
    @Published var cameraMode: Int = 0

    @Published var profile: PlayerProfile?
    @Published var friends: [FriendEntry] = []

    @Published var lastMode: String = "box"
    @Published var lastTeamCount: Int = 2
    @Published var lastPerTeam: Int = 3

    let accent = Color.cyan
    let faceCount = 8
    let patternCount = 8

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init() { load() }

    func t(_ de: String, _ en: String) -> String { language == "de" ? de : en }

    func load() {
        if let t = defaults.string(forKey: "theme"), let v = AppTheme(rawValue: t) { theme = v }
        if let g = defaults.string(forKey: "glassStyle"), let v = LiquidGlassStyle(rawValue: g) { glassStyle = v }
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
        lastTeamCount = max(2, defaults.integer(forKey: "lastTeamCount") == 0 ? 2 : defaults.integer(forKey: "lastTeamCount"))
        lastPerTeam = max(1, defaults.integer(forKey: "lastPerTeam") == 0 ? 3 : defaults.integer(forKey: "lastPerTeam"))
        lastMode = defaults.string(forKey: "lastMode") ?? "box"
        if let data = defaults.data(forKey: "profile"),
           let p = try? decoder.decode(PlayerProfile.self, from: data) { profile = p }
        if let data = defaults.data(forKey: "friends"),
           let f = try? decoder.decode([FriendEntry].self, from: data) { friends = f }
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
        defaults.set(lastTeamCount, forKey: "lastTeamCount")
        defaults.set(lastPerTeam, forKey: "lastPerTeam")
        defaults.set(lastMode, forKey: "lastMode")
        if let p = profile, let data = try? encoder.encode(p) { defaults.set(data, forKey: "profile") }
        if let data = try? encoder.encode(friends) { defaults.set(data, forKey: "friends") }
    }

    func addFriend(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard !friends.contains(where: { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }) else { return }
        friends.append(FriendEntry(id: UUID().uuidString, name: trimmed))
        save()
    }

    func friendPayload() -> String {
        guard let p = profile else { return "" }
        let encoded = p.displayName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? p.displayName
        return "infinity-rumble://friend?name=\(encoded)"
    }
}
