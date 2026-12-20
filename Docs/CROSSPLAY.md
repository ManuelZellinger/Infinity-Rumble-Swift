# Cross-Play: iOS ↔ Android (eine gemeinsame Arena)

Beide Clients (Swift & Kivy) sprechen **dasselbe JSON über WebSocket**.

## Verbindung
```
wss://<server>/rumble
```
Default in Settings: `wss://example.com/rumble` — durch echten Server ersetzen.

## Nachrichten (JSON, UTF-8)

### Client → Server
| type | Felder |
|------|--------|
| `hello` | `platform` (`ios`/`android`/`windows`), `playerId`, `name`, `buckets`, `version` |
| `join` | `mode`, `lobby`, `teamCount`, `perTeam`, `room` (optional privat) |
| `input` | `turn`, `throttle`, `action` (`none`/`fire`/`shove`), `seq` |
| `ready` | |
| `leave` | |

### Server → Client
| type | Felder |
|------|--------|
| `welcome` | `sessionId` |
| `roster` | `players[]` `{id,name,platform,buckets,team,color}` |
| `state` | `t`, `arenaScale`, `players[]` `{id,x,y,facing,alive,ko}` |
| `event` | `kind` (`elim`/`crown`/`splat`/`end`), … |
| `results` | wie MatchResults |

## Farbregeln
- Jeder Spieler **eine** Kugelfarbe (`color` Hex), Team kann Farbe vorgeben.
- iOS und Android rendern lokal, **Autorität = Server** (oder Host-Peer in privater Lobby).

## Offline
Ohne Server: lokale Bots (wie bisher). Sobald `serverURL` erreichbar ist → Cross-Play.
