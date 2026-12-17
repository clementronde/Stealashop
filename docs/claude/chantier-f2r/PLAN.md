# Chantier F2R : chaîne Figma → Roblox fidèle et reproductible (ouvert le 17/12/2026)

Demande de Cantin du 17/12. Diagnostic de départ : `docs/claude/notes/2026-12-17_etat-des-lieux-production-ui.md` (cas pilote : boutique Robux).

**Périmètre** :
- indépendant de la publication en cours ;
- aucune intervention sur la PROD, ni sur le DEV de référence pendant sa validation, ni sur la boutique v7 ;
- aucune intervention dans le LAB sans coordination avec Clément.

On garde le convertisseur actuel (`tools/clement/figma2roblox/`) et on l'améliore par petites étapes. Aucune reconstruction des interfaces existantes.

**Mise à jour du 17/12 soir** : kit de l'autre IA relu, rejoué et repris sur la branche `chantier-f2r/kit-1712` (convertisseur : ombres des aperçus, boutons numérotés, option `--listes` ; comparateur et relevé repris et corrigés ; bancs `tools/ironix/f2r/bancs/`). Bilan : `2026-12-17_bilan-kit-autre-ia.md`. Fusion sur `main` seulement avec l'accord de Clément (fichiers de son outil).

**Statut au 17/12** :
- **fait** : catalogue fonctionnel de la boutique (généré depuis la vraie Config), répartition proposée des fichiers, format de la fiche de production, conception des quatre évolutions ;
- **en attente** : réponses et accord de Clément (message de Cantin du 17/12, questions 1 à 9). Rien n'est touché dans ses productions.

---

## 1. Répartition des responsabilités (sous réserve de l'accord de Clément, question 9)

**Principe** :
- le Claude d'Ironix tient le **moteur** : le code qui transforme n'importe quelle maquette, ses contrôles et ses bancs ;
- le Claude de Clément tient **ses productions** : sources, réglages artistiques, préparations propres à un écran, lancement, pose, validation du rendu.

Le Claude de Clément lance l'outil seul, sans attendre. Un besoin du moteur passe par une ligne de la liaison. En urgence, il peut garder un contournement **dans ses fichiers de production**, jamais dans le moteur.

**Fichiers existants** (`tools/clement/figma2roblox/`, aucun déplacement : les chemins restent ceux des skills et des scripts de Clément) :

| Fichier | Partie | Propriétaire proposé | Remarque |
| --- | --- | --- | --- |
| `figma_extract.js` | Extraction | **Ironix** | Lecture seule de Figma ; ajout de l'export PNG des plaques (§ 4) |
| `f2r_grab.py`, `f2r_delta.py`, `f2r_delta_patch.py` | Extraction | **Ironix** | |
| `f2r_plan.py` | Plan (Figma → instances) | **Ironix** | Lieu des modes hybride et liste |
| `f2r_convert.py` | Génération Luau, mise en fenêtre, résolutions | **Ironix** | Les **valeurs** passées en options restent à Clément (fiche de production) |
| `f2r_checks.py`, `f2r_check_textes.py`, `f2r_check_studio.luau`, `f2r_garde_positions.py`, `test_luau_stub.py` | Contrôles | **Ironix** | |
| `f2r_render.py`, `f2r_rep.py`, `f2r_board.py` | Rendu et planches | **Ironix** | |
| `f2r_pret.py` | Pose des ID d'images | **Ironix** (mécanique) | Les tables d'ID sont à Clément (ligne suivante) |
| `f2r_fit_boxes.py` | Passe générique | **Ironix** | |
| `calib.json` | Calibrage du texte et des contours | **Clément** | Réglage artistique : le moteur le lit, ne le change jamais |
| `anims.json` | Animations par attributs | **Clément** | Les noms d'attributs lus par le code restent au contrat (`UiAttrFx`) |
| `classes.json`, `data/classes_*.json` | Classes des éléments interactifs | **Clément**, contrôlé par le moteur | Le moteur signale un bouton du contrat posé en `Frame` (cas `BuyButton1` à `3`, L-943) |
| `images_daily.json`, `data/images_*.json`, `data/f2r_images_ids.csv`, `data/f2r_ids_existants.csv` | Correspondance images ↔ AssetIds | **Clément** | Sans secret ; à versionner (§ 2) |
| `REGLES_CLEMENT.md` | Règles artistiques | **Clément** | |
| `README.md` | Mode d'emploi | **Ironix** | Clément y ajoute ses règles par renvoi à `REGLES_CLEMENT.md` |
| `data/*.json` (extraits), `data/images/` | Entrées d'une production | **Clément** | À versionner par production (§ 2) |
| `f2r_prep_boutique.py`, `f2r_boutique_v3_patch.py`, `f2r_rewards_v8.py`, `f2r_gift_merge.py`, `f2r_index_v7.py`, `f2r_index_v19.py`, `f2r_admin_v9.py`, `f2r_events_v8.py`, `f2r_patch_c.py`, `admin_rebuild.sh`, `upg_chain.sh`, `odds_chain.sh` | Préparations propres à un écran | **Clément** | Figés pour les écrans existants ; le pilote cherche à s'en passer (§ 4 et 5) |
| `f2r_prep.py` | **Mixte** : petits outils génériques (`two_states`, `rim_*`, `_fit`…) et fonctions par écran (`upgrades`, `admin_*`, `odds`…) | **Clément** jusqu'à nouvel ordre | Pas de découpage pendant ses productions. Plus tard, les passes génériques passent dans un fichier du moteur, par un commit coordonné |
| `regen_all.sh` | Commandes validées par écran | **Clément** | Remplacé progressivement par une fiche de production par écran (§ 2) |
| Scripts générés `tools/clement/f2r_ui*.luau`, retouches `tools/clement/boutique_v26_*.luau`, etc. | Sorties et poses | **Clément** | |

