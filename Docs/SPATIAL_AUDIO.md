# Spatial / Dolby Atmos

## Prinzip
- **Mono-Quellen** an 3D-Position (wo das Geschehen ist)
- Listener = Spieler / Kopf (Vision)
- Gerät + OS mischen zu Atmos / Spatial / Stereo / Mono

## Apple
- iPhone/iPad/Mac/tvOS: `AVAudioEngine` + `AVAudioEnvironmentNode` (`.renderingAlgorithm = .auto`)
- Vision Pro: zusätzlich RealityKit `SpatialAudioComponent` an Entities
- AirPods / Home Theatre: System kann zu **Spatial Audio / Atmos** upmixen

## Android
- Android Q+: `Spatializer` / `AudioAttributes` USAGE_GAME
- Sonst Stereo-Pan nach Richtung

## Assets
User-Paket `Infinity_Rumble_3D_Atmos_Ready_Audio.zip` — **mono_source** Dateien in Bundle legen.
