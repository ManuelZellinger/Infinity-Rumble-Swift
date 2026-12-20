# Cross-Play Server — nur noch hosten

Clients (iOS / Android / Windows / Web) sind auf dasselbe JSON-Protokoll ausgelegt.

## 1. Server starten
```bash
cd Infinity-Rumble-Android
pip install websockets
python server/rumble_server.py
# lauscht auf 0.0.0.0:8765
```

## 2. Öffentlich erreichbar machen
- VPS / Railway / Fly.io / eigener PC + Port-Forward
- TLS empfohlen: `wss://dein-host/rumble` (Reverse-Proxy)

## 3. In den Apps eintragen
- **Swift Settings** → Server-URL `ws://IP:8765` oder `wss://…`
- **Android / Web** → gleiches Feld

## 4. Upload (FTP)
Nur die Server-Datei + Python-Runtime auf den Host:
- `server/rumble_server.py`
- `requirements`: `websockets`

Kein App-Binary nötig auf dem FTP — nur der Relay-Server.

## Auth / Anti-Cheat (nächster Schritt)
Rewards (Kübel, Truhen) serverseitig bestätigen; Client nur Input + Anzeige.
