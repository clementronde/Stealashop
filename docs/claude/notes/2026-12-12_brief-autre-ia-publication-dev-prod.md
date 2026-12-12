# Brief pour une autre IA : publier le DEV en PROD proprement (Roblox Studio)

Écrit le 12/12/2026 pour Cantin, qui le donne tel quel à une autre IA. Ce document est autonome : tout ce qu'il faut
savoir est dedans. Les chiffres ont été mesurés le 12/12 dans la place DEV.

---

## 1. Ce qu'on te demande

Propose **la meilleure façon de publier ce qu'il y a dans notre place DEV vers notre place PROD**, rapidement et sans
risque, chaque fois qu'on le décide (une mise à jour par semaine environ, parfois un correctif urgent).

Ce que veut Cantin (celui qui publie) :
- publier **ce qu'il voit dans le DEV, à l'identique** (même map, mêmes modèles, même UI, même code) ;
- **sans** passer par une copie locale à nettoyer à la main à chaque fois (c'est la méthode actuelle, voir § 5) ;
- avec le moins de gestes possible, idéalement depuis Studio déjà ouvert sur le DEV ;
- sans rien perdre du travail en cours de l'artiste (Clément), qui vit dans la même place DEV.

**Une solution a déjà été proposée et Cantin n'en veut pas pour l'instant** : un script serveur qui, au démarrage de
chaque serveur PROD, détruit les dossiers de travail (§ 7, piste 1). Il cherche **une autre solution**. Tu peux la
critiquer, la combiner avec autre chose ou proposer tout à fait autre chose.

**Ce qu'on attend en retour** (format au § 10) : 2 ou 3 solutions classées, chacune avec ses étapes exactes, ce qu'il
faut mettre en place une fois, ce que Cantin fait à chaque publication, les risques et comment les éviter, et ce qui
reste à vérifier par un essai. Dis clairement ce que tu sais avec certitude (doc officielle Roblox, avec lien) et ce que
tu supposes.

---

## 2. Le jeu et l'équipe

- **Steal a Shop** : jeu Roblox (braquage de magasins, 6 joueurs par serveur), sorti en PROD le 11/12/2026.
- Tout appartient à un **groupe Roblox** (le studio) : le jeu, ses places, ses modèles, animations et sons.
  - Clément est propriétaire du groupe. Il fait les modèles 3D, la map, l'UI et les animations.
  - Ironix (Cantin) a un rôle « Dev » dans le groupe. Il fait le code et publie.
  - **On publie toujours au nom du groupe, jamais sur un compte perso** : une animation d'un compte perso ne se charge pas
    dans un jeu du groupe.
- Un assistant IA (Claude) travaille avec chacun. Il peut lancer du Luau dans Studio (comme la barre de commande),
  lire l'arbre de la place et appeler certaines API Open Cloud avec les droits que Studio lui donne.

---

## 3. Les jeux (univers) et les places

| Nom | Rôle | GameId (univers) | PlaceId |
| --- | --- | --- | --- |
| **PROD** « Steal a Shop » | Le vrai jeu, public depuis le 11/12 | 10774998269 | 121215476173365 |
| **DEV** « Voler un magasin [DEV] » | Le jeu de travail. **Source de toute publication** | 10774974820 | 131580149465482 |
| TEST « Steal a shop [TEST] » | Copie du DEV pour les testeurs | 10778712931 | 94785952318518 |
| LAB | Atelier de l'artiste (animations, effets) | 10779757060 | 97573431489081 |

Chaque univers n'a qu'**une seule place**. Les gamepasses et les produits développeur sont propres à chaque univers :
DEV et PROD ont chacun les leurs, avec des Id différents.

---

## 4. Comment la place DEV est organisée

### 4.1 Deux personnes dedans en même temps

- La place DEV est en **Team Create**. Clément y travaille souvent en direct pendant que Cantin teste.
- Le **code** arrive dans Studio par **Script Sync**, depuis le disque du PC de Cantin (un dépôt git). Quatre dossiers
  de Studio sont le miroir du disque :
  - `ServerScriptService/Server` ;
  - `StarterPlayerScripts/Client` ;
  - `ReplicatedStorage/Shared` ;
  - `ReplicatedFirst/First`.

  Modifier un fichier sur le disque modifie Studio, et inversement. **Le code publié est donc celui du disque de Cantin
  au moment de la publication**, fichiers pas encore commités compris.
- Tout le reste (map, modèles, UI, animations, éclairage) est fait à la main par Clément dans Studio.

### 4.2 Taille de la place DEV (mesurée le 12/12, nombre d'objets)

| Endroit | Objets | Envoyé aux joueurs ? |
| --- | --- | --- |
| Workspace | 51 139 (dont `Map` 50 956) | Oui |
| ReplicatedStorage | 22 030 (dont `Assets` 21 785, `Shared` 209, `GuiAnimatorPlugin` 33) | Oui |
| StarterGui | 11 044 (toute l'UI) | Oui |
| **ServerStorage** | **1 116 994** | **Non** (serveur seulement) |
| ServerScriptService | 132 | Non |
| StarterPlayer | 174 | Oui (scripts client) |

Le détail de ServerStorage :

| Dossier de ServerStorage | Objets | Rôle |
| --- | --- | --- |
| `MapBackups` | **845 968** | Sauvegardes de la map faites avant les gros changements. Inutiles en PROD |
| `RBX_ANIMSAVES` | 65 437 | Brouillons d'animation de Studio. **À garder** (ne jamais supprimer) |
| `Assets` | 71 809 | Modèles lus par le code côté serveur. **Nécessaire au jeu** |
| `_RANGE_2026-11-26`, `_ANCIENNES_ZONES`, `_PROTOS_HORS_MAP`, `_PROTO_GABARIT`, `_PREVIEW_OBJETS`, `_UI_RETIREE`, `_ARBRES_REMPLACES`, `_GREYBOX_REMPLACE`, `_HUB_RETIRE` | environ 128 000 au total | Dossiers de travail et anciennes versions de Clément. Inutiles en PROD |
| `Previews` | 9 931 | À vérifier (aperçus) |
| `AnimRigs` | 924 | Mannequins d'animation. **À garder** |
| `PLOT_Treadmill_Casino_import` | 69 | Import en attente |

Dans le Workspace, il y a aussi `_INBOX_CLEMENT` (116 objets), la zone où l'artiste dépose ses livraisons.

Autres restes en ce moment : un attribut `LaunchProfile` sur ServerScriptService (réglage de test, sans effet en PROD :
le code l'ignore hors du DEV), et `ReplicatedStorage/GuiAnimatorPlugin` (restes d'un plugin).

**En résumé** : sur environ 1,2 million d'objets, il y en a environ **975 000 qui n'ont rien à faire en PROD**, presque
tous dans ServerStorage, donc jamais envoyés aux joueurs. Ils ne font que grossir le fichier de la place.

### 4.3 Règles de rangement déjà en place

- **Tout dossier de travail commence par « _ »** (`_INBOX_CLEMENT`, `_PROTO_*`, `_PREVIEW_*`…). Le code du jeu **ignore
  déjà** tout ce qui commence par « _ » : le jeu tourne normalement avec ces dossiers présents. Les retirer ne sert donc
  pas au fonctionnement : ça sert au poids du fichier, au temps de chargement, et à ne jamais publier un script douteux.
- Le code retrouve les objets par **tags** (CollectionService) et par **noms convenus**, jamais par chemin.
- **Interdit** : supprimer ou déplacer le travail de Clément dans la session Team Create du DEV sans son accord. Une
  suppression dans la session Team Create est faite pour tout le monde.
- Déjà réglé : des packs du Creator Store piégés (`require` cachés), qui étaient rangés dans `_BENCH_*`, ont été retirés
  de la place DEV.

### 4.4 Le code distingue déjà DEV et PROD

- Le code lit `game.GameId` pour savoir s'il tourne dans le DEV, le TEST ou la PROD : Id des gamepasses, achats coupés
  sur TEST, etc.
- Les fonctions du jeu passent par des interrupteurs (`Config/Features`), rallumables sans republier (ConfigService de
  Roblox, clés `Feature_<Nom>`). Depuis le 11/12, la règle est « DEV = PROD » : ce qui est allumé dans le DEV l'est
  aussi en PROD.
- Il n'y a donc **rien à modifier dans le code** au moment de publier : la même place marche dans les deux univers.

---

## 5. Comment on publie aujourd'hui (méthode à remplacer)

Méthode utilisée le 11/12 pour la sortie :
1. Play de contrôle dans le DEV. Un vérificateur interne (le ContractChecker) ne doit afficher aucune ligne rouge.
2. Dans Studio : **Fichier > Enregistrer dans un fichier** (copie locale `.rbxl`), fermer, puis ouvrir ce fichier.
3. Dans la copie, lancer le script de contrôle `tools/prod-check.luau`, d'abord en lecture, puis en mode « retirer ».
   - Il retire : les dossiers « _ » du Workspace et de ServerStorage, `MapBackups`, les imports bruts d'effets,
     `GuiAnimatorPlugin`, le contenu de TestService et les packs piégés connus.
   - Il signale : les scripts suspects (`require(<numéro>)`, `loadstring`, `getfenv`), les scripts hors des dossiers de
     code, les attributs de test, `HttpEnabled`, les Id de produits manquants ou venus du DEV, et les interrupteurs pas
     alignés.
   - Il ne retire jamais `AnimRigs`, `RBX_ANIMSAVES` ni les dossiers de code.
4. Comparer les comptes d'objets avec le DEV.
5. **Fichier > Publier sur Roblox sous… > « Steal a Shop » (groupe) > place de départ > Écraser.**
6. Creator Hub : **Restart servers for updates**.

Ce qui gêne Cantin : l'enregistrement local, l'ouverture d'un 2e Studio, le nettoyage à la main et le temps que tout
ça prend. Il veut pouvoir publier « à tout moment, rapidement ».

---

## 6. Faits Roblox déjà vérifiés (12/12, à recouper si tu as mieux)

- **« Publier sur Roblox sous… » depuis une session Team Create** garde la place source ouverte et publie vers la cible
  (réponse du staff Roblox sur le DevForum, 23/02/2024). Cette publication d'un univers vers un autre a été cassée du
  13/03 au 01/04/2026, puis corrigée. Il vaut mieux garder le Team Create **coupé** sur la place cible.
- **Limite de taille d'une place : 100 Mo.** La taille actuelle du fichier DEV n'est pas mesurée (à faire). Les
  845 000 objets de `MapBackups` pèsent sûrement lourd.
- **ServerStorage n'est jamais envoyé aux joueurs.** Il coûte du poids de fichier, du temps de chargement du serveur et
  de la mémoire serveur.
- **Un plugin Studio ne peut pas lancer « Publier sous ».** `AssetService:SavePlaceAsync` ne sert qu'en jeu, sur une
  place créée par `CreatePlaceAsync`. `SerializationService` produit du `.rbxm` et refuse les services : on ne peut pas
  copier une place entière avec.
- **Open Cloud** :
  - télécharger une place : `GET https://apis.roblox.com/asset-delivery-api/v1/assetId/{placeId}`, droit
    `legacy-asset:manage`. Selon un fil d'avril 2025, refusé (409) avec la clé d'un membre du groupe qui n'en est pas
    le propriétaire ;
  - publier un fichier de place : `PATCH https://apis.roblox.com/assets/v1/assets/{placeId}`, ou l'ancienne route
    `POST /universes/v1/{universeId}/places/{placeId}/versions?versionType=Published`. Droit `universe:publish`. **Une
    clé de groupe ne peut pas recevoir ce droit** : il faut une clé personnelle. Le guide dit que l'API « ne met pas à
    jour » les unions (`PartOperation`), `SurfaceAppearance`, `EditableImage`, `EditableMesh` et `BaseWrap` ;
  - redémarrer les serveurs : `POST https://apis.roblox.com/cloud/v2/universes/{universeId}:restartServers`, droit
    `universe:write`.
- Lune (outil en ligne de commande, successeur de Remodel) sait lire et réécrire un `.rbxl` hors de Studio
  (`roblox.deserializePlace` / `serializePlace`). Il passe par rbx-dom : une propriété très récente peut se perdre.
- L'historique des versions de la PROD (Creator Hub) permet de **revenir à la version précédente** en cas de souci.

---

## 7. Solutions déjà étudiées (à ne pas reproposer telles quelles sans dire ce que tu changes)

1. **Nettoyage au démarrage des serveurs PROD**, avec « Publier sous » depuis le DEV. Le fichier PROD garde tout ; chaque
   serveur PROD détruit les dossiers de travail au démarrage. Environ 7 clics à chaque publication.
   **Refusée par Cantin pour l'instant.**
   - Limites : le fichier publié reste énorme (1,2 million d'objets) ; un script d'un dossier de travail du Workspace
     pourrait démarrer avant le nettoyage ; c'est du code qui agit sur la PROD à chaque démarrage.
2. **Tout par Open Cloud + Lune, hors de Studio** : télécharger le DEV, nettoyer le fichier, publier sur la PROD,
   redémarrer. Un double-clic. Trois inconnues :
   - le droit de téléchargement pour un membre du groupe qui n'est pas propriétaire ;
   - la perte de propriétés avec rbx-dom ;
   - les unions et `SurfaceAppearance` non mis à jour par l'API.

   Il faut aussi une clé personnelle très puissante sur la PROD.
3. **Plugin Studio « Publier la PROD »** : impossible seul (voir § 6). Au mieux, un bouton de confort qui lance des
   vérifications.
4. **Ranger autrement** : sortir les sauvegardes et les dossiers de travail de la place DEV, vers le LAB, une 2e place
   de l'univers DEV, l'historique des versions ou des packages. Le DEV deviendrait presque propre en permanence, et
   « Publier sous » suffirait. Limites :
   - il faut l'accord de Clément (c'est son espace de travail) ;
   - de nouveaux dossiers « _ » réapparaîtront toujours.

Pistes **pas encore creusées**, que tu peux explorer :
- une **2e place dans l'univers DEV** (« atelier ») qui garde tout le brouillon, la place de départ du DEV ne gardant
  que le jeu propre ;
- les **packages** Roblox pour la map et les modèles, partagés entre DEV et PROD (mise à jour auto des packages) ;
- la **publication dans l'autre sens** : une place « PROD-candidate » propre, alimentée par packages ou par copie
  ciblée, que Cantin publie ;
- tout outil ou plugin connu de la communauté Roblox qui fait déjà « publier une copie nettoyée » ;
- la fonction **Drafts** et le mode de collaboration de Studio, s'ils changent quelque chose ;
- ce que font les gros studios Roblox (environnements DEV, STAGING, PROD ; Rojo pour tout ; CI qui publie par Open
  Cloud…).

---

## 8. Contraintes à respecter

- **Ne jamais perdre le travail de Clément.** Rien ne se supprime dans la session Team Create du DEV sans son accord.
  `AnimRigs` et `RBX_ANIMSAVES` ne se suppriment jamais.
- **Publier au nom du groupe**, sur la place PROD 121215476173365.
- **Le code publié doit être celui de git `main`, poussé et propre.** Le code arrive par Script Sync depuis le disque de
  Cantin.
- Aucun script ne doit traîner hors des dossiers de code, sauf de petits scripts d'effet visuel nommés `FX_<Nom>`. Aucun
  `require(<numéro>)`, `loadstring` ni `getfenv` hors des dossiers de code.
- Le jeu est en ligne et public : une publication ratée touche de vrais joueurs. Il faut un retour arrière simple.
- La PROD ne doit **pas** être en Team Create.
- Cantin n'est pas développeur Roblox expert : les gestes doivent être simples et décrits clic par clic.
- Pas de clé d'API personnelle très puissante rangée sur un PC sans protection, ou alors avec ses protections
  (adresse IP, expiration).
- Une publication par semaine environ, plus des correctifs urgents ; l'artiste continue de travailler dans le DEV
  pendant ce temps.

---

## 9. Questions précises auxquelles on aimerait une réponse

1. Existe-t-il une façon officielle ou éprouvée de publier vers une autre place **une copie filtrée** de la place
   ouverte, sans copie locale ?
2. Les packages Roblox conviennent-ils pour une map de 50 000 objets et une UI de 11 000 objets ? Mises à jour
   automatiques, droits du groupe, pièges connus ?
3. Une 2e place dans l'univers DEV pour l'atelier : comment l'organiser pour que l'artiste y travaille aussi
   facilement qu'aujourd'hui ?
4. Comment mesurer simplement la taille du fichier de la place DEV, et à partir de quelle taille ça devient un problème
   (chargement du serveur, limite de 100 Mo) ?
5. Peut-on vider `ServerStorage/MapBackups` (846 000 objets) sans perte en s'appuyant sur l'historique des versions de
   Roblox ? Cet historique garde-t-il les versions assez longtemps et permet-il de récupérer un seul modèle ?
6. Si l'on garde Open Cloud : le téléchargement d'une place du groupe par un membre non propriétaire est-il toujours
   bloqué en 2026 ? Les unions et `SurfaceAppearance` passent-ils vraiment mal ?

---

## 10. Format de ta réponse

1. **En bref** (5 lignes) : la solution que tu recommandes et pourquoi.
2. **Pour chaque solution (2 ou 3 au plus)** :
   - le principe ;
   - la mise en place, une seule fois, étape par étape, avec qui le fait (Cantin, Clément, ou l'assistant IA qui peut
     lancer du Luau dans Studio et appeler Open Cloud) ;
   - les gestes de Cantin à chaque publication, clic par clic ;
   - les risques, et la parade à chacun ;
   - le retour arrière en cas de souci ;
   - ce qui reste à prouver par un essai sur une place jetable.
3. **Tableau comparatif** : nombre de gestes, temps, risque, mise en place, besoin d'une clé d'API, impact sur le
   travail de Clément.
4. **Sources** : liens vers la doc Roblox ou le DevForum pour chaque fait important. Signale ce qui est supposé.
