# Spatial / Dolby Atmos (mm-genau)

## Genauigkeit
- Intern: **Meter** (1 mm = 0.001 m)
- API: `playMM(xMM:zMM:)` oder `playAtArena` (Pixel → mm über `metersPerPixel = 0.001`)
- Dämpfung: Inverse, Reference 15 cm, Max 25 m

## Kompatibilität
| Output | Verhalten |
|--------|-----------|
| AirPods / Spatial / Atmos AVR | System Spatial / Atmos |
| Stereo Lautsprecher | Stereo-Pan aus 3D |
| Mono | Downmix, kein Crash |

`renderingAlgorithm = .auto` — keine Geräte-Sonderfälle nötig.

## Bundle
Nur **mono** `*_mono_source_48k_24bit.wav` in `Audio/Mono/`.
