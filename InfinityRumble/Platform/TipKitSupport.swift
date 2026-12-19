import SwiftUI
import TipKit

// MARK: - TipKit coaching tips
// Docs: https://developer.apple.com/documentation/tipkit

struct PlayTip: Tip {
    var title: Text {
        Text("Spiel starten")
    }
    var message: Text? {
        Text("Wähle Modus, Teams und Lobby — dann Start.")
    }
    var image: Image? {
        Image(systemName: "play.circle.fill")
    }
}

struct FriendsQRTip: Tip {
    var title: Text {
        Text("Freunde per QR")
    }
    var message: Text? {
        Text("Teile deinen QR-Code oder scanne den eines Freundes.")
    }
    var image: Image? {
        Image(systemName: "qrcode.viewfinder")
    }
}

struct GlassTip: Tip {
    var title: Text {
        Text("Liquid Glass")
    }
    var message: Text? {
        Text("Unter Einstellungen: Regular, Clear oder Aus — plus Interactive & Tint.")
    }
}

enum IRTips {
    static func configure() {
        try? Tips.configure([
            .displayFrequency(.daily)
        ])
    }
}
