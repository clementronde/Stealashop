# Publier la PROD en un geste (étude du 12/12/2026)

Demande de Cantin (12/12) : « à tout moment, publier sur la PROD rapidement, sans enregistrer sur mon PC, sans réouvrir,
sans nettoyage : j'appuie sur publier, PROD, point. »

Étude seule : rien n'est codé, rien n'est téléchargé, aucune clé n'est créée. Sources Roblox relues le 12/12 (liens en fin de
note). Ce que le dépôt dit aujourd'hui : `tools/prod-check.luau`, `docs/claude/notes/publication-prod.md` (section 3),
`src/shared/Config/LaunchMode.luau`, `src/shared/Contract/Find.luau`, `src/server/Main.legacy.luau`.

## 0. En bref

- **Recommandation : piste 1 (nettoyage au démarrage des serveurs PROD) + « Publier sur Roblox sous… » directement depuis
  la session Team Create du DEV + redémarrage des serveurs**, avec trois garde-fous (section 6).
- Cantin : dans Studio, déjà ouvert sur le DEV, **Fichier > Publier sur Roblox sous… > Steal a Shop > place de départ >
  confirmer** (4 clics), puis **redémarrer les serveurs** (3 clics sur le Creator Hub, ou une phrase à Claude). Plus de
  copie locale, plus de réouverture, plus de nettoyage à la main.
- À mettre en place : un petit module de code (Ironix, environ une demi-journée avec son banc), une règle rouge du
  ContractChecker, la suppression des packs piégés (décision C5), une publication d'essai sur une place jetable.
  **Aucune clé d'API** n'est nécessaire. Une clé `universe:write` seulement si l'on veut que Claude redémarre les serveurs.
- L'Open Cloud complet (piste 2) marche sur le papier, mais il demande une clé personnelle très puissante et il a trois
  inconnues sérieuses. À garder pour plus tard.

## 1. Deux faits qui changent le problème

