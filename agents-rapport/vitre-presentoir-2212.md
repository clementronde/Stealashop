# Vitre des présentoirs (lot `vitre-presentoir`, 22/12)

Statut : `Codé` · `Vérifié auto` (hors Studio) · pas joué · coupé partout (`DisplayGlass = false`, `DisplayGlassDev = false`).
Aucune valeur existante n'est changée.

## Ce que le joueur verra (une fois allumé et les lignes posées)

- Dans Upgrades, onglet Defense, une ligne « Display Glass », 5 niveaux. Ses objets exposés qui rapportent le plus sont sous une
  bulle de verre. Elle suit les objets : un meilleur objet posé prend la vitre.
- Voleur : porte cassée, l'invite « Steal » n'apparaît pas sur un objet sous vitre. Un message, une fois par vol : « This item is
  under glass: hit it to break it! ». Il frappe avec son arme, la vitre casse pour tout le monde (éclats, sons de la vitrine),
  puis il prend l'objet comme avant.
- Propriétaire : rien ne le gêne. Les pièces n'ont ni collision, ni rayon, ni contact, et rien n'est à frapper hors d'un vol.
- Boutique du bot, tuto, débutant protégé, joueur sans l'amélioration : rien ne change.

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
  restants ; objet posé ailleurs, pas protégé.
- **Prix** : ceux de Reinforced Door, adoucis pareil, comme Door Breaker. Pas passés au simulateur : à voir avec Cantin.
- Bulle : objet × 1,12 + 0,4 stud de chaque côté, + 1,8 de haut (flottement et saut), 3 studs au moins.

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

## Lignes à poser par le chef

Toutes dans `tools/ironix/bancs/vitrepresentoir-banc/pose.patch` (8 fichiers, +83 −4), à appliquer telles quelles depuis la racine :

```
git apply --3way tools/ironix/bancs/vitrepresentoir-banc/pose.patch
```

| Fichier (lot) | Endroit | Ce qui est ajouté |
| --- | --- | --- |
| `PvPService` (bouclier) | après `KeepsInside` | accroche `StealBlocked`, « rien » par défaut |
| `PvPService` | après `shopRefusal` | `CanRobInside(player, plot, quiet?)` = `shopRefusal` sans raison |
| `PvPService` | fin de `stealRefusal` | `return PvPService.StealBlocked(player, plot, slot)` |
| `Config/SkillTree` (ameliorations) | `SkillId`, après le bloc Door Breaker, `categories`, liste adoucie | compétence `DisplayGlass` sous l'interrupteur |
| `SkillTreeService` | `sanitize` | niveau acheté gardé quand l'interrupteur est coupé |
| `PvPController` (bouclier) | `refreshItem`, `watchItem` | pas d'invite sous vitre (attribut `UnderGlass`) |
| `HitController` | boucle `HitTarget` de `findTarget` | on ne vise pas sa propre vitre |
| `TruckController` | `otherTargetFor` | pas de son de camion sur la vitre |
| `Contract/Models` | après `PlotLockGate` | `WIN_Plot_DisplayGlass`, facultatif |
| `FallbackSignal` | avant `BoxTrail` | repli `DisplayGlass`, dit seulement en jeu |

- **Ne jamais allumer l'interrupteur sans la ligne de `SkillTreeService`** : un serveur coupé effacerait l'amélioration achetée
  (mutant `profil`).
- Sans les lignes de `PvPService`, le service l'écrit une fois dans la sortie et ne pose aucune vitre (passe `sanslignes`).
- Inscrire le banc (fichier hors dépôt, pas fait) : ajouter en fin de `BANCS=(` de `run-all-bancs.finale.sh`
  `"vitrepresentoir:$REPO/tools/ironix/bancs/vitrepresentoir-banc/run.sh:$REPO"`.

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
- Une icône pour la ligne d'Upgrades (`Icon` de la compétence, vide aujourd'hui).

## Comment c'est fait

- `src/server/Services/DisplayGlassService.luau` : pose les vitres dans `Workspace/DisplayGlass`, compte les coups, refuse la prise.
- `src/client/Controllers/DisplayGlassController.luau` : éclats et sons, lus sur les attributs ; VISUAL EFFECTS sur OFF : aucun éclat.
- **Aucun remote neuf, `WindowService` non touché** : la vitre est une cible d'événement de plus (`AddTarget`), comme le camion.
  Outil en main, portée de 10 studs et 5 coups par seconde viennent de lui. Le droit de frapper est celui de voler : dans la
  boutique, porte cassée, mains vides, ni interdit, ni victime protégée.
- Une erreur dans le contrôle de la vitre laisse passer la prise : elle ne peut pas bloquer tous les vols.

## Preuves

- Banc neuf `vitrepresentoir` : **103 vérifications, 0 échec**, sur les vrais `DisplayGlassService`, `PvPService`, `WindowService`,
  `DisplayService`, `SkillTreeService`, `CarryService`, `PvPController` et `DisplayGlassController`. `ToolService` est un bouchon.
  - `on` (53) : coup, casse, prise refusée avant et permise après, porteur, propriétaire et passant dehors sans effet, objet retiré, échangé
    ou rendu, réapparition, tuto, niveau 0, départ du joueur ;
  - `modele` (27) : modèle à la forme de la fiche, étiré à un objet de 4 × 6 × 2 studs, fissures, éclats, socle ;
  - `off` (8) : lignes posées, interrupteur coupé, le vol d'avant et l'achat gardé ; `sanslignes` (8) : service inerte ;
  - 7 mutants sur 7 attrapés (puissance comptée, prise permise, droit de frapper, vitre neuve à chaque objet, pas de réapparition,
    mauvais objets, achat effacé).
- Sur un arbre avec `pose.patch`, interrupteur coupé : `vitrepresentoir` 95 / 0, `pvp2112` 176 / 0, `vitreferme` 62 / 0. `l801` a 3
  échecs, les mêmes sur la base sans mes changements (durées du verrou). Lancés directement, pas par le lanceur.
- Types : 28 / 1 sans les lignes, 28 / 1 avec, soit la référence.
- Pas vérifié : la porte recassée sans que la boutique se soit fermée (voleur resté dedans), la visée réelle du client
  (`HitController`, `TruckController` : types seulement), le ContractChecker dans Studio, le coût sur téléphone.

## Risque pour le joueur et ce que seul un humain peut juger

- Risque principal : un objet qu'on ne peut plus voler, ou une amélioration payée et perdue. Le banc joue les deux.
- C'est de l'argent du jeu et une sauvegarde : relecture profonde avant l'allumage, puis un passage humain sur le DEV avant la PROD.
- À juger en jouant : comprend-on qu'il faut frapper la vitre ? voit-on assez l'objet et son halo à travers ? la frappe vise-t-elle bien la vitre
  voulue quand deux présentoirs se touchent (la plus proche devant soi est choisie) ?
- Défaut connu : le chiffre de dégâts affiché sur la vitre est celui de l'arme, alors qu'un coup compte 1.

## À signaler

- Le dossier temporaire commun est partagé avec d'autres agents. À 20 h 20, j'ai vidé `scratchpad/tc` en le croyant à moi : un
  autre agent y lançait son typecheck. S'il a rendu « 0 erreur » ou « Unknown require » vers cette heure, il faut le relancer.
  J'ai aussi écrit `scratchpad/ed.py`, qui a pu remplacer celui d'un autre. Rien du dépôt n'est touché.
