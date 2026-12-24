# Passation au chef code

Un seul bloc, **remplacé** à chaque passation (jamais empilé ; git garde les anciens). 12 Ko au plus. Rien de ce que disent déjà `CLAUDE.md`, la liaison, les skills ou `git log`. L'ancienne version (28/11 au 22/12) : `git show a1ec9d4d:docs/claude/passation-chef-code-2026-11-28.md`.

**À l'arrivée, le chef vérifie** qu'il trouve ici : le point de reprise, l'ordre de travail, les questions à Cantin, les règles. S'il manque quelque chose, il le dit à Cantin et le complète.

## 1. Point de reprise : 24/12, 19 h 51

- **Poussé** : tout, dernier `src` poussé = `1fd6b2d9`. **Studio** (`C:/StealAShop`) : à jour, comparé (13 groupes) ; son commit exact : dernière ligne de `agents/reserve-2112/ETAT.md`. Pour la suite, hors Play : `git -C C:/StealAShop merge --ff-only origin/main`, puis comparer `agents/reserve-2112/groupes-disque.py` et le même relevé en Luau (empreinte d'un octet sur 7, sans `\r`). L'id MCP de Studio change à chaque ouverture : `list_roblox_studios`.
- **Série complète** du 23/12 (43be471f) : 847/860 ; les 13 autres sont expliqués, corrigés et rejoués verts. Aucun rouge connu. Aucun agent ni programme en cours.
- PROD : version du 20/12 (`47120c77`). **Cantin a dit oui à la préparation** : contenu, ordre et retour arrière dans `docs/claude/publications/2026-12-23_prochaine-prod.md`. Il faut T-902, T-904, T-913 joués, puis son « oui, publie ». Zone 7 en PROD le 26/12 à 16 h si son essai passe.
- **Où Cantin joue** : dans Roblox Studio, place DEV (guide : `docs/claude/essais/2026-12-22_essais-cantin.md`). Plus jamais lui demander de publier le DEV ni d'ouvrir une clé Configs. Studio n'a pas accès aux sauvegardes : chaque Play repart d'un joueur neuf ; quitter/revenir et RESET (T-905, T-906) n'y sont pas testables.
- **Règle de Cantin (23/12)** : tout ce qui est codé s'allume au DEV, sauf refus ; argent, achats, sauvegardes, première minute : DEV seul jusqu'à son essai.

**Ajouté le 23/12 après 17 h, DEV seul, rien de joué** : zones 9, 10, 11 (seuls les objets posés sortent ; 12 ouverte le 24/12, 3 objets, sans Épique : pas de PROD ainsi), tapis 1 à 31, effets d'armes, gestes du bouton E, manette et marges télé, cadeaux Robux (`RobuxGiftDev`, écran posé, `RobuxGiftTiers` éteint), scène du camion (`TruckCutscene`, `TruckGuide`), événements en haut (`EventTop`), phrases du tuto (`TutoWhy`), cartes du bouclier branchées (cachées sans produits). DEV et PROD : événements jamais au-delà de la zone d'un joueur présent, fourgon jusqu'à la zone 6, caisses du camion et du fourgon plafonnées à la zone 6, icône des amis, prix centrés.

**Essais à lui proposer, dans l'ordre** : début du jeu (25 min) ; zone 7 à 11 (5 min) ; événements en haut (5 min) ; camion (4 min) ; cadeaux à deux ; zone 6 (3 min) ; manette (8 min). Fiches : `agents-rapport/` (zones9a12, eventtop, camion, manette).

**Décidé par Cantin le 24/12** : ne jamais lancer ni reproposer une demande de plus d'une semaine (dater la ligne L- d'abord) ; en haut de l'écran, jamais deux cartes l'une sur l'autre (`TopNoOverlap`, `UI/TopSpace`) ; cartes des caisses rares en haut ; nuit = moitié du jour (4 min, rue ouverte seulement) ; pas assez d'argent → proposer d'en acheter (`CashShortOffer`, L-1039).
**Faits le 24/12, DEV, rien de joué** (rapports `agents-rapport/*-2412.md`) : haut de l'écran sans chevauchement, icônes géantes du camion, choix du joueur pour un cadeau, nuit de 4 min, HUD à 5 px, zone 12 (3 objets), offre Speed au palier suivant (`SpeedOfferNextTier`) et boutique ouverte sur l'argent (`CashShortOffer`), relues par un relecteur profond, tuto sans « jump » (`TutoNoJump` : avancer suffit), tapis de tri, vue des chances (L-970), décor disco et volcan (`EventDiscoReflections`, `EventVolcano` : visible quand Clément pose ses modèles), textes des cartes Unlocked (L-1042), coche du tuto.
**Décidé par Cantin le 24/12, 16 h** : Luck permanente jusqu'à ×64, sans plafond, caisse payante comprise (L-1035) ; trois propositions d'achat à voir au DEV (Speed dans toutes les zones, arme suivante quand la vitrine est trop dure, présentoirs pleins) ; gadgets : attendre les modèles ; 14 armes des zones 7 à 12 : oui.
**Au DEV depuis le 24/12 au soir, rien de joué** : offres au bon moment, sortie du tapis (`TreadmillMoveExit`), barre d'attente du tuto (`TutoWaitBar`), ambiances de zone (`/moment`), écran de duel (`LockDuelIntro`), armes 7 à 12 (`ZoneWeapons3`, en vente avec modèle et animations), Luck ×64 (`LuckLadder`), nuit et alarme en panne (`NightQuests`, `/alarm`, `/dawn`), haut de l'écran (`TopBannerOrder`, `WantedFade`). Rapports `agents-rapport/*-2412.md`.
**En cours** : L-1049, articulations des avatars (`articulations-2412.md`). **À jouer une fois au calme** : la série complète des bancs ; les lots n'ont passé que leurs voisins (listes dans `armes7a12`, `sortietapis`, `duel`, `hautecran`, `quetesnuit`).
**Questions ouvertes à Cantin** : ×2 Luck payée 199 R$ (conseil : ×8) ; `BackPerMissedDay` à 0 (conseil : oui) ; mesures L-1048 (conseil : oui) ; passe ×2 Luck du DEV à 19 R$ (conseil : oui) ; Long Lock pendant une panne (conseil : sans effet). **Les poser une seule fois, tout à la fin** (24/12 : « tu me les gardes pour tout à la fin »). **Mur** : Cantin a répondu, samedi 02/01/2027 16 h (`NotBefore = 1798902000`) ; en PROD, poser `NextZone_UnixTime = 1798902000` (Creator Hub, Configs) : le droit `universe:write` manque à l'outil ; sans rien faire, la PROD y passe seule le 26/12 à 16 h.
**Passes Luck ×4 à ×64** : créées dans le DEV le 24/12 par Open Cloud (oui de Cantin), Ids dans `Config/ProductIds` avec le lot ; PROD à créer à la publication, avec ×2 Luck de 199 à 19 R$.
**Duel (L-1036, Cantin 24/12)** : aucun coup ne compte pendant l'écran de 1,5 s, le chrono de 15 s démarre après. **Tapis (Cantin 24/12 au soir, après essai)** : exactement comme avant, on saute pour descendre (L-608) ; `TreadmillMoveExit` et `TutoNoJump` éteints partout, « buggé » en jeu et cause pas encore trouvée : ne pas reproposer avant. **Tuto** : Hoverboard et TUTORIAL COMPLETE à la toute fin (`TutoHoverboardEnd`), aucune consigne après (`TutoAfterGuide` éteint).
**Conflit sur la liaison pendant un merge** : `py -I -X utf8 C:/StealAShop/agents/reserve-2112/fusion-liaison.py`, puis relire et valider.
**À coder ensuite** : L-1005 barre vers la zone suivante ; L-1044 frapper à travers sa vitrine ; L-1039 deux ajouts de la carte d'argent ; L-1048 mesures (après son oui) ; L-980 manette ; L-982 scènes, quand elles sont posées ; L-1046 serrurier. Plan de Clément : `docs/claude/notes/2026-12-24_tout_pour_la_mise_en_ligne.md`.
**Boutique v38** (L-1008) : prête côté code, les huit offres sans carte cachées ; `ExclusiveCrateFiveDev` allumé le 24/12 (panneau du hub à 5 cases posé). Reste à Clément de renommer l'écran ; d'ici là, la boutique du DEV n'a pas la caisse. PROD : `ExclusiveCrateFive`, écran et panneau dans la même version, après un achat essayé par Cantin (étapes : `agents-rapport/boutiquev38-2312.md`).
**Mise en ligne (Cantin, 24/12)** : tout reste allumé au DEV ; la nuit ouverte est **prévue pour la PROD**, comme le reste du dossier, mais rien ne part tant que les essais ne sont pas faits, et il peut encore la retirer : lui redemander avant de publier. Clément (L-1033) demande T-902, T-904 et T-913 dès que possible.
**Décidé le 23/12 au soir** : un joueur encore dans le tuto peut recevoir un cadeau Robux ; en zone 6, camion et fourgon ne donnent que des objets de zone 6.
**Attend Cantin** : les essais ci-dessus ; créer les produits du bouclier et des offres d'un coup, une fois la v38 prête ; paliers en cadeau ; notifications `GiftUnlocked` et `DailyReady` ; `docs/claude/topos/2026-12-23_choix-sans-toi.md`.
**Attend Clément** : L-1032 (visuels Speed et armes dans le tuto), L-1029 (`UI_TruckGuide` et 6 réponses), L-1030 (3 réponses, 3 looks), L-1028 (pose du corail et du coquillage), L-1008 (écran v38 à renommer), L-1031 (4 murs, socle), L-1039 (`UI_CashOffer`), L-1040 (textes du tuto en grand), L-977 (`SpeedOffer`, `SpeedButton`), L-970 (`PickTabs`, `Mutations`), L-1023 (modèles disco et volcan), L-1025 (`Content`, peut être posé), L-1008 (modèles de cartes, panneau à 5 cases), L-923, L-1024, L-1000.

