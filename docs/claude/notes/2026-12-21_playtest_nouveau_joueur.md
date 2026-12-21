# Test en jeu « nouveau joueur » — Studio DEV, 21/12/2026

Tâche 1 du plan de Clément (`_Vault/Plan_taches_2026-12-21.md`). Testé par Claude, sous-agent du Chef de projet, dans le Studio DEV « Voler un magasin [DEV] » (place 131580149465482), en Play Solo. Le Play a été autorisé par Clément le 21/12. Codex (gpt-6.3-astra) a joué aussi et a noté ce rapport (section 9).

## Réponse courte

- **Speed réelle du tapis** (mesurée à l'écran et au serveur) :
  - niveau 1 : **6/s** ;
  - niveau 2 : **12/s** ;
  - niveau 3 : **24/s** ;
  - avec les bulles cliquées : environ 31,5/s.
  - « 1 par seconde », c'était l'ancienne table 1. Elle n'est plus active.
- **Atteindre 15 000 de Speed** a pris **20 min 24 s** de vrai jeu, sans admin. Un humain mettrait environ 13 à 17 min (estimation).
- **Mais 15 000 n'est pas un vrai verrou.** Mesuré sur 14 tentatives de braquage en zone 2, dont 10 poursuites avec l'objet (passes 3 et 4, même magasin, même outil, même chemin) :

  | Speed | Fuites avec l'objet | Écart au vigile au passage dans la zone safe (x ≈ 7) |
  | --- | --- | --- |
  | 420 (2,8 % du panneau) | **4 réussies sur 5**, 1 attrapé 38 studs avant la zone safe | 18 et 21 studs (minimum en route : 10 et 15 ; capture à 4) |
  | 3 000 | 2 sur 2 | 20 et 31 |
  | 7 500 | 2 sur 2 | 26 et 33 |
  | 15 000 | 1 sur 1 (+1 essai attrapé dans le magasin par le vigile de ronde, avant d'ouvrir le colis) | 83 |

  La Speed donne de la marge, mais elle n'est pas nécessaire pour réussir en zone 2. Elle change peu la course : la marche passe de 49,8 à 61,6 studs/s (+24 %) entre 420 et 15 000.
- **Pourquoi** (lu dans le code, `Config/Chase` l. 382-407) : la « rampe » qui fait du panneau le vrai minimum d'une fuite ne vaut que pour les zones 3 et 6 (`Ramp.Zones = { [3] = true, [6] = true }`).
  - En zone 2, le vigile part à 40 studs/s (c'est le chiffre du journal serveur, au départ seulement), fait des pointes de 123 à 262 studs/s, puis suit à peu près à la vitesse du porteur.
  - Sous le panneau, `CloseFactor = 2` double son rapprochement (l. 404-407), mais sans la rampe cela n'a pas suffi : sur les essais mesurés, il n'a attrapé que lors d'un départ moins bon (écart de 66 studs au lieu de 85-99).
  - Mon premier rapport disait « le vigile court à 40 studs/s, moins vite que le joueur » : **c'était faux**, Codex l'a relevé dans le code et la passe 4 l'a mesuré.
- **Ce qui gêne le plus** : le HUD dit « SPEED REQUIRED 15K » et pousse le joueur à rester **7 à 10 min sur le tapis** alors que 420 suffit le plus souvent. Ni l'arche ni le jeu ne lui disent qu'il peut déjà y aller.

## 0. Conditions du test

**Un lancement annulé (profil réel), puis trois passages exploitables sur profils neufs (2, 3, 4).**

| Passage | Ce qui s'est passé |
| --- | --- |
| 1 (annulé) | Le Studio écrivait dans les vrais DataStores : le profil DEV de Clément s'est chargé (v8, 94,5 K$/s, sans « mode mock »). Play arrêté après environ 1 min, rien d'écrit (`captures/sortie_play_2026-12-21.txt`). Le DataStore lu par la DEV est `PlayerData_DEV_BT_20261126` (le premier rapport disait `…_20261114` par erreur). |
| 2 (test principal, 25 min de jeu) | Clément a décoché « Enable Studio Access to API Services ». La sortie affiche `[ProfileStore]: Roblox API services unavailable`, puis `profil Player_5011925897 chargé (v8, mode mock : non sauvegardé)`, puis « nouveau joueur, tuto lancé à l'étape 1 ». Journal : `captures/journal_mesures_play2.txt`. |
| 3 (après le tour 1 de Codex) | Même mention mock. Niveau 2, nuit, cinq essais de braquage en zone 2 à 420 de Speed. Aucune commande d'admin. Journal : `captures/journal_mesures_passe3.txt`. |
| 4 (après le tour 2 de Codex) | Même mention mock. Tuto rejoué sans admin (4 min 04), puis **commande d'admin GiveSpeed** pour fixer la Speed à 420, 3 000, 7 500 et 15 000 et répéter le même braquage de zone 2, avec relevé du vigile toutes les 0,25 s. Journal brut : `captures/journal_mesures_passe4.txt`. |

**Admin** : aucune commande dans les passages 2 et 3 (Speed et argent 100 % gagnés en jeu). Dans le passage 4, seulement GiveSpeed, après la fin du tuto. Pour atteindre 420 sans admin, il manquait 228 de Speed, soit 38 s de tapis au niveau 1.

**Écarts avec un vrai nouveau joueur** :

- Le compte est admin (`IsAdmin`, bouton ADMIN visible).
- Like, Favorite et Join group sont déjà « DONE » dans Rewards.
- Je connaissais les objectifs.

**Outil de test.** Tout passe par le MCP de Studio, avec 5 à 20 s de latence par action et des entrées qui ne marchent pas (section 7). **Les temps bruts sont donc plus longs que ceux d'un vrai joueur.** Les temps corrigés sont marqués « estimé ».

**Journaux.** Ils sont résumés. Les relevés bruts pris toutes les 0,25 s vivaient dans le Play et ont disparu à l'arrêt, comme tout ce que j'ai ajouté. Rien n'a été modifié en Edit, rien n'a été publié. Caméra `Fixed` en fin de passage, vérifiée par inspect_instance.

## 1. Chronologie mesurée du passage 2 (secondes depuis l'apparition)

| t (s) | Ce que le joueur voit / fait | Distance (studs) | Remarque |
| --- | --- | --- | --- |
| 0 | Apparition dans la rue (16.9, 3.4, 54.5), voile noir, HUD caché, objectif **GO TO THE MINI MART**, carte projecteur sur la vitrine | 0 | capture 01. Le nom du perso chevauche la carte |
| 26 | **BREAK THE WINDOW** | 65 | 65 studs = 1,5 s de marche ; le reste est de la latence |
| 42-46 | 7 coups de poing (5 PV) → **OPEN THE BOX** | 66 | captures 02-03 |
| 55 | L'objectif revient à **BREAK THE WINDOW** : la vitrine s'est refaite | 66 | Chrono de 10 s **non affiché** (« HeistNoTimer », `NpcWindowRegen`). Reproduit aussi par Codex et dans le passage 3 |
| 110 | Vitrine recassée, entrée aussitôt | 91 | |
| 151-156 | Colis ouvert (E maintenu 0,3 s) : Jelly Double-Decker, Uncommon (imposé par le tuto), 10 kg ; **RUN!**, vigile derrière | 118 | captures 04-07 ; aucune invite « E Open » visible |
| 176 | **RUN TO YOUR SHOP!** | 210 | |
| 200 | **CLICK YOUR ITEM BELOW** | 405 | |
| 211 → 326 | **PLACE IT ON THE FLOOR** ; posé à la manette (R2) | 405 | 115 s perdus par l'outil (section 7). Passage 3 : 0,5 s |
| 332 → 354 | **TAKE YOUR ITEM**, pris (E) | 405 | |
| 369 | Exposé : revenu **30 $/s** ; **STEP ON THE GREEN PAD** | 423 | |
| 388 | Encaissement **578 $** ; objectif « … / +$0 » | 440 | Debout sur la dalle quand elle s'allume : rien. Il a fallu sortir et revenir (Codex aussi) |
| 389-404 | **RUN ON THE TREADMILL** (5 s) → **JUMP TO GET OFF** | 482 | Speed 132 pendant le tuto |
| 422 | **GO TO THE TOOL SHOP** (l'enseigne dit « WEAPONS ») | 482 | |
| 439 → 483 | La boutique d'armes s'ouvre seule ; Plunger acheté 110 $ | 653 | La fenêtre reste ouverte 12 s sans consigne |
| 496-589 | **STEAL ANOTHER ITEM**, 2e vitrine au Plunger, colis | 781 | |
| 598 → 606 | **TUTORIAL COMPLETE!**, **YOU GOT A GALAXY PROJECTOR! +$91,506/s** (au sol, verrou de 900 s), popup **Rewards** ouvert seul | 1 050 | Fin du tuto à **10 min 06 s** bruts |
| 636 | CLAIM Day 1 : **+9 000 $ et +1 800 Speed** (132 → 1 932) | | 12 % de la zone 2 |
| ~650-830 | Popups : New Trail Unlocked (Coins 5,2 K$), New Upgrade Unlocked (Treadmill Lv 2), Starter Pack 99 R$, carte « 2X SPEED Watch ad » et « ×2 SPEED 19 R$ » | | captures 24-30 |
| ~720 | Bouton rouge « Upgrades ! » : DEFENSE / ATTACK / MONEY, badge **BEST** sur Reinforced Door 2,6 K$. **Le tapis n'y est pas** | | captures 27-28 |
| 758 / 769 | Tapis Lv 2 (150 $), puis Lv 3 (450 $), achetés au panneau près du tapis ; ensuite « Lv 3 → 4, **$34K** » | 1 076 | |
| 778 → 1 224 | Tapis niveau 3 + 30 bulles cliquées : **15 000 de Speed à 20 min 24 s** | | Barre « ZONE 2 — SPEED REQUIRED » en haut, seulement sur le tapis (capture 29) |
| 1 287 | Dans la zone 2, à **21 min 27 s** ; aucune barrière ; 304 studs depuis la boutique | 1 390 | capture 31 |
| 1 498-1 522 | Cadeau déverrouillé (900 s) ; **E prend le Dubai Chocolate** (le plus proche) ; **DISPLAY BEST** expose le cadeau : **30 → 91 537 $/s** | 1 726 | captures 33-34 |

**Passages 3 et 4, avec un joueur qui connaît le chemin** (estimation basse) :

- passage 3 : tuto fini à **6 min 32 s**, dont environ 190 s de latence et d'artefacts ;
- passage 4 : **4 min 04 s**, dont environ 35 s perdus par l'outil (colis visé à 12 studs pour une portée de 7,5) ;
- Codex a fini le sien à **4 min 08 s**.
- Passage 4 : une étape « WAIT 5 SECONDS » (compte à rebours) entre la pose et « TAKE YOUR ITEM ».
- **Une autre branche du tuto** (passages 3 et 4) : si l'objet est exposé et encaissé tout de suite, le joueur n'a que 3 $, et le tuto ajoute l'étape **« GET $110 »** avec une barre à 3 %, sans dire où est l'argent (capture 36). Dans le passage 4, au moment où « GET $110 » s'affichait, la dalle de l'objet contenait déjà **1 265 $** (42 s × 30 $/s) : le joueur a l'argent, mais il ne le sait pas.

## 2. Le tapis : Speed réelle par seconde

| Niveau | Mesure brute | Panneau | Prix |
| --- | --- | --- | --- |
| 1 | Passage 4 : 12 versements de +6, de 84 à 150 en 11,00 s entre le premier et le dernier, soit **6,00/s** (relevé dans `journal_mesures_passe4.txt`). Codex : 5,96 et 5,92/s | +6/s | — |
| 2 | Passage 3 : 21 versements de +12, de 84 à 336 (le premier tombe à l'instant 0 de la fenêtre de 20,1 s), soit **12/s** (un versement de +12 par seconde ; 12,5/s si on divise par la fenêtre) | +12/s | 150 $ (ou 19 R$) |
| 3 | Passage 2 : +24 toutes les ~1,02 s à l'écran ; au serveur, 2 316 → 2 436 = 5 versements de +24, soit **24/s**. Le « 23,85/s » du premier rapport divisait par une fenêtre un peu plus longue que les 5 versements : ce n'est pas un écart réel. | +24/s | 450 $ |
| 4 | non atteint | +48/s | **34 000 $** |

- **Bulles** au niveau 3, cliquées dès qu'elles sortent (passage 2) :
  - 32,5/s sur 62 s (9 bulles) ;
  - 31,5/s sur une fenêtre de 241 s (30 bulles comptées sur 268 s : les deux fenêtres ne sont pas alignées).
  - Ordre de grandeur **+30 % environ**, à prendre comme indicatif : un seul joueur, pas de fenêtre témoin sans bulles de même durée.
- **L'écran et le serveur donnent le même chiffre.**
- **Argent** :
  - 30 $/s après le tuto ;
  - 91 537 $/s une fois le cadeau exposé, à 25 min 22 s.
  - L'argent s'accumule sur la dalle de l'objet et se ramasse en marchant dessus.
- **« On gagne que 1 par seconde ? »** Non. 1/s, c'est la table 1 de `Config/Economy` (zone 2 à 3 000). `Features.EconomyBT = true` fait tourner la table 2 (lue dans la DEV ; la PROD n'a pas été vérifiée).

## 3. Zone 2 : quatre moments à ne pas confondre

| Moment | Mesuré | Estimé pour un humain |
| --- | --- | --- |
| Entrer dans la zone 2 (passer l'arche) | Codex : 4 min 26 s, avec **90 de Speed** | dès la fin du tuto |
| **Premier colis de zone 2 ouvert** | Passage 4 : tuto fini à 4 min 04, Speed mise à 420 par admin, 1er colis ouvert vers 5 min 15. Sans admin, il manquait 228 de Speed, soit 38 s de tapis au niveau 1 | ≈ 5 à 7 min (hypothèse : le joueur doit d'abord oser y aller, section 3.4) |
| **Premier objet de zone 2 rentré** | Passage 4 : rentré 13 s après l'ouverture ; passage 3 : 2 sur 2 | ≈ 5,5 à 7,5 min (même hypothèse) |
| Avoir 15 000 de Speed | **20 min 24 s** (passage 2 : Day 1 réclamé, Lv 2 et Lv 3 achetés, bulles cliquées) ; zone 2 atteinte à 21 min 27 s | ≈ 13 min en jouant bien ; ≈ 16-17 min sans Day 1 ni bulles |

### 3.1 Décomposition d'un vol de zone 2 (passages 3 et 4)

| Étape | Durée |
| --- | --- |
| Marche du hub à la vitrine du Navire Nord | 6,9 s |
| Casse de la vitrine (54 PV, Plunger à 2 dégâts, 5 coups/s au plus) | 7,5 à 7,6 s (11 essais) |
| Entrée | moins de 1 s |
| Ouverture et cinématique | 5 à 9 s |
| Fuite jusqu'à la zone safe | 6 à 10 s |

### 3.2 Poursuites mesurées (passages 3 et 4)

Tous les essais ont lieu au même magasin (`STORE_Z2_NavireNord`), avec le même outil et le même chemin de fuite (scripté, en ligne droite). Les objets sont Common ou Uncommon, de 9 à 335 kg. Relevé toutes les 0,25 s : écart au vigile, vitesse au sol du vigile et du joueur. Les traces brutes sont dans `journal_mesures_passe4.txt`.

| Essai | Speed | Marche / portage (studs/s) | Pointe du vigile | Écart le plus court | Issue (journal serveur) |
| --- | --- | --- | --- | --- | --- |
| P3-4 | 420 | 49,8 / 45 | — | 11,5 (virage) | rangé |
| P3-5 | 420 | 49,8 / 36 → 45 | — | non mesuré * | rangé |
| 420-a | 420 | 49,8 / 45 | 145 | 10 | rangé |
| 420-b | 420 | 49,8 / 45 | 228 | 15 | rangé |
| 420-c | 420 | 49,8 / 45 | 123 | **2 : attrapé** à x = 45, 38 studs avant la zone safe | « rattrapé », Dropped (Caught) |
| 3000-a | 3 000 | 56,0 / 50 | 205 | 31 | rangé |
| 3000-b | 3 000 | 56,0 / 50 | 159 | 19 | rangé |
| 7500-a | 7 500 | 59,1 / 53 | 262 | 33 | rangé |
| 7500-b | 7 500 | 59,1 / 53 | 130 | 26 | rangé |
| 15000-a | 15 000 | 61,6 / — | — | — | attrapé **dans le magasin, avant le colis**, par le vigile de ronde (« GuardStoreCatch ») : hasard de la ronde |
| 15000-b | 15 000 | 61,6 / 55 | 194 | 68 | rangé |

\* P3-5 : le « jamais à moins de 142 studs » du rapport précédent suivait **le mauvais vigile** (le premier `Guard_Z2` trouvé, sans doute celui du Navire Sud ; le serveur disait 63 studs au départ). La passe 4 choisit le vigile le plus proche au départ de la fuite.

**Ce que montrent les traces** :

- Le vigile part à 40 studs/s (le « 40.0 » du journal, au départ seulement). Il reste ainsi 1 à 3 s, puis fait une pointe de 123 à 262 studs/s qui le ramène de 90-130 à 20-40 studs, puis il suit à 56-66 studs/s, un peu au-dessus du porteur.
- Il abandonne dès que le porteur entre dans la zone safe (x ≈ 7). La poursuite dure 3,7 à 4,4 s.
- **La marge croît avec la Speed** : au passage dans la zone safe (x ≈ 7), 18-21 studs à 420 (minimum en route 10-15), 20-31 à 3 000, 26-33 à 7 500, 83 à 15 000 (la capture se fait à 4 studs).
- **Avec 420, la fuite est juste** : 4 réussites sur 5, une capture quand le départ était moins bon (écart de 66 studs au lieu de 85-99).
- **La Speed change peu la course** : la marche passe de 49,8 à 61,6 studs/s (+24 %) entre 420 et 15 000.

**Pourquoi** (lu dans `Config/Chase`, l. 382-407) : la rampe qui règle le vigile pour que « le panneau représente le minimum pratique pour réussir une fuite propre » (Cantin, 01/12) ne vaut que pour les zones 3 et 6 : `Ramp.Zones = { [3] = true, [6] = true }`. En zone 2, le vigile n'a pas cette rampe. Le panneau y pèse seulement par la marche du joueur et par `CloseFactor = 2` (l. 404-407), qui double le rapprochement sous le panneau ; sur les essais mesurés, cela ne suffit pas à rendre le panneau nécessaire.

**Limites** : un seul magasin, un chemin scripté en ligne droite (un humain qui hésite ou tourne perd du temps), 1 à 5 essais par niveau, pas d'objet rare ni très lourd, pas de vigile de nuit, pas de policier.

### 3.3 Calcul du temps de tapis

Départ : 1 932 de Speed (après le Day 1). Le calcul ne compte pas les déplacements ni les menus.

| Objectif | Niveau 3 seul (24/s) | Avec bulles (~31,5/s, indicatif) |
| --- | --- | --- |
| 3 000 | 45 s | 34 s |
| 7 500 | 3 min 52 s | 2 min 57 s |
| 15 000 | 9 min 05 s | 6 min 55 s |

### 3.4 Avis sur 3 000 ou 15 000

**Le chiffre n'est pas le seul problème. Le vrai problème : on le présente comme un minimum, alors que le jeu ne l'applique pas en zone 2.**

Ce que dit le jeu :

- le tapis affiche « **SPEED REQUIRED** » ;
- l'enseigne du magasin affiche « Speed 15K » en rouge ;
- le bandeau d'entrée vu par Codex affiche « PIRATE PORT — **Recommended** — Speed 15K (rouge) — Strength 2 — Hard ».

Ce que fait le jeu : à 420 de Speed, 4 fuites sur 5 réussissent ; dès 3 000, toutes celles mesurées réussissent avec 19 à 33 studs de marge.

**Conséquences supposées, à vérifier avec de vrais joueurs** :

- un joueur qui obéit au panneau passerait 7 à 10 min sur le tapis avant d'oser y aller ; c'est la durée où les nouveaux partent (séance moyenne de 7,3 min, 36 % encore là à 5 min, d'après le diagnostic) ;
- un joueur curieux volerait en zone 2 dès 5 à 7 min. Pour lui, la Speed donne surtout de la marge (section 3.2) : elle n'est pas « inutile », mais pas nécessaire.

**Propositions, à arbitrer par Cantin, non appliquées** :

1. **Rendre le panneau vrai, puis le baisser** (mon choix) :
   - ajouter la zone 2 à `Ramp.Zones` avec une `Margin`, comme la zone 6 : sous le panneau, le vigile se règle pour attraper ;
   - mettre le panneau de zone 2 vers **3 000**, le palier où les fuites mesurées deviennent confortables (19-31 studs de marge), soit 45 s de tapis au niveau 3 ; ou vers 7 500 si l'on veut 3 à 4 min de tapis ;
   - ou bien rendre le niveau 4 du tapis bien moins cher (variante 6b de L-802) ;
   - fichiers : `Config/Chase` (`Ramp.Zones`, `Ramp.Margin`), `Config/Zones.luau` (`ZONE2_EASY_SPEED`), `Config/Economy.luau` (WEIGHT_V2).
   - Le seuil optimal reste à régler par simulation (`tools/ironix/poursuite/`) et par un Play humain : mes essais ne disent pas que 3 000 ou 7 500 est le meilleur chiffre.
2. **Garder la zone 2 ouverte à tous et le dire** :
   - remplacer « SPEED REQUIRED » par « RECOMMENDED » partout ;
   - ajouter un objectif « ROB THE PIRATE SHIP » juste après le tuto.

**Le diagnostic du 21/12 est confirmé, avec une correction** :

- confirmé : 6/12/24/s, 150/450/34 000 $, 10,4 min de tapis au niveau 3 sans bulles pour 15 000 ;
- à corriger : le diagnostic suppose qu'« on ne peut pas braquer la zone 2 sans la Speed ». **Faux en DEV aujourd'hui** (4 fuites sur 5 à 420), à vérifier en PROD.

## 4. Les zones : est-ce qu'on voit où l'on peut aller ?

| Source | Ce qu'on voit | Lisible ? |
| --- | --- | --- |
| Enseignes des magasins (`BB_StoreInfo`) | « Treasure Ship / Pirate Ship — Speed 15K (rouge) — Strength 2 », visibles de la zone 1 et du hub ; vertes une fois atteintes ; zone 3 « Speed 1.6M, Strength 300 » en rouge vue de la zone 2 | **Oui de loin**, mais le rouge veut dire « recommandé », pas « interdit » (section 3) |
| Bandeau d'entrée de zone (vu par Codex, pas par moi) | « PIRATE PORT — Recommended — Speed 15K — Strength 2 — Hard » | Bon ; contredit « SPEED REQUIRED » du tapis |
| Barre « ZONE 2 — SPEED REQUIRED 2.5K / 15K » | En haut, **seulement sur le tapis** (`NextZoneTreadmillOnly`) ; disparaît en zone 2 | Bonne, mais invisible ailleurs, et le mot « REQUIRED » est faux |
| Arche / `ZoneGate_2` | Aucune barrière ; ses 2 `SurfaceGui` sont **désactivés**, texte périmé « ZONE 2 — Recommended speed 22 · Recommended damage 10 » ; `ZoneGate_3` porte le même texte « ZONE 2 » | Rien d'affiché |
| « Strength » | Sur les enseignes ; le HUD montre un biceps « 2 » ; la boutique d'armes dit « Power » | Trois mots pour une seule valeur |

## 5. Frictions (aucun correctif appliqué)

**Gravité** : Bloquant = le joueur reste coincé ; Gênant = il hésite, perd du temps ou risque de partir ; Mineur = cosmétique. « Reproduit » = vu dans au moins 2 parcours (les miens et celui de Codex).

| # | Où | Ce que voit le joueur | Pourquoi ça gêne | Gravité | Correctif proposé (non appliqué) | Fichier / objet probable |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Après le tuto | « SPEED REQUIRED 15K » sur le tapis, alors qu'en zone 2 la fuite réussit 4 fois sur 5 à 420 et 5 fois sur 5 dès 3 000 | Le panneau annonce un minimum que le jeu n'applique pas : temps de tapis non nécessaire pour qui obéit (effet sur la rétention supposé, à vérifier avec de vrais joueurs) | **Gênant** (écart mesuré ; effet supposé) | Section 3.4 : zone 2 dans `Ramp.Zones` + panneau vers 3 000 à 7 500, ou « Recommended » partout + objectif « rob zone 2 » | `Config/Chase` (`Ramp.Zones`), `Config/Zones.luau`, `TreadmillGoalController` |
| 2 | Tapis, après le tuto | Niveau 4 à 34 000 $ quand on gagne 30 $/s | Plus aucun achat utile : **19 min** de revenu depuis zéro, **14 min** avec les 8 868 $ du passage 2 | **Gênant** (mesuré) | Niveau 4 vers 1 500-3 000 $ (L-802, 6b) | `Config/Economy.luau` WEIGHT_V2 |
| 3 | Juste après le tuto | Jusqu'à 5 sollicitations en 4 min : Rewards, New Trail Unlocked, New Upgrade Unlocked, Starter Pack 99 R$ (écran central), ×2 Speed (carte latérale + bouton). L'ordre change selon le parcours : Rewards ne s'est pas ouvert seul dans le passage 3 ni chez Codex, qui a eu Frying Pan et Confetti | Le HUD qu'on découvre est caché, et « améliore ton tapis » se perd | **Gênant** (reproduit, ordre variable) | Une fenêtre centrale à la fois ; Starter Pack après le 1er encaissement hors tuto ; au début, seulement « Treadmill Lv 2 » | Contrôleur Rewards, `UI_NextPurchase` / UnlockBannerAction, `Shared/AutoOffer.luau` (StarterDelay) |
| 4 | Bouton rouge « Upgrades ! » | DEFENSE / ATTACK / MONEY, **BEST** sur Reinforced Door 2,6 K$ ; pas de tapis | Le bouton qui crie « ! » pousse vers la défense de porte | **Gênant** (reproduit) | Tapis et présentoirs dans Upgrades, ou BEST sur le tapis tant que la zone suivante n'est pas atteinte | `UI_Upgrades`, `Config/Upgrades` |
| 5 | Vitrine cassée (zones 1 et 2) | La vitrine se refait 10 s après la casse, sans chrono affiché ; l'objectif revient à BREAK THE WINDOW, ou le joueur est remis dehors | On recommence sans comprendre | **Gênant** (reproduit : passage 2, Codex, 2 essais du passage 3 ; ma latence l'aggrave, un humain entre en 1-2 s) | Chrono visible, au moins pendant le tuto et au 1er braquage d'une zone | `Features.HeistNoTimer`, StoreHeistService (`NpcWindowRegen`, chrono HEIST 10 s) |
| 6 | Dalle verte (étape 5) | Debout dessus quand elle s'allume : rien ; texte « +$0 » | Le joueur obéit et il ne se passe rien | **Gênant** (reproduit, aussi chez Codex) | Compter le joueur déjà dessus ; cacher « +$0 » | Contrôleur d'encaissement (Touched seulement), objectif du tuto |
| 7 | Étape « GET $110 » (branche courte du tuto) | Barre à 3 %, « GET $110 », aucune indication de lieu ; dans le passage 4, la dalle contenait déjà 1 265 $ à ce moment | Le joueur ne sait pas que l'argent l'attend sur la dalle de son objet | **Gênant** (reproduit : passages 3 et 4 ; le code prévoit une flèche quand l'argent est prêt, je ne l'ai pas vue) | Flèche et texte « STEP ON YOUR CASH PAD » tant que la barre est sous 100 % | `TutorialV4.luau` v7Buy (`CollectMore`), TutorialV4Controller |
| 8 | Colis sur le rayon | Pas d'invite « E Open » ; anneau à tenir au centre de l'écran ; la flèche rouge de bord pointe à gauche alors que le colis est à droite | On ne sait ni quoi faire ni où regarder | **Gênant** (reproduit) | Invite « E — Open » sur le colis ; flèche calculée sur la cible | UI_Unbox (EdgeGlow / flèche), contrôleur d'ouverture |
| 9 | Tout le tuto | HUD caché (argent, Speed) | On gagne argent et Speed sans voir les compteurs | **Gênant** (reproduit) | Montrer Speed et argent dès l'étape du tapis | TutorialV4Controller |
| 10 | Arche de la zone 2 | Pas de barrière, panneaux éteints et périmés | Rien n'y dit ce qui attend le joueur | **Gênant** (mesuré) | Rallumer les panneaux avec le vrai texte (« Recommended Speed 15K ») ; corriger `ZoneGate_3` | `Workspace.Greybox.Corridor.Zone_N.ZoneGate_N` (SignLeft / SignRight) |
| 11 | Nuit pendant un vol | La nuit tombe pendant qu'on est dans le magasin : l'objet porté retourne au rayon (« Failed (NightClosed) ») | Vol perdu ; la phase d'alerte observée a duré 13 s (Warning à 450 s, Night à 463 s, passage 3), avec ma latence en plus | **Gênant** (mesuré une fois) | Garder l'objet si on sort avant la fin, ou un compte à rebours sur l'écran du vol | CarryService / NightCycleService |
| 12 | Cadeau de fin de tuto | « +$91,506/s » annoncé, puis verrouillé 900 s au sol ; ensuite 3 000 × le revenu | 15 min sans la récompense, puis l'argent ne compte plus | **Gênant** (mesuré ; diagnostic n° 1) | Verrou de 180 s avec compte à rebours ; cadeau moins fort | `Config/Tutorial.luau` V5.Gift |
| 13 | Deux objets au sol | E prend le plus proche (Chocolate), pas le cadeau | Mauvais objet en main | **Mineur** ; DISPLAY BEST corrige | Mettre DISPLAY BEST en avant à la fin du verrou | InventoryController, `UI_Displayed` |
| 14 | Mots | « TOOL SHOP » / enseigne « WEAPONS » / fenêtre « Weapon Shop » ; « Strength » / « Power » / biceps ; « Required » / « Recommended » | Le joueur doit deviner que c'est la même chose | **Mineur** (reproduit) | Un mot par notion : WEAPON SHOP, POWER, RECOMMENDED | `Config/Tutorial.luau`, `BB_StoreInfo`, bandeau de zone |
| 15 | Après l'achat du Plunger | La boutique reste ouverte 12 s, sans consigne | Attente devant une fenêtre | **Mineur** (reproduit) | Fermer après l'achat du tuto | Contrôleur WeaponShop / TutorialService étape 7 |
| 16 | Pose au sol, apparition | « LOCKED » et la carte d'objectif chevauchent le nom du perso. L'objet semble sous le perso, mais il est en fait à 8 à 28 studs (Codex, passage 3) : c'est un effet de cadrage | Peu lisible | **Mineur** | Cacher le nom du joueur pendant le voile ; billboard plus haut | TutorialV4Controller, billboard de verrou |
| 17 | Hotbar | Une « Bat » apparaît à la fin du tuto sans explication (masquée pendant le tuto : `HotbarLayout`, `BatHidden = true`, relevé par Codex) | On ne sait pas d'où elle vient | **Mineur** | Toast « You got a Bat! » à la fin du tuto | Contrôleur de hotbar, TutorialService |
| 18 | Intérieur du Mini Mart | Grande salle grise, rayons au fond | On ne comprend pas qu'on est dans un magasin (retour de Clément) | **Gênant** (visuel, pour Clément) | Intérieurs à thème | `Workspace/Map/Zone_1` |

**Solutions déjà en place qui marchent** :

- voile noir + carte projecteur + un seul objectif ;
- boutique d'armes qui s'ouvre seule ;
- DISPLAY BEST ;
- bulles du tapis (+30 % environ, indicatif) ;
- Day 1 (+1 800 Speed, +9 000 $) ;
- enseignes rouges et vertes lisibles de loin ;
- panneau clair du tapis (« Lv 2 → 3, +12/s > +24/s, $450 ») ;
- nuit courte (15 s) quand le couloir est vide.

## 6. Ce qu'il faut faire jouer à de vrais joueurs (Cantin)

1. 5 à 10 nouveaux joueurs, dont plusieurs sur téléphone, sans explication. Noter le temps par étape, les hésitations et les départs, surtout aux étapes « pose » et « 1er outil » (pertes vues dans le diagnostic).
2. Un humain sur PC : poser l'objet par clic et acheter par clic, deux gestes que mon outil n'a pas pu faire (section 7).
3. Un braquage en zone 2 juste après le tuto. Le joueur y va-t-il de lui-même ? Est-il attrapé ?
4. Rejouer les poursuites de la section 3.2 à la main, avec des objets rares et lourds, et sur téléphone : mon chemin scripté en ligne droite est le cas le plus favorable au voleur.
5. Vérifier en PROD que la rampe du vigile (`Ramp.Zones`) et `EconomyBT` y sont réglées comme en DEV.

## 7. Ce qui vient de l'outil, pas du jeu

- **Clics de souris virtuels** : ils arrivent avec `processed = true`, et le clic pour poser ne part pas. Contournements : touche `Three`, manette R2, `GuiService.SelectedObject` + Entrée, `tool:Activate()`. Codex a pu casser des vitrines et acheter à la souris en corrigeant le décalage de 58 px : le comportement des clics dépend du contexte. Les frictions « pose » et « achat » restent donc à confirmer par un humain.
- **Caméra** : `execute_luau` remet la caméra en Scriptable. Les invites E ne s'affichent plus alors (40 s perdus dans le passage 3).
- **Déplacements** : `MoveTo` sans chemin bute sur les vitres de la boutique (2 min perdues dans le passage 3).
- **Latence** de 5 à 20 s par action. Elle a fait refaire des vitrines et a fait tomber une nuit pendant un vol. Une requête Studio est restée bloquée 16 min.
- **Mauvais vigile suivi** (passage 3, essai 5) : le relevé prenait le premier `Guard_Z2` trouvé ; corrigé dans le passage 4 (vigile le plus proche au départ).
- **Pause** : le jeu n'a pas été mis en pause pendant les mesures. Les temps bruts de 20 min 24 s et 21 min 27 s comprennent des minutes passées à chercher des boutons.

## 8. Mesuré, extrapolé, supposé

- **Mesuré en jeu** :
  - 6, 12 et 24/s (versements bruts : niveau 1 dans le passage 4, niveau 2 dans le passage 3, niveau 3 à l'écran et au serveur dans le passage 2) ;
  - prix 150 $, 450 $ et 34 000 $ ;
  - 30 puis 91 537 $/s ;
  - Day 1 : +1 800 Speed et +9 000 $ ;
  - bulles : environ +30 % (2 fenêtres non alignées, indicatif) ;
  - 15 000 de Speed à 20 min 24 s ; zone 2 à 21 min 27 s ;
  - 14 tentatives de braquage en zone 2, dont 10 poursuites avec l'objet (section 3.2 ; hors 1 essai raté par l'outil) : fuites réussies 4 sur 5 à 420, 2 sur 2 à 3 000, 2 sur 2 à 7 500, 1 sur 1 à 15 000 ; vitesses du vigile et écarts relevés toutes les 0,25 s ; vitrine de zone 2 en 7,5 s au Plunger ;
  - marche du joueur selon la Speed : 49,8 / 56,0 / 59,1 / 61,6 studs/s ;
  - Speed 420, 3 000, 7 500 et 15 000 fixées par admin (GiveSpeed) dans le passage 4, après le tuto ;
  - nuit de 15 s quand le couloir est vide ;
  - frictions 1 à 17.
- **Lu dans le code ou sur les panneaux** :
  - table 2 active (`EconomyBT`) ;
  - règle de poursuite (`Config/Chase`) : rampe limitée aux zones 3 et 6 ; capture à 4 studs (`Config/Balance`) ;
  - flèche prévue à l'étape « GET $110 » (`TutorialV4.luau`).
- **Extrapolé** :
  - temps d'un humain (tuto de 4 à 6 min ; 15 000 vers 13-17 min ; 1er vol de zone 2 vers 5-7 min, en supposant qu'il ose y aller) ;
  - temps de tapis pour 3 000, 7 500 et 15 000.
- **Supposé** :
  - la PROD se comporte comme la DEV (`EconomyBT`, rampe du vigile) ;
  - un humain lent serait aussi surpris par la vitrine qui se refait ;
  - les effets sur la rétention (frictions 1 à 4, 12) : ce sont des hypothèses tirées du diagnostic, pas des mesures ;
  - le seuil « confortable » de 3 000 : il sort de 2 essais seulement.
- **Non testé** :
  - fuite humaine (non scriptée) en zone 2 ; second magasin de zone 2 (Navire Sud) ;
  - objets plus rares de la zone 2 (plus lourds, donc plus lents) ; durée d'affichage des popups ;
  - téléphone ;
  - deux joueurs ;
  - revenu des objets de zone 2, restés sous antivol.

## 9. Notes de ChatGPT (Codex gpt-6.3-astra, réflexion moyenne)

Prompts, réponses et journaux dans `codex/`.

- **Tour 1 : 8/10.** Codex a joué 8 min 27 s en mode mock, tuto fini en 4 min 08 s. Il a confirmé 6/s, la vitrine qui se refait, le colis sans invite, la dalle, le HUD caché, les mots incohérents, le Day 1, le cadeau, Upgrades/BEST, les sollicitations et la Bat. Ses remarques :
  - (1) il est entré en zone 2 avec 90 de Speed : il faut mesurer un vrai braquage sous le minimum ;
  - (2) les temps humains restent fragiles ;
  - (3) les popups ne viennent pas toujours dans le même ordre ;
  - (4) la « pose sous le perso » est un effet de cadrage ;
  - (5) les artefacts de clic sont trop généralisés ;
  - (6) le journal est un résumé ;
  - (7) la dalle est à remonter en Gênant ;
  - (8) le « 19 min » du niveau 4 est à préciser.

  **Ce que j'ai corrigé** : un passage 3 en jeu (niveau 2 mesuré, cinq essais en zone 2 dont 2 vols réussis à 420 de Speed, nuit, branche « GET $110 ») ; section 3 réécrite en quatre moments ; frictions 1, 3, 6, 7, 11, 14, 16 et 17 revues ; artefacts nuancés ; journaux déclarés comme résumés.
- **Tour 2 : 8,5/10.** Codex n'a pas lancé de Play ; il a lu `GuardService`, `Config/Chase` et `Guard/ChaseLaw`. Il a jugé traitées ses remarques 5, 6 et 8, partiellement les autres. Ses points :
  - (1) **l'explication « vigile à 40 studs/s, plus lent que le joueur » est fausse** : 40 est la vitesse au départ, recalculée ensuite ;
  - (2) faire au moins plusieurs fuites à 420, 3 000, 7 500 et 15 000 ;
  - (3) dire « 2 sur 5 tentatives », pas « 2 sur 2 » ;
  - (4) incohérences : 21 versements et non 20 au niveau 2, 23,85/s non justifié, alerte de nuit de 13 s et non 30 s, « jamais à moins de 142 studs » ;
  - (5) les temps humains et le 1er braquage à 5-7 min restent des hypothèses ;
  - (6) bulles : fenêtres non alignées ;
  - (7) séparer observation et effet supposé sur la rétention ;
  - (8) « trois profils neufs » faux ; le tableau des moments doit avoir le 1er colis ouvert.

  **Ce que j'ai corrigé** : un passage 4 en jeu (tuto rejoué sans admin, puis 10 braquages de zone 2 à 4 niveaux de Speed, vigile suivi toutes les 0,25 s, issues lues dans le journal serveur) ; cause trouvée dans le code (`Ramp.Zones` limité aux zones 3 et 6) ; résumé et section 3 réécrits, avec un tableau de tous les essais, échecs compris ; niveaux 1 à 3 justifiés par versements bruts ; nuit, P3-5 et bulles corrigés ; mesuré et supposé séparés (frictions 1, 7, 11 et section 8) ; section 0 et tableau des moments corrigés.
- **Tour 3 : 9/10.** Codex a relu le rapport, ses réponses et le journal de la passe 4, puis `Config/Chase` l. 380-410 (sans Play). Il confirme la rampe limitée aux zones 3 et 6 et la conclusion centrale. Il demandait de :
  - (1) corriger les dénominateurs (14 tentatives, 10 poursuites, 9 fuites réussies) ;
  - (2) citer `CloseFactor` dans la cause ;
  - (3) distinguer l'écart minimal et l'écart au passage dans la zone safe ;
  - (4) garder des traces complètes ;
  - (5) ne pas tirer un seuil optimal de 2 essais par palier ;
  - (6) faire jouer de vrais nouveaux joueurs ;
  - (7) mesurer proprement les bulles et les offres.

  **Ce que j'ai corrigé** : les points 1 à 3. Les points 4 à 7 demandent de nouveaux tests (humains surtout) et restent ouverts, listés en sections 6 et 8.

**Note finale : 9/10 au tour 3. La boucle s'arrête là, comme prévu (note ≥ 9).**
