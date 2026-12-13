---
paths:
  - "src/server/Services/DataService.luau"
  - "src/shared/Types/Profile.luau"
---
# Sauvegardes (règle chargée en touchant ces fichiers)

- Sauvegarde par ProfileStore (verrou de session) ; la table de `DataService.Get` ne se garde jamais après un yield.
- Champ nouveau : `Types/Profile` et `TEMPLATE` ; forme changée : `MIGRATIONS[n]` et `CURRENT_VERSION` (en-tête de `DataService`). La conversion des vieux profils se prouve au banc (a486, profils A9).
- Fonction éteinte = aucune écriture de profil.
- Une restauration ou une remise à zéro n'efface jamais un achat Robux honoré ; données de TEST ou de PROD : jamais sans l'accord de Cantin (DEV : décider seul).
- Essais en mock de ProfileStore ou sur un profil de test, jamais dans les DataStores réels.
- Relecture profonde avant fusion (agent `relecteur-profond`, skill `lot-agents`) : « quelle régression passerait au vert ? ».
