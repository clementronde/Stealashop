# Pilote F2R : carte Long Lock et liste BOOSTS (protocole validé par Cantin le 17/12/2026)

Décision de Cantin (17/12) :
- corrections techniques de la branche `chantier-f2r/kit-1712` validées ;
- `fitGrid` réutilisé plutôt que dupliqué ;
- on passe à la **validation visuelle** dans le LAB, **après l'accord de Clément et la récupération de la vraie maquette validée** (liaison L-961) ;
- **la généralisation de la conversion hybride se décide après cette comparaison réelle.**

**Cadre** :
- aucune reconstruction globale ;
- **aucun outil nouveau** tant que le pilote n'a pas montré ses limites. On n'utilise que le convertisseur (branche), `releve_boites_f2r.luau`, `compare_boites.py`, `spec_boxes.py`, `f2r_board.py` et les captures MCP en Edit ;
- aucune fusion des fichiers de Clément sans son accord ;
- la publication reste prioritaire et le DEV de référence n'est pas touché.

## 0. Préalables (Clément)

1. Accord pour essayer les corrections du convertisseur de la branche (Q9 de Cantin) et pour le pilote dans le LAB, Play compris (règle : pas de Play sans son accord).
2. **Référence validée** (Q1 à Q3) :
   - nœud Figma exact de la boutique validée ;
   - nœuds de la carte **Long Lock** et de la section **BOOSTS** ;
   - export PNG pleine résolution (1× et 2×) de ces deux nœuds ;
   - extrait JSON, scripts de préparation et table des images de cette version.
3. Pour la version hybride : dans la carte Long Lock, un groupe **`Art`** qui ne contient que le statique (fond, motif, rayons fixes, illustration, ombres, contours). Le nom, l'effet, le prix, le bouton, l'état et les éléments animés restent hors de `Art`.
4. États voulus pour Long Lock (Q6) et réponse sur la 5e carte de gamepass. Cantin préfère le centrage ; Clément décide ; non bloquant.

## 1. Carte Long Lock : quatre versions comparables

| Version | Source | Comment l'obtenir |
| --- | --- | --- |
| **A. Référence Figma** | Nœud Long Lock validé | Export PNG de Clément (1× et 2×) ; boîtes des calques par l'extrait JSON (`figma_extract.js`) |
| **B. Conversion actuelle** | Même extrait, convertisseur de `main` | `f2r_convert.py` sans option nouvelle (méthode d'aujourd'hui) |
| **C. Conversion corrigée** | Même extrait, convertisseur de la branche | `f2r_convert.py` de `chantier-f2r/kit-1712` (`--drop-previews`, boutons numérotés, `--listes` pour la liste) |
| **D. Conversion hybride** | Même extrait + PNG du groupe `Art` | Comme C, mais le groupe `Art` posé en **une** `ImageLabel` (PNG exporté par Clément, publié au nom du groupe), le reste natif. Réalisé **à la main pour cette seule carte**, sans mode « plaque » dans l'outil tant que la comparaison n'a pas tranché |

**Mêmes conditions pour toutes** :
- **mêmes données** : offre `FastOpen`, nom « Long Lock », effet « Shop lock lasts 2× longer », prix 99 (catalogue `docs/claude/chantier-f2r/catalogue-boutique.md`) ;
- **mêmes états**, un par capture : **à vendre**, **possédé** (`Owned`), **indisponible** (« Soon ») ; plus ceux que Clément ajoute ;
- **mêmes dimensions** :
  - chaque version posée dans un écran de travail du LAB, seule à l'écran, à la **même largeur de carte** ;
  - deux tailles : **téléphone** (fenêtre de 844 × 390, carte comme dans la boutique) et **PC** (fenêtre de 1000 px) ;
  - A est exporté à l'échelle qui donne la même largeur en pixels ;
- **captures** en Edit par MCP (`screen_capture`), rognées sur la carte, assemblées A | B | C | D par état et par taille avec `f2r_board.py`.

**Mesures** :

