# Inventaire « Atelier » : ce qui peut quitter la place DEV, et ce dont le jeu dépend

Étude en lecture seule du 12-13/12/2026 pour le projet de Cantin « DEV propre + Atelier »
(voir `2026-12-12_brief-autre-ia-publication-dev-prod.md` et `2026-12-12_reponse-ia-clement-publication-dev-prod.md`).

- Lu dans Studio, place DEV 131580149465482 (univers 10774974820), mode Edit, par `execute_luau`. La PROD, ouverte dans un
  autre Studio, n'a pas été touchée.
- Aucune modification, aucun Play, aucun enregistrement, aucune publication. Deux personnes étaient dans la session Team
  Create pendant l'étude (`Players` en Edit = 2).
- Aucun `_BENCH_*` ni pack piégé connu dans la place (ni par nom, ni par script `Runtime` / `ScreenBuilder`).
- **Mesure** = lu ou compté dans Studio ou sur le disque. **Estimation** = calcul à partir d'une mesure, méthode donnée.

---

## 1. En bref

1. **Candidats sûrs pour l'Atelier : environ 1 024 000 objets** sur 1,2 million. Ce sont `MapBackups` (846 400), les 9 dossiers
   « _ » de ServerStorage (122 600), `Previews` (9 900), les 8 `MapBackup_*` / `_Sauvegarde_*` de `ServerStorage/Assets`
   (44 900), `PLOT_Treadmill_Casino_import`, `GuiAnimatorPlugin` et le contenu de `_INBOX_CLEMENT`. **Le jeu n'en lit aucun**
   (preuves au § 3).
2. **`Workspace/Greybox` n'est PAS un candidat, malgré son nom** : il porte les **6 seuls `ZoneGate` du jeu** et 8 des 22
   `NightPatrol`. Le retirer casserait les portes de zone et une partie des rondes de nuit. À garder dans le DEV.
3. **Tags dans les sauvegardes** : aucun tag du contrat de jeu (`NPCStore`, `PlayerPlot`, `Treadmill`, `ZoneGate`…) dans
   les candidats aujourd'hui. Il y a seulement `NightLight` (770) et `WindSway` (1), sans effet en jeu. Le code serveur
   filtre déjà presque partout par Workspace ou par `Find.inMap` (§ 4).
4. **Taille** : DEV propre **environ 7 à 8 Mo**, d'après les copies nettoyées du 11/12 mesurées sur le disque. DEV entier
   **estimé entre 30 et 57 Mo**. La limite de 100 Mo n'est pas menacée aujourd'hui. **La place DEV entière n'a pas été
   mesurée** (§ 5).
5. Deux précautions pour le déménagement : copier aussi `MaterialService` dans l'Atelier (variantes `StudsFine`,
   `PROTO_L80_*`… utilisées seulement par les candidats). Les liens « brouillon d'animation ↔ rig » de 7 brouillons se
   perdront si les rigs partent (§ 6).

---

## 2. Tableau des candidats

Colonnes :
- **Objets** : nombre de descendants, compté dans Studio le 12/12.
- **Taille** : mesurée avec `SerializationService:SerializeInstancesAsync`, au format `.rbxm`. Elle **surestime le poids
  dans le `.rbxl`, environ du double** (§ 5).
- **Scripts** : classe / `RunContext` / actif.
- **Réf. sortantes** : `ObjectValue`, soudures, contraintes, `Beam` ou `PrimaryPart` qui pointent hors du dossier.
- **Réf. entrantes** : des objets du jeu gardé qui pointent dedans.

