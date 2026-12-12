# Release Manager : contrôle avant « Publier sur Roblox sous… » DEV → PROD (étude du 13/12/2026)

Étude de conception seule : rien n'est codé, rien n'est installé, aucune clé n'est créée, rien n'est commité.
Lu : `CLAUDE.md`, `docs/claude/notes/2026-12-12_publication-prod-un-clic.md`,
`docs/claude/notes/2026-12-12_reponse-ia-clement-publication-dev-prod.md`, `docs/claude/notes/publication-prod.md` (section 3),
`tools/prod-check.luau`, `tools/ironix/plugin-studio/` (+ passation, ligne « À faire par Cantin »), `ContractChecker.luau`,
`Config/GameEnv`, `ProductIds`, `LaunchProfile`, `Features` (en-tête), `Monetization` (Pick des Ids), `tools/ironix/profil-lancement.pl`,
`tools/ironix/bancs/lanceur/bancs.sh` et `suite.sh`, un reçu et un `suite-verdict.txt` de `.lancements-bancs/`.
Doc Roblox relue le 12/12 (liens en fin de note). **[sûr]** = doc Roblox ou fichier du dépôt ; **[à prouver]** = essai à faire.

## 0. En bref

- **Deux pièces** : un script local `tools/ironix/release/verifier.sh` (git, bancs, Features, offres PROD calculées hors Studio,
  Open Cloud en lecture) qui écrit un **manifeste**, et un contrôle **dans Studio** (lecture seule) qui lit la place DEV ouverte
  et compare son code au manifeste. Le contrôle Studio existe en deux enveloppes, **même fichier Luau** :
  - **V0, sans plugin** : Claude le lance par le MCP (`execute_luau`, en Edit) quand Cantin dit « je publie ». Rien à installer.
  - **V1, plugin « Release Manager »** : bouton dans Studio, installé par Cantin lui-même. À faire seulement après un essai
    « bonjour » (le plugin V1 candidate est **bien copié** dans `%LOCALAPPDATA%\Roblox\Plugins` mais « ne marche pas chez lui »,
    11/12 ; cause inconnue).
- **Le plugin ne `require` jamais le code du jeu.** Raison trouvée en lisant le code : dans la place DEV (`game.GameId` = DEV,
  `ProductIds.Environment = "Auto"`), `Config/Monetization` remplace chaque Id PROD par l'Id DEV (`ProductIds.Pick`,
  `Monetization.luau` l. 815-837). `prod-check.luau` lancé dans le DEV voit donc des Ids de DEV et met des rouges faux. Tout ce
  qui vient du code (Ids PROD, prix, interrupteurs, profil) se calcule **hors Studio sur git** (GameId 0 = PROD, comme le banc
  `prodcheck`) ; le plugin ne lit que des objets et des `Source`.
- **Contrôle 4** : empreinte SHA-256 de chaque script après normalisation (BOM retiré, CRLF et CR → LF, fins de fichier vides
  retirées), côté Studio (`EncodingService:ComputeStringHash`, sinon SHA-256 en Luau) et côté git (`git cat-file` + perl
  `Digest::SHA`). Comparaison fichier par fichier : en trop dans Studio, absent de Studio, différent.
- **Versions PROD (11, 13)** : l'API Open Cloud `place-version-history-api` donne les versions publiées (numéro, date, auteur)
  avec une clé **en lecture seule** (`universe.place:read`). Sans clé : « impossible à vérifier », Cantin lit le numéro dans
  Version History. Journal commité : `docs/claude/publications.md`.
- **Estimation** : V0 (verifier.sh + contrôle Studio par MCP) ≈ 13 à 16 h ; plugin en plus ≈ 8 à 11 h ; total ≈ 21 à 27 h.
- **Bloquant pratique** : la dernière suite de bancs (10/12) n'est pas verte (bancs qui vérifient encore « PROD coupé, DEV
  allumé », périmés depuis la règle DEV = PROD du 11/12). Le contrôle 12 sera rouge tant qu'ils ne sont pas remis à jour ou
  listés comme échecs connus par Cantin.

## 1. Les 4 états

