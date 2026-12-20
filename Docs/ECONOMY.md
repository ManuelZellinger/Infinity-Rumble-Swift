# Economy · Star Drop · Big Box · Anti-Tamper

## Currencies
- **Farbkübel** — from matches (placement)
- **Münzen** — quests, loot, starting 50

## Chests
| Type | Trigger | Contents |
|------|---------|----------|
| **Star Drop** | every **10** buckets | 1 item · tap 1–3 preview rarity · 4th opens |
| **Big Box** | every **100** buckets | **1–20** items (random count) |

Rarity (Common→Legendary) changes **odds only**, not item count.
Legendary luck bias → much higher chance of good rolls; Common can still roll high, but rarely.

## Shop unlocks
Items need **bucket threshold** + optional **coin price**.
Rarity colors: Blue / Purple / Pink / Red / **Gold**.

## Security
- Local SHA256 seal over playerId + coins + buckets + chest claims
- Real anti-cheat = **server authority** on Cross-Play rewards (clients propose, server grants)
- Local seal only detects casual UserDefaults edits
