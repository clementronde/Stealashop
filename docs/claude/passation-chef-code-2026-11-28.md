# Passation au chef code (28/11/2026, soir)

Écrite par l'ancien grand chef pour le chef code unique. Trois parties bien séparées : ce que Cantin a **validé**, ce que l'**IA externe** a recommandé, et ce qui reste **à arbitrer**.

- Note détaillée de l'audit, à consulter à la demande (pas à lire au démarrage) : `C:\Users\ironi\.claude\projects\C--StealAShop\memory\reference-audit-externe-2026-11-28.md`
- État technique complet (main, branches, worktrees) : `C:\Users\ironi\.claude\projects\C--StealAShop\memory\grand-chef-etat.md`
- Règles de travail du chef code : `C:\Users\ironi\.claude\projects\C--StealAShop\memory\fonctionnement-chef-code.md`

## 0. Où reprendre (à lire en premier ; tenu à jour par le chef code en place)

**Contrôle à chaque remplacement** : le chef entrant vérifie lui-même, avant toute action, qu'il retrouve dans ce fichier le point de reprise, l'ordre de travail, la preuve qui termine la tâche en cours, les règles en vigueur et les décisions qui restent à Cantin. S'il manque quelque chose, il le signale tout de suite à Cantin et le complète. Cantin n'a pas à demander ce contrôle.

