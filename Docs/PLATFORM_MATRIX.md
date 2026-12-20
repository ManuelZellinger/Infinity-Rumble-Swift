# Geräte-Matrix

| Gerät | Build | Audio |
|-------|-------|-------|
| iPhone / iPad | Infinity-Rumble-Swift | SpatialEngine |
| MacBook / Surface-ähnlich (Mac) | Swift macOS | SpatialEngine |
| Apple TV | Swift tvOS target | SpatialEngine |
| Apple Watch | Infinity-Rumble-watchOS | Haptics + optional stereo |
| Vision Pro | Infinity-Rumble-Vision | RealityKit SpatialAudio |
| Samsung / Lenovo / Windows | Infinity-Rumble-Android | Pan / Spatializer |
| Browser (auch Chromebook) | Infinity-Rumble-Web | WebAudio PannerNode |
| Meta Quest | Web build in Quest Browser **oder** später native | WebAudio spatial |
| PlayStation / Xbox / Nintendo | **nicht** nativ in diesen Repos | nur wenn eigener Console-Port |

Console-Stores brauchen eigene Engines/SDKs — hier: Apple + Android/Windows + Web.
