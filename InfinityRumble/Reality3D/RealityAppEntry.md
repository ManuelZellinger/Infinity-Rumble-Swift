# Reality 3D — kein reines Umbenennen

SpriteKit (2D) und RealityKit (3D) sind **verschiedene Engines**.
Du kannst die App **nicht** nur umbenennen und hochladen.

## Schnellster Weg zu „echtem 3D“

1. In Xcode Target: **iOS + visionOS** (RealityKit verfügbar).
2. Starte Match auf 3D-Pfad:
   - visionOS → `ImmersiveSpace` + `RealityArenaView`
   - iOS → `RealityArenaView` in Navigation (ARView/RealityView)
3. Code liegt unter:
   `InfinityRumble/Reality3D/RealityArenaGame.swift`

## Was schon 3D ist
- Sphere-Entities, PBR/metallic materials
- PhysicsBody + Motion (Rollen, Impulse, Schüsse)
- Boden-Kollision, Lichter

## Was SpriteKit weiter kann
- UI, Shop, Economy, Cross-Play-Protokoll bleiben
- Nur die **Arena** wechselt auf RealityKit

## „Nur Datei hochladen?“
Nein für Engine-Wechsel. Ja für **Cross-Play-Server** (`rumble_server.py`).
Für 3D: Xcode Build → TestFlight / App Store / visionOS.
