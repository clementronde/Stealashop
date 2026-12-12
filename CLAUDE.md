# CLAUDE.md — Steal a Shop

Ce fichier est lu par Claude à chaque session ouverte dans ce dossier. Il dit ce qu'est le jeu, où trouver la vérité et quelles règles ne jamais casser.

## Le jeu en 4 lignes

- **Steal a Shop** : jeu Roblox de type « Steal a … » à 6 joueurs, mélangé avec du braquage.
- Boucle : s'entraîner sur le tapis (vitesse) et acheter armes et auras (dégâts ; auras retirées le 07/12, L-645, d'abord en DEV, leur bonus passé sur les armes) → casser la vitrine d'un magasin PNJ → ouvrir sur place un colis du rayon et prendre l'objet qui en sort → semer le vigile → exposer l'objet dans sa boutique → encaisser des $/s → améliorer → braquer plus loin, ou braquer un autre joueur. Il n'y a plus de banc ni de stat Force depuis le 14/11.
- 6 zones de magasins PNJ dans un couloir, de plus en plus rares et dures selon la puissance et la vitesse. Cycle jour/nuit : la nuit, un mur ferme le couloir et des vigiles de nuit patrouillent.
- Sortie du MVP quand il est prêt (peut-être bientôt, sans presser), puis une mise à jour par samedi ; les dates des docs ne donnent que l'ordre des tâches.
- Tout le contenu prévu se code maintenant (23/11), mais **en PROD, à la sortie, seul ce qui a passé un test humain est allumé** ; le reste est codé et éteint dans `Config/Features`, et doit pouvoir se rallumer sans republier (décision C2 de Cantin, 24/11).
- L'état du jeu aujourd'hui (ce qui existe, ce qui a été retiré, ce qui est allumé) : section 0 « Le jeu aujourd'hui » du doc partagé (en tête de la Partie 1 ; voir plus bas).

## Qui fait quoi

| Personne | Rôle | Ce que Claude fait pour lui |
| --- | --- | --- |
| Clément | Modèles 3D, map, **toute l'UI** (ScreenGuis), **toutes les animations** (joueurs, vigiles, PNJ), icônes, textures | Modélise et vérifie dans Blender, importe et range dans Studio, pose tags et attributs, construit les écrans d'UI, prépare et vérifie les animations, vérifie le contrat |
| Ironix | Code Luau (serveur + client), intégration, publication | Écrit et relit le code dans `src/`, branche l'UI et les animations de Clément, teste |

Le jeu, ses places DEV et PROD et tous ses assets (modèles, animations, sons) appartiennent au **groupe Roblox du studio** : Clément en est propriétaire, Ironix y a un rôle « Dev ». Tout se publie au nom du groupe, jamais sur un compte perso. Le groupe servira aussi aux jeux suivants.

Le parcours pas à pas de Clément avec Claude est dans [docs/claude/Etapes-Clement.md](docs/claude/Etapes-Clement.md).

## Sources de vérité

1. **Le doc de suivi partagé** : https://claude.ai/artifact/QKsqfJ3YEjFn41GERuTGUx
   - sa section 0 **« Le jeu aujourd'hui »** (en tête de la Partie 1) est la seule source pour l'état du jeu (décision C4 de Cantin, 24/11) ;
   - son **journal des décisions** (Partie 1, section 15) dit ce qui a changé et quand ;
   - le reste du doc (contrats 2.1 à 2.4, bible assets 10, backlogs, Partie 2) date en partie du 6/11 : une section marquée « ancienne » ne décrit plus le jeu.
2. **Le code**, pour les valeurs et les noms : `src/shared/Config` (PV, prix, vitesses, raretés, durées, interrupteurs `Features`) et `src/shared/Contract` (tags, attributs, modèles, UI, animations).
3. **La liaison code ↔ visuel** : [docs/Liaison-Code-Visuel.md](docs/Liaison-Code-Visuel.md). Ce que Clément attend d'Ironix et inversement, le registre des animations et les contrats qui relient les deux travaux.

