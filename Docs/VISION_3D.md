# Vision Pro · Kopfdrehung (Apple APIs)

## Head look / aim
- **ARKit** `ARKitSession` + `WorldTrackingProvider`
- `cameraFrameUpdates` → head/device transform
- Forward vector = Blickrichtung
- Reticle folgt dem Kopf; Kugel-Yaw richtet sich aus

Immersive view itself already follows the user's head via the system; we use the tracking API for **gameplay aim**.

## APIs
- RealityKit `RealityView`
- ARKit World Tracking
- SwiftUI `glassBackgroundEffect` (visionOS)

## Not included
- No custom "nausea / Kopfweh" mode (removed)
- Only standard Reduce Motion accessibility
