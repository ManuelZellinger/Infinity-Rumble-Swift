import SwiftUI

// MARK: - Extra system integrations (scaffolds)

#if canImport(ActivityKit)
import ActivityKit
// Live Activity for match score — enable in Xcode + Info.plist
struct MatchActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var score: Int
        var place: Int
    }
    var modeName: String
}
#endif

enum IRNotifications {
    static let matchEnded = Notification.Name("ir.matchEnded")
}

/// Share sheet helper
struct ShareSheetLink: View {
    let text: String
    var body: some View {
        ShareLink(item: text) {
            Label("Teilen", systemImage: "square.and.arrow.up")
        }
    }
}