1. **L'attribut `LaunchProfile` ne fait déjà rien en PROD.** `Config/LaunchMode.Games = { Dev = true, Test = false,
   Lab = false }` : hors du jeu DEV, le serveur l'ignore et le dit dans la sortie. Seul `prod-check.luau` le met en rouge.
   Le laisser partir en PROD est sans effet. Il suffit de passer ce rouge en information.
2. **Le code ignore déjà les dossiers de travail.** `Contract/Find.luau` saute tout ce qui commence par « _ » ; le
   ContractChecker, `VendorService`, `OutlineController`, `Reveal/Spot` aussi. Le DEV tourne tous les jours avec
   `_SHOWROOM_CLEMENT` et les autres. Le nettoyage ne sert donc pas au bon fonctionnement du jeu. Il sert à trois choses :
   - ne pas envoyer aux joueurs ce qui est dans le Workspace et ReplicatedStorage (poids, temps de chargement) ;
   - ne pas faire tourner un script venu d'un pack piégé ;
   - garder le fichier sous la limite de 100 Mo.

   Ce qui est dans ServerStorage n'est jamais envoyé aux joueurs. Il ne coûte que du poids de fichier et un peu de
   mémoire serveur.

## 2. Piste 1 : nettoyage au démarrage des serveurs PROD

**Faisable : oui.** C'est la seule piste qui donne exactement le geste demandé.

### Principe

Un module serveur, appelé **en première ligne** de `ServerScriptService/Server/Main` (avant `Loader.start`). Si
`game.GameId == 10774998269` (PROD, lu dans `Config/GameEnv`), il détruit dans l'ordre :

1. les enfants de Workspace et de ServerStorage dont le nom commence par « _ » ;
2. `ServerStorage/MapBackups`, `ServerStorage/Assets/MapBackup_*` et `_Sauvegarde_*` ;
3. `FX_Auras_Import`, `FX_Eclair_Cloud` ;
4. `ReplicatedStorage/GuiAnimatorPlugin`, les enfants de TestService ;
5. les packs piégés de L-143 (par nom), où qu'ils soient ;
6. les attributs de test du Workspace et l'attribut `LaunchProfile`.

Ce sont les règles de `prod-check.luau` : on les déplace dans un module partagé, lu par le script et par le serveur.
Il écrit une ligne de bilan dans la sortie (« N dossiers, M objets retirés »). Ensuite, il lance les vérifications en
lecture seule de `prod-check` (Ids PROD, `GameEnv`, interrupteurs contre le profil). Un rouge devient une alerte aux admins
(même canal que `LaunchMode.Messages`), sans bloquer le jeu.

Un `Destroy()` dans un serveur lancé ne touche jamais le fichier publié : le fichier PROD garde tout, chaque serveur se
nettoie seul au démarrage.

### Ce que fait Cantin

Dans la session Team Create du DEV, déjà ouverte : **Fichier > Publier sur Roblox sous… > tuile « Steal a Shop » du groupe
> place de départ > confirmer.** Studio affiche « publié sur la place cible, vous éditez toujours la source ». Puis il
redémarre les serveurs (section 5). Environ 7 clics en tout, 1 minute.

Comportement de Studio vérifié sur le DevForum :
- depuis une session Team Create, « Publier sous » garde la place DEV ouverte (réponse du staff, 23/02/2024) ;
- la publication d'un univers vers un autre depuis Team Create a été cassée du 13/03 au 01/04/2026, puis corrigée par
  Roblox (fil « Unable to publish one universe to another universe ») ;
- deux bugs anciens (août 2023 : publication partie sur la place source, ou premier « Publier » qui échoue juste après)
  sont marqués corrigés. On vérifie quand même le message de Studio à chaque fois.
- garder le Team Create **coupé sur la PROD** : publier vers une place cible en Team Create a longtemps échoué sans
  message.

Le DEV n'est jamais modifié : rien de Clément n'est déplacé ni supprimé.

### Risques et parades

| Risque | Gravité | Parade |
| --- | --- | --- |
| **Un script d'un dossier de travail tourne avant d'être détruit.** L'ordre de démarrage des scripts n'est pas garanti : un `Script` serveur actif sous `Workspace/_…` peut partir avant `Main`. Un `require(<numéro>)` d'un pack piégé aurait alors déjà agi. | Fort, mais évitable | (1) Supprimer pour de bon les packs piégés `_BENCH_AURAS`, `_BENCH_AURAS_STAGE`, `_BENCH_PACKS_CLEMENT` (décision C5, en attente) **avant** la première publication. (2) Nouvelle ligne **rouge** du ContractChecker dans le DEV : tout `Script` actif (non `Disabled`, contexte Legacy ou Server) sous un dossier « _ » du Workspace, et tout script dont la source contient `require(<numéro>)`, `loadstring` ou `getfenv`. Un rouge = on ne publie pas. Ce qui est dans ServerStorage ne tourne jamais. |
| Scripts `RunContext = Client` dans un dossier de travail | Faible | Ils tournent chez le client, mais les joueurs arrivent quelques secondes après le démarrage : le dossier est déjà détruit, ils ne le reçoivent jamais. La règle rouge ci-dessus les couvre aussi. |
| **Taille du fichier.** Tout part dans le fichier publié (vitrine de 30 000 objets au 14/11, sauvegardes de la map). Limite Roblox : 100 Mo. | Moyen | Mesurer une fois (taille du dernier `.rbxl` enregistré). Le serveur charge un fichier plus lourd : quelques secondes de plus au démarrage, rien côté joueur. La piste 4 réduit ce poids. |
| **Ce que Clément est en train de faire part aussi.** Un modèle à moitié déplacé dans `Workspace/Map` est publié tel quel. | Moyen | C'est déjà vrai aujourd'hui (la copie locale est prise au même moment). Règle simple : Clément travaille dans des dossiers « _ » et ne pose dans `Map` qu'un travail fini ; Cantin le prévient avant de publier. |
| **Le code publié est celui du disque de Cantin** (Script Sync), branche et fichiers non commités compris. | Moyen | Avant de publier : `git status` propre, sur `main`, poussé. Claude peut faire ce contrôle quand Cantin dit « je publie ». En mode Drafts, la fenêtre Drafts doit être vide. |
| Un joueur voit les dossiers avant le nettoyage | Nul | Le nettoyage tourne avant qu'un client soit connecté. |
| Ce qui reste dans le fichier PROD (vitrine, sauvegardes, packs désactivés, attributs) | Faible | Visible seulement des personnes qui ont le droit d'éditer la PROD (le studio). Les joueurs ne peuvent pas télécharger un jeu. |
| Un dossier de travail sans « _ » (`Greybox`, `Backup`…) | Faible | Il partirait chez les joueurs. Le contrôle orange de `prod-check` existe déjà : le passer dans le ContractChecker. |
| Le nettoyage casse quelque chose en PROD | Faible | Il ne touche que des noms en « _ » et des noms listés, que le code ignore déjà. Interrupteur `ProdBootCleanup` (X = XDev = true, règle DEV = PROD) pour le couper par republication. En secours : Creator Hub > historique des versions > restaurer la version précédente. |

### Mise en place

Environ une demi-journée côté code (Ironix) : le module, son appel en tête de `Main`, un banc hors Studio (fausse place PROD,
comme le banc `prodcheck`), la règle rouge du ContractChecker, l'information à la place du rouge `LaunchProfile`. Puis une
publication d'essai (section 7).

## 3. Piste 2 : tout par Open Cloud, hors de Studio

**Faisable : oui sur le papier, avec trois inconnues.** Ce serait un double-clic, même Studio fermé.

### Les API, vérifiées le 12/12

| Étape | API | Droit de la clé | Ce qu'il faut savoir |
| --- | --- | --- | --- |
| Télécharger la place DEV | `GET https://apis.roblox.com/asset-delivery-api/v1/assetId/131580149465482` (renvoie un JSON avec `location`, une adresse temporaire du fichier, à lire avec `Accept-Encoding: gzip`) | `legacy-asset:manage` | 1 000 appels par minute. Version donnée : la dernière enregistrée. **Inconnue 1** : un fil du DevForum (avril 2025) dit qu'une clé d'un membre du groupe qui n'est pas le propriétaire reçoit une erreur 409 « User is not authorized to access Asset ». La seule parade trouvée est de donner au rôle un droit d'admin « legacy ». Les clés de groupe échouent aussi. |
| Nettoyer | Lune (`roblox.deserializePlace`, puis `roblox.serializePlace`) ; Remodel est remplacé par Lune | Aucun | **Inconnue 2** : Lune passe par rbx-dom. Une propriété très récente peut se perdre sans message. Il faut comparer les comptes d'objets et relire les sources. |
| Publier sur la PROD | Guide actuel : `PATCH https://apis.roblox.com/assets/v1/assets/121215476173365`, en multipart (`request` = `{assetId, assetType: "Place", published: true}`, `fileContent` = le `.rbxl`), puis lecture de `GET /assets/v1/operations/{id}` jusqu'à `done`. L'ancienne route `POST /universes/v1/{universeId}/places/{placeId}/versions?versionType=Published` figure encore dans la référence. | `universe:publish` (publier) ; `universe-places:write` (enregistrer sans publier) | **La clé doit être personnelle** : « Group-owned API keys can't be granted the publish permission ». Limite : 100 Mo. **Inconnue 3** : selon le guide, l'API « ne met pas à jour » les `PartOperation` (unions), `SurfaceAppearance`, `EditableImage`, `EditableMesh` et `BaseWrap`. Roblox conseille de publier depuis Studio après les avoir modifiés. La map en contient sûrement. Ces objets viennent d'un fichier déjà enregistré par Studio, donc ça marche sans doute, mais seul un essai le prouvera. |
| Redémarrer | `POST https://apis.roblox.com/cloud/v2/universes/10774998269:restartServers` | `universe:write` | Même effet que « Restart servers for updates ». Ne fait rien si aucune nouvelle version n'a été publiée. Redémarre tout d'un coup, sans délai. |