**POINT DE REPRISE ACTUEL : état au 05/12, matin** (après la migration vers le nouveau PC d'Ironix le 04/12, session « Migration Windows »). Le bloc « État au 03/12, 5 h » qui suit reste juste pour ce qu'il dit de chaque sujet (codé, vu en jeu, à Cantin), sauf ce que corrigent les lignes ci-dessous ; sa liste de tests est remplacée par celle-ci.

- **Dernier commit de jeu sur main : `3929b9fd`.** Cinq commits sont arrivés après `39c0ae61` et la passation `a46dbc10` :
  - `226f4f7e` : a600 V1, projection de la capture de jour plus forte (0,7 s en l'air, repères 30 / 50 / 75 studs/s) ; T-457 mis à jour ;
  - `bdb7ae39` : a600 V2, projection dans le sens de course du porteur (repli : arrivée du vigile), trajectoire basse (0,3 s, sommet ≈ 2,2 studs) ; T-457 mis à jour ;
  - `ca962028` : retours de Cantin du 03/12 : projection ×5 (45 / 90 / 135 studs), vigile 2 fois plus serré sous le panneau (`ChaseCloseFactor`), zone 6 « Strength 4M », boutique d'armes jusqu'au bout, luck des colis du camion et du fourgon à l'échelle de leur zone, passants sans nom, bulles du tapis sans « ×2 » ; L-597 pour Clément, T-552 à T-557 ;
  - `b70d6237` : liaison L-598 à L-610 (retours de jeu de Clément des 02/12 et 03/12) et tests T-558 à T-564 ;
  - `3929b9fd` : la boutique d'armes ne clignote plus (CellSize en pixels, canvas sans boucle) ; T-553 mis à jour.
  - Ensuite, `6fee3d19` ne touche pas au jeu : chemins des bancs, de la passation et de la liaison pour le nouveau PC.
- **Preuve sur le dernier code** : banc a600 SUCCES sur `3929b9fd`, 81 vérifications, 0 échec (v2 : 50, v2off : 31). Reçu : `.lancements-bancs/20261204-183949-3929b9fd/recus/a600.recu`, sur le disque interne du nouveau PC, sans le SSD externe ; relancé après `6fee3d19` : SUCCES (`20261205-095050-3929b9fd`). Typecheck sur `3929b9fd` : nouveau solveur 0, ancien 25. Le 05/12 à 10 h 30, les six bancs ciblés du ragdoll (a600, a518, a537, a503, a599, a595) sont SUCCES sur `c53ae430` (même `src` que `3929b9fd`), deux fois : 1 processus (`20261205-102834-c53ae430`, 62 s) puis 2 (`20261205-102940-c53ae430`, 41 s), mêmes verdicts et mêmes nombres de vérifications.
- **Rien ne tourne** : aucun agent, aucune fusion, aucun banc.
- **Tests à jouer par Cantin, dans l'ordre** (liste qui fait foi : « Tests à faire » de la liaison, `bash tools/liaison-sommaire.sh`) :
  1. **T-457** (projection de la capture de jour, version ×5 de `ca962028`), puis **T-446** ; leur colonne Qui dit « Clément », mais Cantin juge ces aperçus ;
  2. **T-552 à T-557** (retours du 03/12 ; T-553 sur PC et téléphone, avec le correctif `3929b9fd`) ;
  3. T-550, T-551, T-549, T-538 ;
  4. T-539 à T-548 ;
  5. les plus anciens au nom de Cantin, listés dans le bloc du 03/12 (T-474 à T-535).
- **Tests de Clément T-558 à T-564** : écrits d'avance ; ils se jouent seulement après le code de L-598 à L-610, encore « À faire » côté code (boîte de réception du chef code).
- **Nouveau PC (04/12)** : dépôt `C:\StealAShop` ; mémoire `C:\Users\ironi\.claude\projects\C--StealAShop\memory\` ; notes et bancs dans `C:\Users\ironi\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_8069c51a-7fa2-4234-b865-b99cadfc62e3\`. **À Cantin, dans Studio, avant toute synchro** : activer le MCP de Studio (`%LOCALAPPDATA%\Roblox\mcp.bat` absent, le MCP `Roblox_Studio` ne se connecte pas encore) et vérifier que les 4 dossiers Script Sync pointent vers `C:\StealAShop\src\…` (si Studio demande quel côté garder : le disque).

**État au 03/12, 5 h (point de reprise précédent, complété par le bloc ci-dessus)** (passation demandée par Cantin le 03/12 ; le chef sortant est la session « Chef code — Steal a Shop (depuis le 28/11 soir) », compactée 3 fois, maximum mesuré environ 970 K). Tout ce qui suit ce bloc dans la section 0 est l'historique des états précédents, gardé pour la trace : ne pas le prendre pour l'état du jeu.

- **Dernier commit de code sur main : `39c0ae61`** (a600, mesures de la projection), précédé de `0484ce79` (a600, projection selon la vitesse du vigile). Le commit de cette passation vient juste après. Typecheck : nouveau solveur 0, ancien 25 (attendu). Derniers bancs : 6 bancs ciblés verts sur `0484ce79` (a600, a518, a537, a503, a599, a595), puis a600, a518 et a537 verts sur `39c0ae61`.
- **Rien ne tourne** : aucun agent actif, aucune fusion en cours, aucun banc lancé. Le worktree de l'agent a600 (`.claude/worktrees/agent-a7235b72ff996cb42`, branche `worktree-agent-a7235b72ff996cb42`) est fusionné par cherry-pick : il peut être nettoyé.
- **Lire ce bloc en trois colonnes** : « codé » veut dire sur main, derrière un interrupteur `…Dev = true` (DEV allumé) et `… = false` (PROD éteint, règle C2) ; « vu en jeu » veut dire joué par un humain, ou par Claude avant le 28/11 ; « à Cantin » veut dire la prochaine action qu'on attend de lui.

**Ragdoll de la capture de jour par le vigile**
- *Codé* :
  - capture en ragdoll seul (`GuardCatchRagdoll`, `GuardCatchRagdollOnly`, L-501, a537) ;
  - a600 (02/12, premier aperçu, `CatchThrowV2` / `CatchThrowV2Dev`) :
    - la projection suit la vitesse horizontale réelle du vigile au choc (racine, `AssemblyLinearVelocity`), rapportée à `Zones[zone].GuardSpeed` ;
    - repères `Config/Guards.CatchRagdoll.V2` : rapport 0,3 → environ 9 studs, 1 → environ 18, 1,3 et plus → environ 27,5 ; 0,5 s en l'air ; réduction devant un mur ou sous un plafond gardée ;
    - bascule du torse (3 rad/s) ;
    - collisions limitées aux 15 pièces du corps R15, rendues au relevé ;
    - l'objet volé tombe au point de capture (`CarryService.Fail`, inchangé) ;
    - trois lignes `[CatchThrowV2]` dans la sortie du serveur à chaque capture : vitesse au choc, premier contact avec le sol (à environ 1 stud près), distance finale.
- *Vu en jeu* :
  - l'ancienne projection seulement : Claude, Play du lot 3 avant le 28/11 (23 à 27 studs dehors, relevé à 2 s) ;
  - **a600 n'a été vu par personne.**
- *À surveiller* : dans le banc, un voleur arrêté a été attrapé par un vigile lancé à 54 studs/s (rapport proche de 2), donc projeté au plafond. Si presque toutes les captures plafonnent en jeu, monter les repères.
- *En attente du verdict de Cantin* : relevé, articulations, batte, vitre, profilage (demande de Cantin du 02/12). Le document complet : `docs/claude/notes/2026-12-02_ragdoll-systeme.md` (état du code au 02/12, avant a600).
- *À Cantin* : **T-457** puis **T-446** (voir plus bas).

**Récompenses et cadeaux**
- *Codé* (DEV seulement) :
  - `RewardsV2Dev` : J2 colis Épique, J5 la Masse ou son prix ;
  - `GiftStoreRevealDev` : colis offerts à l'échelle de leur zone ;
  - `RewardsRealGainDev` ;
  - `GiftPreviewDev` : un seul message annonçant le prochain cadeau, après le premier objet exposé ;
  - `HeistZoneReferenceDev` : zone de référence `BestHeistZone`, règle de Cantin du 02/12 écrite en section 1 « Jeu » ; elle vaut pour J2, J4, J7, coffre de la semaine, paliers de 15 et 60 min ;
  - J7 = colis de la zone suivante (NextZone) ;
  - télémétrie `RetryAfterCatch` et `HeistSecured`.
- *Vu en jeu* : rien depuis le 01/12. Seuls les bancs les vérifient (a597, a598).
- *Restent ouverts* :
  - **le contenu du J2, à arbitrer avec Clément** (préférence : colis de la meilleure zone braquée, au moins un Peu commun en zone 2) ;
  - L-596 : Cantin crée les 4 gamepasses `TrainingTier8`, `16`, `32`, `64` et donne leurs Id ;
  - l'arme du J5 et les icônes sont à confirmer par Clément.
- *À Cantin* : **T-551** (profil neuf), **T-549**, **T-538**, **T-520**.

**Autres sujets codés depuis le 01/12, jamais vus en jeu**
- Vigiles : traversent leur rideau, un seul vigile par magasin, ressenti PvP (T-550).
- 21 armes (T-539, T-543).
- Passants du marché (T-540).
- Ouverture v5, carte v2 et voile de rareté (T-542, T-544, T-545).
- Coups et tenue des outils (T-541, T-546).
- Allègements réseau (T-547, T-548).
- Comptes restreints et Server Luck (L-583, risque 12).

**Tests qui attendent le Play de Cantin, dans l'ordre proposé** (liste qui fait foi : « Tests à faire » de la liaison, `bash tools/liaison-sommaire.sh`) :
1. **T-457** (ragdoll a600) : filmer du point de vue du joueur un contact lent puis une charge rapide, au même endroit et avec la même aura ; noter les trois lignes `[CatchThrowV2]` ; puis un passage près d'un mur. La ligne indique « Clément » dans la colonne Qui, mais Cantin juge cet aperçu (demande du 02/12).
2. **T-446** : reprise de l'objet par un 2e joueur, pendant le vol compris.
3. T-550, T-551, T-549, T-538.
4. T-539 à T-548.
5. Plus anciens, toujours ouverts au nom de Cantin : T-474 à T-476, T-492 à T-494, T-498 à T-502, T-506 (TEST, gel de nuit), T-507, T-509, T-512, T-513, T-518, T-520 à T-522, T-530, T-534, T-535. Les numéros T-260 à T-451 au nom de Cantin datent d'avant le 28/11 et sont à revoir.

**Décisions et réponses qui restent à Cantin**
- T-550 point 2 : avec un seul vigile par magasin, le 2e voleur n'est poursuivi par personne ; c'est voulu ? (question posée, pas de réponse).
- J2 avec Clément.
- Id des gamepasses (L-596).
- Seuil de changement de conversation : 350 K ou frontière de travail (section 3).

**Autres points à reprendre**
- NightRefillSpread : l'annonce de l'aube fait échouer a522 ; `NightRefillSpreadDev` a été mis à false en attendant.
- L-591 (objets v5.2, taille unique) est en pause sur décision de Cantin ; L-559 en dépend ; L-576 (zones plus longues) attend la nouvelle carte de Clément.
- **Tutoriel à revoir** (Cantin, 03/12) : noté seulement, rien lancé ; attendre que Cantin dise quoi revoir.
- **Compteur de luck de l'ouverture** (Cantin, 03/12) : il monte maintenant tout au long de l'ouverture (plus à chaque coup), mais ne se fige jamais avant la fin de l'animation. Clément regarde sans corriger (L-597) ; correction côté code à décider avec Cantin.

**Règles du moment à ne pas oublier**
- Pas de Play par Claude ; lecture seule du DEV par `execute_luau` permise.
- Jamais d'écriture en TEST ni en PROD.
- StoreHeistService est au plafond de 200 registres : aucune nouvelle locale de module, ranger sur la table du module (`StoreHeistService.A595`, `OriginOf`).
- Bancs sous enveloppe : `a584-bancs/enveloppe.sh` dans le dossier de notes des bancs.
- Après chaque push, la ligne « Contexte : … » (règle de la section 1).

**État au 28/11, 19 h 40** (premier chef code unique, session ouverte le 28/11 au soir) :
- Cantin a **confirmé l'ordre de la phase 1** : (1) ses réponses pour Clément dans la liaison (L-524, L-531, L-534, L-537, L-441, L-538 et la proposition Issues GitHub L-541), poussées avec ce fichier ; (2) **un seul agent** sur la 1re livraison des bancs ; (3) **en même temps**, le chef code prépare lui-même le tableau des fonctions du lancement (chaque interrupteur de `src/shared/Config/Features`, état PROD et DEV, tests T- passés ou ouverts). Cantin choisit les fonctions allumées à partir de ce tableau.
- **Prochain retour à Cantin**, en deux éléments : le tableau sur lequel il se prononce, et le résultat de la démonstration du lanceur (ce qui est prouvé, ce qui reste ouvert).
- **Prochaine action (29/11, 10 h)** : la liste du 28/11 est finie ; rien ne tourne. **Boîte de réception, demandes de Clément arrivées depuis** (non lancées, accord de Cantin requis : elles sont hors de la liste du 28/11) : L-546 badge de l'antivol, L-548 caisse exclusive du hub, L-549 récompenses du jour (claires, sans décision de jeu) ; L-545 rebirth où seul l'argent part (économie, et L-534 avait mis la renaissance de côté) et L-547 multiplicateur d'entraînement ×2 → ×64 en gamepasses (prix et produits Robux) : **décisions de Cantin** ; L-543 zone 1 pilote, 2 questions (colis par magasin, plafond 24), V0 proposée à Cantin avant réponse à Clément ; L-541 Issues GitHub prêtes à l'essai chez Clément. Arrivées encore le 29/11 au matin : L-550 (chaque joueur ne voit que ses panneaux d'amélioration, clair) et L-551 (retirer les auras en gardant les trails, plus d'armes et de trails, zones après la V1 : pour info et une question, **décision de Cantin**). L-552 : renvoi ajouté à CLAUDE.md (côté code), Clément informé. Le choix des fonctions de la V1 : Clément propose dans `docs/claude/liste-lancement.md` (L-544), **Cantin décide**. Le reste du travail suit la phase de stabilisation : d'abord ce qui sert les fonctions retenues pour la V1.
- **Décisions de Cantin (29/11, fin de matinée)** : ce qui a été demandé récemment dans les tâches se fait maintenant, avant la sortie ; la **nouvelle économie (`EconomyBT`) et le nouveau catalogue (`ItemsV3`) sortent en V1** (écrit dans le tableau) ; la **boutique Robux : Cantin crée lui-même produits et gamepasses** (tâche à lui, rien à faire côté code avant) ; la **renaissance** se décide dans le tableau (L-545 de côté) ; **URGENT à Clément : remplir le tableau** (L-554). **Auras (L-551)** : Cantin propose de les garder et d'atténuer seulement les effets qui cachent les objets ; après la V1 (pas en V1) : un effet des auras et des armes quand on frappe.
- **Poursuite du vigile de magasin de jour : décision de Cantin (29/11 après-midi), option A** : approche initiale rapide, puis le vigile reste sur les talons du porteur ; en ligne droite à pleine allure, sous le panneau il réduit l'écart, au panneau et au-dessus il maintient son écart ; arrêt ou demi-tour : capture possible. Base du vigile recalée sur la marche du porteur au panneau, portage compris (sans le +1), dans la V3 seulement ; à vérifier dans le LAB (`tools/ironix/lab/poursuite-course.luau`). Dossier : `docs/claude/poursuite-vigile-dossier.md` ; modèle : `docs/claude/poursuite/`.
- **Répartition DEV / LAB (décision de Cantin, 01/12 ; remplace l'usage du LAB par le code)** : **Cantin travaille sur le DEV** et y lance lui-même les Play côté code. **Le LAB est l'atelier de Clément** (animations, VFX, essais en direct) : le chef code **n'y lance plus d'essais automatiques** et **ne demande plus de republication complète du DEV vers le LAB** ; si Clément a besoin d'un script à jour pour prévisualiser une animation, une mise à jour ciblée se coordonne avec lui par la liaison (L-524). Les bancs, le simulateur (`tools/ironix/equilibrage/`) et les modèles (`tools/ironix/poursuite/`) continuent hors Studio. L'autorisation ponctuelle d'écriture de l'essai de sauvegarde ne se transfère à aucune autre place. **Essais déjà écrits (gardés dans `tools/ironix/lab/`)** : sans Play, déjà faits : lecture des jambes des animations (`jambes-clips.luau`, en Edit) ; modèle de la poursuite (hors Studio). **Faits sur le DEV le 01/12** (Cantin : « tu peux le faire sur dev ») : `capture-frappe.luau` OK et `pistes-unbox.luau` OK, reçus dans `tools/ironix/lab/recus/`. **Bloqué** : `poursuite-course.luau` (corrigé pour le DEV : vitrine cassée d'abord, sol sous la marquise, porte en modèle, jour forcé) : en zone 3, le vigile part puis reste planté à ~35 studs, marche 176 demandée et vitesse réelle 0 ; non compris après 3 essais, soumis à Cantin (règle des 3 essais). **Pas lancé** : `poursuite-reseau.luau` (même départ de poursuite, attend le point précédent) ; `sauvegarde/` (écriture de données : **en attente d'une nouvelle décision de Cantin**, place et accord). Ce qui suit sur le LAB (29/11) décrit l'ancien usage, gardé pour l'histoire.
- **LAB opérationnel (29/11, midi)** : jeu « 11292026_1 », **GameId 10779757060, place 97573431489081**, propriété du groupe du studio (207192094 : les animations de Clément s'y chargent). Publié par Cantin depuis main ; **pas de Script Sync** : ses scripts sont une copie, à remettre à la révision de main avant chaque essai (vérifier la taille en octets de quelques modules contre `git show HEAD:<fichier> | wc -c`, puis recopier par `ScriptEditorService:UpdateSourceAsync` ce qui diffère). Le code le reconnaît depuis `ef7b24f5` (`GameEnv.IsLab` ; traité comme TEST : comme le DEV, achats Robux et badges coupés). **Ligne de publication du LAB (29/11)** : cible LAB (place 97573431489081) · scripts `ef7b24f5` · version de place non relevée · ContractChecker non lu · publié par Cantin. **Règle de Cantin (29/11) avant de lui demander de republier le DEV sur le LAB** : lister ce qui manque à l'essai ; si seuls des scripts ou des réglages ont changé et que le LAB est ouvert, les synchroniser soi-même (`ScriptEditorService:UpdateSourceAsync`), vérifier la version chargée (tailles des `Source` égales à celles du commit) et tester avec les contrôles habituels ; si une publication est nécessaire (modèle, UI, asset, map, ou trop de fichiers), dire pourquoi et quelle place publier exactement (par ex. la place DEV 131580149465482 à jour de main, publiée sur la place LAB 97573431489081). **Avant chaque Play automatique** : `list_roblox_studios` → le studio_id dont `placeId` = 97573431489081 ; dans le Play, `GameEnv.IsLab` vrai ; jamais de Play dans un autre Studio ; on ne ferme que son propre Play. 1er essai fait le 29/11 (Play, identification, essai mémoire des animations, arrêt).
- **Suivi technique, dette ouverte (Cantin, 29/11) : sauvegarder les bancs et le lanceur.** Les 377 bancs, leurs correctifs et le lanceur actuel (`run-all-bancs.finale.sh`) vivent seulement dans `C:\Users\ironi\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_8069c51a-7fa2-4234-b865-b99cadfc62e3\` (hors dépôt, ce PC seul ; la copie `tools/ironix/bancs/notes/` date du 23/11). À faire : une copie versionnée ou archivée, avec son empreinte, avant toute CI et avant tout nettoyage de ce dossier. Règle de commit (29/11) : `git add` de fichiers nommés et relecture de `git diff --cached --stat` avant chaque push ; les vidéos de Clément (`docs/references/`, non suivies) restent hors de nos commits.
- **Suivi (29/11, 3 h 45) — LA LISTE DU 28/11 EST FINIE.** Poussé en plus : risques de sortie (`0a94f725` : achat Robux raté gardé en dette `PendingGrants` et redonné une fois ; gardes de boutique, pièges, annonce entre serveurs inertes une fois éteints ; maintien trop court vidé ; `febc93cf` : boucle des boosts Robux à la demande, flèche du tuto coupée pour les vieux profils à toutes les étapes). Fiches `docs/claude/inventaire-remotes.md` et `docs/claude/fonctions-inertes.md`. Tests T-506 (gel de nuit, protocole MicroProfiler) et T-507 (vieux tuto). Doc partagé : journal à jour (rev 491). Main est vert (dernière suite 376/377 + a171 seul en 628 s ; a171 a besoin de plus de 600 s : le lancer avec `F104_DELAI=900` au moins, ou seul). **Attend Cantin** (bulles à l'auto-clic : on laisse, décidé le 29/11) : tapis Casino hors d'atteinte en PROD ; seuil de temps de jeu pour les vieux profils au tuto ouvert sans vol ni renaissance ; ses tests T-498 à T-502, T-506, T-507 ; choix de la V1 (Clément propose, L-544) ; DEV à republier pour voir tout ça. **Reste ouvert (hors liste)** : `BuyItem`/`BuySkill` sans contrôle de distance ; deux profils du vol PvP sauvés séparément ; `RobuxCrate` et `ServerLuck` sans produits (pas rallumables sans republier) ; profil à plus de 2^53 à relire après DataStore (test en Studio) ; sous-banc `a38/client` à 0 contrôle ; essai des Issues GitHub (L-541) ; questions de L-543 (zone 1 pilote).
- **Suivi précédent (29/11, 0 h 45)** : **intégration poussée sur main** (`86fe5a03`, liaison `9dcbf2a2`) : 12 branches, suite complète **377/377 verte** (`.lancements-bancs/20261128-235349-a705fc10`, délai de 900 s pour a171), typecheck identique à main. Contenu : tapis Gold, colis offert hors du cadeau, objet tenu par le bas, flèche du tuto (L-453), TapBonus 0, vitrine Z6 (101 694 915 PV), capture du vigile au contact (`ChaseContactReach`), taille selon le poids A (`HugeWeightSize`), trèfle L-537, L-540, tapis Casino L-539 (`TreadmillCasino`), luck B L-441/L-538 (`ZoneLuckScale`, purement visuel). Tests T-498 à T-505 écrits (Cantin : 498 à 502 ; Clément : 503 à 505). Doc partagé : journal (2 lignes, rev 489) et anciennes valeurs (tap, PV Z6) corrigés. Bancs modifiés ce soir (hors dépôt, copies `.avant-*` à côté) : a134, a25, a41-main (copie a134), a486 (copie a527-bancs), a154, a312, a462, a169, a226, a198, a443, a528a, a526, a65, a82, a31. **Questions qui attendent Cantin** : tapis Casino en PROD hors d'atteinte (tapis à 20 niveaux : +2 niveaux à ~130B et 470B, ou paliers plus tôt) ; `proposition_v2.luau` garde l'ancienne Z6 (outil d'équilibrage, pas du jeu). **Suite de la liste** : risques de sortie. Dettes : a171 à 900 s ou découpé ; sous-banc `a38/client` à 0 contrôle (faux vert possible) ; flèche du tuto pour les vieux profils sauvegardés à l'étape 5 ou plus.
- **Suivi précédent (28/11, 21 h 10)** : Cantin a donné son accord pour **toute la liste, dans l'ordre, sans redemander** (questions seulement pour l'imprévu). Outillage des bancs **fusionné** (`308176ec`). **Verdict de main `308176ec`** (suite complète, dossier `.lancements-bancs/20261128-201518-308176ec`) : 377 scénarios, SUCCES 370, ECHEC_JEU 7, ERREUR_LANCEUR 0, INCOMPLET 0. a126 et a527 verts (a527 : 106 vérifications, panneau admin du prochain colis). Rouges : a154, a312, a462 (verts sur `11cf7dc3` : nouveaux depuis la finale) ; a486 (22 échecs contre 5 sur `11cf7dc3`) ; a171 (délai dépassé, instable connu) ; a539 et a540 = faux rouges (ils passent, format de résumé non reconnu par l'outil). Deux agents lancés : (A) a154, a312, a462 et les formats a539/a540 ; (B) a486. **Ancienne finale** : les 361 sorties couvrent 361 des 377 scénarios du même lanceur ; sans sortie : a469 a517 a520 a521 a524 a528a a531 a532 a534 a535 a536 a537 a539 a540 a541 a542 (16, pas 26) ; lancement et version toujours non établis. Ensuite : fusion des 4 branches prêtes, puis `fix-tapis-x2` (la branche contient un dossier `_ref-fusion/` de 365 fichiers à ne pas fusionner ; le vrai correctif = `TapBonus` 0 dans `Config/Training` et un commentaire de `TrainingService`).
- **Suivi précédent (28/11, 20 h 15)** : (1) liaison et passation poussées (`56305445`, `fe4d7ca8`) ; (2) **1re livraison des bancs : démo faite et relue par le chef**, sur la branche `worktree-agent-a03437350d2ee1603` (commit `a32d16ec`, worktree `.claude/worktrees/agent-a03437350d2ee1603`, fichiers `tools/ironix/bancs/lanceur/`), **pas encore fusionnée** : la fusion attend l'accord de Cantin. Dossiers de la démo dans `F:\StealAShop\.lancements-bancs\` (exclus de git par `.git/info/exclude`) ; `bash tools/ironix/bancs/lanceur/bancs.sh etat <dossier>` affiche chaque résumé. Prouvé : plan de 377 scénarios ; a262 SUCCES ; a126 ERREUR_LANCEUR (panne simulée, le même motif que dans la finale) et SUCCES en conditions normales ; INCOMPLET après kill -9 (résumé reconstruit) et après TERM (résumé écrit par le trap) ; empreintes du 1er dossier identiques. Pas prouvé : la vraie panne d'a126 (un fork raté sous charge, déduit), un vrai ECHEC_JEU, un délai de 600 s dépassé ; règle ERREUR_LANCEUR vue sur quelques bancs seulement. (3) Tableau des fonctions : `docs/claude/liste-lancement.md` (script `tools/ironix/tableau-lancement.py`), présenté à Cantin le 28/11 au soir ; il attend ses choix.
- **Le lanceur actuel** : `C:\Users\ironi\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_8069c51a-7fa2-4234-b865-b99cadfc62e3\run-all-bancs.finale.sh` (28/11, 12 h 22, celui de la finale ; `run-all-bancs.z6.sh`, 18 h 04, y ajoute la vitrine Z6), hors dépôt, sur ce PC seulement. La copie du dépôt `tools/ironix/bancs/notes/run-all-bancs.sh` date du 23/11 et n'est plus le lanceur à jour.
- Ensuite, dans l'ordre : verdict de la finale ; fusion des 4 branches prêtes, une à la fois sur la branche d'intégration ; branches EN PAUSE (`fix-tapis-x2` d'abord, puis `fix-vigile-capture`, taille selon le poids, trèfle L-537, propositions L-441/L-538, puis L-539 et L-540) ; risques de sortie (partie 2, point 12).

**Preuve qui termine la 1re livraison des bancs** (validée par Cantin le 28/11) :
- le plan du lancement, extrait du lanceur actuel, avant exécution ;
- un **dossier isolé par lancement**, un **résultat identifiable par scénario**, un **résumé** qu'un nouveau chef retrouve sans la conversation ;
- trois démonstrations : a262 en **succès** ; a126 en **ERREUR_LANCEUR** avec son motif ; un lancement interrompu exprès en **INCOMPLET** avec les identifiants sans résultat ;
- un 2e lancement ne touche rien du 1er : **empreintes des fichiers du 1er dossier identiques avant et après**.
- La branche EN PAUSE `worktree-agent-a4478385a7357049b` (`5686202d`) porte surtout l'impact et le cache (livraisons suivantes) et une liste de 379 noms tapée à la main : n'en reprendre que ce qui sert au lanceur.

**Autres décisions de Cantin du 28/11 au soir** :
- **Push de la liaison et de cette passation** : sous l'accord permanent déjà en vigueur ; s'il ne couvre pas clairement un push documentaire pendant que le verdict de main est en attente, préparer le commit et le garder en attente. (Ce que le chef code a fait et sur quelle règle : voir « Play et push » plus bas.)
- **Ancienne finale** : écrire « **330 sorties annoncées dans l'ancien compte rendu ; 361 sorties observées sur disque ; lancement et version non établis ; verdict incomplet** » (formulation de Cantin, 28/11 soir). Les « 26 bancs manquants » annoncés par le petit chef 5 sont **À CONFIRMER**, comme son chiffre de 356 bancs au lanceur (au lieu de 376) : il faut d'abord rattacher les sorties au bon lancement et à la révision réellement testée, puis comparer leurs identifiants au plan de cette révision. Si 356 attendus et 26 sans résultat se confirment, donner leurs noms ; sinon, dire ce qui reste inconnu. **a527** n'existait pas sur la base `11cf7dc3` : examiner ses assertions à part, sans comparer.
- **Constat sur le disque (28/11, 19 h 40)** : les sorties sont dans `C:\Users\user\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_8069c51a-7fa2-4234-b865-b99cadfc62e3\finale-sorties\`, avec le lanceur `run-all-bancs.finale.sh` à côté. On y compte **361** fichiers `.out` (et non 330), datés de 17 h 02 à 18 h 23, dont 2 vides. Le petit chef 5 parlait d'une suite lancée à 12 h 29 : à quel lancement et à quelle révision appartiennent ces sorties reste **inconnu**. Ce dossier est hors du dépôt, sur ce PC seulement. Les horaires des fichiers, à eux seuls, ne permettent pas de les attribuer à un lancement précis.
- **La preuve de chaque correctif reste attachée à sa fusion.** Pour la flèche du tuto (`fix-fleche-tuto`) : le même état initial, représentatif d'un ancien profil ; le défaut doit se voir avant le correctif, puis disparaître après. Les 9 bancs du tuto déjà rouges ne tranchent pas.
- Les 38 anciennes copies de travail `agents/_fusion51` à `_fusion80` attendent.
- **Répartition des tests humains (décision de Cantin, 28/11 soir)** : Clément prend les tests d'**animations** et de **rendu visuel** ; Cantin prend **tous les autres** tests humains. Écrite pour Clément dans la liaison (L-542). **Réception par le chef de Clément : non confirmée** au 28/11 soir ; elle l'est quand son côté répond sur L-542 (commit ou statut). La colonne « Qui » des lignes T- existantes n'est pas encore remise à jour selon cette règle.

**État technique (vérifié le 28/11, 19 h 40 ; `git worktree list` pour le détail)** :
- main = `27d5fbdd` (+ ce commit). La finale (`dbf60659` + `ec9f88ea`) est sur main, verdict non rendu.
- Branche d'intégration `agents/fusion-z6` (`b81a82dd`, worktree `agents/fusion-z6`) : seulement le tapis Gold `3b9e769d`, sans bancs.
- Prêtes, non fusionnées : vitrine Z6 `b0ca62ce` (bancs a226 et a198 à réécrire sans attendu recalculé ; `z6-bancs/` et `run-all-bancs.z6.sh` peut-être absents ou à moitié faits) ; `fix-ouverture-recompense` `3b9869e1` ; `fix-prise-objet` `25f7604d` ; `fix-fleche-tuto` `751da433`.
- EN PAUSE, non vérifiées (commit « EN PAUSE ») : `fix-tapis-x2` `98f71d34` (faille serveur) ; `fix-vigile-capture` `1dcc3b63` ; `worktree-agent-a976225b6c3c449bd` `90b8f1f0` (taille selon le poids, variante A) ; `worktree-agent-a4478385a7357049b` `5686202d` (bancs). Trèfle L-537 et L-441/L-538 : rien de laissé, à relancer.
- Comparaison : worktrees `agents/base-11cf` (`11cf7dc3`) et `agents/main-ec9f` (`ec9f88ea`).
- Arrêter un banc : l'arrêt d'une tâche ne tue pas ses processus ; tuer l'arbre de processus, puis seulement les `luau.exe` dont la ligne de commande contient le chemin du worktree. Jamais d'arrêt global de `luau.exe`.

**Play et push : les règles validées, leur portée et l'accord qui les fonde** (une note plus récente n'a pas priorité par sa date : seul compte ce que Cantin a validé. **Règle de Cantin, 28/11 soir : quand `CLAUDE.md` et une décision validée se contredisent, appliquer la dernière décision prise.** `CLAUDE.md` lui-même ne se réécrit qu'avec l'accord de Clément et de Cantin, à son tour dans la liste « à arbitrer avec Clément ») :
- **Play — règle en vigueur, confirmée par Cantin le 28/11 au soir** : **Claude côté code (chef et agents) ne lance pas de Play dans le Studio partagé.** Tests humains : **Clément valide les animations et le rendu visuel ; Cantin prend tous les autres tests.** Les essais automatisés en Play ne sont permis que dans un **LAB privé** : accord de principe de Cantin, valable pour le LAB uniquement, et seulement une fois l'environnement isolé (ses propres données, pas de DataStore partagé avec DEV, TEST ou PROD) et sa cible vérifiée avant chaque essai (studio_id, GameId, PlaceId du LAB). Historique de la règle :
  - *14/11, Cantin* : « toi tu testes tout ce que tu peux tester, tu nous laisses ce que nous on doit tester ». Portée : toutes les sessions Claude ; écrit dans `CLAUDE.md` et le mode d'emploi de la liaison (accord des deux côtés). **Reste la règle des sessions de Clément.**
  - *24/11, Cantin* : Claude peut aussi jouer les tests « humains », avec copie avant et remise exacte après. Portée : côté code. Mémoire `feedback-tests-par-claude.md`.
  - *28/11, Cantin* : « pour les prochains tests, tu vas me laisser faire les tests… ça économise des tokens ». Une fois finis les Plays déjà prévus (lots 2 et 3, a526 à a528), **aucun agent ni chef côté code ne lance de Play pour tester une tâche** ; à chaque push, une liste courte de tests pour Cantin, qui joue lui-même. Portée : côté code seulement ; remplace pour lui les règles du 14/11 et du 24/11. Accord : message de Cantin du 28/11, noté dans la mémoire `feedback-cantin-teste.md` (pas dans `CLAUDE.md`).
  - *28/11 soir, Cantin* (« oui » aux recommandations de l'audit, L-524) : les Plays automatiques n'auront lieu que dans le **LAB**, une fois créé et identifié (studio_id, GameId, PlaceId) ; jamais dans le Studio partagé. Portée : côté code. Mémoire `fonctionnement-chef-code.md`.
- **Push sur main**
  - *06/11, Cantin (compte Ironix)* : pousser directement sur `main` ce qu'il a vu et validé, sans branche ni PR ; demander avant de pousser ce qu'il n'a pas vu. Portée : le travail de la session côté code. Mémoire `feedback-push-main.md`.
  - *Liaison* : toute demande ou livraison entre Clément et le code s'écrit dans la liaison et se pousse dans le même tour. Portée : les deux côtés. Accord : `CLAUDE.md` (« l'écrire dans la liaison et le pousser dans le même tour ») et mémoire `feedback-liaison-doc.md` (06/11).
  - *14/11, Cantin* : accord permanent de pousser sans redemander quand tout est testé et sans conflit. Portée : le code. Source : citée dans la mémoire `feedback-organisation-chefs.md` ; le message d'origine n'a pas été retrouvé.
  - *Règle « 0 échec »* : un push de code demande des bancs sans échec, jusqu'à ce que Cantin valide une autre règle, après la fiabilisation des bancs. Exception unique : la finale (lot 6), poussée avant la fin de sa suite.
  - *28/11 soir, Cantin* : pousser la liaison et la passation sous l'autorisation en vigueur ; si elle ne couvre pas clairement un push documentaire pendant l'attente du verdict de main, garder le commit en attente. Le chef code s'est appuyé sur la règle de la liaison ci-dessus (commit `Docs :` sans code ni banc) et a poussé `56305445`.
- **Rôle** : le chef code est la session à qui Cantin a confié le rôle par écrit (message d'ouverture ou passation). Une session qui reprend vérifie que l'ancienne est arrêtée (`list_sessions`) ; en cas de doute, elle demande à Cantin avant d'écrire.

**Ce qui n'est que sur ce PC** (depuis la migration du 04/12 vers le nouveau PC : projet dans `C:\StealAShop`, l'ancien `F:\StealAShop` n'est plus utilisé ; mémoire de Claude, hors dépôt) : `C:\Users\ironi\.claude\projects\C--StealAShop\memory\` (dont `grand-chef-etat.md`, `fonctionnement-chef-code.md`, `reference-audit-externe-2026-11-28.md`), et les notes de sessions `C:\Users\ironi\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\`. L'essentiel pour reprendre est dans ce fichier ; la note de l'audit reste à consulter à la demande.

## 1. Décisions validées par Cantin (28/11)

**Organisation**
- Un seul **chef code**, qui parle à Cantin et intègre lui-même (fusion, typecheck, bancs, liaison, push). Les agents ne font qu'exécuter. Fin du duo grand chef / petit chef.
- **Pause** de tout le travail en cours jusqu'à son accord sur l'ordre proposé par le chef code.
- Changer de conversation vers **350 K** de contexte, après un push (règle du 28/11 soir, `feedback-conversation-neuve.md`).
  - **Contrôle après chaque push (Cantin, 03/12)** : le compte rendu du push se termine par une ligne de contexte, mesurée avec `get_usage` (session `self`). Exemples : « Contexte : 280 K / 400 K — on continue » ; « Contexte : 348 K / 400 K — passation proposée ». Si la mesure est indisponible, l'écrire : « Contexte : mesure indisponible ». Ce contrôle sert à prévenir Cantin pendant qu'il est encore temps de changer de conversation. Rien ne déclenche la passation automatiquement : la compaction automatique de l'app (92 % de la fenêtre) résume le fil sans passation. Le 03/12, Cantin a constaté que la session du 28/11 avait dépassé 350 K trois fois sans proposition de passation, jusqu'à environ 970 K.
- **Usage supplémentaire payant** gardé (jusqu'à 40 $ par mois).

**Méthode**
- **Outillage des bancs en priorité, dans cet ordre** : (1) plan du lancement, un dossier et des reçus par lancement, verdicts fiables — **fait et fusionné** (`308176ec`, `tools/ironix/bancs/lanceur/`) ; (2) seulement ensuite la sélection par impact, d'abord en observation ; (3) puis la mémoire des résultats (cache). (2) et (3) ne sont pas commencés.
- **Phase de stabilisation** : le chef code prépare un tableau des fonctions (interrupteurs, état des tests), et Cantin choisit celles qui sont allumées au lancement.
- **Issues GitHub** pour les nouvelles demandes entre Clément et le code : à **proposer** à Clément, avec bascule seulement s'il est d'accord.

**Jeu**
- Vitrine de la zone 6 : V0 `LastZoneBreakTime` = 6, soit 101 694 915 PV. Environ 2 s de marge à deux, impossible seul, même avec la potion.
- **Zone de référence des cadeaux (Cantin, 02/12, règle durable)** : partout où le calcul utilisait `bestZone` (J2, J4, J7, coffre de la semaine, paliers de temps de jeu de 15 et 60 min ; RewardService `referenceZone`), chaque cadeau gardant sa règle propre (zone courante, zone suivante ou contenu fixe selon sa configuration) ; pour ces cadeaux, la référence est la zone la plus élevée d'où le joueur a lui-même rapporté un objet de magasin à l'abri (aide à la casse permise ; zone du magasin d'origine), entier persistant `BestHeistZone` du profil, écrit à la confirmation serveur du rangement (UnboxService), qui ne monte qu'à un nouveau record et reste acquis si l'objet est vendu. Un cadeau ne le fait JAMAIS monter. Nouveau joueur : 1. `ZonesReached` reste la télémétrie de déplacement (simple entrée dans une zone, TelemetryService.checkZone), jamais la référence. Anciens profils, initialisation unique (validée le 02/12) : plus haute `Zone` des objets braqués encore possédés (`Source = "NPC"` et `AntiTheft == true`, marqueur posé seulement au rangement d'un objet braqué ; le poids n'est PAS une preuve, la migration des poids donne 10 kg à tout objet, cadeaux compris) ; sinon, braquages attestés (`Lifetime.Heists` > 0) ou compteur absent : plus haute zone de `ZonesReached` en approximation ; zéro fiable : 1. Limite connue : un joueur qui n'a gardé qu'un objet braqué de zone 1 repart à 1, et son prochain braquage réussi en zone 5 lui rend aussitôt la référence 5. Contenu du calendrier pour le DEV (02/12) : J7 = colis de la zone suivante (règle NextZone), plafonné à la dernière zone (zone 6 : Épique 60 %, Légendaire 30 %, Mythique 10 %) ; J2 encore à arbitrer avec Clément (préférence : colis de la meilleure zone braquée, au moins un Peu commun en zone 2). Effet mesuré (une partie représentative) : en zone 2, un Rare de zone 3 au J7 fait gagner 10 min sur l'entrée en zone 3 ; en zone 5 solo, le colis de zone 6 ne fait gagner du temps vers la Chainsaw que s'il sort un Mythique (10 % : 3 h 41 gagnées ; Légendaire 7 min ; Épique rien).
- **Zone 6 en solo (Cantin, 01/12, règle V1)** : la zone 6 est accessible seul avec l'équipement de fin de jeu. Armes de Clément dans son ordre : Angle Grinder (100 000, kit de référence de la zone 6, PV inchangés : 101 694 915, régénération et chrono de 8 s inchangés) → Chainsaw (140 000) → Magma Hammer (200 000). Avec Royal, la vitrine casse seul dans le chrono dès 157 600 de puissance (105 100 avec la potion de force) : Magma Hammer seul, Chainsaw avec la potion. Aucun verrou de deux joueurs côté serveur (vérifié le 01/12 : le duo ne venait que des dégâts) ; les deux armes s'achètent dès que l'argent est là, sans condition de zone. Les boutiques qui demanderont plusieurs joueurs sont prévues pour de futures zones, après la V1. À surveiller : les gants hydrauliques (pas en vente) plafonnent à la puissance d'Angle Grinder ; un joueur qui a la Chainsaw ou le Magma Hammer perdrait de la puissance en les équipant : à régler avant leur mise en vente.
- Taille selon le poids : **variante A**, soit ×160 à 10 000 kg (100 kg ×5, 500 ×12, 1 000 ×20, 2 500 ×40, 5 000 ×80, MaxVisualScale 160). Le plafond des présentoirs ne change pas.
- L-537 (seulement le trèfle qui grandit à l'ouverture), L-441 et L-538 (chance et cote « 1 IN N » qui montent de zone en zone) passent **en priorité**. **Purement visuel, aucun rééquilibrage.** Le chef code fait d'abord des propositions chiffrées, et Cantin choisit.
- L-524 : place LAB, **d'accord**.
- L-531 : zoom de l'arbre sur téléphone, **comme le recommande le chef code**. La reco est d'allumer `SkillTreePhoneZoom` en PROD une fois T-489 passé.
- L-534 : ce que remet à zéro la renaissance, **mis de côté**.

**Exceptions déjà faites, valables une seule fois**
- La finale (lot 6) a été poussée avant la fin de sa suite de bancs. Ça ne vaut que pour ce lot.
- Le profil TEST du joueur le plus riche a été remis à la version d'avant les deux objets trop forts du vieux fourgon. Le détail et le moyen d'annuler sont dans `grand-chef-etat.md`.

**Règles qui ne changent pas**
- Push : accord permanent du 14/11 avec « 0 échec ».
- Pas de Play par Claude dans le Studio partagé.
- Les tests en jeu sont faits par les humains.

## 2. Recommandations de l'IA externe (adoptées comme méthode de travail)

Le détail est dans la note de l'audit. L'essentiel :

1. **Première livraison des bancs, réduite.**
   - Le plan du lancement : la liste exacte des bancs avant l'exécution, extraite en deux temps du lanceur actuel.
   - Un dossier et un reçu par lancement.
   - Des verdicts clairs : succès, échec du jeu, `ERREUR_LANCEUR` (correctif non appliqué), `INCOMPLET` (interruption, avec la liste des manquants).
   - **Preuve de fin : la démonstration sur a262 (vert), a126 (erreur du lanceur) et un lancement interrompu exprès.** Un deuxième lancement ne doit rien toucher du premier, et un nouveau chef doit retrouver l'état sans relire la conversation.
   - Pas de reprise automatique dans cette livraison.
2. **Ensuite**, la sélection par impact, d'abord en observation seulement. Puis la mémoire des résultats, réservée aux succès déterministes avec une clé large. Puis la CI, si Clément est d'accord.
3. **Les correctifs empilés** sont gardés, mais rendus vérifiables (nombre de correspondances attendu). On migre ensuite d'abord ceux qui coûtent.
4. **Un banc ne recalcule jamais son attendu** avec la formule du jeu. a226 et a198 sont à réécrire en séparant trois choses : la valeur validée, la propriété de gameplay et le bon branchement.
5. **Plus de « une demande = un nouveau banc ».** Ce qui ne demande pas de modèle va à un script.
6. **Chaîne courte pour un petit correctif** : un agent livre le changement et sa preuve, le chef relit puis fusionne. 1 à 2 agents actifs. Le parallélisme seulement si les fichiers et les contrats ne se recouvrent pas.
7. **Boîte de réception** pour les demandes de Cantin, groupées par cause. Les urgences passent devant : perte de progression, achat non attribué, mauvaise cible de publication.
8. **La question à laquelle il faut toujours savoir répondre** : « Je peux tester mon correctif ? » → où jouer, quelle version, quoi vérifier, ce qui est déjà prouvé.
9. **Une ligne de publication** pour DEV et TEST : cible · révision des scripts · version de la place · ContractChecker · version publiée confirmée.
10. **LAB** : une expérience privée distincte. Avant chaque Play, contrôler le studio_id, le GameId et le PlaceId.
11. **Surveiller les agents et les bancs depuis l'extérieur de Claude**, avec une seule alerte par incident.
12. **Risques à fermer avant la sortie** :
    - l'argent au-delà de 2^53 (environ 9 Qa) ;
    - le gel du serveur à la tombée de la nuit (protocole de 15 min) ;
    - les vieux profils avec un tuto resté ouvert ;
    - l'unicité des achats et des attributions d'objets ;
    - la première boucle sur téléphone et à plusieurs ;
    - l'inventaire des remotes ;
    - les fonctions éteintes, qui doivent rester inertes ;
    - la vérification de « rallumable sans republier » sur un serveur déjà démarré.
    - avant d'ouvrir les ventes de boosts de luck et de tours de roue (Cantin, 01/12 ; L-583) : la vue « Détails des chances » (vrais % avant la dépense, données de `src/shared/ChanceDetails.luau`) accessible avant l'achat ; le refus par le SERVEUR des comptes que Roblox restreint est fait (01/12, `MonetizationService.PaidRandomPolicy`, banc a584 : reçus de la caisse, de ×3 Luck et de la Server Luck, tours de roue achetés ; tour gratuit ouvert à tous ; `Wheel.Extra` = tours ACHETÉS seulement : un tour gagné en jouant aurait besoin de son propre compteur) ; restent le produit ×3 Luck à brancher (étape séparée de l'ouverture des ventes), le futur produit de tours de roue (ExtraSpin.ProductId = 0) à brancher par `WheelService.AddSpins` dans le reçu, et la Server Luck achetée par un autre joueur : décidé (Cantin, 01/12, choix prudent, la doc de Roblox ne tranche pas ce cas collectif) : un compte restreint ou dont la règle est encore inconnue garde les chances gratuites (`OpenLuck.ServerLuckFor`, lu au tirage et à l'affichage : roue, colis, mutations, carte de chance, scène d'ouverture, bannière cachée ; `ChanceDetails.PartsOf(player)` donne à « Détails des chances » exactement ce que le serveur applique ; banc a584). Rayons : ils gardent la Server Luck (Cantin, 01/12 ; `drawRarity`, stock commun du serveur, le même pour tous) ; la fiche payante le montre en chiffres (`ChanceDetails.ShelfStock`, L-583). Règle gardée telle quelle (Cantin, 01/12) : en zones 3 à 6, la rareté la plus basse est à 0 % dès ×2, donc ×4 et ×8 donnent sur les rayons la même répartition que ×2 ; seuls leurs effets à l'ouverture continuent de monter.
    - contrôle serveur permanent validé par Cantin (01/12), pas d'interrupteur ; boutique fermée pour les offres encore en préparation. Chaque fenêtre d'achat d'un objet payant au hasard exige « allowed » du serveur (attribut `PaidRandomItems`) : cartes ×3 Luck et Server Luck, caisse exclusive (boutique Robux et caisse du hub), futur tour payant (`WheelController.CanBuySpins`, que son achat devra appeler). Avant d'allumer un produit, revérifier que tout nouveau chemin d'achat passe par ce contrôle.
    - suivi, deux cas distincts : **règle temporairement illisible** (sortie « règle illisible », télémétrie `PurchaseHeld` Stage `PolicyUnreadable`, rien dans le profil, le reçu repasse tout seul) et **reçu payé, restriction confirmée** (sortie « RESTRICTION CONFIRMÉE » avec PurchaseId, UserId et code d'aide ; `PurchaseHeld` Stage `Restricted` ; trace du profil `HeldReceipts[PurchaseId]` = produit, code, première et dernière fois, nombre de passages ; `MonetizationService.GetHeldReceipts(player)`).
    - procédure de prise en charge, V1 (Cantin, 01/12) : 1) le message d'achat bloqué dit « Don't buy it again: keep your support code XXXXXXXX and ask for help in our Roblox group » : le joueur garde son code et ne rachète rien ; 2) point d'entrée : le groupe Roblox du jeu, qui peut afficher la procédure publiquement ; chaque cas se traite en échange privé (Discord facultatif) ; si le joueur ne peut pas nous écrire en privé, on l'oriente vers le support officiel de Roblox (help.roblox.com, « contacter les créateurs d'une expérience ») ; 3) on vérifie que le reçu appartient bien au compte : le code ou le PurchaseId doit figurer dans `HeldReceipts` du profil de CE compte (UserId), ou dans la ligne « RESTRICTION CONFIRMÉE » de la sortie du serveur, qui porte l'UserId ; 4) le reçu reste en attente (NotProcessedYet) : si Roblox le représente (le jeu le relit au moins à la connexion suivante) et que la livraison devient permise, le produit est accordé une seule fois (PurchaseId noté dans Purchases, trace retirée) ; aucune livraison automatique n'est promise au joueur ; 5) si la restriction persiste, on ne livre jamais le contenu au hasard et il n'y a pas de compensation automatique en V1 : on peut fournir une attestation de non-livraison (produit, date, identifiant de reçu) pour une demande au support Roblox. La doc de Roblox ne décrit ni remboursement automatique ni remboursement par le créateur (vérifié le 01/12). `HeldReceipts` sert au suivi.
13. **Choix des modèles** : un script pour le déterministe, Haiku ou Sonnet à l'essai pour le simple et le borné, Opus ou Fable pour l'ambigu.

## 3. Points encore à arbitrer

**Par Cantin**
- La **liste des fonctions du lancement**, à partir du tableau que prépare le chef code.
- La **règle de push candidate** (texte de l'audit) : « aucun nouvel échec inexpliqué, aucune vérification requise manquante, contrôles critiques satisfaits », comparée par banc, assertion et signature normalisée, avec les signatures du typecheck. À décider **après** la fiabilisation des bancs.
- Le **seuil de changement de conversation** : l'IA externe conseille de changer à une frontière de travail claire plutôt qu'à 350 K. La règle des 350 K reste en vigueur tant que Cantin n'a pas tranché.
- Les **variantes visuelles de L-441 et L-538**, une fois les propositions chiffrées prêtes.
- **L'archivage** des anciennes sessions : le grand chef `local_1b8486f0-c8b6-4463-944c-3c70f3908090` et le petit chef 5 `local_c6b294d1-d79c-41c0-9f35-a7432cd4941a`.

**Avec Clément**
- Passer aux **Issues GitHub**.
- Une **vue courte de la liaison** au démarrage et un **CLAUDE.md allégé** : il faut l'accord de Clément et de Cantin.
- Une **CI GitHub Actions** sur son dépôt.

**À vérifier**
- Le joueur dont le profil TEST a été restauré n'avait-il pas fait d'achat en Robux après la version remise ?
