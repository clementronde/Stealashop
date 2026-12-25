# Sons manquants ou faibles, 25/12/2026

**88 trous** : P0 18, P1 54, P2 16. Candidat sûr (A) : 64. À mesurer (B) : 19. Rien de bon (C) : 5.

Personne n'a écouté ces sons pour cette liste. Tout passe par l'oreille de Clément avant la pose.

**Sûreté**
- **A** : licence vérifiée, et son déjà mesuré en muet, déjà dans le jeu, ou noté 9 ou plus.
- **B** : auteur vérifié au catalogue, son pas mesuré.
- **C** : pas de bon candidat.

**Priorité** : P0 = entendu dans les 10 premières minutes. P1 = première heure, ou événement. P2 = zones 7 à 12, fonctions rares ou éteintes.

**Limites**
- Code lu sur `origin/main` (dd5e5245, 25/12). Sons du DEV : audit du 22/12, plus le journal. Studio n'a pas été relu.
- Les noms « à demander à Cantin » sont des propositions : le code ne les lit pas encore.
- Plusieurs moments n'existent qu'en DEV : duel, home run, volcan, quêtes de nuit, écran de fin du tuto.
- Les fichiers locaux sont à publier au nom du groupe avant la pose. Leur chemin part de `C:/Users/Charment/Documents/StealAShop-Art/`.
- Un son de la bibliothèque Roblox reste dans le jeu, jamais dans un film monté hors de Roblox.

## P0 : les 10 premières minutes

| N° | Moment | Aujourd'hui | Nom lu par le code | Candidat | ID ou fichier | Licence | Sûreté | Priorité |
|---|---|---|---|---|---|---|---|---|
| 1 | Coup des premières armes sur la vitre (8 armes, table 2) | Faible : un seul son sourd pour toutes, inaudible au téléphone | À demander à Cantin : `Weapons/<Id>_Hit` | Un son par matière d'arme | Table 2 | Bibliothèque Roblox | A | P0 |
| 2 | L'alarme du magasin quand la vitrine casse | Muet | À demander à Cantin : `Heist_Alarm` | Alarme antivol, le plus proche de l'exemple de Clément (2C) ; autre : 9119160209, sirène courte (2D). Cloches écartées : trop aiguës | 9113719092 | Bibliothèque Roblox | A | P0 |
| 3 | Le vigile te repère | Le nom manque : un bip de repli, déjà refusé | `Guard_Notice` | Grésillement de talkie-walkie, sans voix ; autre : 9120456889 | 9118021734 | Bibliothèque Roblox | A | P0 |
| 4 | Le nom d'une zone s'affiche à l'entrée | Muet | À demander à Cantin : `Zone_Enter` | Cordes pincées, courtes ; volume 0,67 | 9040172806 | Bibliothèque Roblox (APM) | A | P0 |
| 5 | Le joueur encaisse sur son pad | Présent, mais mis en ligne par un joueur, sans licence | `Cash_Pad` (changer le SoundId) | Caisse enregistreuse 5, volume 0,79 ; autre : 11113679, le Ching classique | 9113728756 | Bibliothèque Roblox | A | P0 |
| 6 | Le joueur ramène son objet chez lui | Deux sons à la fois, dont un aigu | `Heist_Escape` seul, sans `Heist_SafeFlash` | Garder `Heist_Escape`, volume 0,84 ; autre : 9045298695 | Déjà dans le DEV | Déjà posé | A | P0 |
| 7 | Un autre joueur ramène un objet | Muet : le nom manque | `Heist_ServerWin` | Un simple ding de sonnette de comptoir (7A). 7B écarté : 74 % d'aigu | 9125485591 | Bibliothèque Roblox | B | P0 |
| 8 | Fin du tuto : écran « YOU GOT A HOVERBOARD » | Faible : seulement `UI_Open` | À demander à Cantin : `Tuto_Reward` | Deux notes Roblox ; autre : 17208327798 | 15675043410 | Bibliothèque Roblox | A | P0 |
| 9 | Les 3 minutes sont finies, l'hoverboard se débloque | Muet | À demander à Cantin : `Gift_Unlock` | Clé dans la serrure ; volume 0,77 | 9116324156 | Bibliothèque Roblox | A | P0 |
| 10 | La rue de jour en zone 1 | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Foule dehors, très bas ; autre : 9112841002 | 9112766533 | Bibliothèque Roblox | A | P0 |
| 11 | La batte touche un joueur | Faible (−38 dB) | `SwingBat_Hit`, `Batte_Coup` | Batte n° 3, « la moins pire » pour Clément | 75976280585380 | CC0 (Freesound 478150) | A | P0 |
| 12 | Le joueur est attrapé | Trois chocs à la fois | `Catch_Slam` seul | Garder `Catch_Slam`, couper `Catch_Impact` et `Arrested_Grab` chez lui | 9113535051 | Bibliothèque Roblox | A | P0 |
| 13 | L'objet se pose sur le présentoir | Faible et en retard de 0,98 s | `Place_Release` | Même son, volume 2,50, départ à 0,98 s ; autre : 9113562640 | Déjà dans le DEV | Déjà posé | A | P0 |
| 14 | Une récompense est réclamée (quête, journalier, cadeau) | Muet | À demander à Cantin : `Reward_Claim` | Pièces de machine à sous (14A). 14B écarté : 21 % d'aigu | 9119220620 | Bibliothèque Roblox | A | P0 |
| 15 | « Tu peux acheter » : le bandeau apparaît | Muet | À demander à Cantin : `NextPurchase_Pop` | Petit pop (15A) ; déjà `Unbox_UpgradePop` à l'ouverture, à dire à Cantin | 15675055424 | Bibliothèque Roblox | A | P0 |
| 16 | Une pastille « ! » ou un cadeau prêt apparaît | Muet | À demander à Cantin : `Badge_Pop` | Une note de boîte à musique (16B), pour ne plus ressembler au pop du 15 | 9117042092 | Bibliothèque Roblox | A | P0 |
| 17 | Nouvel objet dans l'Index | Muet | À demander à Cantin : `Index_New` | Cloche grave (17A) ; autre : 9118833449, un album qu'on referme (17B) | 16480570986 | Bibliothèque Roblox | B | P0 |
| 18 | Une amélioration se débloque | Inaudible (−44 dB) | `Unlock` | Carillon Roblox, volume 0,72 (18A) ; autre : 9116785204, une clé à cliquet (18B) | 15675085146 | Bibliothèque Roblox | A | P0 |

