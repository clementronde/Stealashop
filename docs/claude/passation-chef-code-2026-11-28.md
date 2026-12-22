# Passation au chef code

Un seul bloc, **remplacé** à chaque passation (jamais empilé ; git garde les anciens). 12 Ko au plus. Rien de ce que disent déjà `CLAUDE.md`, la liaison, les skills ou `git log`. L'ancienne version (28/11 au 22/12) : `git show a1ec9d4d:docs/claude/passation-chef-code-2026-11-28.md`.

**À l'arrivée, le chef vérifie** qu'il trouve ici : le point de reprise, l'ordre de travail, les questions à Cantin, les règles. S'il manque quelque chose, il le dit à Cantin et le complète.

## 1. Point de reprise : 22/12 au soir

- **Tout est poussé** : code `20e37daf`, liaison et essais `a1ec9d4d`. Journal du doc partagé à jour (rév. 602).
- **Le DEV en ligne n'a pas ce code** : Cantin le publie. Lien Studio de `Shared` réparé le 22/12, 637 scripts sur 637 identiques à `20e37daf`.
- Dans la PROD : la version du 20/12 à 17 h 58 (`Publish-2012.rbxl`, VIP offert au gagnant du concours ; publiée par Cantin).

**À faire, dans l'ordre**
1. `git pull`.
2. **L-998, onze armes** : codé, fusionné (`d1d02af3`, `WeaponOwnAnims` true / true, banc `armes2212`), pas joué. **À la prochaine publication du DEV, le dire à Clément dans L-998** : il pose alors ses 18 animations. `Hit_Crowbar` sert encore à la pelle, la massue cactus et le piolet, `Hit_Sledge` au marteau de lave.
3. **L-999, bandeau des objets volés et carte PURCHASED** : demande neuve, à présenter à Cantin avant tout agent.
4. Question de Clément dans L-983 : `Assets/Workers`, `Assets/Construction` et `GuiAnimatorPlugin` peuvent-ils sortir ? Aucun chemin trouvé dans `src` ; vérifier d'où viennent les ouvriers de `WindowRepairWorkers` avant de dire oui.
5. Catalogue des zones 8 à 12 et objets de la zone 9 à coder (L-990).
6. **`CLAUDE.md` neuf** : l'oui de Cantin est donné (22/12), celui de Clément est demandé (L-1000). Texte prêt : `docs/claude/organisation/2026-12-22_CLAUDE-propose.md` ; à son oui, il remplace `CLAUDE.md`. Ancienne mémoire : `agents/memoire-avant-2212/` (hors git).

**À jouer par Cantin** : `docs/claude/essais/2026-12-22_essais-cantin.md` ; fiches critiques T-902 à T-908 dans la liaison.

Journal détaillé du 21 et du 22/12 (hors git) : `agents/reserve-2112/ETAT.md`. Rapports : `agents-rapport/`.

## 2. Décisions de Cantin du 22/12 (dernier mot)

- Zone 2 à 3 000 de Speed, zone 3 à 300 000. Zone 4 à 60 M : seulement après essai.
- Bonus de Speed à la première fois de chaque rareté dans chaque zone : 150 / 15K / 300K / 3M / 250M / 6B, **pour la personne qui ramène l'objet en dernier**, peu importe qui l'a porté entre.
- Fin de tuto : Hoverboard, verrou 3 min. Premier cadeau de temps de jeu à 1 min. Tuto à 8 consignes : dans la mise à jour **d'après** celle-ci.
- Caisse exclusive à 5 objets : 60 / 25 / 10 / 4 / 1 % ; les Gramophones déjà possédés passent aussi à ×25. Une fois allumée en PROD, ne plus l'éteindre.
- Zones : bonus ×3 à vie dès la zone 6, vitrines faisables seul dès la zone 7 (la zone 6 reste à deux), cinq armes neuves pour les zones 8 à 12.
- Ouvriers à chaque réparation, boutiques des joueurs comprises. Prix des équipements et valeurs du poids gardés, à juger en jeu. Batte jugée côté frappeur (`BatServerRewind`) : plus tard. « OTHERS' TRAILS » : la rangée reste.

## 3. Ce qui attend Cantin

**Questions**
1. L'offre Robux reste-t-elle visible pendant le mini-jeu du verrou ? (Aujourd'hui oui.)
2. Un RESET garde-t-il les packs d'argent, de vitesse et de tapis payés ? (Aujourd'hui perdus, la fenêtre le dit.)
3. Allumer RESET en PROD après T-905 et T-906 ? Allumer le bouton E dynamique en PROD après T-903 ?
4. Zone 7 : cinq points écrits dans la Réserve (ligne « Zone 7 »).
5. Chance sur la meilleure caisse de chaque zone, et plafond de la caisse exclusive (Réserve).
6. L-999.
7. Changer de conversation à une frontière de travail plutôt qu'à 350 K ?

**À lui dire**
- À 200 000 de Speed, le vigile de la zone 3 n'attrape que 2 fois sur 5. Un creux s'allonge après 11 min de jeu.
- Deux RESET de suite, puis RESTORE : on retrouve le profil d'après le premier RESET.
- Meilleur défenseur : un ami complice peut donner 12 points par heure.
- Un ami avancé peut offrir une rareté lointaine à un débutant (suite voulue de la règle du dernier porteur).
- Ne pas allumer d'essai gratuit pour VIP ni +4 Displays ; seulement ×2 Cash et ×2 Speed.

