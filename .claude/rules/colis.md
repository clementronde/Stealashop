---
paths:
  - "src/server/Services/UnboxService.luau"
  - "src/server/Services/StoreHeistService.luau"
  - "src/shared/Config/Unbox.luau"
  - "src/shared/OpenLuck.luau"
  - "src/shared/ZoneLuckScale.luau"
  - "src/shared/UnboxPlan.luau"
  - "src/shared/ChanceDetails.luau"
---
# Colis et luck (règle chargée en touchant ces fichiers)

- Le serveur seul tire la rareté ; la chance d'une ouverture passe par `OpenLuck`, formule commune à tous les chemins ; le client ne lit que le résultat. Un colis est un `BOX_<Rareté>`.
- Toutes les sources de Luck s'additionnent, sans multiplication ni plafond (Cantin, 18/12, remplace les règles d'avant ; `Shared/LuckP3`, note `docs/claude/notes/luck-1812/DECISION-CANTIN-ADDITIF.md`).
- Affichage (Cantin, 01/12) : « ×N LUCK » et « 1 IN N » gardés ; le score final suit la vraie luck serveur de la zone (bonus et événement compris) ; une caisse à chances fixes ne laisse pas croire qu'un boost améliore son contenu.
- L'ouverture s'accroche aux noms d'animation et aux marqueurs (`Contract/Animations.luau`), jamais à un timing en secondes ; rendu et animations : tests de Clément.
