import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Hell"
        case .dark: return "Dunkel"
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

/// Official Liquid Glass variants only — no continuous opacity API from Apple.
enum LiquidGlassStyle: String, CaseIterable, Identifiable {
    case regular, clear, off
    var id: String { rawValue }
    var label: String {
        switch self {
        case .regular: return "Regular (Standard)"
        case .clear: return "Clear (stärker transparent)"
        case .off: return "Aus (Material-Fallback)"
        }
    }
}

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var faceId: Int
    var patternId: Int
    var avatarData: Data?

    var displayName: String { "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces) }
}

struct FriendEntry: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var selected: Bool = false
}

@MainActor
final class AppState: ObservableObject {
    @Published var screenHint: AppScreen = .home
    @Published var theme: AppTheme = .system
    @Published var language: String = "de" // de | en
    @Published var glassStyle: LiquidGlassStyle = .regular
    @Published var glassInteractive: Bool = true
    @Published var glassTintEnabled: Bool = false
    @Published var reduceMotion: Bool = false

    @Published var autoFocus: Bool = true
    @Published var autoShoot: Bool = false
    @Published var soundEffects: Bool = true
    @Published var backgroundMusic: Bool = true
    @Published var particles: Bool = true
    @Published var tracers: Bool = true
    @Published var joystickSize: Double = 1.0 // 0.7 ... 1.4
    @Published var cameraMode: Int = 0 // 0 near, 1 far

    @Published var profile: PlayerProfile?
    @Published var friends: [FriendEntry] = []

    let accent = Color.cyan

    private let defaults = UserDefaults.standard

    init() {
        load()
    }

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
        if let data = defaults.data(forKey: "profile"),
           let p = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            profile = p
        }
        if let data = defaults.data(forKey: "friends"),
           let f = try? JSONDecoder().decode([FriendEntry].self, from: data) {
            friends = f
        }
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
        if let p = profile, let data = try? JSONEncoder().encode(p) {
            defaults.set(data, forKey: "profile")
        }
        if let data = try? JSONEncoder().encode(friends) {
            defaults.set(data, forKey: "friends")
        }
    }
}