## P1

| N° | Moment | Aujourd'hui | Nom lu par le code | Candidat | ID ou fichier | Licence | Sûreté | Priorité |
|---|---|---|---|---|---|---|---|---|
| 19 | Coup des autres armes 1 à 21 (table 2) | Faible, même son sourd | À demander à Cantin : `Weapons/<Id>_Hit` | Un son par matière d'arme | Table 2 | Bibliothèque Roblox | A | P1 |
| 20 | Le vigile sifflote | Muet : nom absent et `GuardWhistleSound` coupé | `Guard_Hum_1`, `Guard_Hum_2`, `Guard_Hum_3` | Trois sifflotements ; pas en continu, étouffés tant que la vitre tient | 9120687323, 9120687868, 9120686929 | Bibliothèque Roblox | A | P1 |
| 21 | Le vigile dort | Muet | À demander à Cantin : `Guard_Snore` | Ronflement, portée 12 à 15 studs ; autre : 9113862735 | 9114663393 | Bibliothèque Roblox | A | P1 |
| 22 | Un passant crie quand la vitrine casse | Muet : le nom manque | `Passerby_Shout` | Cris de foule (déjà `Crowd_Shout`) | 9114015614 | Bibliothèque Roblox | A | P1 |
| 23 | « INVENTORY FULL! » | Repli sur `UI_Deny` | `UI_Error_InventoryFull` | Refus court, à publier | `Son/Packs_CC0_2026-12-14/_extrait/2_Sheetwise/Pocket Blips SFX/OGG/ui_error/ui_error_05_denied.ogg` | CC0 (Sheetwise) | A | P1 |
| 24 | Clic d'interface au choix, sec | Présent, sans licence | `UI_Click_Sharp` (changer le SoundId) | Clic sec | 9113141689 | Bibliothèque Roblox | A | P1 |
| 25 | Clic d'interface au choix, bulle | Présent, sans licence | `UI_Click_Bubble` (changer le SoundId) | Bulle | 9119668978 | Bibliothèque Roblox | A | P1 |
| 26 | Clic d'interface au choix, tic (sert aussi au chrono) | Présent, ne se charge pas | `UI_Click_Tick` (changer le SoundId) | Le petit clic du tapis | 15675032796 | Bibliothèque Roblox | A | P1 |
| 27 | Changer d'onglet | Muet | À demander à Cantin : `Tab_Switch` | Petit clic | 15675032796 | Bibliothèque Roblox | A | P1 |
| 28 | Retirer un objet du présentoir | Muet | À demander à Cantin : `Item_Remove` | Petit son d'UI Roblox | 17208319162 | Bibliothèque Roblox | A | P1 |
| 29 | Le verrou de la boutique se ferme | Faible : seulement `UI_Success` | À demander à Cantin : `Shop_Lock` | Serrure | 9116175991 | Bibliothèque Roblox | B | P1 |
| 30 | La roue tourne | Muet | À demander à Cantin : `Wheel_Tick` | Un tic par case, qui ralentit avec elle (le gain : `Reward_Claim`) ; autre : 15675028888 | 16480567946 | Bibliothèque Roblox | B | P1 |
| 31 | Un palier de Speed est franchi | Muet | À demander à Cantin : `Tier_Up` | Petit son positif Roblox | 17208380755 | Bibliothèque Roblox | B | P1 |
| 32 | Les ouvriers réparent la vitrine | Muet | À demander à Cantin : `Repair_Hammer` | Marteau (déjà `Unbox_HammerHit`) | 9114757628 | Bibliothèque Roblox | A | P1 |
| 33 | Un événement commence (annonce) | Muet | À demander à Cantin : `Event_Start` | Souffle court Roblox ; annonce de l'admin : grondement 9114224721 | 15675028888 | Bibliothèque Roblox | B | P1 |
| 34 | Disco : la caisse tombe de la boule | Muet | À demander à Cantin : `Event_CrateLand` | DIC6, note 9,23 | `Sons/2026-12-24_ChatGPT/L11/DIC6.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 35 | Disco : fin | Muet | À demander à Cantin : `Event_DiscoEnd` | Machine qui s'éteint | 9117873165 | Bibliothèque Roblox | A | P1 |
| 36 | Volcan : il gronde au réveil | Muet | À demander à Cantin : `Volcano_Rumble` | Souffle de feu | 9114431341 | Bibliothèque Roblox | A | P1 |
| 37 | Volcan : il explose | Muet | À demander à Cantin : `Volcano_Erupt` | Coup de canon | 3149249837 | Bibliothèque Roblox | A | P1 |
| 38 | Volcan : fin | Muet | À demander à Cantin : `Volcano_End` | Débris de roche qui retombent | 9114222038 | Bibliothèque Roblox | B | P1 |
| 39 | Un météore touche le sol | Muet | À demander à Cantin : `Meteor_Impact` | MET5, note 9,15 ; autre : MET7, note 9,07 | `Sons/2026-12-24_ChatGPT/L11/MET5.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 40 | Un météore s'ouvre sous les coups | Muet | À demander à Cantin : `Meteor_Break` | MECY2, note 9,22 | `Sons/2026-12-24_ChatGPT/L20/MECY2.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 41 | Cloverfall : les trèfles se mettent à tomber | Muet | À demander à Cantin : `Event_CloverStart` | Cloche d'église, un coup | 9113804175 | Bibliothèque Roblox | B | P1 |
| 42 | Money Rain : l'argent se met à tomber | Muet | À demander à Cantin : `Event_MoneyStart` | Pièces qui tombent | 1836041655 | Bibliothèque Roblox (APM) | B | P1 |
| 43 | Speed Storm : l'orage | Muet | À demander à Cantin : `Event_Storm` | Tonnerre | 9116282544 | Bibliothèque Roblox | A | P1 |
| 44 | Musique de l'événement Cloverfall | Muet : le nom manque, le code est prêt | `MUS_Event_Cloverfall` | Musique mesurée, volume 0,23 | 1843910026 | Bibliothèque Roblox (APM) | A | P1 |
| 45 | Musique de l'événement MoneyRain | Muet : le nom manque, le code est prêt | `MUS_Event_MoneyRain` | Musique mesurée, volume 0,30 | 1846443011 | Bibliothèque Roblox (APM) | A | P1 |
| 46 | Musique de l'événement SpeedStorm | Muet : le nom manque, le code est prêt | `MUS_Event_SpeedStorm` | Musique mesurée, volume 0,30 | 80257380636383 | Bibliothèque Roblox (APM) | A | P1 |
| 47 | Musique de l'événement Disco | Muet : le nom manque, le code est prêt | `MUS_Event_Disco` | Musique mesurée, volume 0,25 | 1841268474 | Bibliothèque Roblox (APM) | A | P1 |
| 48 | Musique de l'événement MeteorShower | Muet : le nom manque, le code est prêt | `MUS_Event_MeteorShower` | Musique mesurée, volume 0,22 | 1842960025 | Bibliothèque Roblox (APM) | A | P1 |
| 49 | Musique du fourgon | Muet : le nom manque | `MUS_Event_Van` | Diamond Hustlers b | 1841825434 | Bibliothèque Roblox (APM) | B | P1 |
| 50 | Musique de la nuit de soldes | Muet : le nom manque | `MUS_Event_SaleNight` | Shopping Spree A | 9047190316 | Bibliothèque Roblox (APM) | B | P1 |
| 51 | Musique de la pluie d'objets | Muet : le nom manque | `MUS_Event_ItemRain` | Aucun retenu | `Sons/2026-12-22_Mix_et_ambiances/TES_SONS_9_CHOIX.html` | - | C | P1 |
| 52 | Le duel de verrou commence | Muet | À demander à Cantin : `Duel_Start` | DUE2, note 9,08 | `Sons/2026-12-24_ChatGPT/L3/DUE2.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 53 | Duel gagné | Muet | À demander à Cantin : `Duel_Win` | Ta-da ; risque : Clément refuse les fanfares | 1845399641 | Bibliothèque Roblox (APM) | B | P1 |
| 54 | Duel perdu | Muet | À demander à Cantin : `Duel_Lose` | Cuivres comiques | 1845298408 | Bibliothèque Roblox (APM) | B | P1 |
| 55 | Duel : le compteur de 15 s | Muet | À demander à Cantin : `Duel_Tick` | Le petit clic du tapis, un par seconde | 15675032796 | Bibliothèque Roblox | A | P1 |
| 56 | « NIGHT FALLS IN 30s » | Muet | À demander à Cantin : `Night_Warning` | Cloche à main en laiton | 9113584577 | Bibliothèque Roblox | B | P1 |
| 57 | La rue la nuit | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Night` | Ville la nuit ; repli CC0 : `amb_crickets_loop.ogg` (pack 3_2000demon) | 9112759541 | Bibliothèque Roblox | B | P1 |
| 58 | Quête de nuit : l'alarme tombe en panne | Muet | À demander à Cantin : `Alarm_Broken` | Machine qui s'éteint | 9117873165 | Bibliothèque Roblox | A | P1 |
| 59 | Quête de nuit réussie | Muet | À demander à Cantin : `NightQuest_Win` | Petite phrase musicale | 1844442571 | Bibliothèque Roblox (APM) | A | P1 |
| 60 | Quête de nuit ratée | Muet | À demander à Cantin : `NightQuest_Lose` | Machine qui s'éteint, plus courte | 9117872810 | Bibliothèque Roblox | A | P1 |
| 61 | Home run : le coup | Muet | À demander à Cantin : `HomeRun_Launch` | HLAW3, note 9,37 | `Sons/2026-12-24_ChatGPT/L16/HLAW3.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 62 | Home run : le corps traverse la vitrine | Muet | À demander à Cantin : `HomeRun_Glass` | VIT1, note 9,49 | `Sons/2026-12-24_ChatGPT/L1/VIT1.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 63 | Home run : le corps tape le mur | Muet | À demander à Cantin : `HomeRun_Wall` | HWAV1, note 9,26 | `Sons/2026-12-24_ChatGPT/L14/HWAV1.mp3` | Fichier fait par ChatGPT ; conditions et replis en bas de page | A | P1 |
| 64 | Home run : le vol | Muet | À demander à Cantin : `HomeRun_Flight` | Le tournoiement, choisi par Clément | `Sons/2026-12-22_HomeRun_boucles/jeu/Vol_1_tournoiement.ogg` | CC0 (Freesound 60010) | A | P1 |
| 65 | Home run : le voleur devient une étoile | Muet | À demander à Cantin : `HomeRun_Star` | Pas de bon son ; repli « la moins pire » | `Sons/2026-12-22_HomeRun_final/jeu/Etoile_3_scintillement.ogg` | À relire | C | P1 |
| 66 | Home run : la police l'attrape | Muet | À demander à Cantin : `HomeRun_Catch` | Pas de bon son (essais à 7,9) | - | - | C | P1 |
| 67 | Home run : la chute | Muet | À demander à Cantin : `HomeRun_Crash` | Chute de corps | 9113480917 | Bibliothèque Roblox | A | P1 |
| 68 | Ambiance zone 2, port pirate | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Bois de bateau qui craque ; autre : 9112829186 | 9112750181 | Bibliothèque Roblox | A | P1 |
| 69 | Ambiance zone 3, village de Noël | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Pas de bon son ; piste : vent doux | `Son/Packs_CC0_2026-12-14/_extrait/3_2000demon/OGG/ambience/amb_wind_night_loop.ogg` | CC0 | C | P1 |
| 70 | Ambiance zone 4, préhistoire | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Jungle calme | 9114891426 | Bibliothèque Roblox | A | P1 |
| 71 | Ambiance zone 5, espace | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Soucoupe qui ronronne ; l'autre (9119807517) est une nappe, genre refusé | 162670150 | Bibliothèque Roblox | A | P1 |
| 72 | Ambiance zone 6, Grèce | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Vagues au loin | 9120621776 | Bibliothèque Roblox | A | P1 |

