---
paths:
  - "src/server/Services/MonetizationService.luau"
  - "src/shared/Config/Monetization.luau"
  - "src/shared/Config/ProductIds.luau"
  - "src/shared/Config/Boosts.luau"
---
# Achats Robux (règle chargée en touchant ces fichiers)

- Reçu idempotent : le don et son `PurchaseId` noté dans `Purchases`, dans la même exécution, sans yield ; don raté → `PendingGrants`, jamais donné deux fois ; `PurchaseGranted` seulement quand la sauvegarde contient le `PurchaseId` (`DataService.SaveAsync`). L'en-tête de `MonetizationService` fait foi.
- Objets payants au hasard (caisse exclusive, Luck3, Server Luck, tours de roue) : `ArePaidRandomItemsRestricted` (PolicyService) lu par le serveur avant de proposer l'achat et avant de donner (`PaidRandomPolicy`).
- Prix du code (`Config/Monetization`) = prix Roblox, tarification régionale et gérée coupée ; offre créée au nom du groupe, hors vente, mise en vente quand son interrupteur s'allume. Recette Open Cloud : `.claude/skills/interrupteurs-publication/references/prix-robux.md`.
- Ids PROD dans `Config/Monetization` et `Config/Boosts`, DEV dans `Config/ProductIds` ; un Id posé ne se supprime ni ne se réutilise. TEST : achats coupés (`PurchasesDisabled`).
- Achat payé mais bloqué (compte restreint) : le joueur garde son code et ne rachète rien, jamais de livraison au hasard ; procédure entière (Cantin, 01/12) : `.claude/skills/interrupteurs-publication/references/achat-bloque.md`.
- Relecture profonde avant fusion (agent `relecteur-profond`, skill `lot-agents`) : « quelle régression passerait au vert ? ».
