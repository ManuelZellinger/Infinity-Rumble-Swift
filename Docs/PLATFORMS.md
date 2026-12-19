# Infinity Rumble — Apple Platform Matrix

**Priority:** Apple first, best designs. Android/Windows get the **core game** only (similar neon UI, not system Liquid Glass).

| Platform | Status | Input | Notes |
|----------|--------|-------|-------|
| **iPhone (iOS)** | Primary | Touch, haptics, Siri | Liquid Glass, adaptive layout |
| **iPad (iPadOS)** | Primary | Touch, keyboard, trackpad | Wider layout, Stage Manager OK |
| **Mac (macOS)** | Primary | Mouse, trackpad, keyboard, **Touch on Mac** | Settings scene, window size |
| **Apple Watch (watchOS)** | Companion | Crown, touch, Action Button | Separate repo `Infinity-Rumble-watchOS` |
| **Apple TV (tvOS)** | Playable shell | Siri Remote / game controller | Focus engine, no phone joystick |
| **Apple Vision Pro (visionOS)** | Immersive shell | Gaze, pinch, controller | Window + optional immersive |
| **HomePod** | ❌ | — | No third-party game UI |

## Shared core (all playable targets)
Arena, teams, modes (box/block/colorFight), auto-shoot, tracers, ball face/pattern, neon theme.

## Apple-only polish
Liquid Glass, App Intents, TipKit, Handoff, Game Center, system haptics, Continuity.

## Android / Windows
[Infinity-Rumble-Android](https://github.com/ManuelZellinger/Infinity-Rumble-Android) — Kivy client, glass **clone**, same QR payload, same play flow. Not required to mirror Siri/Crown/tvOS focus.
