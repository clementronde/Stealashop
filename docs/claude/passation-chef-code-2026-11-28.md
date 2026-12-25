# Passation au chef code

Un seul bloc, **remplacé** à chaque passation (jamais empilé ; git garde les anciens). 12 Ko au plus. Rien de ce que disent déjà `CLAUDE.md`, la liaison, les skills ou `git log`. L'ancienne version (28/11 au 22/12) : `git show a1ec9d4d:docs/claude/passation-chef-code-2026-11-28.md`.

**À l'arrivée, le chef vérifie** qu'il trouve ici : le point de reprise, l'ordre de travail, les questions à Cantin, les règles. S'il manque quelque chose, il le dit à Cantin et le complète.

## 1. Point de reprise : 25/12, 2 h

- **Poussé et dans Studio** : commit exact à la dernière ligne de `agents/reserve-2112/ETAT.md`. Pour la suite, hors Play : `git -C C:/StealAShop merge --ff-only origin/main`, puis comparer `agents/reserve-2112/groupes-disque.py` et le même relevé en Luau (empreinte d'un octet sur 7, sans `\r`). L'id MCP de Studio change à chaque ouverture : `list_roblox_studios`.
- **Série complète** du 24/12 : 898 bancs sur `c1d329ae`, aucun défaut du jeu ; 15 attentes périmées corrigées (`notes/bancs-rouges-2212`), 2 délais rejoués verts. Rejouée sur le code final (`89f8f83c`, 899 bancs) : aucun défaut du jeu ; 3 attentes corrigées (a316, a41-main, lotl1612), rejouées vertes.
- PROD : version du 20/12 (`47120c77`). **Cantin a dit oui à la préparation** : contenu, ordre et retour arrière dans `docs/claude/publications/2026-12-23_prochaine-prod.md`. Il faut T-902, T-904, T-913 joués, puis son « oui, publie ». Zone 7 en PROD le 26/12 à 16 h si son essai passe.
- **Où Cantin joue** : dans Roblox Studio, place DEV (guide : `docs/claude/essais/2026-12-22_essais-cantin.md`). Plus jamais lui demander de publier le DEV ni d'ouvrir une clé Configs. Studio n'a pas accès aux sauvegardes : chaque Play repart d'un joueur neuf ; quitter/revenir et RESET (T-905, T-906) n'y sont pas testables.
- **Règle de Cantin (23/12)** : tout ce qui est codé s'allume au DEV, sauf refus ; argent, achats, sauvegardes, première minute : DEV seul jusqu'à son essai.

**Au DEV depuis le 23/12** : zones 7 à 12 (12 : 3 objets, sans Épique, pas de PROD ainsi), effets d'armes, bouton E, manette et télé, cadeaux Robux (`RobuxGiftDev`), scène du camion, événements en haut (`EventTop`), phrases du tuto (`TutoWhy`), cartes du bouclier (cachées sans produits).

**Essais à lui proposer, dans l'ordre** : début du jeu (25 min) ; zone 7 à 11 (5 min) ; événements en haut (5 min) ; camion (4 min) ; cadeaux à deux ; zone 6 (3 min) ; manette (8 min). Fiches : `agents-rapport/` (zones9a12, eventtop, camion, manette).

**Décidé par Cantin le 24/12** : aucune demande de plus d'une semaine (dater la ligne L- d'abord) ; jamais deux cartes l'une sur l'autre en haut (`TopNoOverlap`) ; nuit de 4 min, rue ouverte ; Luck permanente jusqu'à ×64 sans plafond, caisse payante comprise (passes créées au DEV ; PROD : à créer à la publication) ; offres Speed, arme et présentoirs au bon moment, à voir au DEV ; gadgets : attendre les modèles ; 14 armes des zones 7 à 12 : oui ; pas assez d'argent → la carte puis la boutique (L-1039).
**Au DEV depuis le 24/12** : la liste, les interrupteurs et l'essai de chacun sont dans `docs/claude/RESERVE-prochaines-MAJ.md` et `agents-rapport/*-2412.md`. Attendent un modèle de Clément : `ZoneGoalV9`, carte d'argent, armes 7 à 12. Commandes d'essai : `/moment`, `/alarm`, `/dawn`, `/bubble`, `/shield`.
**Joué par le chef dans Studio le 24/12, sans image** (PC en veille ; méthode : mémoire `reference-studio-partie-a-deux`) : tuto entier par trois joueurs, vol, défense, duel, home run, coup à travers la vitre, police, capture et chute, départ avec un objet volé, achats, alarme en panne : tout bon, aucune erreur de script. **Reste à regarder** : tout le visuel, l'interface et les sons.
**Joué par le chef le 25/12** : les 26 armes en vente (attente et coups), bouclier (T-915), pièges (T-918), objet convoité (T-916) : tout bon.
**Qui joue la suite (Cantin, 25/12, 2 h)** : « la liste des tests, on va les faire, on va continuer nous-mêmes à 2 ». Le chef ne joue plus la liste, ne lance pas de Play pendant qu'ils testent ; il corrige ce qu'ils remontent et retire les lignes T- passées.
**En cours** : rien.
**Questions ouvertes à Cantin** : ×2 Luck payée 199 R$ (conseil : ×8) ; `BackPerMissedDay` à 0 (conseil : oui) ; passe ×2 Luck du DEV à 19 R$ (conseil : oui) ; Long Lock pendant une panne (conseil : sans effet). Posées une fois, à la fin du travail. **Mur** (samedi 02/01/2027, 16 h) : en PROD, poser `NextZone_UnixTime = 1798902000` (Creator Hub, Configs) : le droit `universe:write` manque à l'outil ; sans rien faire, la PROD y passe seule le 26/12 à 16 h.
**Tapis (Cantin 24/12, après essai)** : exactement comme avant, on saute pour descendre (L-608) ; `TreadmillMoveExit` et `TutoNoJump` éteints partout : ne rien reproposer avant d'avoir trouvé pourquoi c'était « buggé ». **Tuto** : aucune consigne après la fin (`TutoAfterGuide` éteint). **Duel** : aucun coup pendant l'écran de 1,5 s.
**Conflit sur la liaison pendant un merge** : `py -I -X utf8 C:/StealAShop/agents/reserve-2112/fusion-liaison.py`, `git add`, puis toujours `bash C:/StealAShop/agents/reserve-2112/valider-merge.sh "<message>"` (refuse s'il reste une marque ; deux fusions du 24/12 en avaient gardé).
**À coder ensuite** : noms des coups des 14 armes quand Clément les redonne (une ligne par arme dans `Config/Tools`, L-1034) ; L-1046 serrurier ; aura, arme et objet des nuits (L-1043) ; comprendre la sortie du tapis en marchant avant toute nouvelle proposition. Plan de Clément : `docs/claude/notes/2026-12-24_tout_pour_la_mise_en_ligne.md`.
**Boutique v38** (L-1008) : posée et renommée par Clément (v2980), la caisse à 5 objets se vend au DEV. PROD : `ExclusiveCrateFive`, écran v38 et panneau du hub à 5 cases dans la même publication, après un achat essayé par Cantin (étapes : `agents-rapport/boutiquev38-2312.md`).
**Mise en ligne (Cantin, 24/12)** : tout reste allumé au DEV ; la nuit ouverte est **prévue pour la PROD**, comme le reste du dossier, mais rien ne part tant que les essais ne sont pas faits, et il peut encore la retirer : lui redemander avant de publier. Clément (L-1033) demande T-902, T-904 et T-913 dès que possible.
**Décidé le 23/12 au soir** : un joueur encore dans le tuto peut recevoir un cadeau Robux ; en zone 6, camion et fourgon ne donnent que des objets de zone 6.
**Attend Cantin** (longue liste : `docs/claude/topos/2026-12-23_choix-sans-toi.md`) : les essais ci-dessus ; créer les produits du bouclier et des offres d'un coup, une fois la v38 prête ; paliers en cadeau ; notifications `GiftUnlocked` et `DailyReady`.

Journal détaillé (hors git) : `agents/reserve-2112/ETAT.md`. Rapports : `agents-rapport/`. Texte du `CLAUDE.md` neuf : `docs/claude/organisation/2026-12-22_CLAUDE-propose.md`.

## 2. Décisions de Cantin du 22/12 (dernier mot)

- Panneaux : zone 2 à 3 000 de Speed, zone 3 à 300 000, zone 4 à 60 M (marteau 250 M $).
- Bonus de Speed à la première fois de chaque rareté dans chaque zone : 150 / 15K / 300K / 3M / 250M / 6B, **pour la personne qui ramène l'objet en dernier**. Zones 7 à 12 : seulement cette prime, **pas** de ×3 ; les heures de jeu ne changent pas quand on ajoute des zones.
- Fin de tuto : Hoverboard, verrou 3 min, tout à la fin (24/12) ; le Starter Pack ne s'ouvre seul qu'après qu'il a été exposé. Tuto à 8 consignes : dans la mise à jour **d'après** celle-ci.
- Caisse exclusive à 5 objets : 60 / 25 / 10 / 4 / 1 %, en vente dès le début ; une fois allumée en PROD, ne plus l'éteindre.
- Zone 7 : pack de Speed à 399 R$ accepté ; finir l'Index donne 6 Qa d'argent au lieu de la traînée.
- Bouclier de base : 1 h, 24 h, 72 h à **19, 59, 119 R$** (Clément et Cantin, 23/12), en heures réelles ; Lock 10 min sort de la boutique quand il est en vente ; 10 min offertes après le premier vol subi.
- Équipements : ni gifle ni taser en zone safe, pas de soda avec un objet volé ; piège, menottes et lasso permis sur un poursuivi.
- Défenses de boutique : les pièges restent ; caméras, radar, marquage, agent, garde, filet, trappe abandonnés pour l'instant.
- Batte jugée côté frappeur (`BatServerRewind`) et prix des pièges : plus tard. Home run : aucun code avant l'animation.

## 4. Attendu de Clément

L-1039 `UI_CashOffer` · L-1005 modèle de barre v9 · L-1034 attaques des 14 armes et nigiri · L-1043 écrans de l'alarme, aura, arme et objet des nuits · L-1040 quatre sons du tuto · L-1049 quatre `HitPoint` de lampes · L-977 `SpeedButton` (sans lui, l'offre ×2 Speed ouvre toute la boutique) · L-970 `PickTabs`, `Mutations` · L-1029 `UI_TruckGuide` · L-1031 quatre murs et socle · L-1028 corail et coquillage · L-1032 visuels du tuto · L-981 icônes et dôme du bouclier · L-983 visuels (défenseur, auras de série, mutations, `UI_LockTrap`) · L-995 titre « 5 MIN » en « 1 MIN », **avant la PROD** · L-1007 `StolenLabel`, `FX_Coveted_1` à `_3` · `UI_TopItems`, `UI_UpdateLog`, `UI_Revenge`, `UI_StealWin`.

