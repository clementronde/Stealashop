# Passation au chef code

Un seul bloc, **remplacé** à chaque passation (jamais empilé ; git garde les anciens). 12 Ko au plus. Rien de ce que disent déjà `CLAUDE.md`, la liaison, les skills ou `git log`. L'ancienne version (28/11 au 22/12) : `git show a1ec9d4d:docs/claude/passation-chef-code-2026-11-28.md`.

**À l'arrivée, le chef vérifie** qu'il trouve ici : le point de reprise, l'ordre de travail, les questions à Cantin, les règles. S'il manque quelque chose, il le dit à Cantin et le complète.

## 1. Point de reprise : 26/12, fin de nuit

- **Poussé et dans Studio** : commit exact à la dernière ligne de `agents/reserve-2112/ETAT.md`. Pour la suite, hors Play : `git -C C:/StealAShop merge --ff-only origin/main`, puis comparer `agents/reserve-2112/groupes-disque.py` et `groupes-studio.luau` (14 lignes). L'id MCP de Studio change à chaque ouverture : `list_roblox_studios`.
- **PROD** : version du 20/12 (`47120c77`). **Cantin (26/12) : « on fait tout là, tu sors tout »** : Luck ×64, vengeance, bouclier de base, zones 7 à 12 et leurs armes, nuit. Ce n'est pas encore le « oui, publie ». Il joue d'abord les **sept essais** : `docs/claude/essais/2026-12-26_avant-publication.md` (essais, produits, ordre du jour J, ce qui ne sort pas). Dossier de publication : `docs/claude/publications/2026-12-23_prochaine-prod.md`.
- **Version de sortie** : branche locale `sortie-2612` (worktree du même nom), 77 interrupteurs passés à `true`, pas poussée. À refaire à partir de `main` si `main` a bougé : fusion, puis mêmes interrupteurs. `essai-*-2612` (worktrees `essai-A`, `-B`, `-C`) : essais locaux, jamais à pousser ; supprimables, demander à Cantin.
- **Grande vérification de la version de sortie** (926 bancs, tout allumé) : 707 verts ou sans objet, 219 rouges, **un seul défaut, mineur, corrigé** (un avertissement dans Studio). Avec les réglages de `main`, les 219 sont tous verts, dont 8 après accord à une décision de la nuit. Causes et liste : `docs/claude/notes/2026-12-26_verification-sortie.md`. Ces attentes de bancs se changent le jour où les interrupteurs passent dans `main`, pas avant.
- **Produits Robux de la PROD** créés le 26/12, tous **hors vente** ; Ids dans `Config/Monetization`. L'accès Open Cloud ne vaut que pour la place ouverte dans Studio : la PROD doit y être ouverte le jour J. Ancienne passe ×2 Luck (2130518376) → « ×8 Luck » à **99 R$, jamais 19**, juste avant de publier.
- **Où Cantin joue** : Studio, place DEV, à deux par Team Test. Jamais lui demander de publier le DEV. Studio ne garde pas les sauvegardes. Achats de test ouverts et gratuits.
- **Mur et fenêtre Rewards** : samedi 02/01/2027, 16 h. La PROD actuelle annonce encore le 26/12 à 16 h : vérifier la clé Configs `NextZone_UnixTime` (valeur `1798902000`).

**Fait dans la nuit du 25 au 26/12** (tout poussé, bancs verts) : sons des moments, muets tant que Clément n'a pas posé les siens (L-1057) ; 14 armes essayées en jeu (L-1034) ; panneau admin v3043 ; FLASHING LIGHTS (L-432) ; ailes de la 2e nuit (`NightWings`, DEV) ; coup de batte corps entier (`BatFullSwing`, attend l'animation `SwingBat_Full`) ; boutons REVENGE gris ; rouge #FF7A75 ; dôme du bouclier (`BaseShieldDome`) ; Hoverboard de fin de tuto présenté comme une récompense (`TutoGiftShown`, DEV). Rapports : `C:/StealAShop/agents/sons-2512/`.

