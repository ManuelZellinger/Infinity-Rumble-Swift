# RealityKit auf Apple Vision Pro — so baust du Infinity Rumble

## 1. Projekt
1. Xcode → **visionOS App** (oder Multiplatform + visionOS Target)
2. Frameworks: **RealityKit**, **ARKit**, **SwiftUI**
3. Info: `NSWorldSensingUsageDescription` (World Tracking / Kopf)

## 2. Immersive Space (System-API)
In der App:
```swift
@main
struct InfinityRumbleApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
        ImmersiveSpace(id: "Arena") {
            VisionImmersiveArena()
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed, .full)
    }
}
```
Öffnen:
```swift
@Environment(\.openImmersiveSpace) var openImmersiveSpace
await openImmersiveSpace(id: "Arena")
```

## 3. RealityView + Entities
- **Floor**: `MeshResource.generatePlane`
- **Balls**: `generateSphere` + `SimpleMaterial` (metallic/roughness = Liquid-Glas-Look)
- **Physics** (optional): `PhysicsBodyComponent` + `PhysicsMotionComponent` auf Kugeln
- **Licht**: `PointLightComponent` / Image-based lighting

## 4. Kopf = umsehen + zielen
Offiziell:
```swift
let session = ARKitSession()
let world = WorldTrackingProvider()
try await session.run([world])
for await frame in world.cameraFrameUpdates {
    let t = frame.transform
    // Blickrichtung aus Matrix → Aim / Reticle
}
```
Die **System-Kamera** folgt dem Kopf automatisch; `WorldTrackingProvider` liefert die Pose für **Gameplay** (Schussrichtung).

## 5. Input
- **Blick + Pinch** (Spatial Tap Gesture)
- Optional: Game Controller
- Digital Crown auf Watch nur Companion

## 6. Cross-Play
Dieselbe WebSocket-JSON-Logik wie iPhone — Vision ist nur eine weitere Client-Ansicht.

Code im Repo: `InfinityRumble/Platform/VisionOSSupport.swift`
