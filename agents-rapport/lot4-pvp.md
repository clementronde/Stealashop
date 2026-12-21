# Lot 4, joueurs entre eux (Cantin 21/12)

**Statut : codé, vérifié auto** (rien poussé). Interrupteurs, tous `true` / `…Dev = true`, coupés = comme avant : `BeginnerRobShield`, `RobBanDistinct`, `SafeZoneBat`.

## 1. Débutant protégé
- Avant : aucun bouclier sur la boutique (retiré le 12/11) ; `NightCycleService.IsShielded` (10 min) ne protège que l'objet de magasin porté et le coup libre du couloir. Laissé tel quel.
- Maintenant : tant qu'il n'a pas cassé la porte d'un autre joueur et a moins de 15 min de jeu cumulées, `PvPService` refuse les coups sur sa porte et la prise de ses objets (présentoirs et sol), avec un message au voleur. Première des deux conditions remplie : protection finie, message au débutant.
- Panneau existant devant sa porte (`BB_ShopInfo`, pastille `Status`) : « NEW PLAYER · CAN'T BE ROBBED YET ».
- Profil : champ facultatif `BrokePlayerDoor` (sans changement de version), écrit seulement quand un débutant encore protégé casse une porte, pour qu'il ne redevienne pas protégé en revenant. Touche la sauvegarde : relecture profonde à prévoir avant fusion.
- Pour le lot 5 : `PvPService.IsBeginnerProtected(player)`.

## 2. « Verrou vu différemment »
- Cause prouvée (passe `off`, vrai code) : la grille de `ShopLockGateController` tombait aussi pour l'interdiction de revoler, chez le seul joueur interdit, sans aucun `LockedUntil` sur la parcelle.
- Correctif : grille = vrai verrou seulement ; panneau « You can't rob this shop: 0:23 » chez l'interdit ; pendant un vrai verrou, même grille et même texte pour tous, l'interdit compris. Un joueur arrivé pendant un verrou voit la grille, et le serveur refuse ses coups comme ceux des autres.
- Cela remplace la grille « interdit » demandée dans L-606 : à dire à Clément.

## 3. Coups en zone safe
- Frappeur et cible tous deux en zone safe : petite poussée, rien d'autre (ni étourdissement, ni objet qui tombe, ni immunité). Refusé si l'un des deux est sur le tapis ou dans le tuto. Défense de sa boutique, « rouge » et voleur frappé par tous : règles inchangées, et ils passent avant un passant plus proche.
- Son : celui du coup de batte (`BatController`, attribut `BatPush`).

## V0
Textes ; casser la porte du bot ne compte pas ; poussée 16 studs/s à plat et 6 vers le haut pendant 0,15 s (environ 2,4 studs) ; pas de limite à plusieurs pousseurs ; un coup à cheval sur la limite de la zone safe reste refusé ; un débutant peut être poussé.

## À demander à Clément
- Animation courte de la cible poussée (R15, haut du corps, environ 0,3 s, priorité Action, sans boucle), nom proposé `Pushed` ; pas branchée, le nom n'est pas au contrat.
- `BB_ShopInfo.Status` (30 % de la largeur) est calibrée pour « LOCKED 23s » : les deux textes longs y seront petits ou sur deux lignes. Élargir la pastille, et une couleur à part pour « NEW PLAYER » et « You can't rob ».

## Preuves
