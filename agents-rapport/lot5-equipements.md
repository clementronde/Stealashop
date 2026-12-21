# Lot 5, équipements « à la Brainrot » (Cantin 21/12 ; grappin retiré par Cantin le même soir)

**Statut : codé, vérifié auto, coupé partout** (`Gear = false`, `GearDev = false`). Rien ne s'allume avant les prix de Cantin et les modèles.

## Fait
Base (`Config/Gear`, `GearService`, `GearController`) et huit équipements. Le client n'envoie qu'un Id ; le serveur vérifie possession, recharge, outil en main, et choisit la cible. Jamais en tuto, jamais sur un débutant protégé (même s'il a volé le frappeur).

| Équipement | Effet | Durée | Recharge | Portée | Prix V0 |
| --- | --- | --- | --- | --- | --- |
| Speed | marche × 1,5 (Cantin) | 5 s | 30 s | soi | 25 K$ |
| Springs | hauteur de saut × 1,5 (Cantin) : 7,2 → 10,8 studs | 8 s | 30 s | soi | 10 K$ |
| Invisible | effet du boost Robux, même règle (visible avec un objet) | 10 s | 60 s | soi | 100 M$ |
| Slap | coup de batte qui projette 3 fois plus loin (28 studs contre 10) | – | 8 s | 7 | 100 K$ |
| Trap | posé aux pieds, immobilise 2 s, reste 60 s, un seul à la fois | 2 s | 20 s | 3 | 50 K$ |
| Taser | coup de batte à distance | – | 25 s | 20 | 25 M$ |
| Handcuffs | immobile, debout, rien ne tombe | 3 s | 25 s | 7 | 5 M$ |
| Lasso | tire la cible à 5 studs de soi, rien ne tombe | – | 20 s | 25 | 1 M$ |

Tout est V0 sauf la liste et les deux « × 1,5 ». Autres V0 : 8 s sans nouvelle prise après piège, menottes ou lasso ; coup dans le vide : 1 s de recharge ; achat permanent, gardé à la renaissance ; achat depuis le panneau, sans comptoir ; noms et textes anglais.

Perte d'objet : gifle et taser appellent l'effet de la batte lui-même. Piège, menottes et lasso ne font rien tomber, mais un voleur retenu peut être rattrapé par son vigile, comme quand la batte l'étourdit.

## Vitesse × 1,5 et vigile de jour (vraie loi de poursuite, course en ligne droite)
- Au panneau : l'écart monte de moitié pendant l'effet (zone 1 : 20 → 30 studs ; zone 6 : 62 → 93), puis revient exactement à celui d'avant.
- À 85 % du panneau : rattrapé vers 10,5 s au lieu de 2,5 s. La poursuite reste perdable, avec 8 s de répit : durée à juger par Cantin. Rampe de rapprochement (`ChaseRamp`) non simulée.
- Sans effet avec un objet volé à un joueur (vitesse fixe) : refusé, recharge gardée. Vigile de nuit et police : leur vitesse suit celle du joueur (lu dans `GuardService`, pas simulé).

## Accroches hors de mes fichiers
- `BatService` : une ligne (`BatService._Gear`). `PvPService`, `InventoryController` : aucune.
- `InvisibleService`, `InvisibleController` : l'effet se prête à l'équipement même quand le boost Robux est coupé.
- `Net/Definitions` : `UseGear`, `BuyGear` en fin de liste. `Types/Profile` : champ facultatif `Gear`.
- Banc `invisible` : `GearService` ajouté à la liste attendue des lecteurs de l'invisibilité.

## À demander à Clément
- Modèles `Assets/Tools` : `TOOL_Slap`, `TOOL_Trap`, `TOOL_Taser`, `TOOL_Handcuffs`, `TOOL_Lasso` (pièces soudées à un `Handle`). `TOOL_Speed`, `TOOL_Springs`, `TOOL_Invisible` : facultatifs, rien n'est tenu en main aujourd'hui.
- Huit icônes, et un écran à la place du panneau gris `GearV0`.
- Animations : gifle, tir de taser, lancer de lasso, pose du piège, menotté, pris au piège (attribut `GearEffect` du joueur). Son de chaque geste.

## Reste
- Prix et durées de Cantin ; le contrat des `TOOL_*` (point de frappe, icône) est à adapter à ces modèles avant leur livraison.
- Le piège posé au sol reste un bloc gris même quand `TOOL_Trap` existera : à brancher avec le modèle.
- Un joueur menotté ou piégé ne peut plus utiliser d'équipement, mais il peut encore donner un coup de batte.
- Avant d'allumer : achat et sauvegarde à jouer par un humain (règle C2). Aucun Play fait ; le panneau client n'a pas de banc.

## Preuves (arbre `src` f1e56225, base `d2e9d180`)
- Banc neuf `equipements` (inscrit au lanceur) : 145 vérifications, 0 échec ; passe coupée, passe allumée, 11 mutants rouges.
- Voisins verts : `invisible`, `hotbar`, `feedback`, `a503`, `a442`, `sleepguards`.
- Rouges à l'identique sur la base : `tutodefend` (3 échecs, passe « off »), `lotl1612` (1 échec, `GiftController` non déclaré ; `GearController`, lui, est déclaré).
- `pvp2112` : pas joué, son script est dans un autre lot. À lancer après la fusion.
- Typecheck A/B : 30 / 2 des deux côtés, aucune différence.
