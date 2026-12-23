# Passation au chef code

Un seul bloc, **remplacé** à chaque passation (jamais empilé ; git garde les anciens). 12 Ko au plus. Rien de ce que disent déjà `CLAUDE.md`, la liaison, les skills ou `git log`. L'ancienne version (28/11 au 22/12) : `git show a1ec9d4d:docs/claude/passation-chef-code-2026-11-28.md`.

**À l'arrivée, le chef vérifie** qu'il trouve ici : le point de reprise, l'ordre de travail, les questions à Cantin, les règles. S'il manque quelque chose, il le dit à Cantin et le complète.

## 1. Point de reprise : 23/12 au matin

- **Poussé et dans Studio** : `ad601942` (3 h 30), puis les commits de la fin de nuit (`git log`). Lien Studio contrôlé, scripts identiques au dépôt.
- **Le DEV en ligne n'a pas encore ce code** : Cantin le publie le 23/12, place **v2870 ou plus** (Clément y a posé la rue de la zone 5, les cartes Unlocked v5 et la carte « caisse rare »).
- Dans la PROD : la version du 20/12 à 17 h 58 (`47120c77`).
- **Les trois documents du matin**, à lire avec Cantin : `docs/claude/topos/2026-12-23_topo.md` (tout ce qui a changé, ligne par ligne), `docs/claude/topos/2026-12-23_choix-sans-toi.md` (choix à trancher par numéro, essais dans l'ordre), et la liste « Tests à faire » de la liaison (T-902 à T-918).

**Dès que Cantin a publié le DEV**
1. Ligne dans `docs/claude/publications.md` (y ajouter aussi la PROD du 20/12, qui y manque).
2. Le dire à Clément dans la liaison : L-1005 (il lance `tools/clement/hud_v2_pose_2026-12-22.luau`, réponse prête dans `agents-rapport/hud-appareil-2212.md`) ; L-1008 et L-998 (ordre de pose des armes : `agents-rapport/armes9-2212.md`) ; L-1010 (animations des passants) ; L-1007 (`agents-rapport/convoite-2212.md`).
3. Boutique Robux v38 et caisse à 5 objets : même publication, la suivante ; prévenir Clément **la veille** (L-1008), puis `ExclusiveCrateFive` true / true.

**Codé, gardé hors du jeu jusqu'au choix de Cantin** (branches `worktree-agent-<id>`, à fusionner puis tester ; relecture profonde d'abord si argent)
| Quoi | Branche | À trancher |
| --- | --- | --- |
| Magasin vedette à l'aube | `ac4d21f80b2e7d85c` | l'idée ; zone 3 à +72 % sur la valeur des rayons |
| Quêtes élargies | `a536ba7220a3c08a1` (2d8039be, relue et corrigée) | l'idée ; bonus de 10 ou 5 min ; C44 |
| Prime sur le voleur en série | `a48411475eec705de` (34b7f6a8, relue et corrigée) | l'idée ; zone safe ; 10 ou 3 primes par jour |
| Décompte du Nouvel An | `aa96df86664b6e40f` | avant le 31/12 |
| Lock 30 min, porte et vitrine d'un coup, Quick Grab | `a9890a93b7bb7f174` (d03fd1ca, relue et corrigée) | prix, nombre de prises, limites A19 à A22 codées |
| Gamepass acheté pendant une panne de Roblox | `a4da4f74b2e8e6c47` (f5743ee4, relue) | C43 |
| L-1009 caméra du crochetage, L-1013 carte « caisse rare », L-1014 cartes Unlocked v5 | `a37423dd4e870e583` | demandes de Clément de la nuit |

**Recette de fusion de chaque branche** (conflits, bancs à inscrire, contrôles) : `agents-rapport/repetition-2312.md`. L'agent `afcb7ef1a8626248d` contient les six à la fois : ne pas fusionner.

Journal détaillé (hors git) : `agents/reserve-2112/ETAT.md`. Rapports : `agents-rapport/`. **`CLAUDE.md` neuf** : l'oui de Cantin est donné, celui de Clément est demandé (L-1000) ; texte prêt : `docs/claude/organisation/2026-12-22_CLAUDE-propose.md`.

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

Tout est dans `docs/claude/topos/2026-12-23_choix-sans-toi.md` (A : à trancher ; B : petits réglages ; C : questions ; D : essais). Avant la PROD, au minimum T-902, T-904 et T-913 (33 min).

## 4. Attendu de Clément

L-980 marges télé · L-981 icônes et dôme du bouclier (`BaseShieldUntil`, `BaseShieldTier`) · L-982 home run · L-983 visuels (panneau de boutique, défenseur, auras de série, mutations, équipements, `UI_LockTrap`) · L-985 panneau à 5 cases · L-987, L-988, L-998, L-1008 animations, **une fois le DEV publié** · L-990, L-993, L-1009, L-1011 zones 7 à 12 (rangées dans `ServerStorage/_ZonesAVenir`, sans tag) · L-995 titre « 5 MIN » à changer en « 1 MIN », **avant la PROD** · L-1000 CLAUDE.md · L-1005 pose du HUD · L-1007 `StolenLabel` et `FX_Coveted_1` à `_3` · `SpeedButton` de la carte d'aide (sans lui, l'offre ×2 Speed ouvre toute la boutique Robux) · `WIN_Plot_DisplayGlass`, `UI_TopItems`, `UI_UpdateLog`, `UI_Revenge`, `UI_StealWin`.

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

Les 46 bancs de l'ancienne liste relus un par un le 22/12 (`agents-rapport/bancs-rouges-2212.md`) : aucun vrai défaut du jeu, attentes mises à jour. **S'ils rougissent, c'est à examiner.** Reste rouge, exprès :

- **a312** : 2 échecs, `UI_GiftPicker` et `UI_LockTrap`, écrans ajoutés depuis la photo du contrat de novembre. Un troisième est à examiner.

Les 81 autres rouges trouvés sur `main` (18 au 22/12) jugés à leur tour dans la nuit du 23/12 : aucun vrai défaut du jeu, tous corrigés (`agents-rapport/rouges-a-2312.md`, `-b`, `-c`). `a247` et `a285` comptent les produits Robux reliés au nombre exact : ils rougiront au prochain produit créé, c'est voulu.

Nouveau rouge après une décision : l'attente se corrige dans le même lot que la règle, avec la date de la décision. Un interrupteur neuf à `X = true` rougit les bancs d'avant : couper X **et** XDev dans leur copie (`tools/ironix/bancs/notes/bancs-rouges-2212/enveloppe.sh`). Bancs hors dépôt : leurs attentes à jour sont dans ce même dossier.