Journal détaillé (hors git) : `agents/reserve-2112/ETAT.md`. Rapports : `agents-rapport/`. Texte du `CLAUDE.md` neuf : `docs/claude/organisation/2026-12-22_CLAUDE-propose.md`.

## 2. Décisions de Cantin du 22/12 (dernier mot)

- Panneaux : zone 2 à 3 000 de Speed, zone 3 à 300 000, zone 4 à 60 M (marteau 250 M $).
- Bonus de Speed à la première fois de chaque rareté dans chaque zone : 150 / 15K / 300K / 3M / 250M / 6B, **pour la personne qui ramène l'objet en dernier**. Zones 7 à 12 : seulement cette prime, **pas** de ×3 ; les heures de jeu ne changent pas quand on ajoute des zones.
- Fin de tuto : Hoverboard, verrou 3 min ; le Starter Pack ne s'ouvre seul qu'après qu'il a été exposé. Tuto à 8 consignes : dans la mise à jour **d'après** celle-ci.
- Caisse exclusive à 5 objets : 60 / 25 / 10 / 4 / 1 %, en vente dès le début ; une fois allumée en PROD, ne plus l'éteindre.
- Zone 7 : pack de Speed à 399 R$ accepté ; finir l'Index donne 6 Qa d'argent au lieu de la traînée.
- Bouclier de base : 1 h, 24 h, 72 h à **19, 59, 119 R$** (Clément et Cantin, 23/12), en heures réelles ; Lock 10 min sort de la boutique quand il est en vente ; 10 min offertes après le premier vol subi.
- Équipements : ni gifle ni taser en zone safe, pas de soda avec un objet volé ; piège, menottes et lasso permis sur un poursuivi.
- Défenses de boutique : les pièges restent ; caméras, radar, marquage, agent, garde, filet, trappe abandonnés pour l'instant.
- Demandes de Clément acceptées : L-1005, L-1007, L-1008. Bulle du tapis : taille actuelle gardée.
- Batte jugée côté frappeur (`BatServerRewind`) et prix des pièges : plus tard. Home run : aucun code avant l'animation.