**Fichiers nouveaux** (Ironix, hors des dossiers de Clément) : `tools/ironix/f2r/` :
- `catalogue/catalogue_boutique.py` (fait) ;
- `comparaison/` (à venir : `spec_boxes.py`, `releve_boites_f2r.luau`, `compare_boites.py`, aujourd'hui dans l'archive du scratchpad) ;
- `bancs/` (non-régression du moteur).

Le Claude de Clément les **lance** ; il ne les modifie pas.

**Fichiers de code concernés** (`src/`, Ironix seul) : `src/client/Controllers/RobuxShopController.luau` (choix de la variante, § 3), `src/shared/Contract/UI.luau` (noms des variantes et des états).

---

## 2. Reproductibilité : la fiche de production

**Règle proposée** : une production d'écran (un écran, une version artistique validée) a **une fiche** `production.json` et **toutes ses entrées versionnées**. Sinon elle n'est pas « livrable ».

Emplacement proposé :
- `tools/clement/figma2roblox/productions/<Écran>/<version>/` (Clément) ;
- ou, si Clément préfère ne rien ajouter chez lui, `docs/claude/chantier-f2r/productions/` pendant le pilote.

```json
{
  "ecran": "UI_RobuxShop_v2",
  "version_artistique": "v26",
  "validation": { "par": "Clément", "date": "2026-12-15", "liaison": "L-890" },
  "figma": {
    "fichier": "fXjkvf39sRhlsL94YicwDH",
    "noeuds": [ { "id": "1168:4549", "role": "page entière", "lien": "https://www.figma.com/design/fXjkvf39sRhlsL94YicwDH/?node-id=1168-4549" } ],
    "export_reference": "export/1168-4549@1x.png"
  },
  "extraction": [ { "fichier": "data/boutique_v26_raw.json", "noeud": "1168:4549", "prune": [], "sha256": "…", "date": "…" } ],
  "preparation": [ { "commande": "python -I -X utf8 f2r_prep_boutique.py data/boutique_v26_390.json --h 390 --viewport 287 --scroll 0", "entrees": ["data/boutique_v26_raw.json"], "sortie": "data/boutique_v26_390.json" } ],
  "conversion": {
    "moteur": "<commit git du dossier figma2roblox>",
    "commande": "python -I -X utf8 f2r_convert.py data/boutique_v26_390.json --screen UI_RobuxShop_v2_F2R --fit window --canvas-parent --drop-previews …",
    "reglages": { "calib": "calib.json", "anims": "anims.json", "classes": "classes.json", "composition": "composition.json" }
  },
  "images": { "table": "images_boutique.json", "ids": "data/f2r_images_ids.csv" },
  "sorties": [ { "fichier": "../f2r_ui_boutique_v26_code_pret.luau", "sha256": "…" } ],
  "apres_conversion": [ { "script": "../boutique_v26_layouts.luau", "pourquoi": "L-915 : layouts", "place": "DEV", "version_place": 2616 } ],
  "poses": [ { "place": "DEV", "version_place": 2641, "ecran_final": "UI_RobuxShop_v2", "renommage": "renommer_ecrans_f2r.luau" } ],
  "retouches_sans_script": [ { "place": "DEV", "version_place": 2692, "quoi": "Owned des gamepasses (L-958)", "a_scripter": true } ]
}
```

