# Ouverture entière : besoin code (pour Cantin)

Clément, 26/12 : « Je suis carrément fan de la vidéo que tu m'as envoyée. » On a compris : le film de l'ouverture entière. **Il sert de référence : on ne change plus ses temps ni ses plans.**
Film : `StealAShop-Art/VFX_Calques/2026-12-25_Apparition_objet_rare/ouverture_entiere/ouverture_entiere.mp4` (muet), planche `planche_moments_cles.jpg` à côté.
**Limite** : ce film vient de Blender. Le module a joué hors Studio (de 9 à 12 000 kg, de Common à Divine) sans erreur ; il n'a jamais tourné dans Roblox ni sur un téléphone. Essai au LAB d'abord, branchement ensuite.

## Le chemin court

Rien n'est à réécrire. `Rendu.luau` a le même contrat que ton `V29/Rendu` (`play`, `timeline`, `pick`, `prime`, `capture`) : `CinemaV29Scene` lui donne déjà presque tout. Lu sur origin/main `2d3ffd76`.

| Fichier livré (ce dossier) | Où |
| --- | --- |
| `Rendu.luau`, tel quel (SHA-256 `f3776cd1…f5af`) | `ShelfOpen/Entiere/Rendu` |
| `BoxBurst.luau` (retrouve maillages et images par leur nom) | `ShelfOpen/Entiere/BoxBurst` |

`PartitionArcade` et `Sons` : ceux de `V29`, inchangés.

## Interrupteur

`UnboxFilmEntier = false`, `UnboxFilmEntierDev = true` (nom proposé), lu avec `UnboxV29`, `UnboxV29Qte` et `UnboxV29Selection`. DEV et TEST sont donc allumés. **Il reste à `false` même si « tout sort » (L-1059)** tant que Clément ne l'a pas joué. Coupé : le V29 d'aujourd'hui, exactement.

**D'abord sous 100 kg seulement.** Clément a vu 45 kg et 9 kg. À 100 kg et plus : V29 et StoreSmash comme aujourd'hui, donc pas de double casse du toit. La suite viendra après un film des gros poids.

## La suite, instant par instant

Image = numéro à 60 par seconde. Tout est calculé par `Rendu` à partir du résultat ; rien à recopier. Départ après un crochetage ; sans crochetage, ajouter 0,42 s (la caisse tombe du rayon).

### Objet Rare et plus (exemple : Pégase, Legendary, 45 kg, 10,76 s)

| Temps (image) | Ce qu'on voit, courbe | Caméra | Son | Code |
| --- | --- | --- | --- | --- |
| avant 0 | Crochetage, la caisse grossit | celle du V29 | actuels | **existe**, garder `V29/Rendu.pick` |
| 0 (0) | Dans la caisse, vers l'ouverture | dedans | `Unlock` à 0,015, `Lid` à 0,10 | nouveau, dans `Rendu` |
| 0,70 (42) | Dehors : la caisse blanchit et gonfle en 4 poussées | dehors, trois quarts, s'approche | aucun | nouveau, dans `Rendu` |
| 2,10 (126) | 1re ouverture : couvercle à 108° en 0,15 s, départ vif, léger rebond | recule un peu | `Lid` | nouveau, dans `Rendu` |
| 2,20, 2,38, 2,59 | 3 silhouettes de l'Index ; la 3e tient 0,66 s | fixe | `Roll0` à `Roll2` | l'Index trié **existe** |
| 3,25 (195) | La caisse claque : fermeture en 0,10 s de plus en plus vite, tassement | secousse 0,20 s | `Unlock` à 3,35 | nouveau, dans `Rendu` |
| 3,52 (211) | 2e ouverture ; silhouettes à 3,62, 3,80, 4,01 ; la 3e tient 0,76 s | pareil | `Lid`, `Roll3` à `Roll5` | pareil |
| 4,77 (286) | Elle claque | secousse | `Unlock` à 4,87 | pareil |
| 5,04 (302) | 3e ouverture ; silhouettes à 5,14 et 5,32. La dernière n'est jamais l'objet gagné | se resserre | `Lid`, `Roll6`, `Roll7` | pareil |
| 5,52 à 6,22 | « 1 IN N » monte, la lumière passe de rang en rang jusqu'au vrai | se resserre | aucun | cote de la zone : **existe** |
| 6,64 (398) | Dernier claquement, puis 0,40 s sans rien bouger | immobile | `Unlock` à 6,74 | nouveau, dans `Rendu` |
| 7,14 (428) | Le couvercle saute (0,11 s), une boule noire monte | suit la boule | aucun | nouveau, dans `Rendu` |
| 7,57 (454) | L'objet retombe et écrase la caisse : 1 image claire, 16 morceaux, dalles levées, 1,15 s | secousse 0,34 s | `Prize` | nouveau, dans `Rendu` |
| 7,91 (475) | Nom et rareté en haut, jamais sur l'objet | recule sans coupe, 0,60 s | aucun | nouveau, dans `Rendu` |
| 8,12 à 9,11 | Le poids monte, l'objet grandit avec | cadre l'objet entier | `Rise10`, `Hit10` ; à 100 kg et plus, les suivants | `ScaleAt`, poids, couleurs : **existent** |
| 9,71 à 10,76 | L'objet glisse à côté du joueur | revient au joueur | aucun | nouveau ; retour en fondu : **existe** |

