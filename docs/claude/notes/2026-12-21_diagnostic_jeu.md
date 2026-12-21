# Diagnostic du jeu : pourquoi Steal a Shop est sous la médiane (21/12/2026)

Sources : `donnees_dashboard_2026-12-21.md` (même dossier), code `origin/main` lu en lecture seule (worktree `wt_lancement`), simulateur d'économie du dépôt (`tools/ironix/equilibrage/sim-v1/sim.sh`, mode rythme, PROD, profil débutant, objet du tuto réel, 101 parties ; lancé hors Studio, rien d'écrit dans le dépôt). Aucun Play.

## En bref

Le jeu perd ses nouveaux joueurs **entre le premier encaissement (vers 2 à 3 min) et la 5e minute** : 70 % encaissent, 36 % jouent encore à 5 min. À ce moment, le jeu ne leur donne **ni but proche** (la zone 2 demande environ 15 min de jeu), **ni récompense qui arrive** (le cadeau de fin de tuto se débloque 15 min après avoir été donné), **ni raison de revenir le lendemain** (le cadeau du J2 n'est pas annoncé, aucune notification pour lui). Les pubs Kids Select ont amené une audience qui part encore plus vite (1,3 min de session sur la meilleure pub). Le reste (accueil, boutique Robux) découle surtout de là.

## 1. À savoir avant de lire les chiffres

- **Deux versions de PROD se mélangent** dans la fenêtre de 7 jours : celle du 13/12 (sans le tuto V5/V7 ni le cadeau de fin) jusqu'au 18/12 midi, puis « DEV = PROD » (18/12, révision 21546370 la nuit du 18 au 19). Le cadeau de fin et son entonnoir TutoGift (L-940, 16/12) n'existent que depuis le 18/12 : **ses taux portent sur environ 3 jours**.
- **Les volumes ne collent pas entre eux** : 1 452 entrées dans l'entonnoir Onboarding en « 7 jours », pour un DAU moyen de 73 (70 nouveaux). La fenêtre réelle des entonnoirs est sans doute plus large que 7 jours : je ne compare que des taux à l'intérieur d'un même entonnoir.
- **« Zone 2 atteinte » (Progression) veut dire avoir marché au-delà de l'arche**, pas avoir la Speed pour y braquer : `TelemetryService.checkZone` (relevé toutes les 0,5 s de la position, hors zone safe). L'arche ne bloque personne.
- **« Offre regardée » (RobuxShop)** : sur téléphone, seul un défilement de 40 px compte (`Config/Funnels.luau`, étape View) ; le −58 % est en partie un artefact de mesure.

## 2. Causes classées par impact

| # | Cause | Stats touchées | Preuves |
| --- | --- | --- | --- |
| C1 | **Après le premier encaissement, plus de but atteignable dans la séance.** La zone 2 s'ouvre vers 15 min de jeu ; le revenu stagne (42 $/s à 5 min, 60 à 10 min) ; l'objectif de vitesse ne se voit que sur le tapis. | J1, temps de jeu, engagement | Calcul et simulateur (question 2) ; `Features.NextZoneTreadmillOnly = true` |
| C2 | **Le cadeau de fin de tuto arrive trop tard et se débloque trop tard.** Donné après le 2e vol guidé (ou 300 s), verrouillé 900 s, il ne rapporte rien pendant ce temps, peut être volé, et aucun achat ne le débloque d'un coup. 31 % des joueurs qui l'ont posé le voient déverrouillé. | J1, temps de jeu, conversion | `Config/Tutorial.luau` V5.Gift, `TutorialService.giveEndGift`, `UnboxService`, `Config/Monetization` OpenNow (question 1) |
| C3 | **Aucune raison de revenir connue au moment de partir.** Le cadeau du J2 (un objet de zone 3) n'est annoncé qu'après avoir réclamé celui du J1 ; la demande d'accord pour les notifications vient à 4 min (après le départ de la plupart) ; aucune notification « cadeau prêt » ni « objet déverrouillé ». | J1, J7 | `Config/Rewards.luau` (DailyJ2J7, Preview), `Config/Notifications.luau` (question 4) |
| C4 | **Une audience de pub qui ne reste pas.** 1 667 des 1 943 joueurs de la cohorte de 56 jours viennent des pubs ; la meilleure pub en CTR (avant_noel, 3,9 %) donne 1,3 min de session ; first_campaign (0,8 %) en donne 7,2. | J1, temps de jeu | Dashboard, section Pubs |
| C5 | **L'accueil ne nous montre presque pas.** 153 vues par jour, 1 joueur par jour (0,36 % sur 56 jours, médiane 2,36 %). Roblox teste peu un jeu à 3 % de J1, et l'icône actuelle est une poursuite générique sans objet ni vitrine. | Engagement accueil | Dashboard ; `page_du_jeu/icone.png` (question 6) |
| C6 | **Boutique Robux large, offre de départ tardive.** Environ 70 offres ; le Starter Pack (99 R$) s'ouvre seul 180 s après la fin du tuto ; pas d'essai gratuit des passes ; l'achat « Open Now » sur le cadeau ne retire que 3 min sur 15 pour 39 R$. Conversion déjà à la médiane (0,76 %), revenu par payeur juste dessous (61,5 contre 62,8 R$). | Revenu par payeur, conversion | `Config/Monetization.luau`, `Shared/AutoOffer.luau` (question 5) |
| C7 | **Frottements du tuto.** −10,3 % au dépôt de l'objet en boutique, −14,8 % au premier outil, −27,3 % entre l'objet exposé et la première amélioration. | J1, temps de jeu | Entonnoirs Onboarding et FirstSteps |

## 3. Réponses aux six questions

### Question 1 : pourquoi 64 % ne déverrouillent pas le cadeau de fin de tuto

- **Condition** : le cadeau (Galaxy Projector, `Z3_ProjecteurGalaxie`, Rare de zone 3, hors tirage) est donné par `TutorialService.giveEndGift` **après le second vol guidé, ou au bout de `SecondStealTimeout = 300` s** (`Config/Tutorial.luau`, V5). Il arrive donc vers 5 à 8 min de jeu.
- **Durée** : `Gift.LockSeconds = 900`. L'objet est posé au sol sous antivol (`AntiTheft = true, UnlockAt = maintenant + 900`). Un Rare ordinaire est verrouillé 20 s (`Config/ShelfOpen.AntiTheft`) : **le cadeau l'est 45 fois plus**. Pour le voir déverrouillé, il faut rester jusque vers **20 à 23 min de jeu**, ou revenir plus tard. La séance moyenne d'un nouveau dure 7,3 min.
- **Pendant le verrou, il ne rapporte rien** (jamais sur un présentoir sous antivol) **et il peut être volé** au sol par un autre joueur (`UnboxService`, `PvPService.StealFloorItem`). Le joueur ne gagne donc rien à rester.
- **Aucun achat ne le débloque d'un coup** : « Open Now » ne vend plus que 60 s (19 R$) et 180 s (39 R$) ; les paliers de 480 et 900 s ont été coupés le 25/11 parce que « l'antivol le plus long fait 180 s », avant l'arrivée du cadeau. `Monetization.OpenNowTier(900)` renvoie le dernier palier : **39 R$ pour retirer 3 min sur 15**, l'objet reste verrouillé 12 min. Un acheteur en sort déçu.
- **Clarté** : le message dit « YOU GOT A … / UNLOCKS IN 15 MIN » (`Tutorial.V5`). Rien ne rappelle le cadeau ensuite, ni en jeu ni par notification.
- **Mesure** : « déverrouillé » compte le joueur présent à l'heure du déverrouillage ou revenu après (`watchGiftUnlock`). Un « Open Now » acheté avance le déverrouillage sans avancer la mesure (commentaire de `TutorialService`).

Conclusion : le levier imaginé pour faire rester (L-940, « pour donner envie de rester ») se débloque après le départ de la plupart des joueurs. Sur 650 joueurs qui l'ont posé, 414 ne l'ont jamais vu débloqué.

### Question 2 : pourquoi 44 % ne dépassent pas la zone 1, et en combien de temps on atteint la zone 2

Valeurs de Config (PROD, table 2 « B/T », poids V2) :

- Speed demandée en zone 2 : **15 000** (`Config/Zones.luau`, `Zone2Easy`).
- Gain du tapis : 6 × 2^(niveau − 1) Speed par seconde (`Config/Training.luau`) : niveau 1 = 6/s, 2 = 12/s, 3 = 24/s, 4 = 48/s.
- Prix du tapis (`Config/Economy.luau`, WEIGHT_V2) : niveau 2 = 150 $, niveau 3 = 450 $, **niveau 4 = 34 000 $**, niveau 5 = 70 000 $.
- Revenu d'un nouveau après le tuto : l'objet du tuto, Jelly Double-Decker, **30 $/s** (médiane du simulateur).

Calcul à la main : le niveau 3 se paie en une demi-minute ; le niveau 4 demande 34 000 $, soit environ 19 min de revenu à 30 $/s. Au niveau 3, 15 000 / 24 = **625 s, soit 10,4 min de tapis sans s'arrêter** (environ 6 min si le joueur clique toutes les bulles ×2 à ×7 ; estimation de ma part, `Config/Bubbles.luau`).

Simulateur (101 parties, joueur débutant sans Robux, PROD, temps comptés depuis l'exposition de l'objet du tuto) :

| Repère | Aujourd'hui | Guidé par un objectif à l'écran | Variante 6b (prix du début revus) | 6b + guidé |
| --- | --- | --- | --- | --- |
| Revenu à 5 / 10 / 15 min | 42 / 60 / 97 $/s | — | 71 / 114 / 634 $/s | 49 / 56 / 991 $/s |
| Zone 2 ouverte (Speed et outil) | **12,2 min** | 8,1 min | 9,3 min | 8,1 min |
| Premier braquage en zone 2 | **14,6 min** | 11,5 min | 11,5 min | 11,5 min |
| Premier braquage en zone 3 | **51,6 min** | 48,4 min | 41,5 min | 33,0 min |
| Plus long creux sans hausse de 25 % (30 premières min) | 4,3 min | 4,3 min | 4,8 min | 4,7 min |

En ajoutant les 2 à 3 min du tuto, **un nouveau joueur peut braquer la zone 2 vers 17 min de jeu**. Le 11,5 min qui revient souvent vient de la nuit : le couloir ferme 2 min toutes les 10 min (8 min de jour), ce qui retarde le braquage même quand la zone est ouverte.

Pourquoi 44 % ne passent pas l'arche : la moitié des joueurs sont partis vers 2 min 30, avant même d'aller voir. Les 56 % qui « atteignent » la zone 2 y ont surtout marché ; sans la Speed, le vigile les rattrape. Le jeu ne mesure pas aujourd'hui la vraie étape (« Speed de la zone 2 atteinte »), mais il envoie déjà `FirstHeistZone` et `QuitAfter` (moment `Caught`), à lire dans les événements custom.

### Question 3 : pourquoi la moitié part vers 2 min 30 et 36 % seulement restent 5 min

- Vers 2 min 30, le joueur vient d'**encaisser pour la première fois** (70,5 % y arrivent). Le tuto lui demande ensuite d'acheter un outil (−14,8 %), puis de refaire un vol guidé avant le cadeau.
- **Après l'encaissement, le revenu ne bouge presque plus** : 42 $/s à 5 min, 60 $/s à 10 min (simulateur). La seule progression visible est le tapis, et le saut de prix 450 $ → 34 000 $ arrive tout de suite.
- **Aucun but n'est affiché hors du tapis** : la barre « Speed de la zone suivante » (`TreadmillGoalController`) ne descend sur le HUD que lorsque le joueur est sur le tapis (`NextZoneTreadmillOnly = true`). Les bandeaux « Unlock » (`UnlockBannerAction`) ne viennent que quand l'argent suffit, une fois par article. Les quêtes du jour (« Rob 3 stores »…) restent derrière un bouton.
- **Les récompenses de l'arrivée viennent trop tard** : demande d'accord pour les notifications à 4 min, Starter Pack 180 s après la fin du tuto, page Free Gift à 10 min (`Rewards.GroupGift.AutoOpenSeconds`), cadeau de fin à 20-23 min.
- La note d'équilibrage du 12/12 (`docs/claude/notes/2026-12-12_equilibrage-debut-v4.md`) disait déjà qu'il fallait un objectif à l'écran après le tuto (L-810) et des prix du début revus (L-802, variante 6b). **Ni l'un ni l'autre n'est dans le code de PROD** : les prix du tapis sont toujours 150, 450, 34 000.

### Question 4 : pourquoi les joueurs ne reviennent pas le lendemain

- **Récompense du J2 forte mais cachée** : J2 = un objet de zone 3 (`Rewards.DailyJ2J7`, ZoneBox « Zone3 »), J7 = Dragon Egg. Mais l'aperçu (`Rewards.Preview`, une fois par profil, dès le premier objet exposé) annonce le cadeau **du jour** (« Finish the tutorial to claim your daily gift: … »). Le message « Come back tomorrow for your next gift » ne part qu'après avoir réclamé le J1, ce que peu de nouveaux font avant de partir.
- **Notifications** : seulement trois moments (`Config/Notifications.luau` : gains hors ligne pleins, événement du samedi, boutique volée). Rien pour « ton cadeau du jour est prêt » ni « ton Galaxy Projector est débloqué ». La demande d'accord arrive après 240 s de jeu (`PromptDelay`), donc pour moins de 40 % des nouveaux. Roblox ne la montre pas aux moins de 13 ans, qui étaient visés par les pubs Kids Select.
- **Les gains hors ligne existent mais personne ne le sait** : 50 % du revenu pendant 2 h (`Config/Offline.luau`), soit environ 108 000 $ pour l'objet du tuto à 30 $/s, de quoi payer 3 niveaux de tapis. Je n'ai trouvé aucune annonce avant le départ (supposé).
- **Le cadeau verrouillé, qui se débloque même hors ligne, pourrait être la raison de revenir**, mais il n'est rappelé nulle part.

### Question 5 : la boutique Robux (405 ouvertures, 22 achats lancés, 6 réussis)

- **Offres** (`Config/Monetization.luau`) : 20 passes environ (×2 Cash 19 R$, ×2 Speed 19, ×4 Training 49, Auto Collect 99, VIP 249, +4 Displays 349, ×4 à ×64 Cash et ×8 à ×64 Speed de 49 à 799 R$, ×2 Luck 199…) et environ 50 produits (Starter Pack 99, packs d'argent 29 à 699, packs de Speed 19 à 399, Open Now 19 et 39, chance du serveur 19 à 99, ×2 de 30 min à 19, armes 19 à 499, trails 49 à 499, caisse exclusive 99 à 799, bulles payantes 2 à 19, ×2 hors ligne 49, « +1 LEVEL » du tapis).
- **Il y a déjà des offres pas chères** (bulles à 2-19 R$, ×2 de 30 min à 19 R$, Open Now à 19). Ce qui manque, c'est **une offre de départ mise en avant au bon moment** : le Starter Pack (×2 Cash 1 h + Hammer + 2 600 $, 99 R$, valable la première heure) ne s'ouvre seul que 180 s après la fin du tuto (`AutoOffer.StarterDelay`), alors que la moitié des joueurs sont partis.
- **Pas d'offre contextuelle** au moment où le joueur bloque : après une capture, la carte `HelpInvite` conseille seulement d'inviter un ami ; sur le cadeau verrouillé, « Open Now » ne retire que 3 min sur 15 (question 1).
- **Essais gratuits des passes** proposés par Roblox et pas activés (dashboard).
- 22 achats lancés pour 6 réussis (27 %) : ordre de grandeur courant pour une audience jeune, souvent sans Robux (supposé). **Ce n'est pas la priorité** : conversion à la médiane, revenu par payeur à 1,3 R$ de la médiane. Ces deux chiffres monteront surtout avec le temps de jeu.

### Question 6 : recommandations d'accueil à 0,36 %

- **Icône actuelle** (`page_du_jeu/icone.png`) : voleur cagoulé au pull rayé qui court avec un diamant, policier furieux derrière, route et ciel bleu, sans texte. Lisible, mais c'est la scène que montre tout le genre « braquage » : **aucune vitrine, aucune boutique, aucun chiffre** qui dise « Steal a Shop ».
- **Miniatures** : vigile endormi « DIAMOND +$897.43B/s », poursuites, « RUBY +$412.86B/s », « Diamond Dragon $977B/s MYTHIC ». Elles suivent la règle du « +$X/s », mais au moins une porte encore « YOU! », que la règle de Clément interdit.
- **Le nom affiché en français** (« Voler un magasin ») vaut pour les comptes français ; à vérifier pour les autres langues.
- **Ce qui pèse le plus** : Roblox ne montre un jeu sur l'accueil qu'en proportion de ses signaux de qualité (J1, temps de jeu). Avec 3 % de J1, il ne le teste que 153 fois par jour. Les pubs prouvent qu'une image peut faire 3,6 à 3,9 % de CTR : l'écart vient d'abord de l'icône, et aussi du peu de vues.

## 4. Plan : 10 correctifs, classés par gain attendu pour le coût

Les gains sont des estimations, sauf ceux tirés du simulateur. Une valeur de Config demande une republication ; le reste passe derrière un nouvel interrupteur `Features` (règle C2 : éteint en PROD jusqu'au test humain).

| # | Quoi | Où | Stat visée | Gain attendu | Coût | Interrupteur |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Cadeau de fin plus tôt et verrou court** : le donner dès la fin du premier vol (sans attendre le second vol ni les 300 s), verrou de 900 s ramené à 180 s (le palier Open Now à 39 R$ couvre alors tout le verrou), et un rappel « UNLOCKS IN 2:40 » au-dessus de l'objet. **À arbitrer par Cantin** : le Galaxy Projector (91 506 $/s) donné tôt ouvre la zone 3 en 11,6 min, puis aplatit tout (creux de 11,8 min, zone 4 à 1 h 13). Le Hoverboard (6 250 $/s, déjà cité dans L-940) donne la zone 2 en 11,4 min et la zone 3 en 36 min (simulateur). | `Config/Tutorial.luau` V5.Gift (`LockSeconds`, `ItemId`) ; ordre d'appel de `giveEndGift` dans `TutorialService` | TutoGift Unlocked (31 % → 60 % et plus visé), temps de jeu, J1 | Fort | Config seul pour le verrou et l'objet ; code Cantin (petit) pour le moment du don | Oui (ex. `TutorialGiftEarly`) |
| 2 | **Un but toujours visible après le tuto** : la barre « Speed 3 200 / 15 000 → ZONE 2 » reste sur le HUD hors du tapis (pas seulement dessus), avec une flèche vers le tapis ; une fois la zone ouverte, le prochain achat utile. C'est L-810, jamais fait. | `TreadmillGoalController` (le HUD existe) ; `NextZoneTreadmillOnly` | Temps de jeu, J1, braquages en zone 2 | Simulateur : zone 2 ouverte à 8,1 min au lieu de 12,2, braquée à 11,5 au lieu de 14,6 | Code Cantin (moyen), UI Clément (petite : le cadre existe) | Oui |
| 3 | **Prix du début revus (variante 6b de L-802)** : niveaux 5 à 10 du tapis, présentoirs 3 et 4, outil de zone 3. | `Config/Economy.luau` (WEIGHT_V2_PRICES) | Temps de jeu, J1 | Simulateur : revenu à 10 min 114 $/s au lieu de 60, première hausse de 25 % à 2,3 min au lieu de 4,5, zone 3 à 41,5 min (33 min avec le n° 2) | Config seul (déjà calculé, attend l'accord de Cantin) | Valeur de Config (ou poids derrière un interrupteur, comme `WeightIncomeV2`) |
| 4 | **Raison de revenir annoncée avant le départ** : montrer « Tomorrow: Zone 3 item! » dès que le J1 est réclamable, et faire réclamer le J1 à la fin du tuto (le J2 s'annonce alors tout de suite) ; demander l'accord pour les notifications au moment du cadeau (« We'll tell you when it unlocks ») plutôt qu'à 4 min. | `Config/Rewards.luau` (Preview, textes) ; `Config/Notifications.luau` (`PromptDelay`) ; `RewardService` | J1, J7 | Moyen à fort | Config seul pour `PromptDelay` et les textes ; code Cantin pour le moment de la demande et la réclamation du J1 | Oui |
| 5 | **Deux nouvelles notifications** : « Your Galaxy Projector is unlocked! » (heure connue : `UnlockAt`) et « Your daily gift is ready: Zone 3 item » au J+1. | `Config/Notifications.luau` (Moments), chaînes à créer sur le Creator Hub | J1 (joueurs de 13 ans et plus qui ont accepté) | Moyen | Code Cantin (petit), texte sur le Creator Hub | Oui (`ExperienceNotifications` existe) |
| 6 | **Pubs vers les 13 ans et plus** maintenant que le jeu est tous âges ; arrêter l'audience Kids Select ; juger chaque pub sur la séance, pas seulement sur le CTR (avant_noel : 3,9 % mais 1,3 min ; first_campaign : 0,8 % mais 7,2 min). | Gestionnaire des annonces | J1, temps de jeu, accord pour les notifications | Fort sur le J1 affiché (meilleur mélange de joueurs) | Marketing | — |
| 7 | **Nouvelle icône, testée en A/B** sur la base des pubs à 3,6-3,9 % : vitrine qui éclate, objet brillant porté, « +$X/s » avec flèche, visage du voleur en gros plan. Retirer « YOU! » des miniatures. | Page du jeu (Creator Hub) | Engagement accueil | Moyen (et plus de vues dès que le J1 monte) | Visuel Clément | — |
| 8 | **Starter Pack au bon moment** : l'ouvrir 30 à 60 s après le premier encaissement plutôt que 180 s après la fin du tuto ; le mettre en tête de la boutique. Activer les essais gratuits des passes ×2 Cash et ×2 Speed proposés par Roblox (vérifier d'abord que le code relit la possession d'un passe à chaque usage). | `Shared/AutoOffer.luau` (`StarterDelay`) ; Creator Hub | Conversion, revenu par payeur | Moyen | Config seul ; réglage du Creator Hub | Valeur de Config (`StarterPackAuto` existe) |
| 9 | **Offre utile quand le joueur bloque** : après une capture en zone 2 faute de Speed, la carte `HelpInvite` propose en plus « ×2 Speed 30 min — 19 R$ » (le produit existe). | `HelpInviteController`, `Config/HelpInvite` | Conversion | Faible à moyen | Code Cantin (petit), UI Clément (un bouton validé) | Oui |
| 10 | **Mesurer avant de corriger le tuto** : lire `QuitAfter` (moment), `SessionEnd` (phase, dernière action) et `TutorialStepTime` (déjà envoyés) pour les étapes « posé » (−10 %) et « 1er outil » (−15 %) ; ajouter l'étape « Speed de la zone 2 atteinte » à l'entonnoir Progression ; compter « déverrouillé » aussi après un Open Now. | Dashboard (événements custom) ; `Config/Funnels.luau` ; `TutorialService` | Tout (pilotage) | Indirect | Lecture : rien ; code Cantin : petit | Oui |

**Ordre conseillé** : 1, 2 et 3 ensemble (une seule version à tester par Cantin), puis 4 et 5, et en parallèle 6 et 7 qui ne touchent pas au code. Objectif : 8,2 % de J1, soit 2,4 fois le chiffre actuel. Aucun correctif seul n'y suffit ; c'est l'enchaînement « but visible, cadeau qui arrive pendant la séance, rendez-vous du lendemain annoncé, bonne audience » qui peut y mener.

## 5. Ce que le jeu fait déjà (donc pas proposé)

Quêtes du jour (3 par jour), roue gratuite quotidienne, récompenses de temps de jeu (5, 10, 15, 20, 30, 45 et 60 min ; 60 min = soucoupe de zone 5), calendrier J1 à J7, aperçu du cadeau du jour, cadeau du groupe avec ouverture seule à 10 min, objectif de vitesse sur le tapis, bandeaux « Unlock », conseil après capture, gains hors ligne (et ×2 payant), Starter Pack qui s'ouvre seul, aucune offre payante pendant le tuto, « +1 LEVEL » du tapis en Robux, Open Now sur un objet verrouillé, événements de départ (`QuitAnalytics`).

## 6. Vérifié dans le code, ou supposé

**Vérifié dans le code (`origin/main`, lecture seule)** :
- interrupteurs PROD cités (`Config/Features.luau`) ;
- cadeau de fin : objet, verrou, moment du don, antivol, rien gagné au sol, volable, mesure ;
- paliers Open Now (60 s / 19 R$, 180 s / 39 R$) et choix du palier pour 900 s ;
- Speed de la zone 2, gain et prix du tapis, définition de « zone atteinte » ;
- délais du Starter Pack (180 s), de la demande d'accord (240 s) et de la page Free Gift (10 min) ;
- moments de notification ; textes et règle de l'aperçu du cadeau du jour ; hors ligne 50 % pendant 2 h ;
- simulateur relancé le 21/12 sur ce code.

**Supposé ou à vérifier** :
- les gains attendus (sauf ceux du simulateur, qui suppose un joueur qui joue sans s'arrêter) ;
- l'effet des bulles (+70 % au plus) ;
- l'absence d'annonce des gains hors ligne avant le départ ;
- le comportement réel de l'écran Open Now sur le cadeau (non lancé en Play) ;
- que le code relit la possession d'un passe à chaque usage (pour les essais gratuits de Roblox) ;
- la disponibilité du test A/B d'icône pour ce jeu ;
- la fenêtre réelle des entonnoirs ;
- la part de moins de 13 ans dans l'audience des pubs.
