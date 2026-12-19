# Infinity Rumble (Swift)

Native iOS / iPadOS client for **Infinity Rumble** built with **SwiftUI** and Apple **Liquid Glass** (iOS 26+).

## Requirements
- Xcode 26+ (or current beta with iOS 26 SDK)
- iOS 26 / iPadOS 26 for real Liquid Glass
- On older OS versions the UI falls back to `Material.ultraThin` / solid panels

## Liquid Glass in Settings
Apple does **not** expose a continuous blur/transparency slider for system Liquid Glass.
What you *can* control (and what this app exposes):

| Setting | API |
|---------|-----|
| Style | `.regular` / `.clear` / off (`.identity` or Material fallback) |
| Tint | `.tint(Color?)` |
| Interactive | `.interactive()` (scale / bounce / shimmer on press) |
| Reduce Motion | respects system accessibility |

There is no official `glassOpacity` or `blurRadius` on `glassEffect`. Strength is system-driven so it stays physically consistent with iOS.

## Structure
```
InfinityRumble/
  App/
  Features/Home, Friends, Settings, Play, Game
  Shared/Theme, Glass, Networking
```

Open `InfinityRumble.xcodeproj` (or the Swift Package sources) in Xcode and run on a simulator/device with iOS 26.

Multiplayer still talks to the same WebSocket server as the web client (`ws://` / `wss://`).