### Autres risques

- **Le code** : la place téléchargée contient le code que Script Sync a poussé dans la session Team Create et que Team Create
  a enregistré. Le décalage avec git est possible. Parade : comparer les sources du fichier avec `src/` de `main`, et refuser
  s'ils diffèrent.
- **La clé** : une clé personnelle `universe:publish` sur la PROD, rangée sur un PC, permet à qui la vole de publier sur le
  vrai jeu. Il faut limiter l'adresse IP, mettre une date d'expiration et la garder hors du dépôt.
- **Le propriétaire** : la publication se fait au nom de la personne qui a créé la clé, pas du groupe. Le jeu reste au
  groupe, mais l'historique montre ce compte.

### Ce que fait Cantin

Un double-clic sur un raccourci, ou une phrase à Claude. Environ 2 minutes d'attente.

### Mise en place

1 à 2 jours : la clé, le script Lune (téléchargement, nettoyage, contrôle des sources, publication, attente, redémarrage), des
essais sur une place jetable, puis les trois inconnues. Il faut installer Lune (avec l'accord de Cantin).

## 4. Piste 3 : un plugin Studio « Publier la PROD »

**Faisable seul : non.**

- Un plugin ne peut pas lancer « Publier sur Roblox sous… ». Aucune API ne le permet.
- `AssetService:SavePlaceAsync` sert seulement en jeu, sur une place créée par `CreatePlaceAsync`. Un rapport de 2026 la dit
  aussi en échec au-delà d'environ 8 Mo. Elle n'est pas utilisable ici.
- `SerializationService:SerializeInstancesAsync` (plugins et Open Cloud) produit du `.rbxm`. Elle refuse les services : elle
  ne peut pas copier une place entière (réglages de Lighting, Workspace…).
- Un plugin qui retire les dossiers de travail dans la session Team Create les supprime pour tout le monde. C'est interdit :
  le travail de Clément serait perdu.

Ce qu'un plugin peut faire :
- (a) afficher les vérifications de `prod-check` en lecture seule dans la session DEV, avant le « Publier sous » de Cantin ;
- (b) servir de bouton à la piste 2, en appelant un petit serveur local (un plugin a le droit d'appeler `localhost` après
  accord).

C'est un confort, pas une solution. Le plugin « V1 candidate » n'a pas pu être installé par Claude (refusé par le mode
auto) : même obstacle ici.

## 5. Redémarrer les serveurs

- **Creator Hub** : le jeu PROD > menu « … » > Restart servers for updates (ou la page Server Management). 3 clics.
- **Par Claude** : l'appel `restartServers` ci-dessus, avec `open_cloud_invoke` du MCP Studio, comme pour les produits le
  11/12. Il faut cocher le droit `universe:write` sur la PROD dans l'assistant de Studio. **À vérifier** : le 11/12,
  `game-pass:write` n'était pas coché, il faudra regarder si `universe:write` est proposé.
- La règle reste la même : ne jamais publier pendant une soirée chargée sans redémarrer juste après.

## 6. Piste 4 : ranger autrement

**Faisable : oui, en partie.** Ça ne remplace pas la piste 1.

- Déplacer la vitrine (`_SHOWROOM_CLEMENT`), les prototypes (`_PROTO_*`, `_PREVIEW_*`) et les essais d'effets dans le LAB
  (atelier de Clément, univers 10779757060), ou dans une 2e place de l'univers DEV (même Team Create).
- Les modèles partagés entre les places passent en **packages**.
- Les sauvegardes de la map (`ServerStorage/MapBackups`) vont dans l'historique des versions de Roblox ou dans le LAB.
- Supprimer pour de bon les packs piégés (C5) et `GuiAnimatorPlugin` s'il ne sert plus.
- Gain : fichier PROD bien plus léger, presque plus rien à nettoyer.
- Limite : Clément créera toujours de nouveaux dossiers « _ » dans le DEV (`_INBOX_CLEMENT` est sa zone de dépôt). Le
  nettoyage au démarrage reste le filet de sécurité.
- **Demande une décision de Clément**, par le Chef de projet : c'est son espace de travail. Environ 1 à 2 heures pour
  déplacer, puis une habitude à prendre.

## 7. Comparaison

| Piste | Faisable | Gestes de Cantin pour publier | Clé d'API | Risque principal | Mise en place |
| --- | --- | --- | --- | --- | --- |
| 1. Nettoyage au démarrage + « Publier sous » | Oui | 4 clics + redémarrage (3 clics ou une phrase) | Aucune (option `universe:write` pour le redémarrage) | Script piégé actif dans un dossier « _ » du Workspace : neutralisé par C5 et la règle rouge | ½ journée + 1 essai |
| 2. Open Cloud + Lune | Oui, 3 inconnues | 1 double-clic | Personnelle, `legacy-asset:manage` + `universe:publish` + `universe:write` | Clé qui publie sur la PROD ; droits de groupe ; unions et SurfaceAppearance ; code en retard | 1 à 2 jours, plus les essais |
| 3. Plugin seul | Non | – | – | – | – (bouton de confort pour 1 ou 2) |
| 4. Ranger autrement | En partie | Ne supprime pas le nettoyage | Aucune | Dépend des habitudes de Clément | 1 à 2 h + accord de Clément |

## 8. Recommandation et plan pas à pas

**Recommandation : piste 1, avec la piste 4 en complément au fil de l'eau. La piste 2 seulement si Cantin veut un jour
publier sans ouvrir Studio.**

1. **Décision C5 (Cantin et Clément)** : supprimer du DEV `_BENCH_AURAS`, `_BENCH_AURAS_STAGE` et `_BENCH_PACKS_CLEMENT`.
   Sans ça, on ne fait pas la piste 1.
2. **Code (Ironix, liaison L-xxx, interrupteur `ProdBootCleanup`, X = XDev = true)** :
   - sortir les règles de nettoyage de `prod-check.luau` dans un module de `Shared`, lu par le script et par le serveur ;
   - l'appeler en première ligne de `Server/Main`, actif seulement si `game.GameId` est celui de la PROD ;
   - ligne de bilan dans la sortie ;
   - vérifications en lecture seule de `prod-check`, en alerte aux admins ;
   - banc hors Studio.
3. **ContractChecker (DEV)** :
   - rouge pour tout `Script` actif côté serveur sous un dossier « _ » du Workspace ;
   - rouge pour une source avec `require(<numéro>)`, `loadstring` ou `getfenv` hors des dossiers de code ;
   - orange pour un dossier de travail sans « _ ».
4. **`prod-check.luau`** : `LaunchProfile` passe de rouge à information. Le script reste utile pour un contrôle manuel.
5. **Essai à blanc** :
   - Cantin crée une place jetable et privée dans le groupe ;
   - depuis le DEV, il fait « Publier sous » vers cette place ;
   - il la rejoint et regarde le bilan dans la console (F9). Dans l'explorateur du client, plus aucun dossier « _ » ;
   - aucune ligne rouge, et la boucle de jeu marche.
6. **Première vraie publication** :
   - Claude vérifie : `git status` propre sur `main`, aucune ligne rouge au dernier Play ;
   - Clément est prévenu ;
   - Cantin fait « Publier sous > PROD », puis redémarre les serveurs ;
   - en cas de souci : Creator Hub > historique des versions > restaurer.
7. **Docs** :
   - remplacer les étapes 5 et 6 de `publication-prod.md` (section 3) et la procédure de la section 0 de la passation ;
   - noter la décision dans le journal du doc partagé (section 15).
8. **Option** : faire cocher `universe:write` sur la PROD dans l'assistant de Studio. Claude pourra alors redémarrer les
   serveurs sur demande.
9. **Plus tard (piste 4)** : proposer à Clément de déplacer la vitrine et les sauvegardes vers le LAB, pour alléger la PROD.

## Sources

- Guide Place Publishing (PATCH Assets, clé personnelle obligatoire, unions et SurfaceAppearance) : https://create.roblox.com/docs/cloud/guides/usage-place-publishing
- Référence Assets (droits, limites d'appels, Asset Delivery `legacy-asset:manage`) : https://create.roblox.com/docs/en-us/cloud/reference/features/assets.md
- Ancienne route universes/v1 (versionType) : https://create.roblox.com/docs/ko-kr/reference/cloud/universes-api/v1
- Asset Delivery (routes, avertissements) : https://create.roblox.com/docs/cloud/reference/domains/assetdelivery.md
- Droits manquants pour un membre de groupe (409) : https://devforum.roblox.com/t/api-endpoint-refusing-access-to-some-users-in-group/3590504
- Droit `legacy-asset:manage` non documenté (corrigé) : https://devforum.roblox.com/t/asset-delivery-endpoint-scope-requirements-are-undocumented/4333732
- Redémarrage des serveurs (référence Universe, `restartServers`) : https://create.roblox.com/docs/en-us/cloud/reference/Universe
- Annonce de l'API Universes (même effet que le bouton) : https://devforum.roblox.com/t/open-cloud-universes-api/2865540
- Demande d'un délai au redémarrage : https://devforum.roblox.com/t/opencloud-api-restartuniverseservers-feature-request/4225856
- Limite de 100 Mo : https://create.roblox.com/docs/projects/place-files
- « Publier sous » et Team Create (staff, 2024) : https://devforum.roblox.com/t/new-publish-to-roblox-as-behavior-reverts-changes/2849226
- Publication d'univers à univers depuis Team Create, corrigée le 01/04/2026 : https://devforum.roblox.com/t/unable-to-publish-one-universe-to-another-universe/4525352
- Bugs de 2023, corrigés : https://devforum.roblox.com/t/publishing-to-a-different-place-file-publishes-to-the-current-place-file-instead/2500679 et https://devforum.roblox.com/t/publishing-to-roblox-after-publishing-to-roblox-as-fails/2508826
- Cible en Team Create qui échoue sans message : https://devforum.roblox.com/t/publishing-to-a-team-create-place-from-another-place-will-always-silently-fail-to-publish/609734
- SerializationService (pas de services) : https://create.roblox.com/docs/reference/engine/classes/SerializationService.md
- SavePlaceAsync, plus de 8 Mo : https://devforum.roblox.com/t/assetservicesaveplaceasync-fails-with-form-data-is-null-if-the-place-exceeds-8-mib/4859850
- Lune, lire et écrire une place : https://lune-org.github.io/docs/api-reference/roblox et https://lune-org.github.io/docs/roblox/3-remodel-migration
- Script Sync et Team Create : https://create.roblox.com/docs/scripting/sync
- Exécution Luau par Open Cloud (rien n'est enregistré dans la place) : https://devforum.roblox.com/t/beta-open-cloud-engine-api-for-executing-luau/3172185
