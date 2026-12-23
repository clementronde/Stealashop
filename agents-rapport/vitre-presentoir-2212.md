# Vitre des présentoirs (lot `vitre-presentoir`, 22/12, branchée le 23/12)

Statut : `Codé` · `Vérifié auto` (hors Studio) · pas joué · **branché** sur `integration-2212` (`49911627`) · coupé partout (`DisplayGlass = false`, `DisplayGlassDev = false`).
Aucune valeur existante n'est changée.

## Ce que le joueur verra (une fois allumé)

- Dans Upgrades, onglet Defense, une ligne « Display Glass », 5 niveaux. Ses objets exposés qui rapportent le plus sont sous une
  bulle de verre. Elle suit les objets : un meilleur objet posé prend la vitre.
- Voleur : porte cassée, l'invite « Steal » n'apparaît pas sur un objet sous vitre. Un message, une fois par vol : « This item is
  under glass: hit it to break it! ». Il frappe avec son arme, la vitre casse pour tout le monde (éclats, sons de la vitrine),
  puis il prend l'objet comme avant.
- Propriétaire : rien ne le gêne. Les pièces n'ont ni collision, ni rayon, ni contact, et rien n'est à frapper hors d'un vol.
- Boutique du bot, tuto, débutant protégé, joueur sans l'amélioration : rien ne change.
- Bouclier de base, verrou, tuto, débutant protégé, interdiction : leur refus passe avant celui de la vitre, et la vitre ne se frappe pas non plus.

## V0 à valider (toutes dans `src/shared/Config/DisplayGlass.luau`, sauf les prix)

| Niveau | Objets protégés | Coups par vitre | Prix (table active) |
| --- | --- | --- | --- |
| 1 | 1 | 3 | 1 K |
| 2 | 2 | 3 | 3,8 K |
| 3 | 3 | 4 | 3,9 M |
| 4 | 5 | 5 | 6,1 B |
| 5 | 8 | 6 | 9 T |

