import SwiftUI
import Combine

struct PlayerProfile: Codable, Equatable {
    var firstName: String
    var lastName: String
    var faceId: Int
    var patternId: Int
    var displayName: String { "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces) }
}

enum AppTheme: String, CaseIterable {
    case system, light, dark
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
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
    @Published var joystickSize: CGFloat = 1
    @Published var cameraMode: Int = 0
    @Published var lastMode: String = "box"
    @Published var lastLobby: String = "onlineOnly"
    @Published var teamCount: Int = 2
    @Published var perTeam: Int = 3
    @Published var reduceMotion = false
    @Published var reduceTransparency = false
    @Published var glassVariant: Int = 0 // 0 regular 1 clear 2 off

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
        lastMode = defaults.string(forKey: "lastMode") ?? "box"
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

    func applyPaintReward(_ delta: Int) {
        paintBuckets = max(0, paintBuckets + delta) // floor at 0 for display economy; or allow negative — user said negative ranks
        // Allow stored negative for matchmaking skill signal:
        paintBuckets = paintBuckets + 0 // keep as computed; use unrestricted:
        let unrestricted = (defaults.object(forKey: "paintBucketsRaw") as? Int ?? paintBuckets) + delta
        defaults.set(unrestricted, forKey: "paintBucketsRaw")
        paintBuckets = unrestricted
        defaults.set(paintBuckets, forKey: "paintBuckets")
    }

    /// Call after a match with computed placement
    func rewardMatch(mode: GameModeID, place: Int?, teamRank: Int?, knockoutKing: Bool, originalTeamRank: Int?) {
        switch mode {
        case .box:
            applyPaintReward(PaintReward.box(lastAlivePlace: place, knockoutKing: knockoutKing))
        case .block:
            if let place { applyPaintReward(PaintReward.solo(place: place)) }
            else if let teamRank { applyPaintReward(PaintReward.team(rank: teamRank)) }
        case .colorFight:
            if let r = originalTeamRank { applyPaintReward(PaintReward.colorFight(originalTeamRank: r)) }
        }
    }

    func persistSettings() {
        defaults.set(language, forKey: "language")
        defaults.set(autoFocus, forKey: "autoFocus")
        defaults.set(autoShoot, forKey: "autoShoot")
        defaults.set(particles, forKey: "particles")
        defaults.set(tracers, forKey: "tracers")
        defaults.set(lastMode, forKey: "lastMode")
        defaults.set(selectedFriends, forKey: "selectedFriends")
    }
}