**Vu en jeu par le chef** : sons (avec des sons d'essai), armes, panneau admin sur PC, flashs ; dôme posé, à la bonne couleur, puis retiré ; ailes portées. **Pas vu à l'écran** (PC en veille) : rendu du dôme et des ailes, boutons gris, textes du camion, fin de tuto, panneau admin au téléphone.

**Réponses de Cantin le 26/12** : Ninja Sushi au 2e jour, oui (codé, `DailyDay2Item`, DEV seul) ; vol rapide annulé, porte et vitrine d'un coup en réserve (éteints partout) ; rue ouverte la nuit en PROD, oui ; Clément pose jusqu'à ce qu'il ait fini et le dit en L-1059, puis copie. **Anti-triche : elle part avec cette sortie si T-912 passe** (oui de Cantin ; déjà allumée sur `sortie-2612`). RESET : après la sortie, sans republier (T-905, T-906).

**À coder ensuite** (Clément, après la sortie) : Index v20 (L-1064) ; « avant de partir » (L-1048) ; ouverture entière des caisses (L-1061) ; jeu sans le son (L-1062) ; cible qui encaisse (L-580) ; réserve d'objets (L-1058). **Inventaire (L-1065) : ne rien coder**, Clément le redessine. Récompenses des nuits 4 et 5 (L-1043). **Ne plus rien proposer** sur la sortie du tapis en marchant.

**Outils** : conflit de liaison pendant un merge : `py -I -X utf8 C:/StealAShop/agents/reserve-2112/fusion-liaison.py`, `git add`, puis `bash C:/StealAShop/agents/reserve-2112/valider-merge.sh "<message>"`. Un nouveau `require` dans un contrôleur casse les faux jeux d'une dizaine de vieux bancs : `notes/bancs-rouges-2212` les complète.

## 2. Décisions de Cantin (dernier mot)

- Panneaux : zone 2 à 3 000 de Speed, zone 3 à 300 000, zone 4 à 60 M (marteau 250 M $).
- Bonus de Speed à la première fois de chaque rareté dans chaque zone : 150 / 15K / 300K / 3M / 250M / 6B, **pour la personne qui ramène l'objet en dernier**. Zones 7 à 12 : seulement cette prime, **pas** de ×3 ; les heures de jeu ne changent pas quand on ajoute des zones.
- Fin de tuto : Hoverboard, verrou 3 min, tout à la fin (24/12) ; le Starter Pack ne s'ouvre seul qu'après qu'il a été exposé. Tuto à 8 consignes : dans la mise à jour **d'après** celle-ci.
- Caisse exclusive à 5 objets : 60 / 25 / 10 / 4 / 1 %, en vente dès le début ; une fois allumée en PROD, ne plus l'éteindre.
- Zone 7 : pack de Speed à 399 R$ accepté ; finir l'Index donne 6 Qa d'argent au lieu de la traînée.
- Bouclier de base : 1 h, 24 h, 72 h à **19, 59, 119 R$** (Clément et Cantin, 23/12), en heures réelles ; Lock 10 min sort de la boutique quand il est en vente ; 10 min offertes après le premier vol subi.
- Équipements : ni gifle ni taser en zone safe, pas de soda avec un objet volé ; piège, menottes et lasso permis sur un poursuivi.
- Défenses de boutique : pièges retirés le 25/12 ; caméras, radar, marquage, agent, garde, filet, trappe abandonnés pour l'instant.
- **24 et 25/12** : jamais deux cartes l'une sur l'autre en haut ; nuit de 4 min, rue ouverte ; Luck permanente jusqu'à ×64, sans plafond, caisse payante comprise ; un objet attrapé tombe toujours au sol ; jour de récompense manqué sans recul ; Long Lock sans effet pendant une panne ; duel : aucun coup pendant l'écran de 1,5 s ; cadeau Robux permis pendant le tuto ; en zone 6, camion et fourgon ne donnent que du zone 6 ; tuto : aucune consigne après la fin ; gadgets : attendre les modèles ; aucune demande de plus d'une semaine.

## 4. Attendu de Clément

L-1050 points 13, 16, 20 à 23, film court du home run, musiques `MUS_Event_*`, icônes de cinq trails, `UltraPerfRow` · L-1034 noms des coups des 14 armes, bélier et nigiri · L-1043 ouvriers et gyrophares de l'alarme · L-1049 quatre `HitPoint` de lampes · L-977 `SpeedButton` · L-970 `PickTabs`, `Mutations` · L-1029 `UI_TruckGuide` · L-1031 quatre murs et socle · L-1028 corail et coquillage · L-1032 visuels du tuto · L-981 icônes et dôme du bouclier · L-983 visuels · L-995 titre « 5 MIN » en « 1 MIN », **avant la PROD** · L-1007 `StolenLabel`, `FX_Coveted_1` à `_3` · `UI_TopItems`, `UI_UpdateLog`, `UI_Revenge`, `UI_StealWin`.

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

Aucun attendu sur `main` (série du 26/12). **Un rouge s'examine.** `correctifsargentmut` et `primemut` demandent `F104_DELAI=2400`. Une nouvelle zone ouverte au DEV fait rougir `zone7dev`, `zones8a12`, `armes812`, `zone7prep`, `zone7`, `unlockv5` : comptes à relever.
