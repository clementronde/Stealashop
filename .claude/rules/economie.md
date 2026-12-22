---
paths:
  - "src/shared/Config/Economy*.luau"
  - "src/server/Services/DisplayService.luau"
  - "src/server/Services/OfflineService.luau"
  - "src/server/Services/LeaderboardService.luau"
---
# Économie (règle chargée en touchant ces fichiers)

- Aucune valeur de jeu inventée : `Config` fait foi, une valeur nouvelle se décide avec Cantin ; avant/après au simulateur `tools/ironix/equilibrage/sim-v1/` (limites : `docs/claude/simulateur-v1.md`).
- Trois chaînes de multiplicateurs tenues à la main : `DisplayService.GetIncomeMultiplier` (×), `DisplayService.GetIncomeBonus` (% additionnés), `MonetizationService.GetTemporaryIncomeMultiplier` (part temporaire). Une source nouvelle se déclare dans chacune qui la concerne.
- Revenu hors ligne et classement sans les temporaires (boost ×2 argent, événement live) : OfflineService et LeaderboardService les retirent en divisant (bug potion du 11/11). Bonus d'amis : retiré du classement, gardé hors ligne (audit du 13/12, E4, à trancher par Cantin).
- L'argent ne change que par `DataService.AddCash` et `SpendCash` ; au-delà de 2^53 il perd ses unités (`BigMoneySafe`).
- Relecture profonde avant fusion (agent `relecteur-profond`, skill `lot-agents`) : « quelle régression passerait au vert ? ».
