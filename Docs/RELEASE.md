# Infinity Rumble — Release 1.0

## Version
- Marketing: **1.0.0**
- Build: setzen in Xcode (`CFBundleShortVersionString` / `CFBundleVersion`)

## Bundle-Checkliste (iOS / iPadOS / macOS / tvOS)
1. Target: Multiplatform oder getrennte Targets wie gewünscht
2. Signing + Team
3. **Audio/Mono/** — alle `*_mono_source_48k_24bit.wav` aus `InfinityRumble-Audio-Mono-For-Bundle.zip`
4. Privacy Keys (bei Nutzung):
   - Kamera (QR): `NSCameraUsageDescription`
   - Lokales Netzwerk / Bonjour falls GameKit: passende Usage Strings
5. Capabilities: Game Center optional, In-App Purchase wenn StoreKit live
6. App Icon + Launch Screen
7. Test: Box / Schießen / Farbe, Shop, Truhe, Freunde-QR, Settings, Match-Ende + Kübel

## Cross-Play
```bash
pip install websockets
python server/rumble_server.py   # aus Android-Repo
```
In Settings Server-URL setzen (`ws://…` oder `wss://…`).

## Vision Pro
Separates Repo: **Infinity-Rumble-Vision** — eigenes visionOS-Target + Hands Tracking.

## Watch
**Infinity-Rumble-watchOS** — Companion / kompaktes Match.

## Nicht in 1.0
- Native PS / Xbox / Nintendo
- Echte IAP-Validierung (StoreKit 2 anbinden wenn Accounts stehen)
- Server-Anti-Cheat (Client-Seal vorhanden, Server-Validate folgt)
