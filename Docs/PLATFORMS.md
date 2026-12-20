# Alle unterstützten Systeme

| System | Projekt | Liquid Glass |
|--------|---------|--------------|
| **iPhone / iPad (iOS)** | Infinity-Rumble-Swift | **Native** `glassEffect` · Regular / Clear · Interactive · GlassEffectContainer |
| **Mac (macOS)** | dasselbe Swift-Projekt | Native Glass + Keyboard / Touch on Mac |
| **Vision Pro** | Swift + visionOS | `glassBackgroundEffect` + glassEffect |
| **Apple TV** | Swift tvOS shell | Focus UI |
| **Apple Watch** | Infinity-Rumble-watchOS | Kompakt, kein Full Glass |
| **Android** | Infinity-Rumble-Android (Kivy) | **Klon** (Specular, Glow, chromatischer Rand, Press) |
| **Windows** | dasselbe Kivy-Projekt | **Klon** (wie Android) |

## Design-Priorität
1. **iOS/Swift = perfekt** (echte Apple-APIs)
2. Android/Windows = **ähnlich & cool**, nicht pixelgleich

## Cross-Play
Ein WebSocket-Protokoll für alle Clients → `Docs/CROSSPLAY.md`