| État | Sens | Effet sur le verdict |
| --- | --- | --- |
| Réussi | vérifié, conforme | – |
| Avertissement | vérifié, à lire (n'empêche pas de publier) | « Publier après lecture » |
| Erreur bloquante | vérifié, non conforme | « NE PAS PUBLIER » |
| **Impossible à vérifier** | l'outil ne peut pas savoir ; il dit **pourquoi** et **comment le vérifier à la main** | jamais compté comme réussi ; « Publier après lecture » |

Verdict global : une erreur → « NE PAS PUBLIER » ; sinon un avertissement ou un impossible → « PUBLIER APRÈS LECTURE » (liste
des lignes concernées) ; sinon « PRÊT ». Chaque ligne affiche sa source (« git », « Studio », « reçus de bancs »,
« Open Cloud », « journal ») et l'heure de la mesure.

## 2. Tableau des 13 contrôles

Légende « Où » : **S** = dans Studio (plugin ou MCP), **L** = outil local (`verifier.sh`), **OC** = Open Cloud avec clé.

| N° | Contrôle | Où | Comment | États possibles | Impossible si… |
| --- | --- | --- | --- | --- | --- |
| 1 | Identité de la place source | S | `game.PlaceId == 131580149465482` et `game.GameId == 10774974820` ; `game.CreatorType == Group` et `game.CreatorId == 207192094` **[sûr : propriétés lisibles]** | Réussi : DEV. Avertissement : `PlaceId 0` (copie locale, ancienne procédure : alors seuls les contrôles de place valent). Erreur : PROD, TEST, LAB ou autre place | jamais |
| 2 | Destination PROD attendue | S avant, S/OC après | **Avant** : aucune API ne lit ni ne règle la fenêtre « Publier sous » (`PublishAs` fermé aux plugins **[sûr, DevForum]**). Le plugin affiche la cible attendue (« Steal a Shop », groupe 207192094, place 121215476173365) lue par `MarketplaceService:GetProductInfoAsync(121215476173365, Enum.InfoType.Asset)` (`Name`, `Creator`, `Updated`) et retient `Updated`. **Après** (bouton « Après publication ») : `Updated` a changé, et (avec clé) une nouvelle version `isPublished` de la PROD, créée par Cantin dans les dernières minutes | Avant : **toujours impossible** (dit tel quel). Après : réussi / erreur (« aucune nouvelle version PROD : la publication est peut-être partie ailleurs ») | avant la publication ; après, si `Updated` est mis en cache **[à prouver]** et sans clé |
| 3 | git `main` poussé et propre | L | `git fetch origin` ; branche `main` ; `HEAD == origin/main` ; `git status --porcelain -- src` vide (suivi et non suivi). Le reste du dépôt sale (vidéos, notes) = avertissement listé | Réussi / avertissement (sale hors `src/`) / erreur (autre branche, non poussé, en retard, `src/` sale) | manifeste absent (plugin seul) |
| 4 | Code Studio = code git validé | S + L | Section 3 | Réussi / erreur (fichier en trop, absent, différent) / impossible (nom en double, hachage indisponible) | manifeste absent ou d'un autre arbre `src` ; nom en double dans un dossier |
| 5 | ContractChecker | S | Il n'écrit que dans la sortie, en Play. V0 (MCP) : Claude lit la sortie du dernier Play (`get_console_output`), ligne `[Contrat] Contrat : OK` ou `N problème(s)`. V1 (plugin) : le plugin tourne aussi dans le modèle serveur du Play, écoute `LogService.MessageOut`, garde le résultat avec l'heure et l'empreinte du code (`plugin:SetSetting`, relu en Edit **[à prouver : réglage partagé entre Edit et Play]**) | Réussi (OK, empreinte du code = actuelle) / avertissement (OK avec avertissements) / erreur (≥ 1 problème) / impossible | aucun Play depuis le dernier changement de code (empreinte différente) ; sortie illisible |
| 6 | Interrupteurs et configurations | L (+ S pour l'attribut) | Sur git : (a) aucun `XDev = true` avec `X = false` (règle DEV = PROD, 11/12 ; 309 lignes `…Dev` dans `Features` au 12/12) ; (b) `perl tools/ironix/profil-lancement.pl --verifier` = à jour ; (c) écarts `Features` contre profil (`Shared/LaunchProfile.Gaps`, variantes ignorées) et empreinte du profil, calculés par `luau.exe` comme le banc `prodcheck`. En Studio : attribut `LaunchProfile` de `ServerScriptService` | Réussi / erreur (a, b, c) / avertissement (attribut `LaunchProfile` posé : sans effet en PROD, `LaunchMode.Games = { Dev = true }`, étude du 12/12 § 1) | clés `Feature_X` des Configs **de la PROD** : le plugin ne lit que les Configs du jeu ouvert ; impossible sans API Configs Open Cloud **[à vérifier qu'elle existe]** |
| 7 | Gamepasses et produits | L (liste) + S ou OC (Roblox) | La liste des offres **vendues en PROD** (clé, type, Id PROD, prix du code, `Ready`) est calculée hors Studio sur git (GameId 0). Contrôles hors ligne de `prod-check` 0.2 : Id non nul pour ce qui est vendu, pas un Id de DEV, pas de doublon. Puis comparaison avec Roblox, section 5 | Réussi / avertissement (remise ou tarif régional visible, offre non vendue à 0) / erreur (Id 0 vendu, prix différent, hors vente) / impossible | `GetProductInfoAsync` en échec (quota) ; état « en vente » d'un produit développeur sans clé OC |
| 8 | Dossiers de travail | S | Règles 1 à 7 de `prod-check.luau` en lecture seule + noms de travail sans « _ » (`WORK_WORDS`). Gravité réglée dans le manifeste selon la politique choisie (Atelier de l'IA de Clément ou non) ; V0 proposée : enfant « _ » non vide du **Workspace** ou de **ReplicatedStorage** = erreur (envoyé aux joueurs), `ServerStorage/_*` et `MapBackups` = avertissement (poids seul), `_INBOX_CLEMENT` vide admis | Réussi / avertissement / erreur | jamais (poids du fichier : impossible, aucune API ; estimation possible par `SerializationService` **[à prouver]**) |
| 9 | Scripts suspects | S | Partie 3 de `prod-check` (packs piégés L-143, `Runtime`, `ScreenBuilder`, `DesactiveParClaude`, `require(<numéro>)`, `loadstring`, `getfenv/setfenv`, `HttpService`) **sur toute la place**, plus : tout `Script` non `Disabled` (Legacy ou Server) hors des 4 dossiers de code ; tout script dans `StarterGui` ; `FX_*` admis seulement en `Script` + `RunContext = Client` ; `HttpService.HttpEnabled` et `ServerScriptService.LoadStringEnabled` à false. **Lecture du texte seulement**, jamais d'exécution | Réussi / avertissement (FX_ à regarder, script désactivé hors code) / erreur | `Source` illisible (ne devrait pas arriver en contexte plugin) |
| 10 | Modèles indispensables | S | Liste fournie par le manifeste (calculée sur git à partir de `Contract/Tags`, `Contract/UI`, `Config/Zones`) : nombre d'objets par tag obligatoire (`NPCStore` = nombre de zones allumées, `PlayerPlot` = 6, `Treadmill`, `WeaponShop`, `RobuxShop`, `PawnShop`, `SafeZone`, `ZoneGate`, `NightWall`…), écrans `UI_*` du contrat dans `StarterGui`, `ReplicatedStorage/Assets` et `ServerStorage/Assets` présents. Plus : comptes d'objets par grand dossier (`Workspace/Map`, `ReplicatedStorage/Assets`, `StarterGui`), comparés à la dernière publication (contrôle 11). Le détail du contrat reste le contrôle 5 | Réussi / avertissement (chute de plus de 10 % d'un grand dossier) / erreur (tag obligatoire absent, écran absent) | manifeste absent |
| 11 | Comparaison avec la dernière publication | L (+ S pour les comptes) | Dernière ligne de `docs/claude/publications.md` : commits depuis (`git log --oneline <dernier>..HEAD -- src`), interrupteurs qui ont changé de valeur, offres ajoutées ou retirées, comptes d'objets avant/après, version PROD actuelle = celle notée (sinon quelqu'un a publié sans le journal) | Réussi (résumé lu) / avertissement (journal vide, publication hors journal, gros écarts) | journal vide (1re fois) ; version PROD illisible sans clé |
| 12 | Bancs de cette version du code | L | Cherche dans `.lancements-bancs/` une suite (`suite.sh`, fichier `suite-verdict.txt`) sur le **même arbre git de `src`** (`git rev-parse HEAD:src`, règle déjà prise par `suite.sh` : un commit de docs garde les reçus). Vérifie aussi `src_modifie` absent de `meta.txt` et `lanceur_sha256` = lanceur actuel | Réussi : VERT. Avertissement : seulement des lancements ciblés tous `SUCCES` sur cet arbre, ou INCOMPLET. Erreur : ROUGE, ou rien sur cet arbre | dossier `.lancements-bancs/` absent (autre PC) |
| 13 | Version précédente pour le retour arrière | OC (ou Cantin) | `GET https://apis.roblox.com/place-version-history-api/v1/121215476173365/history?isPublished=true&pageSize=…` (clé `universe.place:read`) : numéro, date, auteur de la version publiée actuelle = **version de retour**. Notée dans le journal **avant** la publication | Réussi (numéro lu et noté) / impossible (sans clé : Cantin lit Version History et tape le numéro ; l'outil l'écrit alors « saisi à la main ») | pas de clé et rien de saisi |

## 3. Contrôle 4 en détail : code Studio = git, sans faux écarts

### 3.1 Correspondance fichier ↔ objet (relevé du dépôt le 12/12)

- Racines : `src/server` ↔ `ServerScriptService/Server`, `src/client` ↔ `StarterPlayer/StarterPlayerScripts/Client`,
  `src/shared` ↔ `ReplicatedStorage/Shared`, `src/first` ↔ `ReplicatedFirst/First`.
- Classe par suffixe : `.legacy.luau` = `Script` (RunContext Legacy), `.local.luau` = `LocalScript`, `.luau` = `ModuleScript`.
  Aujourd'hui : 497 fichiers, 1 `.legacy` (`server/Main`), 2 `.local` (`client/Main`, `first/LoadingScreen`). Un dossier = un
  `Folder`.
- **Aucun fichier `init.*`** et aucun dossier doublé d'un fichier du même nom (vérifié). Règle : le manifeste met une **erreur**
  si l'un apparaît, tant que la façon dont Script Sync le traduit n'a pas été prouvée par un essai.
- `src/server/Packages/ProfileStore.luau` est dans `Server` : compté comme le reste.
- `ReplicatedStorage/Packages` (admis par `prod-check` comme dossier de code) n'est pas sous Script Sync : empreintes notées au
  journal, avertissement s'il change entre deux publications.

### 3.2 Forme canonique d'un texte (la même des deux côtés)

1. retirer un BOM UTF-8 de tête (`EF BB BF`) ;
2. `\r\n` → `\n`, puis `\r` seul → `\n` (disque en CRLF, git en LF ; ce que Studio garde dans `Source` n'est pas connu :
   **[à prouver]**, la normalisation rend la question sans effet) ;
3. retirer tous les `\n` de fin de texte (Studio ou Script Sync peut ajouter ou ôter le dernier saut de ligne **[à prouver]**) ;
4. rien d'autre : espaces, tabulations et lignes vides internes comptent.

Empreinte d'un fichier : SHA-256 en hexadécimal de la forme canonique. Clé : `<racine>/<chemin sans suffixe>|<classe>`,
par exemple `shared/Config/Features|ModuleScript`. **Empreinte du code** : SHA-256 de la liste triée des lignes
`clé \t empreinte \n`.

### 3.3 Côté outil local (`verifier.sh`)

Lire **git, pas le disque** (le disque est en CRLF et peut contenir du non commité, déjà refusé au contrôle 3) :

```
arbre = git rev-parse HEAD:src
pour chaque ligne de `git ls-tree -r HEAD src` (blob, chemin) :
    texte = git cat-file blob <sha>           # LF
    canon = perl : s/^\xEF\xBB\xBF//; s/\r\n?/\n/g; s/\n+\z//;
    classe = selon le suffixe ; erreur si init.* ou suffixe inconnu
    empreinte = Digest::SHA::sha256_hex(canon)   # perl de Git Bash, module standard
manifeste.code = { arbre, commit, fichiers: [{cle, classe, empreinte}], empreinte_code }
```

### 3.4 Côté Studio (lecture seule)

```
pour chaque racine (4) :
    pour chaque descendant d de la racine :
        si d est un LuaSourceContainer :
            classe = ModuleScript | LocalScript | Script(+RunContext)
            Script avec RunContext ≠ Legacy → « classe inconnue de Script Sync » (erreur : ajouté à la main)
            cle = alias racine .. "/" .. noms des parents jusqu'à la racine .. "|" .. classe
            si cle déjà vue → « nom en double » (impossible pour cette clé)
            texte = d.Source            -- la version enregistrée dans la session (celle qui sera publiée)
            empreinte = sha256hex(canon(texte))
        sinon si d n'est pas un Folder : avertissement « objet hors git dans un dossier de code »
        Folder sans script dedans : avertissement « dossier vide (fichier supprimé sur le disque ?) »
comparer au manifeste :
    clé dans Studio, absente du manifeste → ERREUR « script ajouté dans Studio, hors git » (il partirait en PROD)
    clé du manifeste absente de Studio    → ERREUR « fichier de git absent de Studio (Script Sync coupé ?) »
    empreintes différentes                → ERREUR « différent de git » (liste des 20 premiers)
    empreinte_code égale                  → RÉUSSI « code = git <commit court>, arbre <arbre court> »
```

- `Source` et non `ScriptEditorService:GetEditorSource` : en Team Create, un brouillon non validé n'est pas publié. Un
  brouillon ouvert se signale à part (avertissement « brouillons en cours », si l'API le permet **[à prouver]**).
- Hachage : `EncodingService:ComputeStringHash(texte, Enum.HashAlgorithm.Sha256)` existe **[sûr : doc]** ; qu'un plugin ou le
  MCP puisse l'appeler, et sous quelle forme il rend le résultat (octets ou hexadécimal), **[à prouver]**. Repli : SHA-256 en
  Luau avec `buffer` et `bit32` (12 Mo de `src` : quelques secondes, à mesurer). Ne pas prendre FNV-1a 32 bits (celui de
  `LaunchProfile.Fingerprint`) pour 500 fichiers : collisions possibles, et ce contrôle doit être sûr.
- Écart trouvé, disque propre (contrôle 3 vert) : Script Sync n'a pas suivi. Message : « rouvrir la connexion Script Sync,
  attendre, relancer ». Vérifier une fois que Script Sync de Cantin pointe sur `C:\StealAShop\src` et pas sur un worktree.

### 3.5 Transport du manifeste vers Studio

| Voie | Pour | Contre |
| --- | --- | --- |
| **MCP (V0)** | Claude injecte le manifeste comme table Luau dans le script lancé par `execute_luau`. Rien à installer, rien d'ouvert | demande Claude à chaque fois |
| **Serveur `localhost` (V1)** | `verifier.sh servir` : petit serveur Node (déjà installé) sur `127.0.0.1:8765`, 15 min : `GET /manifeste` (recalculé si `HEAD:src` a bougé), `POST /rapport` (le plugin rend son rapport, rangé dans `.release/rapports/`). Le plugin appelle `HttpService:RequestAsync` ; Studio demande l'accord à la 1re fois **[sûr pour les plugins ; `HttpEnabled` du jeu reste false, à prouver qu'il n'est pas requis]** | un serveur à lancer ; port à fixer |
| Manifeste commité (`tools/ironix/release/manifest.json`) | traçable | un plugin ne lit pas le disque ; il faudrait un commit de plus à chaque version ; n'apporte rien que le journal n'ait déjà. **Non retenu** : le manifeste reste local (`.release/`, ignoré par git), seule la ligne du journal est commitée |

## 4. Contrôles 11 et 13 : versions de la PROD

Ce que Roblox expose :

- **Studio / Creator Hub** : Version History (« Save with notes », recherche, « Open Local Copy », « Restore »). Une
  restauration crée une nouvelle version **sans la publier** ; il faut publier et redémarrer **[sûr, doc Version History]**.
- **Open Cloud, lecture** : `GET /place-version-history-api/v1/{placeId}/history` (`isPublished`, `startTime`, `pageSize`,
  `cursor`…) → `placeVersions[]` avec `version`, `title`, `description`, `isPublished`, `publishStatus`, `createdTime`,
  `createdBy` ; droit `universe.place:read` ; 120 appels/min **[sûr, référence Places]**.
- **Open Cloud, notes** : `POST /place-version-history-api/v1/{placeId}/version/{version}/notes` (`title`, `description`) ;
  droit `universe.place:write`. Permet d'écrire sur la version PROD « commit abc1234 · code 9f3e… » : utile, mais c'est un
  droit d'écriture sur la PROD → option, pas en V0.
- `GET /assets/v1/assets/{id}/versions` et `versions:rollback` existent (bêta) ; pour une place, non documenté et signalé
  instable sur le DevForum : non retenu.
- Le MCP `open_cloud_invoke` ne sert pas ici : il refuse la PROD depuis la session DEV (passation, ligne « Reste »).

Clé : **personnelle de Cantin, lecture seule** (`universe.place:read`, et si on veut le contrôle 7 exact `game-pass:read` et
`developer-product:read`), limitée à la PROD, à son adresse IP, avec une date d'expiration ; rangée hors du dépôt
(`%APPDATA%\StealAShop\release.key` ou le gestionnaire d'identifiants Windows). Claude ne la crée pas et ne la lit pas en clair
dans la conversation.

**Journal `docs/claude/publications.md`** (commité, `Docs :`), une ligne par publication :

| Date | Version PROD avant (retour) | Version PROD après | Commit | Arbre `src` | Empreinte code | Empreinte profil | Offres | Contrat | Bancs | Verdict | Par |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

`verifier.sh` écrit la partie « avant » (version de retour lue ou saisie, empreintes, verdict) ; le bouton « Après publication »
ou `verifier.sh apres` complète « version après » ; Claude commite. Le contrôle 11 compare toujours à la dernière ligne : si
la version PROD actuelle n'est pas la « version après » notée, quelqu'un a publié sans passer par l'outil (avertissement).

Retour arrière, écrit dans le rapport à chaque fois : « Creator Hub > Steal a Shop > Places > place de départ > Version
History > version N > Restore, puis Publier, puis Restart servers for updates ».

## 5. Contrôle 7 en détail : prix et mise en vente

1. **Liste des offres** (hors Studio, sur git, GameId 0 donc Ids PROD) : même parcours que `prod-check` 0.2 (`Passes`,
   `Products` et paliers, `RetiredTiers`, `ShopBoosts`, `Crate` si `Live`, `ItemRobux` si `CosmeticRobuxBuy`, plus `BubbleOffers`
   que `prod-check` ne lit pas encore). Pour chacune : clé, type (`GamePass` / `Product`), Id PROD, prix du code, vendue ou non.
2. **Avec le plugin, sans clé** : `MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.GamePass | Product)` (asynchrone ;
   appels lancés ensemble, le moteur les regroupe **[sûr, doc]**). Gamepass : `PriceInRobux`, `IsForSale`,
   `PriceDiscountDetails`. Produit développeur : `Name`, `PriceInRobux` ; **`IsForSale` non documenté** → « en vente » impossible
   pour les produits sans clé.
   - prix Roblox ≠ prix du code → erreur (règle de Cantin du 11/12 : prix du code = prix Roblox) ;
   - gamepass vendu par le code mais `IsForSale = false` → erreur ; non vendu par le code mais en vente → avertissement ;
   - `PriceDiscountDetails` non vide ou prix « utilisateur » ≠ prix de base → avertissement (tarification gérée ou régionale
     revenue).
3. **Avec la clé (exact)** : `GET /game-passes/v1/universes/10774998269/game-passes/creator` et
   `GET /developer-products/v2/universes/10774998269/developer-products/creator` (recette du 11/12) : prix, en vente,
   `isManagedPricingEnabled`, `isRegionalPricingEnabled`. Fait par `verifier.sh`, résultat dans le manifeste.
4. **Limites** : quota de `GetProductInfoAsync` non documenté (une soixantaine d'appels : étaler à ~10 par seconde, `pcall`,
   2 essais) ; réponse peut-être mise en cache quelques minutes après un changement de prix **[à prouver]** : un prix changé
   il y a moins de 10 minutes se revérifie. Un appel raté reste « impossible », jamais « réussi ».

## 6. Architecture minimale

```
tools/ironix/release/
  verifier.sh            # contrôles locaux 3, 6, 7 (liste + OC), 11, 12, 13 ; écrit .release/manifeste.json
                         #   sous-commandes : (rien) | servir | apres | noter
  regles.json            # règles de place partagées : préfixes « _ », packs piégés, motifs suspects, suffixes de test,
                         #   WORK_WORDS, dossiers protégés, gravités du contrôle 8 ; source unique
  hors-studio.luau       # lancé par luau.exe sur git (faux jeu GameId 0, comme le banc prodcheck) : offres PROD,
                         #   écarts Features/profil, empreinte du profil, tags et écrans obligatoires (contrôle 10)
  controle-studio.luau   # contrôles 1, 2, 4, 5, 8, 9, 10 en lecture seule ; prend le manifeste en entrée ; rend un rapport
                         #   (table + texte) ; ni require du jeu, ni écriture, ni Destroy, ni SetAttribute
  plugin/ReleaseManager.lua   # V1 : bouton + fenêtre (DockWidgetPluginGui) ; embarque controle-studio.luau à la construction
  serveur.mjs            # V1 : 127.0.0.1 seulement, GET /manifeste, POST /rapport
.release/                # local, ignoré par git : manifeste, rapports
docs/claude/publications.md   # journal commité
```

**Qui lance quoi, dans l'ordre**

1. Cantin : « je publie » (à Claude) ou `bash tools/ironix/release/verifier.sh` lui-même.
2. `verifier.sh` : contrôles locaux, manifeste. Erreur locale (git sale, bancs rouges…) → s'arrête là et le dit.
3. V0 : Claude lance `controle-studio.luau` par le MCP dans la session DEV (Edit), manifeste injecté ; lit la sortie du dernier
   Play pour le contrôle 5 (ou demande à Cantin un Play si l'empreinte a changé). V1 : `verifier.sh servir`, puis Cantin clique
   « Vérifier » dans le plugin.
4. Rapport des 13 lignes et verdict. « NE PAS PUBLIER » → on corrige, on relance.
5. **Cantin** : Fichier > Publier sur Roblox sous… > Steal a Shop (groupe) > place de départ > Écraser. Ni le plugin ni Claude
   ne publient.
6. « Après publication » (plugin) ou `verifier.sh apres` : contrôle 2 après coup, version après.
7. **Cantin** : Restart servers for updates (Creator Hub).
8. Claude : ligne du journal, commit `Docs : publication PROD vN`.

**Lecture seule garantie** : `controle-studio.luau` n'appelle aucune méthode qui modifie (`Destroy`, `SetAttribute`,
`Parent =`, `ChangeHistoryService`) ; un banc hors Studio le vérifie en cherchant ces mots dans le fichier, et le fait tourner
sur une fausse place (scripts CRLF, BOM, script en trop, script absent, nom en double, pack piégé).

## 7. `prod-check.luau` : ce qu'il fait déjà, ce qui change

| Partie | Aujourd'hui | Dans le Release Manager |
| --- | --- | --- |
| 0.1 Environnement | rouge si GameId = DEV | **faux en publication directe** : remplacé par le contrôle 1 (le DEV est la source attendue) ; garder le contrôle « `ProductIds.Environment = "Auto"` » mais hors Studio sur git |
| 0.2 Ids PROD | `require` de `Monetization` dans la place | **faux dans le DEV** (Ids remplacés par `Pick`) : déplacé dans `hors-studio.luau` (GameId 0), + `BubbleOffers`, + comparaison avec Roblox |
| 0.3 Features / profil | `require` de `Features`, `LaunchProfile.Gaps` | déplacé hors Studio ; + règle « aucun `XDev = true` avec `X = false` » (absente aujourd'hui) |
| 0.4 attribut `LaunchProfile` | rouge | avertissement (sans effet en PROD, étude du 12/12 § 1) |
| 0.5 attributs de test, noms de travail | orange | repris tel quel (contrôle 8) |
| 1-7 dossiers de travail | liste puis retrait (`RETIRER`, copie locale seulement) | liste seule (contrôle 8) ; le retrait reste dans `prod-check` pour la procédure de secours (copie locale) |
| packs, scripts suspects, `HttpEnabled` | oui | repris (contrôle 9) + `Script` actif hors dossiers de code = erreur, `StarterGui`, `LoadStringEnabled` |

Extraction : les constantes (préfixes, `TRAPPED_PACKS`, `TRAP_SCRIPT_NAMES`, `SUSPECT_PATTERNS`, `TEST_SUFFIXES`,
`TEST_ATTRIBUTES`, `WORK_WORDS`, `PROTECTED`) passent dans `regles.json`. `prod-check.luau` (collé à la main dans la barre de
commande) garde sa copie ; le banc `prodcheck` vérifie qu'elle est égale à `regles.json`. Rien de cela ne touche `src/`.

## 8. Gestes de Cantin

**Une fois**
1. (Option, recommandée) créer la clé Open Cloud **lecture seule** sur la PROD (§ 4), la ranger où `verifier.sh` la lit.
2. (V1) Essai « bonjour » : un plugin de 10 lignes qui affiche un bouton. S'il n'apparaît pas : Plugins > Plugins Folder (pour
   voir le vrai dossier), Manage Plugins. Comprendre pourquoi `V1Candidate.lua`, présent dans `%LOCALAPPDATA%\Roblox\Plugins`,
   ne marche pas, avant d'installer le Release Manager (copie du fichier par Cantin : Claude n'installe pas de plugin).
3. (V1) Accepter l'accès à `localhost` à la 1re demande de Studio.
4. Décider la gravité des dossiers de travail (contrôle 8) selon la solution retenue (Atelier ou non) et le sort des bancs
   périmés (contrôle 12).

**À chaque publication** : « je publie » → lire le rapport → Publier sous → « Après publication » → Restart servers. Environ
2 minutes de plus qu'aujourd'hui, et plus de copie locale ni de nettoyage si la place DEV est propre.

## 9. Estimation et risques

| Lot | Heures |
| --- | --- |
| `verifier.sh` : git, empreintes, bancs, journal, saisie de version | 4 à 5 |
| `hors-studio.luau` (faux jeu, offres, profil, tags) en reprenant le banc `prodcheck` | 3 à 4 |
| Open Cloud lecture (versions, gamepasses, produits), clé hors dépôt | 1,5 à 2 |
| `controle-studio.luau` (contrôles 1, 2, 4, 8, 9, 10) + SHA-256 Luau de secours | 3 à 4 |
| Bancs (fausse place, parité `regles.json` / `prod-check`, lecture seule) | 2 à 3 |
| Essai réel sur le DEV par MCP (normalisation de `Source`, `EncodingService`, comptes) | 1 à 1,5 |
| **V0 (sans plugin)** | **≈ 13 à 16** |
| Plugin : fenêtre, 4 états, bouton « Après publication », capture du Contrat en Play | 4 à 6 |
| Serveur `localhost` + échange manifeste/rapport | 1,5 à 2 |
| Essai d'installation et réglages avec Cantin | 2 à 3 |
| **Total avec plugin** | **≈ 21 à 27** |

| Risque | Gravité | Parade |
| --- | --- | --- |
| Le plugin ne se charge pas chez Cantin (déjà vu avec V1 candidate) | Fort pour la V1 | V0 par MCP d'abord ; plugin seulement après l'essai « bonjour » |
| Faux écarts au contrôle 4 (Script Sync modifie le texte autrement que prévu) | Moyen | forme canonique ; 1er essai réel sur 497 fichiers ; un écart inexpliqué = on regarde le texte, on n'élargit pas la normalisation sans preuve |
| `EncodingService` refusé au plugin ou au MCP | Faible | SHA-256 en Luau |
| Contrôle 12 toujours rouge (bancs « PROD coupé » périmés depuis DEV = PROD) | Fort au départ | décision de Cantin : remettre ces bancs à jour (chef code) ou liste d'échecs connus signée par Cantin (`echecs-connus.tsv`) qui fait passer en avertissement |
| La cible de « Publier sous » ne se vérifie pas avant | Moyen | contrôle 2 après coup + version de retour notée avant (13) |
| `GetProductInfoAsync` en cache ou limité | Faible | « impossible » plutôt que « réussi » ; la clé OC donne l'exact |
| Clé Open Cloud volée | Faible (lecture seule) | portée PROD seule, IP, expiration, hors dépôt ; pas de droit d'écriture en V0 |
| Faux sentiment de sécurité | Moyen | « impossible » toujours affiché ; le rapport rappelle ce qu'il ne voit pas (travail à moitié fait dans `Map`, poids du fichier, Configs de la PROD) |
| Exécution d'un script piégé pendant le contrôle | Nul si la règle tient | lecture de `Source` seulement, aucun `require` de la place |

## Sources

- `EncodingService` (`ComputeStringHash`, `ComputeBufferHash`) : https://create.roblox.com/docs/reference/engine/classes/EncodingService
- `Enum.HashAlgorithm` (Blake2b, Blake3, Md5, Sha1, Sha256) : https://create.roblox.com/docs/reference/engine/enums/HashAlgorithm
- `MarketplaceService:GetProductInfoAsync` : https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Places (historique des versions, notes, publication) : https://create.roblox.com/docs/cloud/reference/features/places.md
- Assets (versions d'un asset, rollback, bêta) : https://create.roblox.com/docs/cloud/reference/features/assets
- Versions publiées par Open Cloud absentes de l'historique (corrigé) : https://devforum.roblox.com/t/place-versions-published-from-opencloud-api-dont-appear-in-asset-manager-place-version-history-view/4743900
- Liste des versions d'asset instable : https://devforum.roblox.com/t/consistent-upstream-request-timeout-error-on-asset-versions-list-endpoint/3915131
- `PublishAs` fermé aux plugins, Version History, Restore : voir les sources de `2026-12-12_reponse-ia-clement-publication-dev-prod.md`.