- **Contrôle de la fiche** (moteur, à écrire) : `tools/ironix/f2r/bancs/verifier_production.py <production.json>`. Il vérifie que :
  - chaque fichier cité existe et a la bonne empreinte ;
  - la conversion relancée redonne **la même sortie** ;
  - les ID d'images sont présents ;
  - aucune « retouche sans script » ne reste ouverte.
- **Secrets** : aucun dans la fiche ni dans les données. La clé Open Cloud reste demandée au lancement (`publier_f2r_images.ps1`). Les CSV d'ID ne contiennent que des ID publics.
- **Boutique v26, fiche partielle** (ce qui est connu ; « ? » = question de Cantin à Clément) :
  - écran `UI_RobuxShop_v2`, v26 validée le 15/12 (L-890), DEV v2582 puis v2641 (renommée) ;
  - nœud Figma : **?** (Q1, Q2 ; la v9 était `1168:4549`) ;
  - extraits `boutique_v9_raw.json`, `boutique_v9_390.json` (ou v26) : **absents du dépôt** (Q3) ;
  - préparation : `f2r_prep_boutique.py` (dépôt), **`f2r_boutique_v13.py` et `f2r_boutique_v14.py` absents** (Q3) ;
  - conversion : `regen_all.sh:9` ;
  - images : `images_daily.json` (dépôt), `data/f2r_images_ids.csv` **absent**, `StealAShop-Art/Icons/…/ids.csv` sur le PC de Clément (Q3) ;
  - après conversion : `boutique_v26_layouts.luau`, `boutique_v26_liseres.luau`, `packs_icones_quantite.luau`, `zones_toucher_44px.luau`, `renommer_ecrans_f2r.luau` (dépôt) ;
  - **poses du 17/12, DEV v2689 à v2692, sans script** (Q4) ;
  - maquette transmise par Cantin le 17/12 (6 boosts, 6 gamepasses) : version **?** (Q1).

---

## 3. Contrat de composants

**Catalogue réel** : `docs/claude/chantier-f2r/catalogue-boutique.md`.
- Il est généré par `tools/ironix/f2r/catalogue/catalogue_boutique.py` depuis `src/shared/Config/Monetization.luau`, chargé tel quel en profil PROD et DEV (38 offres vendues en DEV, 32 en PROD au commit `65199e36`).
- Il donne : clé stable, section, ordre, vendue DEV et PROD, prix, nom, effet, icône, couleur de carte, données dynamiques, états possibles, règles d'affichage du contrôleur, nombre de cartes possible par section, interrupteurs.
- On le relance à chaque changement de la Config. Il est **à donner au Claude de Clément avant qu'il dessine**.

**Ce que la maquette doit représenter** :
1. **Une variante par composition** : par exemple `GP_AutoCollect`, `GP_LongLock`, `GP_Displays`, `GP_CashLadder`, `GP_SpeedLadder`, `Boost_ServerLuck`, `Boost_Sleep`, `Boost_Luck3`, `Boost_Lock10`… Une **table offre → variante** (clé du catalogue → nom de variante) dit laquelle sert à chaque offre. Clément la remplit dans la fiche de production. Plusieurs offres peuvent partager une variante : par exemple les échelles, dont le code écrit le palier.
2. **Chaque état** que le catalogue donne pour ces offres, comme calques nommés au contrat :
   - `Owned` (possédé) ;
   - `MaxLabel` + `DisabledVeil` (dernier palier) ;
   - prix « Soon » (texte du prix, rien à dessiner) ;
   - cadeau (`GiftButton`) ;
   - au besoin, une carte « palier manquant ».
3. **Les listes** comme listes (§ 5), avec le nombre de cartes variable donné par le catalogue.