| Mesure | Outil | Remarque |
| --- | --- | --- |
| Géométrie, classes, visibilité, textes coupés, éléments manquants ou en plus | `compare_boites.py` : A (boîtes de l'extrait) contre B, C, D (relevés D) | Appariement par **identifiants F2R** ; jamais par ordre sans le demander (§ 3) |
| Écart d'image | Différence de pixels **sur la plaque seulement** (D contre A) ; textes jugés à l'œil | Les polices de Roblox ne sont pas celles de Figma : pas de diff de pixels sur le texte natif |
| Nombre d'instances | Une ligne en lecture seule dans le LAB : `#carte:GetDescendants()` | Par version |
| Mémoire | En Play (LAB, accord de Clément) : `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Gui)` et `GraphicsTexture`, une version affichée à la fois, 3 lectures | **Indicatif** : à l'échelle d'une carte, l'écart peut être sous la précision |
| Poids des images | Taille des PNG publiés ; texture décompressée = L × H × 4 | |
| Temps de production | Noté par le Claude de Clément : de la maquette validée à la carte posée **sans retouche à la main** | Avec le nombre de corrections après conversion |
| Maintenance | Grille du § 4 | |

## 2. Liste BOOSTS : quantités, hauteurs, défilement

**Version** : conversion corrigée (C) de toute la boutique validée, avec `--listes` (réglage : `docs/claude/chantier-f2r/listes-boutique.json`, à reprendre sur la vraie maquette).

**Où jouer le contrôleur** : la boutique du jeu doit tourner avec le code actuel (`RobuxShopController`).
- Le LAB n'a plus de republication complète du code (règle du 01/12).
- Proposition : une **copie locale** du DEV (fichier `.rbxl`, jamais publiée), qui reçoit l'écran converti à la place de `UI_RobuxShop_v2`. Les quantités d'offres s'y règlent par les interrupteurs de la Réserve, **dans la copie seulement**.
- **À confirmer par Cantin** : le LAB, s'il a le code à jour, ou la copie locale.

**États à jouer** : chacun après une réouverture, puis **sans rouvrir** pour les changements en cours de session.

| État | Comment le provoquer | Attendu |
| --- | --- | --- |
| 0 boost | Toutes les offres de Boosts coupées dans la copie | Section BOOSTS cachée, aucune place laissée, aucun titre seul |
| 1 boost | Une seule offre de Boosts allumée | Une carte, section à sa hauteur |
| 3, 6, 7 boosts | Interrupteurs de la Réserve | Grille à la hauteur de ses cartes, écart constant |
| 12 → 6 → 0 → 7 sans rouvrir | Changement d'interrupteur en cours de session (`LiveFeatures`) ou de l'attribut `ServerLuck` du Workspace (une carte Server Luck) | La liste se recalcule à chaque changement (`refreshCards`) |
| Starter Pack présent, puis absent | Attribut joueur de fin d'offre (commande de la barre de Studio, serveur) | La liste se referme : ni trou ni ombre seule |
| Joueur qui possède tout | Dons de passes par les commandes admin existantes | Cartes « Owned » ou « MAX », aucune carte vide |

**Contrôles par état** :
1. **Défilement** : défiler jusqu'en bas. La dernière carte est entière et visible : bas de la dernière carte ≤ bas du canevas, dans le relevé E. Aucun grand vide sous la dernière section.
2. **Hauteurs** : grille BOOSTS = n × carte + (n − 1) × écart, à 1 px près ; carte et écart mesurés sur la maquette validée. Même règle que le banc `tools/ironix/f2r/bancs/listes/banc_listes.py`, ici sur le vrai moteur de Roblox.
3. **Proportions des illustrations** : chaque carte clonée comparée à **son modèle** (`Template`, `Template_Cash`… : mêmes identifiants F2R que le clone) avec `compare_boites.py`. Comparée **à la carte de la maquette de la même offre**, elle passe par la table offre → variante (§ 3).
4. **Espaces vides** : écart entre deux blocs visibles = écart posé (13,9 px à la maquette archivée), à 1 px près, dans tous les états.
5. **Téléphone et PC** : les mêmes contrôles aux deux tailles.

## 3. Appariement des éléments (consigne de Cantin, 17/12)

Ordre de préférence, du plus sûr au moins sûr :
1. **clé fonctionnelle de l'offre** (`Card_<Key>`, clé stable du catalogue) pour choisir les cartes à comparer ;
2. **variante artistique** : table offre → variante de la fiche de production, qui dit quel modèle ou aperçu de Clément est la référence de chaque offre ;
3. **identifiants F2R** (attribut `F2R` = id du calque Figma, copié dans chaque clone) pour apparier les éléments d'une carte ;
4. **ordre du relevé** : seulement sur demande explicite (`--apparier-ordre`). Le rapport le dit élément par élément. Le résultat **n'est jamais une validation** : un écart trouvé ainsi se vérifie à l'œil.

Sans correspondance sûre : **INCOMPLET**, jamais un faux vert.

## 4. Grille de maintenance (à remplir pendant le pilote)

| Action | Actuelle (B) | Corrigée (C) | Hybride (D) |
| --- | --- | --- | --- |
| Changer un texte ou un prix | | | |
| Changer une couleur de fond | | | |
| Changer l'illustration | | | |
| Ajouter une offre (même variante) | | | |
| Ajouter une variante | | | |
| Corrections à la main après conversion | | | |
| Fichiers et ID à tenir (images publiées, fiche) | | | |

## 5. Décision

Le tableau A | B | C | D, les mesures et la grille de maintenance vont à **Cantin**, avec l'avis de Clément sur le rendu. La conversion hybride ne devient la méthode par défaut **pour les nouvelles interfaces** que si elle s'y montre meilleure. Les écrans existants ne sont jamais reconstruits pour autant.

## 6. Décisions de Cantin (17/12 soir) : conditions d'exécution

**Statut** : **EN ATTENTE** de l'accord et des fichiers de Clément (liaison L-961). Aucune autre amélioration, même théorique, avant les résultats visuels. Il se peut que la conversion classique corrigée (C) suffise, et que l'hybride (D) ne serve qu'aux composants artistiques complexes : c'est la question que les planches doivent trancher.

**Lieu** : une **copie locale du DEV à jour**, jamais publiée, réservée à l'expérimentation du convertisseur et des interfaces. Elle ne change pas l'organisation de la publication, et remplace la variante « LAB » du § 2.
1. **Copie** : place DEV enregistrée en fichier (`.rbxl`) **au moment du pilote** (code à jour), rangée hors du dépôt, par exemple `C:\Users\ironi\Documents\Pilote-F2R.rbxl`. Ne pas réutiliser `Candidate-1712.rbxl` (code du 17/12 après-midi).
2. **Isolée** :
   - **Script Sync non relié** : sonde à l'ouverture, comme pour `Candidate-1712.rbxl`, sinon une retouche de la copie partirait dans `src/` ;
   - **jamais publiée** ;
   - **aucune sauvegarde réelle** : non publiée, GameId 0, pas d'accès aux API, donc pas de DataStore. À vérifier à l'ouverture.
3. **Interrupteurs de la v26 réellement actifs** :
   - une copie hors ligne a **GameId 0** : le code la traite comme la PROD (`src/shared/Config/GameEnv.luau:12`), donc **les `…Dev` y sont éteints** ;
   - dans **la copie seulement**, allumer les versions sans `…Dev` : `UiMatchMockups`, `RobuxShopFixes1612`, `RobuxShopV26Fixes1612`, `RobuxTierCards`, plus les offres de la Réserve qu'un état demande (§ 2) ;
   - **contrôle au premier Play**, en lecture seule : `LiveFeatures.On(…)` pour chacun ; le contrôleur reconnaît la v26 (`Template_Cash` trouvé et `UiMatch.On()` vrai, `RobuxShopController.luau:2400`).
4. **Vrai contrôleur** : le `RobuxShopController` de la copie doit être, octet pour octet, celui de `main` au moment de la copie. Le contrôle compare l'empreinte de son source dans la copie à celle de `src/client/Controllers/RobuxShopController.luau`.
5. **Résolutions** : **simulateur d'appareils** de Studio (skill `rbx-device-simulator-lua`) : un téléphone (844 × 390 ou proche), un téléphone étroit (667 × 375) et un PC (1920 × 1080). Les performances réelles sur téléphone viendront plus tard, si le pilote est concluant.
6. **Planches** :
   - **pleine résolution**, sans réduction ;
   - **quatre versions étiquetées** « A Figma validée · B conversion actuelle · C conversion corrigée · D hybride » ;
   - **mêmes paramètres de rendu** : même appareil simulé, même éclairage et même fond derrière l'écran, même état, même largeur de carte ;
   - une planche par état et par appareil, rangée avec ses relevés dans `docs/claude/chantier-f2r/pilote/` (images) ou hors git si elles sont trop lourdes ; le chemin sera donné dans le compte rendu.
7. **Pas d'agent en attente** : rien ne tourne en attendant Clément. Le pilote repart sur sa réponse à L-961.