## 3. Ce qui attend Cantin

Voir 1. Liste longue des choix : `docs/claude/topos/2026-12-23_choix-sans-toi.md`.

## 4. Attendu de Clément

L-981 icônes et dôme du bouclier (`BaseShieldUntil`, `BaseShieldTier`) · L-982 home run · L-983 visuels (panneau de boutique, défenseur, auras de série, mutations, équipements, `UI_LockTrap`) · L-985 panneau à 5 cases · L-987, L-988, L-998, L-1008 animations · L-990, L-993, L-1009, L-1011 zones 7 à 12 (rangées dans `ServerStorage/_ZonesAVenir`, sans tag) · L-995 titre « 5 MIN » à changer en « 1 MIN », **avant la PROD** · L-1000 CLAUDE.md · L-1005 pose du HUD · L-1007 `StolenLabel` et `FX_Coveted_1` à `_3` · `SpeedButton` de la carte d'aide (sans lui, l'offre ×2 Speed ouvre toute la boutique Robux) · `WIN_Plot_DisplayGlass`, `UI_TopItems`, `UI_UpdateLog`, `UI_Revenge`, `UI_StealWin`.

## 5. À la publication

Procédure : skill `interrupteurs-publication`, puis `docs/claude/notes/2026-12-17_publication-candidate.md` (étapes ; sa partie « branche candidate » est dépassée). PROD : seulement avec l'oui explicite de Cantin.