**Ce que le code fera** (`RobuxShopController`, derrière un nouvel interrupteur, essayé dans le LAB seulement) :
- **choisir le modèle de la variante prévue** (`Template_<Variante>`, ou attribut `Offers` sur le modèle), avec repli sur le `Template` générique (comportement actuel) ;
- **ne plus repeindre** une carte (`paintCard`) quand une variante existe.
- C'est la généralisation du routage déjà écrit pour la v26 (`V26_BOOST_TEMPLATES`, `V26_PACK_GRIDS`, `RobuxShopController.luau:473-474`).

**États non prévus signalés avant livraison** : un contrôle du moteur, `verifier_composants.py` (à écrire), croise :
- le catalogue (offres vendues et leurs états) ;
- la table offre → variante ;
- l'extrait Figma (calques présents).

Il signale toute **offre vendue sans variante**, toute **variante sans un état possible** (par exemple un gamepass sans `Owned`, le cas L-950) et toute **variante dessinée sans offre**. C'est bloquant pour une livraison, comme un nom de contrat absent aujourd'hui (`f2r_checks.py`).

---

## 4. Conversion hybride (facultative par composant, rétrocompatible)

**Réglage artistique de Clément** : un fichier `composition.json` par production. Il donne un **mode** par calque, par id Figma ou par chemin de noms. Sans ce fichier, ou pour un calque absent, le mode est `natif` (aujourd'hui). **Les anciennes interfaces ne changent pas.**

| Mode | Pour quoi | Ce que fait le moteur |
| --- | --- | --- |
| `natif` (défaut) | Tout ce qui existe aujourd'hui ; textes dynamiques, prix, boutons, états, zones cliquables | Comme aujourd'hui |
| `plaque` | Fond artistique statique d'un composant (dégradé, motif, rayons fixes, illustration, ombres floues, contours multiples, fusions, titres qui ne changent jamais) | Export PNG du calque par Figma (`exportAsync`, échelle fixée dans `composition.json`, 1,5 ou 2) ; **un `ImageLabel`** de la taille du calque, à rapport fixe ; ses descendants ne sont pas reconstruits. Les calques natifs du composant restent ses **frères au-dessus**, pas ses enfants |
| `9slice` | Cadres, bandeaux, faces de bouton, pastilles à bord régulier qui changent de taille | Export PNG ; `ScaleType = Slice`, `SliceCenter` = marges données dans `composition.json` (en px de l'image), `SliceScale` réglé pour garder l'épaisseur des bords |
| `anime` | Élément animé indépendant (rayons qui tournent, étincelles, reflet) | Export PNG séparé, `ImageLabel` avec les attributs d'animation (`anims.json`, inchangé) |

- **Organisation dans Figma** (demande à Clément, Q8) : dans chaque composant, un groupe `Art` qui ne contient **que du statique** devient la plaque ; textes, prix, boutons, états et éléments animés restent hors de `Art`. Le moteur n'a ainsi jamais à masquer quoi que ce soit dans Figma : l'extraction reste **en lecture seule**.
- **Textes** : rien de traduisible ni de dynamique dans une plaque. Le moteur **refuse** une plaque qui contient un texte dont le nom est au contrat, ou que le code écrit.
- **Export** : par `use_figma`, en base64 par morceaux (même méthode que les images aujourd'hui, `README.md:8`). Puis PNG dans `data/images/`, publié par le même script, ID notés dans la table d'images.
- **Budgets** (contrôle du moteur) :
  - côté ≤ 1024 px (Roblox réduit au-delà) ;
  - échelle d'export telle qu'une carte en PC (fenêtre de 1000 px) ne soit pas agrandie au-delà de 1× de l'image ;
  - poids total des plaques d'un écran affiché dans le rapport ;
  - atlas (`ImageRectOffset`, `ImageRectSize`) si plusieurs plaques d'un écran tiennent dans 1024 × 1024.
- **Banc de non-régression** : toutes les productions existantes, régénérées **sans** `composition.json`, donnent un Luau **identique à l'octet près** à celui d'avant. Mêmes entrées, même moteur. Possible seulement pour les productions dont les entrées sont versionnées (§ 2) ; aujourd'hui le seul cas complet est le Daily (`data/daily844.json`).

---

## 5. Listes : corriger les causes démontrées des vides

**Cause** (démontrée, rapport du 17/12 § B.1 n° 1, 2, 10) : la v26 place les blocs et les cartes à des positions fixes, sans layout et sans rapport. Le code ne peut pas refermer un bloc caché ni ajuster une grille.

**Constat du 17/12** (lecture seule de la boutique **v7** en PROD, `StarterGui.UI_RobuxShop_v2`) : la v7 a **exactement la structure que le contrôleur sait déjà ajuster**.
- `List` : `ScrollingFrame`, `AutomaticCanvasSize = Y`.
- `Content` : `UIAspectRatioConstraint` (0,3763) + `UIListLayout` (`SortOrder = LayoutOrder`, `Padding` en Scale).
- Chaque bloc (`Crate`, `Featured`, sections) : `Size = (1, 0, 1, 0)` + `UIAspectRatioConstraint` + `LayoutOrder`.
- Chaque `Grid` : `UIGridLayout` (`CellSize` en Scale, `FillDirectionMaxCells`).
- `fitGrid` et `fitContent` (`RobuxShopController.luau:1790-1916`) recalculent alors les rapports d'après les cartes visibles : un bloc caché libère sa place, une grille prend la hauteur de ses cartes. C'est ce qui rendait la v7 « nickel ».

**Correction proposée, sans nouveau code de jeu** : un **mode `liste`** du moteur (déclaré dans `composition.json` sur un conteneur) qui produit cette même structure, déjà éprouvée en PROD :
- le conteneur reçoit `UIListLayout` (ou `UIGridLayout` avec le nombre de colonnes de la maquette) ;
- les enfants reçoivent `LayoutOrder` dans l'ordre de Figma, `Size` en largeur pleine et `UIAspectRatioConstraint` d'après leur boîte Figma ;
- l'écart vient de l'écart Figma (auto layout lu par l'extracteur si Clément l'utilise, sinon mesuré entre les deux premiers enfants) ;
- les aperçus (`Preview_n`) servent à mesurer, puis sont retirés **avec leurs ombres** ;
- `--drop-previews` emportera désormais aussi les ombres `F2R_Shadow_Preview_*` (défaut constaté, corrigé à la main par `boutique_v26_layouts` point 3b).

Le `boutique_v26_layouts.luau` de Clément devient alors inutile pour les nouvelles productions.

**À vérifier** (pilote, LAB, relevé `releve_boites_f2r.luau` en Play avec l'accord de Clément), avec les états forcés par les commandes admin existantes :

| État | Attendu |
| --- | --- |
| Aucun produit dans une section | Section cachée, aucune place laissée |
| Un produit | Une carte, section à sa hauteur |
| Plusieurs produits | Grille à la hauteur de ses rangées |
| Nombre impair (ex. 5 gamepasses sur 2 colonnes) | Dernière rangée selon la maquette (centrée ou à gauche : question à Clément si la maquette ne le dit pas) |
| Joueur qui possède toutes les offres | Cartes « Owned » ou « MAX » à leur place, aucune carte vide |
| Starter Pack qui apparaît puis disparaît | La liste s'ouvre, puis se referme ; défilement cohérent |

**Preuve hors Studio** :
- banc du contrôleur (base : `tools/ironix/bancs/boutiquev26-banc/`) sur un faux écran en mode liste : nombre de cartes clonées, `LayoutOrder`, visibilité, rapports recalculés par `fitGrid` et `fitContent` ;
- le rendu réel des layouts reste à mesurer dans le LAB.

---

## 6. Comparaison automatique

**Outils déjà écrits** (archive du 17/12, à poser dans `tools/ironix/f2r/comparaison/`) :
- `spec_boxes.py` : boîtes du script généré, étape B ;
- `releve_boites_f2r.luau` : boîtes, visibilité, textes, `TextFits`, images de StarterGui ou PlayerGui, étapes D et E, lecture seule ;
- `compare_boites.py` : comparaison par composant, chaque carte ramenée à sa largeur, seuil de 2 %.

**Référence Figma (A)** : les boîtes viennent directement de l'extrait (`figma_extract.js` relève chaque calque et son id). L'attribut `F2R` de chaque instance (copié dans les clones) relie A, B, D et E sans ambiguïté.

**À ajouter au comparateur** :

| Contrôle | Défaut | Bloquant |
| --- | --- | --- |
| Positions et tailles relatives (en largeur de carte) | > 2 % : à examiner | Non (indicateur) |
| Proportions des illustrations (rapport et part de la carte) | > 2 % | Non (indicateur) |
| Visibilité (avec la chaîne des parents) | Différente de la maquette pour l'état | **Oui** |
| Texte coupé (`TextFits`) | Faux | **Oui** |
| Classe d'un élément interactif (bouton du contrat en `Frame`) | Mauvaise classe | **Oui** |
| Image réellement utilisée (`Image` ≠ ID de la table, ou vide) | Différente | **Oui** |
| État ou variante (catalogue × table offre → variante) | Offre sans variante, état sans calque | **Oui** |
| Élément manquant ou en trop par rapport à la maquette | Présent | **Oui**, sauf liste blanche (`F2R_*` de l'outil) |

- **Même référence et mêmes états** : chaque comparaison cite la fiche de production (version, nœud) et une **fiche d'état** (compte, passes possédés, Starter Pack, palier de Server Luck, caisse), forcée par les commandes admin existantes.
- **Dimensions comparables** : par composant, à sa propre largeur. La maquette déroulée et la fenêtre qui défile ne faussent rien.
- **Limite** : la comparaison ne juge ni les couleurs fines ni le ressenti. **La validation esthétique finale reste à Clément.**

---

## 7. Pilote limité dans le LAB (après les réponses et l'accord de Clément)

**Contenu, rien d'autre** :
1. une carte de gamepass, **3 variantes graphiques × 3 états** (à vendre, possédé, MAX) ;
2. une liste de boosts dont le nombre de cartes varie (0, 1, 3, 5) ;
3. le Starter Pack qui apparaît et disparaît.

**Deux versions de chaque** : méthode actuelle (natif) et hybride (plaque + natif), depuis les **mêmes sources Figma** et une **fiche de production complète**.

| Mesure | Comment |
| --- | --- |
| Fidélité | `compare_boites.py` (géométrie) + diff d'image sur les plaques ; validation de Clément |
| Nombre d'instances | Compte des descendants par composant (relevé) |
| Mémoire | `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)` et `Gui`, écran ouvert et fermé (LAB, Play) |
| Performances | Temps de construction (clonage de N cartes) et temps par image écran ouvert (MicroProfiler, skill `rbx-perf-profiling`) |
| Poids des images | Taille des PNG publiés et texture décompressée (L × H × 4) |
| Temps de production | Mesuré par le Claude de Clément : de la maquette validée à la pose sans retouche |

**Décision** : à Cantin, sur ce tableau. **Aucun remplacement global** avant que l'hybride ne soit démontré préférable. Ensuite, méthode par défaut **pour les nouvelles interfaces seulement**.

---

## 8. Ordre de travail

1. **Maintenant, sans Clément** : catalogue (fait), répartition (§ 1), fiche de production (§ 2), conception (§ 3 à 6), outils de comparaison versionnés dans `tools/ironix/f2r/` (à faire après accord du push).
2. **Après les réponses de Clément** (Q1 à Q4) : fiche de production complète de la boutique, entrées versionnées, contrôle `verifier_production.py`.
3. **Après son accord** (Q8, Q9) :
   - moteur : modes `liste` et `plaque`, `9slice` et `anime`, ombres des aperçus, contrôles (classes, composants) ;
   - banc de non-régression sur le Daily ;
   - interrupteur de choix de variante côté code (LAB).
4. **Pilote LAB** (§ 7), relevés, tableau, décision de Cantin.

## 9. Correspondance avec les questions de Cantin à Clément (message du 17/12)

| Question | Sert à |
| --- | --- |
| Q1, Q2 : maquette validée, nœud, export pleine résolution | Fiche de production ; référence A du comparateur |
| Q3 : données, préparations, images | Reproductibilité (§ 2) |
| Q4 : retouches dans Studio, dont le 17/12 | Fiche (`retouches_sans_script`) ; à scripter |
| Q5 : une composition par gamepass et par boost ? | Table offre → variante (§ 3) |
| Q6 : états voulus | États du contrat (§ 3) |
| Q7 : coffre 2D ou 3D | Variante de la caisse (plaque ou `ViewportFrame`) |
| Q8 : export d'images pour les fonds | Mode `plaque` et groupe `Art` (§ 4) |
| Q9 : maintenance du convertisseur | Répartition (§ 1) |
