# RealityKit = echtes 3D

## Kurzantwort
**Nein** — man kann SpriteKit nicht in RealityKit „umbenennen“.  
**Ja** — die Arena ist als RealityKit-Modul neu gebaut:  
`InfinityRumble/Reality3D/RealityArenaGame.swift`

## visionOS
```swift
ImmersiveSpace(id: "Arena") {
    RealityArenaView()
}
.immersionStyle(selection: .constant(.mixed), in: .mixed, .full)
```

Kopf-Tracking: `ARKitSession` + `WorldTrackingProvider`  
→ `game.setFacing(forwardFromHead)`

## iOS
`RealityArenaView()` in den Play-Flow einhängen (RealityView).

## Physik
- `PhysicsBodyComponent` dynamic spheres
- `PhysicsMotionComponent` velocity
- Floor static collider
- fire() / shove() Impulse

Shop, Pass, Quests, WebSocket bleiben SwiftUI — nur die Arena ist 3D.
