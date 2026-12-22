# Équipements, défauts qui empêchaient de les allumer (lot `equipements-2212`, 22/12)

**Statut : codé, vérifié auto ; `Gear = false` et `GearDev = false` inchangés (`Config/Features:4951`).** Base 8f79323e.

## Ce que le joueur verra
- Aujourd'hui : **rien**. Coupé, aucun écouteur, outil ni attribut, et la batte garde son comportement (passes `off` et `repos`).
- Le jour où on allume :
  - touché par la gifle, le taser, le piège, les menottes ou le lasso, on ne peut être retouché par **aucun des cinq** pendant 8 s ;
  - retenu ou au sol au lasso, on ne donne plus de coup de batte et on ne ramasse plus rien au sol ;
  - un achat n'efface plus un équipement que cette version ne connaît pas ;
  - la cape s'arrête à la mort (le boost Robux garde sa fin) ; objet porté ou en main : refusée, sans perdre la recharge ;
  - quitter et revenir **sur le même serveur** ne remet plus les recharges à zéro.

Aucune valeur neuve, aucune valeur changée. Les 8 s (`Config/Gear.HoldImmunity`, V0 du lot 5) s'appliquent maintenant aussi à la gifle et au taser.

## Défauts : rouge avant, vert après
Banc `equipements-banc`, vrais `GearService`, `BatService`, `InvisibleService`. Avant : `defauts` 52 échecs sur 127, `achat` 2 sur 10. Après : 0 et 0.

| Défaut | Vérifié avant correction | Correction |
| --- | --- | --- |
| Immobilisations à la suite | 16 paires sur 25 en échec (N1) : dont taser puis menottes, menottes puis taser ou gifle | immunité lue (`GearService:324`, `:399`, `:419`) et posée (`:391`) |
| Retenu, il frappe et ramasse | piège, menottes, lasso (H2, H3) | accroche `BatService.IsHeld` (`BatService:620`), lue `:1118` et `:1231`, remplacée seulement si allumé (`GearService`, `Init`) |
| Achat qui efface | Id « Jetpack » perdu au profil relu (A6, vrai `DataService`) | Id ajouté à la liste telle quelle (`Buy`) |
| Cape après la mort, objet en main | K3b, I3, I4, I5 | `clearInvisible` (`:271`) ; `HeldItem` lu (`:283`) |
| Recharges au départ | R2 et R3 sur les huit | clé `UserId`, oubliée à la fin de la plus longue (`forgetReady`, `:609`) |
| Achat hors télémétrie | E1, A5 | `LogEconomy` (`:218`), genre `Tool`, SKU = Id ; une panne ne bloque pas l'achat (E3) |

La batte simple n'a pas changé : elle ne donne ni ne lit l'immunité. Batte puis menottes, ou menottes puis batte, restent donc possibles.

Un mutant par correctif : 28 mutants, 28 rouges (12 anciens, 16 neufs). Achat à 50 Qa avec le vrai `DataService` : débit exact, session rouverte, rien de perdu. Mort et départ essayés avec chaque effet.

Typecheck : 28 / 1 avant et après, aucune différence.

Bancs voisins (lanceur, un à la fois, arbre `src` 74935e7f du commit c01f00b7, dossier `.lancements-bancs/20261222-205027-c01f00b7`) : 11 verts sur 19, dont `equipements` (350 s sous charge), `pvp2112`, `coups2212`, `batrewind`, `refusedhit`, `a503`. **8 rouges, donc « Validation : NON »** : `a124` (3), `a159` (12), `a177` (1), `a411` (1), `l800` (6), `ragdollstate` (8), `tutodefend` (3), `invisible` (1). Les mêmes, relancés sur la base 8f79323e (`20261222-212727-8f79323e`), donnent exactement les mêmes lignes d'échec : **aucun nouvel échec**. `invisible` rougit parce que `StoreHazardService` (pièges des magasins) manque à sa liste de lecteurs de l'invisibilité : à ajouter par le chef.

## Trois décisions pour Cantin (rien n'a changé)
Chaque option a été essayée sur une copie : elle fait ce qui est écrit, les passes `on` et `defauts` restent vertes, sauf mention.

**1. Gifle et taser en zone safe pour défendre sa boutique.** Aujourd'hui : permis, comme la batte. Pour l'interdire, `GearService`, fonction `eligible` :
`if target ~= nil and target.usage == "Push" then` devient
`if target ~= nil and (target.usage == "Push" or userSafe or BatService._Gear.InSafeZone(root.Position)) then`
Le contrôle B6 du banc `on` rougit alors, normal : il décrit la règle actuelle, à retourner avec la décision.