**Avant**
- `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : **22** attendus au 23/12 ; chacun a sa ligne et son essai dans la Réserve. Les dire à Cantin.
- `bash tools/ironix/bancs/publication-paires-banc/verifier.sh --env prod --repo C:/StealAShop`.
- Comparer Studio et le disque : `agents/reserve-2112/groupes-disque.py` (hors git) et le même relevé en Luau, et `InstanceFileSyncService:GetStatus` sur les 4 dossiers.
- `Odd_1` à `Odd_6`, ni plus ni moins, dans les deux écrans de la caisse actuelle : sinon elle n'est plus vendue.
- ContractChecker : aucune ligne rouge.
- Retirer de la copie les dossiers `_*`, `MapBackups`, `Previews`.
- **Jamais un dimanche soir** si `MoneyFixes2212` est allumé en PROD (le classement change le lundi à 0 h UTC).

**Chez Roblox**
- **Open Now 3 et 4 (PROD 3735790266 et 3735790374) doivent être EN VENTE** ; « Open Now (15 min) » devient « Open Now (24 min) » (3735790374, et OpenNow4 du DEV).
- Créer les notifications `GiftUnlocked` et `DailyReady`.
- **Fermer les anciens serveurs aussitôt** : sur un ancien serveur, Open Now à 39 R$ ne retirerait que 3 min d'un antivol de 16.
- Ensuite : essais gratuits ×2 Cash et ×2 Speed seulement (T-908) ; quelques jours après, mettre hors vente les 9 produits de serveur.
- Mur « prochaine zone » : il annonce le samedi 26/12 à 16 h, zone 7 éteinte ; clé Configs `NextZone_UnixTime` pour repousser (−1 : « SOON »).
- Avant d'allumer RESET en PROD : déclarer `ProfileBackup_{UserId}` au Creator Hub. Avant de vendre le bouclier en PROD : l'ancien RESET (`ProdProfileReset` éteint) efface encore les achats en attente (`PendingGrants`).
- **Une compétence neuve** (`DisplayGlass`) : publier le lot éteint, fermer les anciens serveurs, puis allumer par la clé Configs ; un ancien serveur efface le niveau acheté.
- `consoleEnabled` reste à false (liste d'ouverture dans la Réserve).

**Après** : une ligne dans `docs/claude/publications.md`.

## 6. Règles qui ne sont pas dans CLAUDE.md

- Quand une règle écrite et une décision plus récente de Cantin se contredisent, la plus récente gagne ; corriger l'écrit dans le même tour.
- **Confirmé par Cantin le 22/12** : on pousse quand il n'y a aucun nouvel échec de banc (les anciens : section 8). Une fonction neuve qui touche argent, achats, sauvegardes ou première minute reste au DEV seul jusqu'à ce qu'il l'ait jouée. `EarlyPrices`, `RarityDiscoverySpeed` et `TomorrowGift` sont déjà à `true` : T-902 et T-904 à jouer avant la PROD.
- N'écrire à Cantin que quand c'est fini, pour une question ou un blocage. Dans le compte rendu, dire d'abord les choix faits sans lui.
- Une demande neuve de Clément se présente à Cantin avant tout agent. « En réserve pour Clément » : rappel à Cantin, section F de la Réserve.
- Aucun Play lancé par Claude ; aucun essai au LAB (atelier de Clément).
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

Aucun attendu : toute la suite a été jugée banc par banc le 23/12 (`agents-rapport/rouges-*-2312.md`, `bancs-dev-2312.md`). **Un rouge s'examine.** `correctifsargentmut` demande `F104_DELAI=1500`. Une nouvelle zone ouverte au DEV fait rougir `zone7dev`, `zones8a12`, `armes812`, `zone7prep`, `zone7`, `unlockv5` : comptes à relever.