## P2

| N° | Moment | Aujourd'hui | Nom lu par le code | Candidat | ID ou fichier | Licence | Sûreté | Priorité |
|---|---|---|---|---|---|---|---|---|
| 73 | Ambiance zone 7, Japon | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Ruisseau, volume 7,67 ; autre : 9114895000 | 9119645862 | Bibliothèque Roblox | A | P2 |
| 74 | Ambiance zone 8, animalerie | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Perruches, volume 1,95 | 9113844462 | Bibliothèque Roblox | A | P2 |
| 75 | Ambiance zone 9, Viking | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Mer, volume 0,12 ; autre : 9120550888 | 9113592145 | Bibliothèque Roblox | A | P2 |
| 76 | Ambiance zone 10, Égypte | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Marché, volume 1,14 ; autre : 9114057104 | 9112766533 | Bibliothèque Roblox | A | P2 |
| 77 | Ambiance zone 11, chevaliers | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Torches, volume 1,10 ; dragon : 9120046510 | 9112780462 | Bibliothèque Roblox | A | P2 |
| 78 | Ambiance zone 12, Atlantide | Muet | Aucun code : `Sound` dans le Workspace, attribut `PlayAt` = `Day` | Eau lointaine ralentie, volume 0,12, vitesse 0,40 ; autre : 9120304951 | 9120549564 | Bibliothèque Roblox | A | P2 |
| 79 | Coup des 14 armes neuves et des 5 armes intermédiaires (table 2) | Faible, même son sourd | À demander à Cantin : `Weapons/<Id>_Hit` | Sons de la table 2 réutilisés | Table 2 | Bibliothèque Roblox | A | P2 |
| 80 | Le Fortune Vault casse | Muet : le nom manque | `Vault_Break` | Choc de métal | 9114225400 | Bibliothèque Roblox | A | P2 |
| 81 | Le Fortune Vault arrive | Emprunte le son du camion | À demander à Cantin : `Vault_Land` | Choc de métal avec écho | 9114225758 | Bibliothèque Roblox | B | P2 |
| 82 | Arrestation : la porte de la cage | Muet | À demander à Cantin : `Police_Cage` | Porte de prison | 9117911726 | Bibliothèque Roblox | A | P2 |
| 83 | Roi de la colline : début | Muet | À demander à Cantin : `Event_Start` | Le même son que les autres événements | 15675028888 | Bibliothèque Roblox | B | P2 |
| 84 | Renaissance (coupée) | Muet : fonction éteinte | À demander à Cantin : `Rebirth` | Cuivres courts, volume 1,08 | 1844257717 | Bibliothèque Roblox (APM) | A | P2 |
| 85 | Pièges de magasin (coupés) | Muet : fonction éteinte | À demander à Cantin : `Hazard_Warn` | Bip court | 9113718962 | Bibliothèque Roblox | A | P2 |
| 86 | Trappe d'un piège (coupée) | Muet : le nom manque | `Trap_Door` | Pas de bon son : la recherche ne donne que des portes | - | - | C | P2 |
| 87 | Hibou marchand (pas encore codé) | Muet | À demander à Cantin : `Night_Owl` | Hibou, quelques hululements ; autre : 9117181886 | 9117181540 | Bibliothèque Roblox | B | P2 |
| 88 | Voleur fantôme (pas encore codé) | Muet | À demander à Cantin : `Night_Ghost` | Souffle court qui passe ; autre : 9113080188 | 9113080102 | Bibliothèque Roblox | B | P2 |