| Chemin | Objets | Taille `.rbxm` (mesurée) | Scripts | Tags | Réf. sortantes / entrantes | Propriétaire probable | Utilisé par le jeu ? (preuve) | Verdict |
| --- | ---: | ---: | --- | --- | --- | --- | --- | --- |
| `ServerStorage/MapBackups` (470 sauvegardes) | 846 439 | **26,83 Mo** (en un appel ; 138,9 Mo si chaque sauvegarde est mesurée seule, car les unions identiques ne sont plus partagées) | 39 `LocalScript` `Framewisp*` (Legacy, actifs, sans effet dans ServerStorage ; 8 `FramewispTextScaler` contiennent « HttpService ») ; 2 `FX_NeonFlicker` (Script, Client) | `NightLight` 388 (toutes dans `2026-12-11_nettoyage`) | Sortantes : 22 vers `RBX_ANIMSAVES`, 134 vers `Workspace/Map` (`Zone_2/Decor_Plage_V3/Reperes`, `Zone_2/Navires/…`). Entrantes : aucune | Clément (et agents de Clément) | Non. `src/` le cite seulement pour l'**exclure** (`LeaderboardService` l. 428 et 469, `LeaderboardStatueService` l. 266) | **Atelier** |
| `ServerStorage/_ANCIENNES_ZONES` | 43 252 | 14,03 Mo (5 948 unions) | 1 `FX_NeonFlicker` (Script, Client) | aucun | Sortantes : 4 vers `RBX_ANIMSAVES`. **Entrantes : `RBX_ANIMSAVES/NPC_Witness_Z1_01` et `_02` pointent sur des rigs d'ici** | Clément | Non. Seulement un commentaire dans `Config/Balance.luau` l. 72 (mesure du 10/12) | **Atelier** (copier aussi les 2 brouillons, voir § 6) |
| `ServerStorage/_RANGE_2026-11-26` | 37 149 | 0,81 Mo | aucun | aucun | Sortantes : 83 vers `RBX_ANIMSAVES` (liens des rigs vers leurs brouillons) | Clément | Non (aucune occurrence dans `src/`) | **Atelier** |
| `ServerStorage/_PROTOS_HORS_MAP` | 23 990 | 0,31 Mo | aucun | aucun | Sortantes : 8 vers `RBX_ANIMSAVES` | Clément | Non | **Atelier** |
| `ServerStorage/_PROTO_GABARIT` | 13 621 | 1,17 Mo (3 414 unions) | aucun | aucun | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Previews` | 9 931 | 0,38 Mo | aucun | aucun | aucune | Clément | Non. Les « Previews » de `src/` sont des noms de fonctions (`RewardsController`, `RobuxShopController`). Le vrai `ENV_Hub_ExclusiveShowcase` est dans `Workspace/Map/Hub/Zones` (lu par `Find.inMap`, `Config/Hub.luau` l. 53) ; celui de `Previews` est une copie | **Atelier** (à confirmer par Clément : `CHANTIER`, `KITS`, `TREADMILLS`, `UI_VanGauge`…) |
| `ServerStorage/_PREVIEW_OBJETS` | 1 757 | 0,25 Mo | aucun | aucun | Sortantes : 84 vers `RBX_ANIMSAVES` | Clément | Non | **Atelier** |
| `ServerStorage/_ARBRES_REMPLACES` | 966 | 0,04 Mo | aucun | aucun | aucune | Clément | Non | **Atelier** |
| `ServerStorage/_GREYBOX_REMPLACE` | 856 | 0,03 Mo | aucun | aucun | aucune | Clément | Non | **Atelier** |
| `ServerStorage/_UI_RETIREE` | 836 | 0,06 Mo | aucun | aucun | aucune | Clément | Non | **Atelier** |
| `ServerStorage/_HUB_RETIRE` | 414 | 0,13 Mo | aucun | `NightLight` 7 | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_2026-11-25_VitresPNJ` | 18 068 | 0,73 Mo | aucun | `NightLight` 125 | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_2026-11-25_VitresRayons` | 18 068 | 0,73 Mo | aucun | `NightLight` 125 | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_Z1_StoreFit_2026-11-17_15h28` | 4 757 | 0,24 Mo | aucun | aucun | Sortantes : 2 vers `RBX_ANIMSAVES` | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_Z1_Ambiance_2026-11-17_14h50` | 3 999 | 0,18 Mo | aucun | aucun | Sortantes : 2 vers `RBX_ANIMSAVES` | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_2026-11-25_Classements` | 23 | 0,00 Mo | aucun | `WindSway` 1 | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Assets/_Sauvegarde_Lighting_2026-11-14` | 6 | 0,01 Mo | aucun | aucun | aucune | Clément | Non | **Atelier** |
| `ServerStorage/Assets/MapBackup_2026-11-25_ZonesSol` et `…_FeuxArtifice` | 0 (vides) | 0,00 Mo | — | — | — | Clément | Non | **Atelier** (ou suppression, avec l'accord de Clément) |
| `ServerStorage/PLOT_Treadmill_Casino_import` | 69 | 0,04 Mo | aucun | aucun | aucune ; contient un `PackageLink` (paquet 95727521103986, `AutoUpdate` coupé), à ne pas supprimer ni déplacer seul | Clément | Non. Le jeu lit `ReplicatedStorage/Assets/Plots/PLOT_Treadmill_Casino` (`Config/Features.luau` l. 1441), qui n'est pas un paquet | **Atelier** (à confirmer par Clément) |
| `ReplicatedStorage/GuiAnimatorPlugin` | 33 | 0,02 Mo | 3 `ModuleScript` (envoyés aux joueurs, jamais `require` par le jeu) | aucun | aucune | Plugin d'animation d'UI (Clément) | Non (aucune occurrence dans `src/`) | **À voir avec Clément** : retirable, mais le plugin le recrée s'il s'en sert encore |
| `Workspace/_INBOX_CLEMENT` (contenu : `Meshy_Lot2`, `ITM_Z3_Souris`) | 116 | 0,02 Mo | aucun | aucun | **Entrantes : 5 brouillons de `RBX_ANIMSAVES` pointent sur des rigs d'ici** (`ITM_Z1_PackDAutocollants`, `ITM_Z1_PorteClesPeluche`, `ITM_Z2_ChamallowGeant`, `ITM_Z3_FauteuilGamer`, `ITM_Z5_AmbreFossile`) | Clément (dépôt), vidé par Ironix | Non : `Find.inMap` saute les noms en « _ », et le ContractChecker le lit comme boîte de dépôt | **Garder le dossier, le vider avant de publier** (livraisons à ranger d'abord) |
| `TestService/LuauLSP_Settings` | 1 | 0,00 Mo | 1 `ModuleScript` | aucun | aucune | Ironix (réglages de luau-lsp) | Non | **À voir avec Ironix** (sans effet en jeu ; `prod-check` le retire) |
| `MaterialService/PROTO_T01_*`, `PROTO_T02_*` (6 variantes) | 6 | 0,00 Mo | — | — | Utilisées par **aucune** pièce, ni dans le jeu ni dans les candidats | Clément | Non (aucune occurrence dans `src/`) | **À voir avec Clément** |
| `MaterialService/PROTO_L80_1`, `_2`, `_4` | 3 | 0,00 Mo | — | — | Utilisées seulement par des candidats (451 pièces) | Clément | Non | **Copier dans l'Atelier** ; dans le DEV, à voir avec Clément |

### Ce qui reste dans le DEV (jamais proposé)

| Chemin | Pourquoi |
| --- | --- |
| **`Workspace/Greybox`** (62 objets) | **Jeu.** Porte `ZoneGate` × 6 (seuls du jeu : `ZoneGate_1` à `_6`, attribut `Zone`) et `NightPatrol` × 8 (zones 2, 4, 5 et 6 ; les 14 autres sont dans `Map`). Il est dans le Workspace sans « _ », donc `Find.inMap` le compte, et les services `ZONE_GATE_TAG` le lisent. `prod-check` le signale en orange à cause du mot « greybox » : c'est un faux positif à noter. Le ranger dans `Map` sous un autre nom serait un changement du contrat (Clément et Ironix), hors de cette étude. |
| `ServerStorage/AnimRigs`, `ServerStorage/RBX_ANIMSAVES` | Protégés (CLAUDE.md). |
| `ServerScriptService/Server`, `StarterPlayerScripts/Client`, `ReplicatedStorage/Shared`, `ReplicatedFirst/First` | Code (Script Sync). |
| `ServerStorage/Assets/Env`, `ServerStorage/Assets/Stores`, `ReplicatedStorage/Assets/*`, `Workspace/Map`, `StarterGui/UI_*`, `ReplicatedFirst/UI_Loading`, `Lighting/*`, `MaterialService` (`Studs`, `Tapis/*`…) | Jeu. Les 37 écrans `UI_*` sont tous cités dans `src/`. |

---

## 3. Le jeu ne dépend d'aucun candidat : les preuves

- **Recherche dans `src/`** de chaque nom de candidat (`MapBackups`, `MapBackup`, `Previews`, `GuiAnimatorPlugin`,
  `PLOT_Treadmill_Casino_import`, `_ANCIENNES_ZONES`, `_PROTO`, `_PREVIEW`, `_RANGE`, `_HUB_RETIRE`, `_UI_RETIREE`,
  `_ARBRES`, `_GREYBOX`, `_Sauvegarde`, `TestService`, `LuauLSP`, `PROTO_T0`, `PROTO_L80`, et les enfants de `Previews`).
  - Aucune lecture.
  - Les seules occurrences sont des exclusions (Leaderboard, `Find.inMap`, ContractChecker), des commentaires ou des noms
    de fonctions.
- **Aucun accès par chemin à ServerStorage** dans `src/`, en dehors de `ServerStorage:FindFirstChild("ShopFloorParking")`
  et `("MapEndsOff")`, deux dossiers que le code crée lui-même.
- **Recherches récursives dans `ServerStorage/Assets`** :
  - `ArmoredVanService.findAsset` et `FortuneTowerService.findTemplate` font `FindFirstChild(nom, true)` dans
    `ReplicatedStorage/Assets` puis dans `ServerStorage/Assets`.
  - Vérifié dans Studio : `ENV_Event_FortuneVault`, `ENV_Event_ArmoredVan`, `BB_ArmoredVanHP`, `BB_VanGauge` et
    `FX_Collect_Bill` sont tous dans `ReplicatedStorage/Assets`, trouvés en premier. Aucun n'existe dans les `MapBackup_*`.
  - Les autres lectures de `ServerStorage/Assets` (`Guards` dans `GuardService`, `Flashlight`, `ShopDefenseService`) sont
    des enfants directs, sans récursion.
- **Références entrantes** : 177 701 objets du jeu gardé ont été parcourus (Map, Greybox, Assets des deux côtés,
  StarterGui, Lighting, ReplicatedFirst, StarterPlayer, ServerScriptService, AnimRigs, RBX_ANIMSAVES, MaterialService).
  - Aucun objet du jeu ne pointe dans un candidat.
  - Seule exception : les 7 `ObjectValue` de `RBX_ANIMSAVES` (liens de brouillons d'animation, § 6), qui ne sont pas lus
    par le jeu.
- **Paquets** : aucun `PackageLink` dans le jeu gardé. Il y en a deux dans les candidats (`PLOT_Treadmill_Casino_import` et
  sa copie dans `MapBackups/2026-11-28_Casino_import`).
- **Variantes de matière** : le jeu gardé n'utilise que `Studs` (23 445 pièces) et `Tapis_*`. Le code ne pose aucune
  `MaterialVariant`.

---

## 4. Risques : surtout les tags dans les sauvegardes

**Le constat** : `CollectionService:GetTagged` rend aussi les objets rangés dans ServerStorage, côté serveur. Côté client,
ServerStorage n'est pas répliqué, donc ce risque ne concerne que le serveur.

**Aujourd'hui, dans les candidats** :
- seulement `NightLight` (388 dans `MapBackups`, 250 dans `ServerStorage/Assets/MapBackup_*`, 7 dans `_HUB_RETIRE`) et
  `WindSway` (1) ;
- aucun tag du contrat de jeu. Le L-330 signalait des `Leaderboard` copiés dans `MapBackups` : il n'y en a plus.

**Le code serveur, tag par tag** : 39 fichiers appellent `GetTagged` côté serveur ou partagé.

- **Filtrés par Workspace ou `Find.inMap`** : tous les tags qui comptent. Ce sont `NPCStore`, `PlayerPlot`, `Treadmill`,
  `SafeZone`, `ZoneGate`, `NightWall`, `NightPatrol`, `Leaderboard`, `LeaderboardStatue`, `TruckSpawn`,
  `FortuneVaultSpawn`, `PawnShop`, `InviteZone`, `RewardsZone` et la fin de map.
  - Exemples : `PlotService`, `NightCycleService`, `GuardService`, `ShopWallsService.track` (l. 256),
    `TrainingService` (l. 721), `NextZoneService` (l. 84).
  - Une sauvegarde de la map rangée dans ServerStorage **ne peut donc pas être prise pour un vrai magasin, une parcelle
    ou un tapis**, même si elle garde ses tags.
- **Non filtrés, mais sans danger** :
  - `MachineVariantService` (l. 156) et `GlassThrowService` / `ShopGlass.Collect` : ils exigent `IsDescendantOf(plot)`,
    et la parcelle vient du Workspace ;
  - `ShelfSight` : liste d'objets ignorés par un rayon ;
  - `FeedbackService` (l. 439-445) : dans le DEV seulement, il cherche un point d'ancrage parmi `RewardsZone`, `PawnShop`
    et `SafeZone`, et pourrait choisir une copie rangée. Sans effet sur le jeu.
- **Un seul faux résultat possible aujourd'hui** : `Guard/LightDiag` (l. 155) compte toutes les `NightLight`, y compris
  les 645 des sauvegardes, rangées aux mêmes coordonnées que la vraie map.
  - C'est un relevé de diagnostic temporaire, coupé par défaut, qui peut compter des lampes fantômes.
  - Le déménagement le règle.
- **Le ContractChecker** parcourt tous les descendants de `ServerStorage/Assets`, donc aussi les 44 900 objets des
  `MapBackup_*`. Cela ne fait que du travail en plus : retirer ces dossiers accélère sa vérification.

**Risque futur** : une nouvelle sauvegarde de la map (avec tous ses tags) déposée dans ServerStorage reste sans effet tant
que chaque nouveau `GetTagged` du serveur filtre par `Find.inMap`. Le garde-fou rouge proposé par l'IA de Clément
(`MapBackups` ou dossier « _ » non vide dans la place de départ) couvre aussi ce cas.

**Scripts dans les candidats** :
- 3 `FX_NeonFlicker` (Script, `RunContext = Client`), qui ne tournent pas dans ServerStorage ;
- 39 `LocalScript` `Framewisp*`, inertes dans ServerStorage ;
- 3 `ModuleScript` de `GuiAnimatorPlugin`, répliqués mais jamais `require` ;
- `LuauLSP_Settings`.

Aucun `require(<numéro>)`, `loadstring` ni `getfenv`. Les 8 `FramewispTextScaler` contiennent seulement le mot
« HttpService » (`prod-check` les signale).

---

## 5. Tailles

| Quoi | Valeur | Nature |
| --- | ---: | --- |
| Copie nettoyée de la PROD du 11/12, `C:\Users\ironi\Downloads\Stealashopprod2.rbxl` | **7,63 Mo**, 232 461 objets | **Mesure** : taille du fichier, nombre d'objets lu dans l'en-tête `.rbxl` |
| Autre copie nettoyée du 11/12, `C:\Users\ironi\Downloads\Stealashopprod.rbxl` (même nombre d'objets que l'AutoRecovery du même jour) | 7,14 Mo, 187 140 objets | **Mesure** |
| Jeu gardé aujourd'hui, en un seul appel `SerializeInstancesAsync` (177 701 objets) | 14,00 Mo `.rbxm` | **Mesure `.rbxm`** |
| `MapBackups` en un seul appel | 26,83 Mo `.rbxm` | **Mesure `.rbxm`** |
| Autres candidats ensemble, en un appel | 15,83 Mo `.rbxm` | **Mesure `.rbxm`** |
| Total des trois | 56,7 Mo `.rbxm` | Somme de mesures |
| **Place DEV entière** | **environ 30 Mo (fourchette 30 à 57 Mo)** | **Estimation** : le `.rbxm` du jeu gardé (14,0 Mo pour 178 000 objets) pèse environ deux fois le `.rbxl` nettoyé du 11/12 (7,1 Mo pour 187 000 objets) ; même rapport appliqué au total. La borne haute est la somme brute. |
| **DEV propre** (sans les candidats « Atelier ») | **environ 7 à 8 Mo** | **Estimation** appuyée sur la mesure des copies nettoyées du 11/12 |
| **Atelier** (tous les candidats) | **environ 21 à 43 Mo** | **Estimation** (même rapport) ; tient dans une seule place, sans place « Archives » |

Remarques :
- **Le partage des unions compte beaucoup** : 4 sauvegardes de la zone 1 pèsent 41,2 Mo mesurées une par une, et
  10,7 Mo ensemble.
  - Il faut donc toujours mesurer un dossier en un seul appel.
  - Couper `MapBackups` en morceaux gonfle beaucoup la taille : 73 Mo en lots de 40, 40 Mo en lots de 160.
- Le Terrain est vide (`CountCells` = 0).
- **La place DEV entière n'a pas pu être mesurée en un seul appel.** L'appel sur tous les candidats ensemble (environ
  1 million d'objets) a fait perdre la connexion du MCP. Rien n'a été modifié, et Studio a répondu normalement juste
  après. Arrêt là, comme demandé.
- **Geste simple pour une mesure exacte, sans toucher au DEV** : Cantin fait **Fichier > Enregistrer dans un fichier**
  depuis la session DEV (cela écrit une copie locale, rien n'est changé sur Roblox), lit la taille du fichier, puis le
  supprime.
- Aucune copie locale récente de la place DEV entière n'a été trouvée : `AutoSaves` ne contient qu'un
  `Stealashopprod_AutoRecovery_0.rbxl` du 11/12, déjà nettoyé.
- Limite Roblox : 100 Mo par place. Aucune des deux places n'en approche.

---

## 6. Faisabilité

### Script Sync

- Script Sync relie des dossiers d'une place ouverte à des dossiers du disque, réglés pour cette place **[supposé : le
  lien est propre à la place, pas à l'univers]**. Une 2e place n'aurait donc pas de Script Sync tant que personne ne le
  règle.
- **Elle n'en a pas besoin** : l'Atelier ne contient aucun code de jeu.
- Règles à poser :
  - ne jamais copier les 4 dossiers de code dans l'Atelier (ils y deviendraient une copie figée et trompeuse) ;
  - ne pas y régler de Script Sync.
- Un Play dans l'Atelier ne lancera pas le jeu : les essais en jeu restent dans le DEV.

### Team Create

- Le Team Create (édition collaborative) se règle pour l'expérience entière : les places ajoutées à l'univers DEV
  s'ouvrent aussi en Team Create **[supposé fort ; à vérifier à la première ouverture de l'Atelier : le volet
  « Collaborate » doit montrer l'autre personne]**.
- Les brouillons de scripts (Drafts) ne concernent pas l'Atelier, puisqu'il n'a pas de code.

### Permissions (lues dans Studio)

| Fait | Valeur |
| --- | --- |
| `game.CreatorType` / `game.CreatorId` | `Group` / 207192094 (« RoundStone Studio ») |
| Propriétaire du groupe | compte 5011925897 |
| Rôles du groupe (`GroupService:GetGroupInfoAsync`) | `Membre` (rang 1), `Tester` (10), `Dev` (1 selon l'API, à vérifier), `Admin` (254) |
| Compte connecté à ce Studio (296770611) | rôle **`Admin`** (rang 254), et non « Dev » comme le dit le brief |
| Personnes présentes dans la session | 2 |

**À vérifier sur le Creator Hub** (les droits des rôles ne se lisent pas depuis Studio) :
- quels rôles ont « Create and edit community experiences » : il faut ce droit pour ajouter une place (Gestionnaire
  d'assets > Places > Add New Place), l'ouvrir et l'enregistrer ;
- que Clément (propriétaire) et le rôle d'Ironix ouvrent bien l'Atelier sans réglage en plus ;
- que l'Atelier reste **privé** : une place secondaire n'est pas jouable de l'extérieur sans téléportation, mais il faut
  vérifier qu'elle n'est pas ouverte au public ;
- le rang du rôle `Dev`, qui paraît anormal (1, comme `Membre`).

### Copier un modèle de l'Atelier vers le DEV

1. **Copier-coller entre deux fenêtres Studio**, l'Atelier ouvert par double-clic dans le Gestionnaire d'assets.
   - C'est la voie la plus simple.
   - Elle garde propriétés, attributs et tags **[supposé fort, à vérifier sur un modèle qui a des tags, des attributs, une
     `SurfaceAppearance` et une union]**.
   - Les assets (meshes, textures, animations) appartiennent au même groupe et restent valides.
2. **Paquets** : seulement pour un élément partagé durablement (par exemple un kit de zone). Ils ne sont pas recommandés
   en général (voir la réponse de l'IA de Clément, § 2.3).
3. **À savoir avant le déménagement** :
   - **Copier aussi `MaterialService`** (au moins `StudsFine`, `StudsFineRelief`, `StudsSmall`, `Universal`,
     `PROTO_L80_*` et `Tapis/*`) dans l'Atelier. Sinon les 121 305 pièces `Studs` et les variantes des sauvegardes et
     prototypes s'affichent en matière de base, dans l'Atelier comme au retour dans le DEV.
   - **Liens des brouillons d'animation** : les rigs ont un `ObjectValue` vers `RBX_ANIMSAVES`, et `RBX_ANIMSAVES` en a
     vers 7 rigs : 5 dans `_INBOX_CLEMENT`, 2 `NPC_Witness_Z1_*` dans `_ANCIENNES_ZONES`. Une fois copiés dans une autre
     place, ces liens pointent dans le vide. Les brouillons ne se perdent pas, mais l'éditeur d'animation ne les rattache
     plus au rig. Si Clément veut garder ce lien, il copie (sans les retirer du DEV) les entrées concernées de
     `RBX_ANIMSAVES` dans l'Atelier.
   - **Liens qui pointent dans le vide après le déménagement** : 134 `ObjectValue` de `MapBackups` pointent dans
     `Workspace/Map` (zone 2), et environ 200 `ObjectValue` de rigs copiés pointent vers `RBX_ANIMSAVES`. Ils n'ont aucun
     effet sur le jeu.
   - `PLOT_Treadmill_Casino_import` : déplacer le modèle entier, avec son `PackageLink`.
   - Mesurer avant de déplacer : faire `SerializeInstancesAsync` **en un seul appel par dossier**, jamais le million
     d'objets d'un coup.

---

## 7. À trancher

| Qui | Question | Proposition V0 |
| --- | --- | --- |
| Clément | Accord pour déménager les candidats « Atelier » du § 2 | Oui, dans l'ordre du plus petit au plus gros, `MapBackups` en dernier |
| Clément | `Previews`, `PLOT_Treadmill_Casino_import`, `GuiAnimatorPlugin`, variantes `PROTO_*` : Atelier, suppression ou garder ? | Atelier pour les deux premiers ; `GuiAnimatorPlugin` retiré s'il n'utilise plus le plugin ; `PROTO_T0*` à l'Atelier |
| Clément | Brouillons d'animation liés aux rigs qui partent (7) | Copier les 7 entrées de `RBX_ANIMSAVES` dans l'Atelier |
| Ironix | Ajouter au futur contrôle rouge : `ServerStorage/Assets/MapBackup_*` et `_Sauvegarde_*` ; ne pas signaler `Workspace/Greybox` | Oui |
| Ironix | `TestService/LuauLSP_Settings` | Garder dans le DEV (sans effet) ; `prod-check` le retire de toute façon |
| Cantin | Mesure exacte de la place DEV | « Enregistrer dans un fichier » une fois, lire la taille, supprimer le fichier |
