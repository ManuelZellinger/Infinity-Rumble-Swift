# Apple-Ziele (kompatibel)

| Gerät | Target | Grafik / UI |
|-------|--------|-------------|
| iPhone | iOS | Liquid Glass API + Neon-Kugeln |
| iPad | iPadOS | adaptive Breite |
| Mac | macOS | Touch on Mac, Keyboard, Settings |
| Apple Watch | watchOS Repo | Crown / Touch |
| Apple TV | tvOS shell | Focus / Remote |
| **Vision Pro** | visionOS | `glassBackgroundEffect`, WindowGroup, volumetrisches Fenster-Stub |
| HomePod | — | nicht sinnvoll für Arena |

## Kugel-Look
- **SwiftUI UI:** echtes `glassEffect` (iOS/macOS/visionOS 26+)
- **Arena (SpriteKit):** `NeonBallFactory` — Neon-Glow, Specular, chromatischer Rand, Visor-Gesicht (Liquid-Glass-*Look*, weil SpriteKit kein system glassEffect hat)

## Flüssigkeit
- 60 fps Preferred
- Velocity smoothing
- Camera damping
- Physics damping erhöht