**2. Soda pendant un vol de magasin.** Aujourd'hui : permis, refusé seulement avec l'objet d'un joueur. Mesure : vraie loi (`ChaseLaw`), `ChaseRamp` et `ChaseCloseFactor`, trajet entier jusqu'à la zone safe, 4 départs du vigile. Fuites réussies sur 4, sans soda puis avec **un** soda au meilleur moment :

| Vitesse du porteur (part du panneau) | Zone 3 | Zone 4 | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- |
| 10 % | 0 → 4 | 0 → 4 | 0 → 4 | 0 → 0 |
| 30 % | 1 → 4 | 4 → 4 | 3 → 4 | 0 → 1 |
| 50 % | 1 → 4 | 4 → 4 | 4 → 4 | 0 → 1 |
| 70 % | 4 → 4 | 4 → 4 | 4 → 4 | 0 → 1 |
| 85 % | 4 → 4 | 4 → 4 | 4 → 4 | 0 → 1 |
| 95 % | 4 → 4 | 4 → 4 | 4 → 4 | 0 → 4 |
| 100 % | 4 → 4 | 4 → 4 | 4 → 4 | 4 → 4 |

27 des 43 fuites perdues deviennent gagnées. En zones 3 à 5, un joueur très en dessous du panneau s'en sort, et le bon moment est facile à trouver (67 à 100 % des instants). En zone 6, il faut viser (0 à 20 %). Limites du modèle : ligne droite, course sans faute, ping de 50 ms, départs relevés en zone 2.
Pour l'interdire avec tout objet volé, `HANDLERS.Speed` : `if payload ~= nil and payload.Kind == "PlayerItem" then` devient `if payload ~= nil then`. Le message `NoSpeedStolen` est alors à relire.

**3. Piège, menottes ou lasso sur un porteur poursuivi.** Aujourd'hui : permis. Même au panneau, une fuite toujours gagnée devient presque toujours perdue : prise au milieu du trajet, 1 réussite sur 4 en zone 3 avec le piège, 0 sur 4 partout ailleurs, attrapé 0,8 à 2,9 s après. Le lasso n'est pas mesuré.
Pour l'interdire, `GearService`, fonction `holdable`, avant `and notImmune(target)` : `and not GuardService.IsChased(target.player)`. Seule la poursuite du vigile de jour est couverte (`GuardService:6708`) ; pour la nuit, ajouter `IsNightChased` (non essayé).

## Lignes pour le chef
Aucune n'est nécessaire au jeu. Facultatif : `Config/Telemetry`, table `Economy`, après `Tool` : `Gear = { Flow = "Sink", Transaction = "Shop" },`, puis `"Tool"` devient `"Gear"` dans `GearService:218`, pour séparer équipements et armes dans les chiffres.

## Ce qui reste ouvert
- Changer de serveur remet les recharges à zéro (60 s au plus) : les garder demande un champ de profil.
- Retenu, un joueur peut encore ouvrir ou prendre un colis (`StoreHeistService:5660`), voler un joueur (`PvPService:2847`) et taper une vitrine (`WindowService:724` ne lit que l'étourdissement du vigile). Hors de mes fichiers et de la demande : à décider avant d'allumer.
- Le geste de batte se joue encore sur l'écran du joueur retenu, sans effet.

**Manque de Clément** : inchangé, voir `lot5-equipements.md` (modèles, icônes, écran, animations, sons).
**Risque pour le joueur** : nul tant que c'est éteint. Allumé, l'achat touche l'argent et le profil : test humain avant la PROD (règle C2).
**Seul un humain peut juger** : si 8 s de répit et l'interdiction de frapper, une fois retenu, se sentent justes.

## Incident dans le dossier temporaire commun
Pour un premier typecheck, j'ai écrit vers 20 h 41 dans `scratchpad/tcA` et `scratchpad/tcB`, qui existaient déjà et ne sont pas à moi. `tcB` a été recréé depuis par un autre agent (20 h 46). **`tcA/src` contient encore ma base 8f79323e par-dessus l'ancien contenu** : un typecheck A/B lancé avec ce `tcA` compare à la mauvaise base si la sienne est autre, il faut le ré-extraire. Je n'y ai plus touché ; mes essais sont dans `scratchpad/equip-2212`.