## Table 2 : le coup de chaque arme

Le code joue `HitWindow_Impact` ou `HitWindowHeavy_Impact` pour toutes. Il faut que Cantin lise d'abord `Weapons/<Id>_Hit`, joué au marqueur `Impact`, à la place du son commun.

| Arme | Nom à demander | Candidat | ID | Volume de départ | Priorité |
|---|---|---|---|---|---|
| Fists | `Fists_Hit` | Gants de boxe | 9113568125 | 0,56 | P0 |
| Plunger | `Plunger_Hit` | Ventouse | 9119667379 | 0,67 | P0 |
| FryingPan | `FryingPan_Hit` | Casserole | 9125782644 | 0,35 | P0 |
| Wrench | `Wrench_Hit` | Tuyau de métal | 9117387948 | 0,45 | P0 |
| Crowbar | `Crowbar_Hit` | Masse sur l'acier (hors écoute P0) | 9125672551 | 0,46 | P0 |
| Machete | `Machete_Hit` | Tôle frappée (hors écoute P0) | 9116649764 | 0,40 | P0 |
| TikiClub | `TikiClub_Hit` | Planche contre un poteau | 9120888980 | 0,48 | P0 |
| StoneAxe | `StoneAxe_Hit` | Pierre contre pierre | 9118607553 | 0,80 | P0 |
| Shovel | `Shovel_Hit` | Tôle frappée | 9116649764 | 0,40 | P1 |
| CactusClub | `CactusClub_Hit` | Cactus écrasé | 9113660664 | 0,46 | P1 |
| Hammer | `Hammer_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P1 |
| Sledgehammer | `Sledgehammer_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P1 |
| Anchor | `Anchor_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P1 |
| Pickaxe | `Pickaxe_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P1 |
| MagmaHammer | `MagmaHammer_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P1 |
| ShipOar | `ShipOar_Hit` | Planche contre un poteau | 9120888980 | 0,48 | P1 |
| FireAxe | `FireAxe_Hit` | Hache dans le bois | 9120811299 | 0,83 | P1 |
| ObsidianAxe | `ObsidianAxe_Hit` | Pierre contre pierre | 9118607553 | 0,80 | P1 |
| IcePick | `IcePick_Hit` | Pierre contre pierre | 9118607553 | 0,80 | P1 |
| AngleGrinder | `AngleGrinder_Hit` | Ponceuse | 9117715977 | 0,43 | P1 |
| Chainsaw | `Chainsaw_Hit` | Coup de gaz | 9113764906 | 3,00 | P1 |
| MochiMallet | `MochiMallet_Hit` | Planche contre un poteau | 9120888980 | 0,48 | P2 |
| GiantChopsticks | `GiantChopsticks_Hit` | Planche contre un poteau | 9120888980 | 0,48 | P2 |
| BatteringRam | `BatteringRam_Hit` | Planche contre un poteau | 9120888980 | 0,48 | P2 |
| GiantNigiri | `GiantNigiri_Hit` | Gants de boxe | 9113568125 | 0,56 | P2 |
| CatPaw | `CatPaw_Hit` | Gants de boxe | 9113568125 | 0,56 | P2 |
| RopeToy | `RopeToy_Hit` | Gants de boxe | 9113568125 | 0,56 | P2 |
| MummyFist | `MummyFist_Hit` | Gants de boxe | 9113568125 | 0,56 | P2 |
| Hammerhead | `Hammerhead_Hit` | Gants de boxe | 9113568125 | 0,56 | P2 |
| BeardedAxe | `BeardedAxe_Hit` | Hache dans le bois | 9120811299 | 0,83 | P2 |
| SailAxe | `SailAxe_Hit` | Hache dans le bois | 9120811299 | 0,83 | P2 |
| GoldKhopesh | `GoldKhopesh_Hit` | Hache dans le bois | 9120811299 | 0,83 | P2 |
| BeerTankard | `BeerTankard_Hit` | Tuyau de métal | 9117387948 | 0,45 | P2 |
| JackalSceptre | `JackalSceptre_Hit` | Tuyau de métal | 9117387948 | 0,45 | P2 |
| SwordAndShield | `SwordAndShield_Hit` | Tuyau de métal | 9117387948 | 0,45 | P2 |
| GoldTrident | `GoldTrident_Hit` | Tuyau de métal | 9117387948 | 0,45 | P2 |
| VikingShield | `VikingShield_Hit` | Tôle frappée | 9116649764 | 0,40 | P2 |
| LobsterClaw | `LobsterClaw_Hit` | Cactus écrasé | 9113660664 | 0,46 | P2 |
| FishBone | `FishBone_Hit` | Cactus écrasé | 9113660664 | 0,46 | P2 |
| MorningStar | `MorningStar_Hit` | Masse sur l'acier | 9125672551 | 0,46 | P2 |
| BatBat | `BatBat_Hit` | Batte n° 3 (CC0) | 75976280585380 | à régler | P2 |

## Trop faibles ou en retard : même son, réglage à changer

| Nom | Volume | Départ |
|---|---|---|
| `Glass_BreakThud` | 1,64 | - |
| `Glass_BreakShatter` | 1,87 | - |
| `Glass_BreakDebris` | 1,40 | - |
| `Cash_Collect` | 1,26 | - |
| `TheftAlert_Siren` | 1,19 | 1,20 s |
| `Index_Reward` | 4,95 | - |
| `Shop_Buy` | 1,84 | 0,45 s |
| `UI_Success` | 2,60 | - |
| `UI_Click_Classic` | 0,40 | - |
| `Bubble_Pop` | 0,34 | - |
| `Bubble_PopBig` | 0,18 | - |
| `Offline_Claim` | 1,00 (sature à 1,20) | - |

Script déjà écrit : `tools/clement/sons_pose_unique.luau`. Ces réglages ne sont pas comptés dans les trous.

## Sons faits par ChatGPT : conditions et replis

Lu le 25/12 sur les pages officielles : [monde](https://openai.com/policies/row-terms-of-use/) (en vigueur le 01/01/2026) et [Europe](https://openai.com/policies/eu-terms-of-use/). Le texte dit que l'utilisateur « own the Output ». Deux limites écrites : un autre utilisateur peut recevoir un son semblable, et il est interdit de dire que le son a été fait par un humain. Rien de particulier n'y est écrit sur les sons. C'est une lecture du texte, pas un avis juridique.

Tant que Clément n'a pas dit oui, ces 7 sons restent de côté. Le repli de la bibliothèque Roblox :

| Nom | Son ChatGPT mis de côté | Repli | ID | État |
|---|---|---|---|---|
| `Event_CrateLand` | DIC6 | Caisse en bois fracassée | 9126242457 | Mesuré |
| `Meteor_Impact` | MET5, MET7 | Petite explosion | 9119236749 | Mesuré |
| `Meteor_Break` | MECY2 | Débris de roche | 9114222038 | À mesurer |
| `Duel_Start` | DUE2 | Gong | 9114630316 | À mesurer |
| `HomeRun_Launch` | HLAW3 | Batte n° 3 (CC0, publiée par le groupe) | 75976280585380 | Mesuré |
| `HomeRun_Glass` | VIT1 | Le verre du jeu, `Glass_BreakShatter` | 9114590265 | Déjà posé |
| `HomeRun_Wall` | HWAV1 | Corps contre un mur, `Catch_Impact` | 9113518407 | Déjà posé |

## À laisser comme c'est

- Muets voulus : pas du joueur, $/s qui rentre, messages d'information, `Cash_Whoosh`, `Cash_Tick`, entrée de magasin (il n'y a plus de porte).
- Boutiques Cash et Speed, roue, quêtes, récompenses : l'ouverture joue déjà `UI_Open`. Carte PURCHASED : `Shop_Buy` seul.
- Traités par d'autres agents : ouverture des caisses et packs à télécharger.
