import SwiftUI

// MARK: - Continuity / Handoff via NSUserActivity
// Docs: https://developer.apple.com/documentation/foundation/nsuseractivity

enum IRUserActivity {
    static let playType = "com.manuelzellinger.infinityrumble.play"
    static let friendsType = "com.manuelzellinger.infinityrumble.friends"
}

struct HandoffModifier: ViewModifier {
    let activityType: String
    let title: String

    func body(content: Content) -> some View {
        content.userActivity(activityType) { activity in
            activity.title = title
            activity.isEligibleForHandoff = true
            activity.isEligibleForSearch = true
            activity.isEligibleForPrediction = true
        }
    }
}

extension View {
    func irHandoff(type: String, title: String) -> some View {
        modifier(HandoffModifier(activityType: type, title: title))
    }
}
