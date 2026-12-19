# Apple APIs — Infinity Rumble (Swift) · WWDC 25 / 26 / 27 era

## Liquid Glass (iOS 26+)
- `View.glassEffect(_:in:)` · `Glass.regular` / `.clear` / `.interactive()` / `.tint`
- `GlassEffectContainer` · `glassEffectID`
- Fallback: `Material` + Reduce Transparency

## App Intents / Siri / Shortcuts
- `AppIntent` · `AppShortcutsProvider` · phrases DE/EN
- Deep link into Play / Friends / Settings

## TipKit · Handoff · GameKit
- TipKit tips · `NSUserActivity` Handoff · `GKMatchRequest` scaffold

## Touch on Mac (macOS 27 · MacBook touch display)
Apple: touches often map to clicks automatically; for native touch:
- SwiftUI: `.directTouchSystemGesturesDisabled()` when game needs exclusive touch
- `GestureInputKinds` / `inputKinds: .directTouch` on gestures (when SDK available)
- Min touch target ≈ **36 pt** (Apple guidance); we use **≥ 44 pt** for primary controls
- Info.plist: `NSIsTouchNative` = YES (see `Supporting/Info-Touch.plist.example`)
- Test with **Sidecar iPad** if no touch Mac

## Adaptive layout (iPhone / iPad / Mac)
- `horizontalSizeClass` · `verticalSizeClass`
- Safe areas · readable width on iPad/Mac
- Compact = phone stack · Regular = wider max content width

## Input
- Touch joystick · Keyboard WASD + Space · Haptics on iPhone

## QR
- Core Image generate · AVFoundation scan