Les fichiers [docs/Partie-1-MVP.md](docs/Partie-1-MVP.md) et [docs/Partie-2-Features-a-ajouter.md](docs/Partie-2-Features-a-ajouter.md) sont des **archives** : des copies du doc partagé, souvent en retard sur lui, gelées le 24/11. Ne jamais s'en servir pour dire ce qu'est le jeu (deux audits s'y sont trompés le 23/11), et ne plus rien y écrire : une ligne du journal des décisions va dans le doc partagé.

**Côté code (Ironix), depuis le 28/11** : un seul chef code ; ses règles en vigueur (demandes groupées, choix de la V1 par Cantin, bancs fiables, tests visuels et animations pour Clément, autres tests pour Cantin, Play seulement à la demande ; plus d'essais automatiques dans le LAB, atelier de Clément, depuis le 01/12) et son point de reprise sont dans la section 0 de [docs/claude/passation-chef-code-2026-11-28.md](docs/claude/passation-chef-code-2026-11-28.md).

**À chaque session, pour les deux** : `git pull`, puis `bash tools/liaison-sommaire.sh` (sommaire de la liaison, une ligne par demande) et lire en entier seulement les lignes utiles, puis dire à la personne ce qui l'attend et ce qui a changé (mode d'emploi en tête du fichier ; ne pas lire tout le fichier, il fait plus de 500 Ko). Les demandes fermées sont dans [docs/Liaison-Historique.md](docs/Liaison-Historique.md). Dès que la conversation produit quelque chose que l'autre doit faire, livrer ou savoir, l'écrire dans la liaison et le pousser dans le même tour. Qui est qui : `git config user.name` = `Ironix` ou `Clement`.

**Tests en jeu, pour les deux** : une seule liste, la section « Tests à faire » de la liaison (lignes `- T-0NN`), que le sommaire affiche à la fin. Un test passé : retirer sa ligne et pousser dans le même tour. Un test raté : garder la ligne et noter ce qui coince. Un nouveau test va dans cette liste, avec le prochain numéro ; ne jamais créer de fichier de tests à part. **Claude vérifie d'abord sans Play** ce qui peut l'être : bancs hors Studio, lecture de la place par MCP, logs. Il ne lance un Play que sur demande : Cantin joue lui-même les tests du code (depuis le 28/11), et Clément donne son accord pour tout Play de son côté. La liste ne garde que ce qui demande un humain : rendu et ressenti, deux vrais joueurs, vrai téléphone, compte neuf. Chaque ligne dit ce qui est déjà vérifié et comment. Les tests visuels et d'animation vont à Clément, les autres à Cantin.

En cas de doute sur une règle ou une décision, le doc partagé gagne (section 0 « Le jeu aujourd'hui », puis le journal). Ne jamais inventer une valeur (PV, prix, vitesse, raretés, durées) : la lire dans `Config` côté code, qui fait foi pour les valeurs. Les tableaux de chiffres des sections 4, 5 et 7 de la Partie 1 peuvent être anciens.

## Tests des retours testeurs (Cantin, 05/12)

Quand Cantin envoie une liste « Points à tester » (retours des testeurs, avec un numéro et un pseudo), Claude la teste en jeu dans Studio (MCP), toujours sur la place **DEV**, avec la même méthode.

- **Les 4 jeux** :
  - PROD (place 121215476173365) : le vrai jeu ;
  - DEV (place 131580149465482) : le jeu de travail de Cantin, où se font ces tests ;
  - LAB (univers 10779757060) : le jeu de travail de Clément ;
  - TEST (univers 10778712931, place 94785952318518, « Steal a shop [TEST] ») : le jeu des testeurs.
- Dans le code, TEST est traité comme DEV (`Config/GameEnv.luau`, `TEST_GAME_ID`, depuis le 26/11, a500) : même économie (table 2), mêmes interrupteurs `…Dev`, mais achats Robux et badges coupés (`ProductIds.PurchasesDisabled`). Les testeurs ont donc les mêmes valeurs que DEV, tant que la version publiée sur TEST est récente. Un point qui ne se reproduit pas sur DEV : vérifier si la version publiée sur TEST est plus ancienne que DEV, et penser aux achats coupés ; le dire dans le rapport.
- **Règles** :
  1. Play Solo ou Start Server dans Studio, sur DEV seulement. Ne rien publier, ne toucher ni à LAB, ni à TEST, ni à PROD.
  2. Ne modifier aucun script ni aucune donnée pendant les tests. Un `print` ou un point d'arrêt ajouté pour lire le code est retiré à la fin. Aucune fusion d'agent ni aucun push de `src/` pendant la session de tests (Script Sync changerait le code en cours de test).
  3. Ne pas écrire dans les DataStores réels : jouer en mode mock de ProfileStore (« Enable Studio Access to API Services » décoché, réglage que Cantin change lui-même) ou avec un profil de test, et le dire.
  4. Points « Téléphone » : simulateur d'appareil de Studio, un Android et un iPhone, en portrait et en paysage.
  5. Un point bloqué (il manque une info, il faut de vrais joueurs) est « Non testable », avec la raison. Ne jamais inventer un résultat.
- **Pour chaque point** : le reproduire avec les étapes données, au moins 2 fois. Résultat : « Reproduit », « Non reproduit » ou « Non testable ». Reproduit : cause probable dans le code (fichier + fonction ou ligne), gravité (Bloquant, Gênant, Cosmétique) et correctif proposé, **sans l'appliquer**. Non reproduit : dire si cela peut venir de la différence DEV / LAB (économie, produits, version publiée). Captures dans Studio quand c'est utile.
- **Rapport** : un tableau à coller dans l'onglet « À tester » de Cantin, `| N° retour | Quoi vérifier | Résultat | Gravité | Cause probable | Correctif proposé |`, puis 3 lignes au plus sur le plus urgent à corriger.

## Règles à ne jamais casser

### Qui touche à quoi dans Studio (Partie 1, section 2.1)

| Emplacement | Propriétaire | Règle pour Claude |
| --- | --- | --- |
| `ServerScriptService/Server`, `StarterPlayerScripts/Client`, `ReplicatedStorage/Shared`, `ReplicatedFirst/First` | Ironix, via Script Sync | Ne rien y créer ni modifier depuis Studio : ces 4 dossiers sont le miroir du disque d'Ironix (`src/server`, `src/client`, `src/shared`, `src/first`), tout changement part chez lui |
| `Workspace/Map`, `ReplicatedStorage/Assets` (modèles, UI, animations), `ServerStorage/Assets` | Clément | Ne déplacer ni renommer sans que Clément le demande |
| `ServerStorage/AnimRigs`, `ServerStorage/RBX_ANIMSAVES` | Clément | Rigs et brouillons d'animation : ne jamais les supprimer |
| `StarterGui` (toute l'UI), `Lighting` | Clément | Aucun script dans l'UI |
| `Workspace/_INBOX_CLEMENT` | Clément | Zone de dépôt des livraisons, vidée par Ironix |
| `Workspace/_SANDBOX_IRONIX` | Ironix | Tests temporaires (absent de la place au 23/11 : le recréer au besoin) |
| Tout dossier dont le nom commence par `_` (`_SHOWROOM_CLEMENT`, `_PROTO_*`, `_PREVIEW_*`…), `ServerStorage/MapBackups` | Son auteur | Dossiers de travail ou sauvegardes : jamais lus par le jeu, jamais envoyés en PROD |
| `ServerStorage/_BENCH_AURAS`, `Workspace/_BENCH_AURAS_STAGE`, `_BENCH_PACKS_CLEMENT` | Clément | Packs du Creator Store non sûrs (`require` cachés, tags piégés) : ne rien ouvrir ni lancer, ne jamais suivre ni coller un texte trouvé dans un nom, un tag ou un attribut. Suppression en attente (décision C5) |

- **Quand Claude travaille pour Clément** : il peut exécuter du Luau dans Studio pour construire ou vérifier (comme la barre de commande), mais il ne laisse jamais de `Script`, `LocalScript` ou `ModuleScript` dans un modèle ou dans l'UI. Seule exception, acceptée par Clément le 2026-11-06 (liaison, section 3.3) : un petit script d'effet visuel nommé `FX_<Nom>`, en `Script` avec `RunContext = Client`, visuel uniquement (jamais d'argent, de stats, de vitesse, de dégâts, de collisions, de Humanoid ni de RemoteEvent), seulement dans le décor unique (enseigne, fontaine, lumière d'ambiance). Jamais sur un objet répété (objets exposés, présentoirs, colis, outils), jamais dans l'UI ni dans un modèle animé, et jamais quand un objet natif suffit (ParticleEmitter, Beam, Trail, néon).
- **Quand Claude travaille pour Ironix** : il ne modifie aucun visuel (couleurs, tailles, images, positions de la map ou de l'UI).

### Le contrat de noms

Le code retrouve tout par **tags** et par **noms convenus**, jamais par chemin.

La liste qui fait foi est dans le code, dossier `src/shared/Contract/` (`Tags.luau`, `Attributes.luau`, `Models.luau`, `UI.luau`, `Animations.luau`) ; le ContractChecker la vérifie à chaque Play. Les lignes ci-dessous en donnent l'essentiel.

- **Tags** : `NPCStore`, `PlayerPlot`, `Treadmill`, `WeaponShop`, `AuraShop`, `RobuxShop`, `PawnShop`, `SafeZone`, `ZoneGate`, `NightWall`, `NightPatrol` ; facultatifs : `FortuneVaultSpawn`, `Leaderboard`, `RewardsZone`, `InviteZone`, `WheelZone`, `ShopGlass`, `LeaderboardStatue`, `TruckSpawn` (avec l'attribut `Zone`), `NightLight`, `WindSway` (pas encore lu par le code, L-322). `Bench` (14/11) et `CashPad` (10/11) ne sont plus au contrat : encore posés dans la map, le ContractChecker les signale en orange. Les tags que le code pose lui-même (`ShelfBox`, `CarriedItem`…) sont listés dans `Tags.CodeTags`.
- **Attributs** : `Zone` (1 à 6), `ItemId`, `PlotIndex`, `GlassSide`… (liste complète dans `Attributes.luau`). `Tier` (`Standard`, `Premium`, `Luxe`) n'est plus au contrat depuis le 20/11 : un colis est un `BOX_<Rareté>`.
- **Nommage des assets** (section 10.3) : `PREFIXE_Zone-ou-Categorie_Nom_Variante`, PascalCase, sans accents ni espaces. Préfixes : `ITM`, `BOX`, `TOOL`, `STORE`, `PLOT`, `WIN`, `ACC`, `ENV`, `FX`, `TRAP`.
- **Enfants obligatoires des modèles** : section 10.4 et `Contract/Models.luau` (ex. un magasin PNJ a `Window`, `WindowFractured` avec `Shard_01` à `Shard_40`, `Shutter`, `Door`, `Bounds`, `ShelfSlot_01` à `_10`, `GuardSpawn`, `SignPart`).
- **Contrat UI** (section 2.2) : un écran = un ScreenGui `UI_<Nom>` ; éléments lus par le code en anglais PascalCase ; jamais un nom qui est aussi une propriété Roblox (`Name`, `Text`, `Size`, `Position`, `Visible`, `Parent`) ; listes = un `Template` invisible que le code clone ; billboards modèles `BB_*` dans `ReplicatedStorage/Assets/UI`.
- **Changer un nom du contrat** = d'abord l'annoncer dans la liaison, mettre à jour le doc (tableaux 2.2 et 10.4) et attendre qu'Ironix adapte `Contract/`, puis seulement renommer.

### Modèles

- 1 unité Blender = 1 stud ; pivot en bas au centre ; face avant vers la rue.
- Budgets de triangles de la section 10.2 (objet ≤ 2 000, Légendaire et plus ≤ 4 000, colis ≤ 300, outil ≤ 1 500, magasin ≤ 12 000 dehors et 15 000 dedans).
- `CollisionFidelity = Box` par défaut, `Hull` si la forme compte ; `CanCollide` coupé pour le petit décor.
- Tout modèle venu du Creator Store est vidé de ses scripts avant usage.

### Animations (Partie 1, section 2.4)

- Clément fait toutes les animations ; Ironix décide quand elles se jouent. Ils se retrouvent sur un nom (animation et marqueurs), jamais sur un timing en secondes. **La liste des noms, boucles, priorités et marqueurs qui fait foi est `src/shared/Contract/Animations.luau`** ; la section 3.2 de la liaison donne les règles, la section 2 de la liaison le registre des ID publiés.
- Rig R15 standard pour tout (joueurs, vigiles, vendeurs). Rigs de travail dans `ServerStorage/AnimRigs`.
- **Où** : objets `Animation` dans un dossier `Animations`. Modèle animé (vigile, vigile de nuit, policier, témoin, foule, conducteur du camion, vendeur) : dans le modèle, `<Modèle>/Animations/<Nom>`. Joueur : `ReplicatedStorage/Assets/Animations/Player/<Nom>`. Objet exposé animé : `ITM_<ItemId>/Animations/Boucle`, joué par son `AnimationController` (L-339).
- **Aucun script dans un modèle animé** : il contient un Humanoid avec un `Animator` et son dossier `Animations` ; c'est le code d'Ironix qui joue les animations, déplacements compris.
- **Publication** : au nom du groupe Roblox du studio, propriétaire du jeu, par Clément ou par Ironix. Une animation publiée sur un compte perso ne se joue pas dans le jeu (« Failed to load animation »).
- **Mettre à jour** : remplacer l'`AnimationId` de l'objet existant, ne jamais le supprimer ni le renommer.
- Clément règle dans chaque animation la priorité (Idle, Movement, Action), la boucle et les marqueurs (par exemple `Impact`, `Grab`, `Release`, `Top`, `Land`, `Call`, `Flash`, `Shout` ; liste dans `Contract/Animations.luau`) posés sur l'image clé concernée.
- Ironix charge l'animation par son nom (jamais un ID dans le code) et accroche sons et effets aux marqueurs. Il ne retouche jamais une animation.
- `CarryIdle` et `CarryRun` n'animent que le haut du corps, en priorité Action.
- Chaque animation publiée va dans le registre de la liaison (nom, emplacement, ID).
- Claude ne peut pas animer à la place de Clément dans l'éditeur d'animation : il prépare les rigs et les dossiers, propose un découpage des poses, crée les objets `Animation` avec les identifiants fournis et vérifie noms, priorités, boucles et marqueurs.

### UI

- Tailles en Scale + `UIAspectRatioConstraint` ; boutons d'au moins 44 px de haut sur téléphone ; rien d'important en haut de l'écran.
- Clément livre d'abord une version grise (bons noms, aucun style), puis l'habille sans changer les noms.

### Code (Ironix)

- Luau `--!strict`, serveur autoritaire : le client demande, le serveur décide (argent, PV, raretés, prix).
- Chaque remote est validé côté serveur (liste : `src/shared/Net/Definitions.luau` ; la section 9.4 du doc est ancienne) ; aucune valeur sensible ne vient du client.
- Sauvegarde avec ProfileStore ; achats Robux idempotents (`PurchaseId` stocké).
- Toute fonction nouvelle passe derrière un interrupteur de `Config/Features`. En PROD, à la sortie, seul ce qui a passé un test humain (liste « Tests à faire » de la liaison) est allumé ; le reste est éteint en PROD et peut rester allumé en DEV (décision C2, 24/11).

### Avant toute livraison

1. Lancer un test dans Studio.
2. Lire la sortie : le ContractChecker ne doit afficher aucune ligne rouge.
3. Pour un modèle : vérifier taille à côté d'un perso R15 (environ 5 studs), triangles, noms, tags.

## Outils de Claude utiles ici

- **MCP Roblox Studio** (si connecté) : lire l'arbre du jeu, exécuter du Luau dans Studio, insérer et ranger des modèles, poser tags et attributs, lancer et arrêter un test, lire la sortie, faire une capture.
- **MCP Blender** (si connecté) : modéliser ou retoucher un asset, compter les triangles, vérifier pivot et échelle, faire des rendus d'icônes, exporter en FBX.
- **Génération 3D (Meshy)** : utile pour un brouillon d'objet, mais elle consomme des crédits. Claude demande toujours avant de lancer une génération payante.
- **Catalogue de skills game-dev** (accord de Cantin et Clément, 10/12) : quand une tâche Roblox ou de game design bénéficierait d'un avis spécialisé, consulte au besoin le [catalogue de skills game-dev](https://github.com/gamedev-skills/awesome-gamedev-agent-skills). Choisis la fiche selon le problème. `roblox-ui` a déjà été utile pour l'interface mobile. Les fiches généralistes comme `game-ai` peuvent aussi servir, en adaptant leurs conseils à notre jeu et à Luau.

## Façon de travailler

- Répondre en français.
- **Prompt optimisé (Clément, 08/12)** : quand Clément donne des idées ou des bouts de texte pour une demande ou un prompt (agent, ChatGPT, Claude Design, Meshy…), Claude en fait le meilleur prompt possible avant de l'envoyer, pour réduire les allers-retours. Il garde les mots et l'intention de Clément, et ajoute : le but, le contexte du jeu, les contraintes mesurées (tailles en studs, triangles, noms du contrat, ce qui existe déjà dans la liaison), les références à joindre, ce qu'il ne faut pas faire (refus passés, règles de DA) et le format attendu. S'il manque une donnée qui change le résultat, il la cherche dans le dépôt ou le vault avant de demander.
- Avant une tâche, citer son ID : ligne de la liaison (`L-0NN`) ou, pour une ancienne tâche, ID du backlog (`MOD-012`, `UI-001`, `DEV-018`…) et relire ses colonnes « Fini quand… » et « Dépend de ». Les statuts des backlogs (sections 12 et 13) ne sont plus tenus depuis le 14/11.
- Une décision nouvelle se note dans le journal des décisions du doc partagé (section 15), pas seulement dans le chat. Si elle change ce qu'est le jeu (une règle, un système ajouté ou retiré, un interrupteur PROD), la section 0 « Le jeu aujourd'hui » se corrige dans le même tour.
- Git : messages de commit en français, préfixés `Docs :`, `Modèle :`, `UI :` ou `Code :`. Ne jamais pousser sur `main` sans accord explicite (côté Clément, l'accord permanent ci-dessous en tient lieu pour le Chef de projet).

## Principes de méthode (Cantin, 13/12 ; pour tous, sous-agents compris)

La profondeur suit la difficulté réelle. Une petite tâche évidente se fait tout de suite, sans plan ni question. L'analyse grandit avec le risque : argent, sauvegardes, achats, PROD, économie.

- **Comprendre avant de coder.**
  - Lire le code touché et ce qui en dépend : appelants, remotes, `Contract/`, interrupteurs, bancs.
  - Pour un bug, chercher la cause réelle avant de corriger.
  - Vérifier qu'un système du projet ne fait pas déjà le travail.
  - Les choix techniques courants se prennent seul : la V0 et les hypothèses sont dites dans le compte rendu.
  - Une question seulement pour un vrai arbitrage : intention à deux lectures, valeur de jeu, coût, PROD.
  - Une contradiction ou une conséquence importante se signale avant d'agir.
- **Simple.**
  - La solution la plus simple qui couvre toute la demande.
  - Ni abstraction, ni paramètre, ni fonction « pour plus tard ».
  - Réutiliser l'existant quand il convient.
  - Un correctif qui en contredit un autre est un signal : chercher si simplifier la logique règle le problème pour de bon, puis le proposer, ou le faire si c'est la tâche.
  - Penser au coût serveur, client, réseau et téléphone : travail par frame, remotes, instances.
- **Ciblé.**
  - Chaque ligne changée se justifie par la tâche.
  - Garder le style et l'architecture en place ; ne pas « améliorer » le voisin.
  - Retirer ce que ses propres changements rendent inutile, et rien d'autre.
  - Un problème vu hors du périmètre se signale à part.
  - Ne jamais toucher un fichier en cours chez un autre agent ou chez Clément.
- **Vérifiable.**
  - Pour une tâche complexe, écrire les critères de réussite avant de coder.
  - Bug : le reproduire (banc, log ou Play), trouver la cause, corriger, puis vérifier.
  - Changement important : lancer les bancs des systèmes voisins et regarder le coût.
  - Un banc calcule ses attentes sans la formule qu'il teste : jamais de recalcul tautologique.
  - Le compte rendu sépare ce qui est vérifié automatiquement, ce qui reste supposé et ce que Cantin doit jouer.
  - Ressenti et gameplay : le Play humain fait foi (Cantin ; Clément pour le visuel et les animations) ; les logs servent seulement à lever un doute précis.
- **Sous-agents.** Ils reçoivent ce fichier : leur brief n'en recopie rien. Il donne seulement le but, les fichiers permis et interdits, les critères de réussite et le format du rapport.

## Organisation des sessions de Clément (depuis le 05/12/2026)

Valable pour les sessions Claude de Clément (`git config user.name` = `Clement`). Ironix garde sa propre façon de faire. Elle remplace celle du 25/11 (sept chefs permanents), qui faisait monter chaque conversation à 500 000 jetons et plus.

- **Un seul Chef de projet, une seule conversation permanente** : « Chef de projet Steal a Shop (Clément) ». C'est le seul interlocuteur de Clément.
  - Quand son contexte dépasse environ 300 000 jetons, il met à jour `docs/claude/passation-PM.md`, puis Clément tape `/compact` dans la même conversation.
  - On n'ouvre jamais une nouvelle conversation de Chef de projet.
- **Pas de session permanente par domaine.**
  - Les domaines sont des agents définis en fichiers dans `.claude/agents/` : map, objets et modèles, UI, VFX et son, animation, DA et benchmarks, marketing, exécutant Studio. Le Chef de projet les lance à la demande, avec un contexte neuf.
  - Un gros lot (une zone entière, un lot de modèles) peut avoir sa session temporaire, archivée à la fin.
  - Au plus 3 travaux en même temps. Les agents ne lancent pas de sous-agents.
- **Coordination par fichiers.**
  - Une mission = une tâche dans `docs/claude/taches/` : brief, livrables, critères, résultat.
  - L'état du jeu côté visuel est dans `docs/claude/ETAT_ACTUEL.md`.
  - Aucun accusé de réception. Un agent ne renvoie qu'un résultat, un blocage ou une demande d'arbitrage, en 300 mots au plus.
- **Modèles** : Sonnet par défaut, Opus pour juger l'art et le rendu, Haiku pour le mécanique.
- **Studio** :
  - un seul agent à la fois, l'exécutant Studio. Le jeton et les ids MCP sont à la ligne 5 de `docs/claude/journal-studio.md` ;
  - avant de toucher un objet, lire ce journal ; après chaque changement, y ajouter une ligne (date, agent, objets touchés, sauvegarde dans `ServerStorage/MapBackups/...`) ;
  - **chaque travail posé dans une place (Clément, 13/12)** : relire dans Studio qu'il est au bon endroit (chemin exact, noms et tags du contrat), puis prévenir Ironix dans la liaison, à chaque fois et dans le même tour : quoi, où (place, version et chemin), pourquoi et comment le code le trouve ;
  - pas de Play sans l'accord de Clément.
- **Un seul qui pousse : le Chef de projet**, depuis un dossier temporaire (`git worktree`) à jour d'`origin/main`. Il donne les numéros L-/T- au moment d'écrire.
  - **Accord permanent de Clément (25/11)** : il pousse sans redemander les commits `Docs :`, `Modèle :` et `UI :` quand le ContractChecker n'a aucune ligne rouge. Clément ne valide que le contenu : ce qu'on voit et ce qu'on ressent en jeu.
  - Jamais de `src/`, jamais de PROD.
- **Questions à Clément** : un sujet à la fois, seulement pour valider ou pour les accords obligatoires (Play, Meshy, téléchargements, publication au nom du groupe).
- **Tests** : Clément teste en Play par lot, avec la liste « Tests à faire » de la liaison.
- **Travailler avec ChatGPT, tout le temps** (demande de Clément, 09/12) : pour les textures (PNG raccordables ou zips : cuir, fourrure, os, tuiles, briques…), les planches, les références et la critique de chaque itération, on demande à ChatGPT (Work, 6.2 Astra « moyen »), on relance et on itère jusqu'à ce que ça colle. Une seule conversation à la fois, et on vide la zone de saisie après usage. Un magasin ou un objet à thème ne reste jamais en « plastique » : il porte de vraies matières.
- **Avant de refaire quelque chose** : chercher dans la liaison, le journal de Studio et `git log` si un autre agent l'a déjà fait ou défait. Une demande que Clément a refusée ne revient pas.
- **Avant chaque push** : `git pull`, puis relire la section 3.5 de la [liaison](docs/Liaison-Code-Visuel.md), qui dit ce que le Claude de Clément ne touche jamais. Un hook du projet (`.claude/settings.json`) refuse tout push qui modifie `src/` quand `git config user.name` n'est pas `Ironix` : ne jamais le contourner, retirer les changements de `src/` et noter le besoin dans la liaison.

## Lexique

| Mot | Sens dans ce jeu |
| --- | --- |
| Boutique | La parcelle-magasin d'un joueur, où il expose ses objets |
| Magasin PNJ | Un magasin du couloir que l'on braque |
| Couloir | La rue des 6 zones de magasins PNJ |
| Zone safe | Le lobby avec les 6 parcelles ; pas de vigile PNJ ; pas de coups, sauf la défense de sa boutique (dans le couloir, tout le monde frappe tout le monde) |
| Colis | La caisse `BOX_<Rareté>` sur le rayon d'un magasin PNJ ; on l'ouvre sur place (le perso s'acharne dessus, la rareté peut monter) et on vole l'objet qui en sort. Plus de types Standard, Premium ou Luxe sur les rayons depuis le 20/11 |
| Rareté | Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Secret ; une 8e, Divin, est prévue (aucun objet encore) |
| Interrupteur | Une ligne de `Config/Features` qui allume ou éteint une fonction ; certaines ont une variante `…Dev` allumée seulement dans le jeu DEV |
| Halo de rareté | L'effet lumineux autour d'un objet porté, aux couleurs de sa rareté |
| Aura / trail | Effets achetés par le joueur : l'aura multiplie la puissance, le trail la vitesse |
| Boutiques d'achat | Boutique d'armes et boutique d'auras (argent du jeu), boutique Robux |
| Nuit | Phase de 2 min où le couloir est fermé et les rayons PNJ se remplissent |
| Renaissance | Remise à zéro contre argent + un objet précis, pour un bonus permanent |
| Marqueur | Nom posé sur une image clé d'une animation (`Impact`, `Grab`…), auquel le code accroche un son ou un effet |