- **Quels présentoirs** : ceux des plus gros revenus, pas des numéros fixes (le joueur n'a rien à ranger). À égalité, le plus petit numéro.
- **PV = nombre de coups**, comme la porte (L-163), et non les dégâts : les armes vont de 1 à 200 000 de puissance et changent
  de ×47 dans une même zone. Avec des dégâts, la même vitre casserait en 1 coup ou en 47. Ici, 3 à 6 coups pour tous.
  Door Breaker et la potion Strength ne comptent pas.
- **Réapparition** : quand la boutique se referme (porte refaite), ou si la porte est recassée. Pendant un vol, une vitre cassée le reste, même
  si l'objet revient.
- **Pendant un vol**, les places sont figées : objet retiré, la vitre se range ; objet échangé, la même vitre avec ses coups
  restants ; objet posé ailleurs, pas protégé. Amélioration achetée pendant un vol, la première comprise : elle compte au vol suivant.
- **Prix** : voir le calcul ci-dessous. Pas passés au simulateur.
- Bulle : objet × 1,12 + 0,4 stud de chaque côté, + 1,8 de haut (flottement et saut), 3 studs au moins.

### Calcul des prix (vrai `Config`, table active du 23/12, prix du début compris)

Point de départ : les prix de Reinforced Door, `1 K / 15 K / 7,7 M / 6,1 B / 9 T`. L'onglet Upgrades divise déjà le niveau 2 par 4 et le
niveau 3 par 2 pour cette famille, avec un arrondi à 2 chiffres. La vitre passe par le même calcul :

- niveau 1 : 1 K ; niveau 2 : 15 K ÷ 4 = 3,75 K, arrondi à 3,8 K ; niveau 3 : 7,7 M ÷ 2 = 3,85 M, arrondi à 3,9 M ; niveaux 4 et 5 tels quels.

| Amélioration | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- |
| **Display Glass** | 1 K | 3,8 K | 3,9 M | 6,1 B | 9 T |
| Reinforced Door | 1 K | 3,8 K | 3,9 M | 6,1 B | 9 T |
| Door Breaker | 1 K | 3,8 K | 3,9 M | 6,1 B | 9 T |
| Door Repair | 1,5 K | 15 K | 5,5 M | 6,1 B | 5 T |
| Lock | 3,5 K | 1,8 M | 6,1 B | 9 T | |

Ils suivront Reinforced Door si ses prix changent. `Economy.BeforeEarly` ne sert pas ici : aucun niveau n'est déduit d'un autre (elle
corrige Offline Time, dont le niveau 4 montait quand le niveau 1 baissait).

## Durée d'un vol

Calcul à 5 coups par seconde. **Hypothèse** : 1 s de course à l'aller et 1 s au retour dans la boutique (non mesuré), 0,3 s pour viser la vitre.

| Étape | Porte 30 PV, sans vitre | Vitre niveau 1 | Porte 40 PV, sans vitre | Vitre niveau 5 |
| --- | --- | --- | --- | --- |
| Porte | 5,8 s | 5,8 s | 7,8 s | 7,8 s |
| Entrer | 1 s | 1 s | 1 s | 1 s |
| Vitre | 0 | 0,7 s | 0 | 1,3 s |
| Prise | 1 s | 1 s | 1 s | 1 s |
| Sortir | 1 s | 1 s | 1 s | 1 s |
| **Total** | **8,8 s** | **9,5 s** | **10,8 s** | **12,1 s** |
| Avec le mini-jeu du verrou (15 s au plus) | 23,8 s | 24,5 s | 25,8 s | 27,1 s |

**Ce n'est pas trop** : la vitre ajoute 0,7 à 1,3 s, soit 8 à 12 % ; la porte et le verrou font l'essentiel. Le total reste sous les 30 s
de la porte refaite. En revanche, un voleur qui prend 1 objet sans vitre ne perd rien : la vitre protège les meilleurs, pas tout.
La durée de la vitre au niveau 2 (0,40 s pour 3 coups) est relevée par le banc.

## Ce qui est posé

L'ancien `pose.patch` est appliqué, puis retiré du dépôt. **Aucune ligne ne reste à poser.** Seul conflit : dans `PvPService`, `CanRobInside`
arrivait au même endroit que `breakerSteals` du bouclier ; les deux sont gardées.

| Fichier | Ce qui est ajouté |
| --- | --- |
| `PvPService` | accroche `StealBlocked` (« rien » par défaut), lue à la dernière ligne de `stealRefusal`, donc après bouclier, verrou et protections ; `CanRobInside` = `shopRefusal` sans raison |
| `Config/SkillTree` | compétence `DisplayGlass`, créée seulement interrupteur allumé |
| `SkillTreeService` | un niveau déjà acheté est gardé quand l'interrupteur est coupé (sans cela, il serait effacé au chargement) |
| `PvPController` | pas d'invite sous vitre |
| `HitController` | on ne vise pas sa propre vitre |
| `TruckController` | pas de son de camion sur la vitre |
| `Contract/Models` | modèle `WIN_Plot_DisplayGlass`, facultatif |

Relu avec ce qui a changé depuis :

- **bouclier** : `shopRefusal` refuse avant tout ; `sealedStep` ferme la boutique, donc les vitres reviennent neuves. Un voleur
  lui-même sous bouclier peut casser une vitre sans le perdre : son avertissement arrive à la prise, comme prévu par ce lot ;
- **objet convoité** : `Coveted.Mark` ne change que l'objet, la vitre l'entoure pareil ; `deposit` n'est pas concerné ;
- **coupée** : la vitre n'écrit jamais dans un profil, et le service ne branche rien.

## Pour l'allumer (au DEV d'abord, puis en PROD, même ordre)

1. Publier le lot éteint.
2. Attendre la fermeture de tous les anciens serveurs.
3. Allumer par la clé Configs `Feature_DisplayGlass` ; elle est prise au prochain serveur.

Un serveur d'avant ce lot efface le niveau acheté au chargement du profil (passe `ancien` du banc). Ordre inscrit dans la Réserve.

## Corrections de la relecture (23/12)

- La vitre n'arrête la prise que si elle a une cible à frapper : un objet sans pièce reste volable, son invite aussi.
- Une première vitre achetée pendant un vol n'apparaît qu'au vol suivant.
- PV de la cible à 1e300 (avec 1e15, un coup énorme la rendait incassable).
- Le volume invisible du halo de rareté ne grossit plus la vitre.
- `PvPController` coupe le suivi de `UnderGlass` quand l'objet disparaît (relu, pas mesuré par un banc).

## Ce qui manque chez Clément : `WIN_Plot_DisplayGlass`

Sans lui, le code pose une bulle bleutée simple. Un seul modèle, dans `ReplicatedStorage/Assets` (n'importe quel sous-dossier).

- **Taille** : construit autour d'un cube de référence de 10 × 10 × 10 studs. Le code l'étire séparément en largeur, hauteur et
  profondeur : un objet de 1,5 stud donne une vitre d'environ 3 studs de large, un objet de 14 studs d'environ 16,5. Éviter les détails fins et les
  gravures qui se déforment ; pièces droites ou tournées d'un quart de tour.
- `Root` : pavé invisible 10 × 10 × 10, PrimaryPart. Son bas est le pied de l'objet.
- `Intact` (Model) : le verre, une boule ou une cloche qui remplit `Root`. Caché à la casse.
- `Cracks` (Model, facultatif) : `Crack_01` à `Crack_05`, posées à leur transparence finale ; le code les montre l'une après l'autre.
- `Shards` (Model, facultatif) : `Shard_01` à `Shard_12`, projetés à la casse chez chaque joueur.
- Toute autre pièce (un socle) reste après la casse.
- Verre en **SmoothPlastic transparent** avec un peu de reflet, pas en matériau Glass : Glass cache les particules et les objets
  transparents placés derrière, donc les halos de rareté.
- MeshPart ou Part, jamais de SpecialMesh à fichier (il ne suit pas l'étirement). Aucun script. 1 500 triangles au plus hors éclats
  (proposition : jusqu'à 8 vitres par boutique, 48 au total), 600 pour les éclats.
- Une icône pour la ligne d'Upgrades (`Icon` de la compétence). Sans elle, la ligne garde le cadenas du gabarit.

## Comment c'est fait

- `src/server/Services/DisplayGlassService.luau` : pose les vitres dans `Workspace/DisplayGlass`, compte les coups, refuse la prise.
- `src/client/Controllers/DisplayGlassController.luau` : éclats et sons, lus sur les attributs ; VISUAL EFFECTS sur OFF : aucun éclat.
- **Aucun remote neuf, `WindowService` non touché** : la vitre est une cible d'événement de plus (`AddTarget`), comme le camion.
  Outil en main, portée de 10 studs et 5 coups par seconde viennent de lui. Le droit de frapper est celui de voler : dans la
  boutique, porte cassée, mains vides, ni interdit, ni victime protégée.
- Une erreur dans le contrôle de la vitre laisse passer la prise : elle ne peut pas bloquer tous les vols.

## Preuves

Lancées par `bancs.sh`, 2 à la fois, sur `77bd15ff` ; `vitrepresentoir` relancé sur `b2f7fb39` (un de ses mutants visait une ligne corrigée,
`src` identique).

- `vitrepresentoir` : **166 vérifications, 0 échec**, sur les vrais services de vol et contrôleurs (`ToolService`, temps de jeu et tuto sont des
  bouchons) :
  - `on` (58) : coup, casse, prise refusée avant et permise après, puissance 1 ou 200 000, porteur, propriétaire, joueur dehors, bouclier, débutant et
    tuto d'abord, objet retiré, échangé ou rendu, réapparition, départ du joueur ;
  - `modele` (27) : modèle à la forme de la fiche, objet avec son halo ; `dedans` (17) : porte refaite avec le voleur dedans, recassée, verrouillée ;
  - `revue` (24) : achat pendant un vol, niveau 3, deux voleurs sur la même vitre, coup à plus de 10 studs, dégâts de 1e15, objet sans pièce,
    niveau effacé puis racheté ; `prix` (6) : les cinq prix du `Config` livré, en littéraux ; `ancien` (3) : ancien serveur ;
  - `off` (9) : le vol d'avant, rien en vente, achat gardé ; `sanslignes` (9) : service inerte ;
  - 13 mutants sur 13 attrapés.
- 14 voisins verts, interrupteur coupé : `pvp2112` 176, `vitreferme` 62, `bouclierbase` 284, `convoite` 258, `correctifsvol` 134, `verroupiege` 153,
  `trouexpulsion` 54, `l801` 87, `a436` 30, et `refusedhit`, `revenge2212`, `topitems2212`, `lotl1612`, `vitrecoups`.
- Lancés avant la relecture seulement (`e03b771b`), verts : `bouclierachat`, `defenses`, `lockfor`, `doorbreaker`, `l801b`, `ancienprofil`, `l605`. Deux rouges ce
  jour-là, les mêmes sur la base d'alors : `a85` et `arbrev2`.
- Types : 28 / 1 avant, 28 / 1 après, aucune différence.
- Pas vérifié : la visée réelle du client (`HitController`, `TruckController` : types seulement), le ContractChecker dans Studio, le coût sur téléphone.

## Risque pour le joueur et ce que seul un humain peut juger

- Risque principal : un objet qu'on ne peut plus voler, ou une amélioration payée et perdue. Le banc joue les deux.
- C'est de l'argent du jeu et une sauvegarde : relecture profonde avant l'allumage, puis un passage humain sur le DEV avant la PROD.
- À juger en jouant : comprend-on qu'il faut frapper la vitre ? voit-on assez l'objet et son halo à travers ? la frappe vise-t-elle bien la vitre
  voulue quand deux présentoirs se touchent (la plus proche devant soi est choisie) ?
- Défaut connu : le chiffre de dégâts affiché sur la vitre est celui de l'arme, alors qu'un coup compte 1.
