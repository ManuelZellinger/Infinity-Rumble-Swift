# Infinity Rumble — Apple (Swift)

Native **iOS / iPadOS** client. Same game features as the Android/Python repo, implemented with **Apple frameworks only**.

| Area | Apple API |
|------|-----------|
| UI | SwiftUI |
| Liquid Glass | `glassEffect`, `Glass`, `GlassEffectContainer` (iOS 26+) |
| Fallback glass | `Material.ultraThin` |
| QR generate | Core Image `CIFilter.qrCodeGenerator` |
| QR scan | AVFoundation + Vision |
| Arena | SpriteKit |
| Storage | UserDefaults / Codable |
| Multiplayer | URLSessionWebSocketTask |
| Haptics | UIImpactFeedbackGenerator |

**Not available from Apple:** continuous Liquid Glass opacity/blur slider — only `.regular` / `.clear` / off + tint + interactive.

Sister repo (Android / Python): [Infinity-Rumble-Android](https://github.com/ManuelZellinger/Infinity-Rumble-Android)