## 5. À la publication

Procédure : skill `interrupteurs-publication`, puis `docs/claude/notes/2026-12-17_publication-candidate.md` (étapes ; sa partie « branche candidate » est dépassée). PROD : seulement avec l'oui explicite de Cantin.

**Avant**
- `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : **22** attendus au 23/12 ; chacun a sa ligne et son essai dans la Réserve. Les dire à Cantin.
- `bash tools/ironix/bancs/publication-paires-banc/verifier.sh --env prod --repo C:/StealAShop`.
- Comparer Studio et le disque : `agents/reserve-2112/groupes-disque.py` (hors git) et le même relevé en Luau, et `InstanceFileSyncService:GetStatus` sur les 4 dossiers.
- La caisse : autant de cases `Odd_<n>` que d'objets (5 avec `ExclusiveCrateFive`) dans les deux écrans, sinon elle n'est plus vendue.
- ContractChecker : aucune ligne rouge.
- Retirer de la copie les dossiers `_*`, `MapBackups`, `Previews`.
- **Jamais un dimanche soir** si `MoneyFixes2212` est allumé en PROD (le classement change le lundi à 0 h UTC).

**Chez Roblox**
- **Open Now 3 et 4 (PROD 3735790266 et 3735790374) doivent être EN VENTE** ; « Open Now (15 min) » devient « Open Now (24 min) » (3735790374, et OpenNow4 du DEV).
- Créer les notifications `GiftUnlocked` et `DailyReady`.
- **Fermer les anciens serveurs aussitôt** : sur un ancien serveur, Open Now à 39 R$ ne retirerait que 3 min d'un antivol de 16.
- Ensuite : essais gratuits ×2 Cash et ×2 Speed seulement (T-908) ; quelques jours après, mettre hors vente les 9 produits de serveur.
- Mur « prochaine zone » : samedi 02/01/2027 à 16 h, zone 7 éteinte ; clé Configs `NextZone_UnixTime` pour repousser (−1 : « SOON »).
- Avant d'allumer RESET en PROD : déclarer `ProfileBackup_{UserId}` au Creator Hub. Avant de vendre le bouclier en PROD : l'ancien RESET (`ProdProfileReset` éteint) efface encore les achats en attente (`PendingGrants`).
- **Une compétence neuve** (`DisplayGlass`) : publier le lot éteint, fermer les anciens serveurs, puis allumer par la clé Configs ; un ancien serveur efface le niveau acheté.
- `consoleEnabled` reste à false (liste d'ouverture dans la Réserve).

**Après** : une ligne dans `docs/claude/publications.md`.

## 6. Règles qui ne sont pas dans CLAUDE.md

- Quand une règle écrite et une décision plus récente de Cantin se contredisent, la plus récente gagne ; corriger l'écrit dans le même tour.
- **Confirmé par Cantin le 22/12** : on pousse quand il n'y a aucun nouvel échec de banc (les anciens : section 8). Une fonction neuve qui touche argent, achats, sauvegardes ou première minute reste au DEV seul jusqu'à ce qu'il l'ait jouée. `EarlyPrices`, `RarityDiscoverySpeed` et `TomorrowGift` sont déjà à `true` : T-902 et T-904 à jouer avant la PROD.
- N'écrire à Cantin que quand c'est fini, pour une question ou un blocage. Dans le compte rendu, dire d'abord les choix faits sans lui.
- Une demande neuve de Clément se présente à Cantin avant tout agent. « En réserve pour Clément » : rappel à Cantin, section F de la Réserve.
- Depuis le 24/12, Claude joue lui-même ses Play dans Studio, place DEV, à la fin d'un lot (mémoire `reference-studio-partie-a-deux`) ; aucun essai au LAB (atelier de Clément).
- Après chaque push : « Contexte : N K / 400 K — on continue » ou « passation proposée » (vers 350 K, jamais au milieu d'une tâche), mesuré avec `get_usage`.
- Travail en parallèle sans plafond, un seul agent par fichier. Rien ne change dans `src` pendant qu'un lancement de bancs tourne sur le dépôt.

**Règles de jeu durables**
- Cadeaux : la zone de référence est la plus haute d'où le joueur a lui-même rapporté un objet (`BestHeistZone`, 02/12).
- Dans un magasin PNJ, le chrono ne sert qu'à casser la vitrine ; dedans, le danger vient de la ronde et de la lampe, qui dit vrai (05/12).
- Achat payé mais bloqué par la restriction d'un compte : le joueur garde son code d'aide et ne rachète rien ; on vérifie `HeldReceipts` sur SON profil ; on ne livre jamais le contenu au hasard, au plus une attestation pour le support Roblox. Procédure entière (01/12) : `.claude/skills/interrupteurs-publication/references/achat-bloque.md`.
- Server Authority de Roblox : pas avant que les testeurs signalent souvent des captures où le vigile paraît trop loin (10/12).

## 7. Recettes

- **Bancs** : skill `bancs`. `bash tools/ironix/bancs/lanceur/bancs.sh lancer --repo <dépôt> <ids>` ; `--jobs 4` à `6` si des agents en lancent aussi (sinon des DELAI). État d'un banc : `bancs.sh historique <id>`. Inscrire : `python agents/reserve-2112/inscrire.py <id>`.
- Le lanceur et beaucoup de bancs vivent **hors dépôt, sur ce PC seul** : `C:\Users\ironi\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_8069c51a-7fa2-4234-b865-b99cadfc62e3\`. Aucune sauvegarde (dette du 29/11). La mémoire de Claude aussi : `C:\Users\ironi\.claude\projects\C--StealAShop\memory\`.
- **Typecheck** : 28 erreurs connues (ancien solveur), 1 (nouveau, `Audio61.luau` de Clément).
- **Push** : `git pull` et `git push` en deux appels, sans pipe ni rebase ; `git add` de fichiers nommés ; `git diff --cached --stat` relu.
- **Liaison** : numéro L- vérifié sur `origin/main` juste avant d'écrire ; modifier la ligne voulue seulement. Contrôle de la place : `bash tools/ironix/contrat/controle-studio.sh`.
- `StoreHeistService` et `GuardService` sont au plafond de 200 locales : passer par un champ de table.

## 8. Bancs rouges anciens

Aucun attendu (série du 24/12). **Un rouge s'examine.** `correctifsargentmut` et `primemut` demandent `F104_DELAI=2400`. Une nouvelle zone ouverte au DEV fait rougir `zone7dev`, `zones8a12`, `armes812`, `zone7prep`, `zone7`, `unlockv5` : comptes à relever.
