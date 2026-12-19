# Apple Developer APIs used / scaffolded in Infinity Rumble (Swift)

Research basis: [App Intents](https://developer.apple.com/documentation/AppIntents), [GameKit](https://developer.apple.com/documentation/gamekit), [Liquid Glass](https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)), WWDC25/26 sessions on Siri & App Intents.

| Feature | Framework | Status in repo |
|---------|-----------|----------------|
| Liquid Glass UI | SwiftUI `glassEffect` | Implemented |
| Siri / Shortcuts | **App Intents** | `StartPlayIntent`, `OpenFriendsIntent`, AppShortcuts |
| Spotlight deep links | App Intents + `OpenURL` | Via intents |
| Haptics (iPhone) | UIKit `UIImpactFeedbackGenerator` | `Haptics` |
| Trackpad / mouse (Mac) | SwiftUI gestures + `onHover` | Mac polish |
| Keyboard (Mac/iPad) | `.onKeyPress` / commands | WASD + space fire |
| Continuity Handoff | `NSUserActivity` | Activity when entering Play |
| TipKit coaching | TipKit | First-run tips |
| Game Center matchmaking | GameKit `GKMatchRequest` | Scaffold |
| SharePlay hook | GameKit group activity notes | Documented |
| QR | Core Image + AVFoundation | Implemented |
| WebSocket multiplayer | URLSessionWebSocketTask | Scaffold |
| Focus / Reduce Motion | Environment values | Implemented |

**Not cloned on Android:** real Siri, Game Center, TipKit, Handoff, system Liquid Glass.