Le nombre d'ouvertures suit la rareté : Rare et Epic 2, Legendary et Mythic 3, Secret et Divine 4. Durées à 45 kg, départ après crochetage : Rare 8,5 s, Epic 9,1 s, Mythic 11,1 s, Secret 13,1 s, Divine 13,3 s.

### Objet Common (exemple : 9 kg, 4,80 s) et Uncommon (45 kg : 7,3 s, 2 ouvertures)

| Temps (image) | Ce qu'on voit | Son | Code |
| --- | --- | --- | --- |
| 0 (0) | Dehors tout de suite, la caisse blanchit | `Unlock`, `Lid` à 0,20 | nouveau, dans `Rendu` |
| 0,80 (48) | Une seule ouverture, 3 silhouettes à 0,90, 1,08 et 1,29 | `Lid`, `Roll0` à `Roll2` | pareil |
| 2,08 (125) | Elle claque | `Unlock` à 2,18 | pareil |
| 2,22 (133) | La caisse éclate (mesh flip validé : 18 poses d'une image) | aucun | **54 maillages à publier** |
| 2,30 (138) | L'objet sort ; son nom à 2,70, posé à 2,75 | `Prize` | nouveau, dans `Rendu` |
| 3,18 (191) | Poids final, puis retour au joueur | aucun | existe |

## Ce qui change dans ton code

**1. `CinemaV29Scene.Options`**
- Interrupteur allumé, `selection` vrai et poids sous 100 kg : `Rendu` vient de `Entiere`, le reste de `V29`. `PickStart`, `Target` et `prime` restent sur `V29`.
- `Rendu.play` refuse (par exemple aucun autre objet que le gagnant dans l'Index : il en faut au moins un) : essayer `V29`, puis la v22b comme aujourd'hui.

**2. À ajouter dans `view`, pour ce film seulement**

| Champ | Valeur |
| --- | --- |
| `avatar` | le `Character` local (copié ; l'original n'est caché que chez l'ouvreur) |
| `magasin` | `input.Store` |
| `facade` | `StoreSmash/Frame.Of(store)` |
| `eclat` | `BoxBurst.Mesh`, et `BoxBurst.Preload()` une fois au démarrage du client |
| `planche`, `plancheTeinte` | `BoxBurst.Planche(box.Name)` ; `nil` : couleur unie |
| `oddsShown` | `function(n) return UnboxPlan.itemOddsShown(zone, n, scale) end` |
| `formatShown` | `ItemOdds.Format` |
| `tel` | `ShatterController.IsLowEnd()`, ou écran tactile sans clavier |

Sans `oddsShown`, « 1 IN N » monterait sur la mauvaise échelle.

**3. Meubles et murs.** Ce film cache lui-même ce qui gêne sa caméra, et le rend à la fin. Pour lui, couper `HideShelves` dans `onPose` et passer `walls = nil` : sinon une étagère peut rester invisible (chacun rendrait l'état laissé par l'autre). Garder les fondus.

**4. Mutation d'effet.** `dress` la pose à `age ≥ 0`, quand l'objet est encore une boule noire. Pour ce film : à `age ≥ view.film.T.pose - view.film.T.rev` (0,43 s plus tard).

**5. `Shared/StoreSmash/Film`** (serveur et autres joueurs). Lire `Entiere/Rendu` avec **la même condition** (interrupteur et moins de 100 kg), sinon l'objet ne grandit pas au même moment chez les autres. Passer aussi `Grounded = true` après un crochetage, sinon 0,42 s de décalage.

**6. Sons.** Les 25 du kit suffisent, un par geste.
- `Audio61.route` compte ses crans d'après l'Index (4 à 9). Ici il y en a de 3 à 11 : lui donner le vrai nombre, ou `route = nil` pour ce film.
- P29 (contact au sol) : 0,42 s au lieu de 0,32 s, seulement sans crochetage.
- Personne n'a encore écouté ce montage.

**7. Départ.** La scène se construit d'un coup à la première image (environ 540 à 940 instances). Démarrer `epoch` après ce premier `frame()`, pour ne pas sauter le début. Si l'à-coup se voit, on préparera la scène pendant le crochetage. Clément refuse les images perdues.

Déjà bon, rien à faire : plafond du client (`session.duration + 5`), plafond du serveur (38,7 s), `RevealDone`, mouvements réduits, arrêt si la caméra change.

## Ce qu'on ne touche pas
Tirage, rareté, poids, cote, mutation, crochetage, portage, argent. Tout vient du serveur ; le film ne tire rien.

## À poser avant (Clément)

| Élément | État | Sans lui |
| --- | --- | --- |
| `Assets/FX/BoxBurst`, 54 maillages (`EI_01` à `EC_18`) | prêt, **pas publié** : `publier_eclat_caisse_2026-12-24.ps1`, puis `eclat_caisse_dev_pret.luau` | Common et Uncommon : la caisse n'éclate pas |
| 8 images de caisses (Common Z1 à Z4, Uncommon Z2 à Z5), attributs sur `BoxBurst` | prêt, **pas publié** : `publier_ouverture_planches_2026-12-26.ps1`, puis `ouverture_planches_dev_pret.luau` | éclats de couleur unie |
| Morceaux et dalles du choc (Rare et plus) | faits en Parts par `Rendu`, rien à publier | – |
| Animations | aucune : poses calculées par `Rendu` | – |
| Particules | textures livrées avec Roblox | – |
| Caisses `BOX_*`, objets `ITM_*`, sons | déjà dans le jeu | – |

**Écart connu avec le film** : les morceaux et les dalles y sont de vraies formes cassées, dans le jeu ce sont des blocs de bois et de pierre aux mêmes tailles. La boule y est l'objet ramassé, ici une sphère noire. Le LAB dira si ça suffit ; sinon, un petit lot de maillages en plus.

## Téléphone faible (`tel = true`)

| | Ordinateur | Téléphone |
| --- | --- | --- |
| Dalles levées | 22 | 11 |
| Échardes au choc | 16 | 8 |
| Échardes de l'éclat (Common / Uncommon) | 18 / 30 | 9 / 14 |
| Planches qui passent devant l'écran | 3 | 2 |
| Flou et lueur d'écran (`DepthOfField`, `Bloom`) | oui | **non** |
| Ombres de la lampe | oui | **non** |
| Copies du contour des silhouettes | 4 | 2 |

**Il joue tout le reste** : mêmes temps, mêmes ouvertures, mêmes silhouettes, 16 morceaux, éclat, textes et caméra.
« Réduire les mouvements » : ni échardes, ni planches, ni flash, ni secousse.
Coût mesuré hors Roblox seulement ; le LAB donnera les vrais chiffres.

## Vérifier au DEV
1. Interrupteur coupé : le V29 d'aujourd'hui, à l'identique.
2. Pégase 45 kg et un Common de moins de 10 kg, en 844 × 390 : comparer au film.
3. Rien ne reste caché à la fin (étagères, murs, joueur), même si on meurt ou si on quitte pendant la scène.
4. Un deuxième joueur voit l'objet grandir au même moment.
5. 100 kg : le V29 et la casse d'aujourd'hui.
6. Sur un vrai téléphone : aucune image perdue au départ, ni au choc. C'est Clément qui juge.