**Choix faits sans lui la nuit du 21/12, à redire s'ils ne l'ont pas été** : objets de 1 à 10 kg inchangés ; Open Now à 99 R$ retire 24 min ; crochetage, appui accepté jusqu'à 0,7 s de retard ; dézoom dès 10 studs, recul jusqu'à 150 ; objets translucides dès 90 kg environ ; passants loin des joueurs rafraîchis toutes les 0,5 s ; série de vols à 3, 5 et 10, perdue au moindre coup, pas sauvegardée ; défenseur, 1 point par voleur toutes les 5 min ; le propriétaire garde sa sortie par la vitre 10 s.

## 4. Attendu de Clément

L-980 marges télé · L-981 prix du bouclier · L-982 home run (**aucun code avant**) · L-983 visuels de la nuit (panneau de boutique, défenseur, auras de série, mutations, équipements, `UI_LockTrap`) · L-985 écran à 5 cases, `Odd_6` supprimée · L-987 et L-988 animations à poser **une fois le DEV publié** · L-990 et L-993 zones 7 et plus · L-994 `UI_Wanted` · L-995 titre « 5 MIN » à changer en « 1 MIN », **avant la PROD** · L-996 `BB_Prompt` · L-997 écran de récompense · L-977 et L-467 `SpeedButton`, `UI_StarterPack`.

## 5. À la publication

Procédure : skill `interrupteurs-publication`, puis `docs/claude/notes/2026-12-17_publication-candidate.md` (étapes ; sa partie « branche candidate » est dépassée). PROD : seulement avec l'oui explicite de Cantin.

**Avant**
- `bash .claude/skills/interrupteurs-publication/xdev-sans-prod.sh` : **8** attendus au 22/12 : `AdminForceUnbox`, `BubbleTrigger`, `CarryWeightPhysics`, `FallbackSignal`, `PerfDiag`, `ProdProfileReset`, `PromptDynamic`, `UnboxAudio61`. Les dire à Cantin.
- `bash tools/ironix/bancs/publication-paires-banc/verifier.sh --env prod --repo C:/StealAShop`.
- Comparer Studio et le disque : `agents/reserve-2112/compare-studio.py` (hors git), et `InstanceFileSyncService:GetStatus` sur les 4 dossiers.
- `Odd_1` à `Odd_6`, ni plus ni moins, dans les deux écrans de la caisse actuelle : sinon elle n'est plus vendue.
- ContractChecker : aucune ligne rouge. Lignes orange normales : les 9 `_Full` de `Hit_Light`, `Hit_Crowbar` et `Hit_Sledge` tant que Clément ne les a pas posés.
- Retirer de la copie les dossiers `_*`, `MapBackups`, `Previews`.

**Chez Roblox**
- « Open Now (15 min) » devient « Open Now (24 min) » : PROD 3735790374, et OpenNow4 du DEV.
- Créer les notifications `GiftUnlocked` et `DailyReady`.
- Après publication : essais gratuits ×2 Cash et ×2 Speed (puis T-908) ; fermer les anciens serveurs ; quelques jours après, mettre hors vente les 9 produits de serveur.
- Avant d'allumer RESET en PROD : déclarer `ProfileBackup_{UserId}` au Creator Hub (droit à l'effacement). Il s'allume ensuite sans republier : clé Configs `Feature_ProdProfileReset`, prise au prochain serveur.
- Pub du tapis (L-911) : activée le 22/12 ; carte à voir avec un vrai joueur.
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

## 8. Bancs rouges anciens (pas des défauts du jeu)

Les mêmes échecs existaient avant le 21/12. Une assertion de plus, ou un autre nom, est à examiner. Relevé du 22/12 : le refaire avant de s'y fier.

- **Attentes à mettre à jour** : l801, l800, grosobjets, etiquettetaille, tailleminimum, a188, crochetage, v22fixes, crochetarbre, cinemav22, lotl1612, tutodefend, a41-anim, a590, foule1612, l605, a159, profils (9), a98 (1), adminjournal (4), a08, a284, tutov4, tutov5, tutov7, tutogift, vitres889, fideliteb1 (13), a598 (5), promesses, l884, clement1412, a53, a61, a62, a105, a303, a309, zone2easy (depuis le 17/12).
- **a486** (économie) : sa passe « chance » plante au démarrage, 0 vérification. Elle teste le modèle « R2 » d'avant le 18/12, remplacé par `LuckP3` (banc `luckp3`, vert) : la retirer au prochain passage sur la Luck. Ses autres échecs comparent à des fichiers d'avant.
- **a09** (1 échec, « une entrée par marqueur du joueur ») : des animations à marqueur (ouverture des colis, entre autres) n'ont pas d'entrée dans `Anim/MarkerSounds` ; rouge avant et après L-998. Les coups d'armes ont tous la leur.
- **Ne pas adapter** : a312 (photo du contrat de novembre).
- **Script absent** : lockpicktiming, lockpicktimingcoupe, testprep. **Cause non cherchée** : a158.
