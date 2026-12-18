# Réserve : ce qui est codé mais pas en jeu (pour les prochaines mises à jour)

**Règle de Cantin (11/12)** : le DEV est le jeu définitif, exactement ce qui part en PROD. Tout ce que Cantin dit de ne
pas sortir maintenant est **éteint dans le DEV comme en PROD**, sans être effacé, et noté ici. Quand Cantin demande
« quoi faire pour la prochaine mise à jour », le chef code lui ressort cette liste.

**Rallumer une fonction** :
1. dans `src/shared/Config/Features.luau`, passer `X = true` (et `XDev = true` s'il existe) ;
2. retirer sa ligne « exclu » de `tools/ironix/profil-lancement.exceptions.tsv`, puis lancer `perl tools/ironix/profil-lancement.pl` ;
3. refaire ses tests (colonne « Tests ») ;
4. publier.

Le code, les modèles et l'UI sont toujours dans le jeu : rien n'est à refaire.

**Vue d'ensemble** :
- **Fonctions** : 9 ensembles, rangés par thème (section 1).
- **Outils de développement** : 2, éteints eux aussi (section 2).
- **Idées en attente** : 7, jamais codées (section 3).

À tenir à jour : ajouter une ligne dès que Cantin retire quelque chose, retirer la ligne quand c'est remis en jeu.

## 1. Fonctions codées, éteintes dans le DEV et la PROD

| Thème | Ce que le joueur ne voit plus | Interrupteurs | Retiré le, par | Ce qu'il manque avant de rallumer | Tests |
|---|---|---|---|---|---|
| Cadeau Robux (tout) | Bouton cadeau de la boutique : offrir une offre à un joueur du serveur (14 consommables, VIP, Auto Collect, Long Lock, +4 Displays ; cartes à paliers en plus, à décider) | `RobuxGift`, `RobuxGiftPasses`, `RobuxGiftTiers` (codé, relu trois fois le 18/12, bancs `cadeau` et `cadeaumut`) | Cantin 18/12 : « on le met en réserve finalement, on le met pas en prod » ; aucun bouton cadeau visible | 18 produits cadeau créés en DEV et en PROD (Ids dans le code ; en PROD **retirés de la vente** le 18/12, à remettre en vente au rallumage) ; écran de choix du joueur de Clément (le code a un repli gris, jugé « dégueulasse ») ; règle des paliers (suivant de qui reçoit, recommandé) | Achat réel par Cantin |
| Animation des gardes endormis | Une vraie animation de sommeil des vigiles et policiers quand un joueur achète Sleeping Guards (« Guard Sleep ») | Aucun pour l'instant (l'achat Sleeping Guards 60 s est en jeu) | Cantin 18/12 : « note en réserve : une réelle animation des gardes qui dorment quand on achète Guard Sleep » | Animation `Sleep` (boucle) de Clément dans `<Modèle>/Animations` des vigiles, déclarée dans `Contract/Animations.luau`, jouée par `GuardService` pendant le sommeil | Rendu jugé par Clément |
| Idées : vols plus difficiles dans les prochaines zones | Rien (idées, rien de codé) | — | Cantin 18/12 : « dans les prochaines zones, on va rajouter des mécaniques encore plus difficiles pour pouvoir voler dans le magasin : caméras, éventuellement lasers, petits mini-jeux dans le magasin (attendre le bon moment, des choses qui se déclenchent), des pièges… juste des idées générales pour plus tard » | Tout : conception (quelles zones, quelle difficulté, comment on échoue), visuels de Clément, code ; voir aussi la ligne « Défense de la boutique » (pièges et caméras côté joueur, déjà codés) | — |
| PNJ projetés à la batte | Taper un PNJ du dehors avec la batte l'envoie voltiger très loin hors de la map (façon Super Smash Bros), il finit en étoile qui scintille (façon Team Rocket), avec un son « Faaaah » | Rien (idée) | Cantin 18/12 : « une modification purement esthétique, pour un côté drôle » | Effet de projection et d'étoile, son, règle (quels PNJ, réapparition) | — |
| Interactions avec la map | Objets du décor avec lesquels jouer (par exemple un ballon à prendre en main), pour que le décor soit un vrai jeu dans le jeu | Rien (idée) | Cantin 18/12 | Choix des objets (Clément), règles et code | — |
| Bouton de verrou au sol (façon Brainrot) | Marcher sur un bouton au sol de sa boutique lance le verrou, à la place du bouton actuel | `ShopLockFloorButton` (codé le 14/12, allumé) : attend la pièce `LockButton` de Clément dans `PlayerPlot` (L-906) | Cantin 18/12 : « que le bouton lock ne soit plus ce bouton… où on marche dessus pour activer le lock ; ou alors on le laisse comme ça, à voir » | Décider si on remplace le bouton actuel ; pose de `LockButton` (+ `Timer`) par Clément | Essai en jeu |
| Chance sur la meilleure caisse de chaque zone | Aujourd'hui (`ShelfOpen.LuckBoost = "AboveBox"`) la chance ne monte que les raretés au-dessus de la caisse : sur la meilleure caisse d'une zone (Secret en zone 6), ×3 Luck, Server Luck et ×2 permanent ne changent pas la rareté (seulement le poids) | Règle actuelle gardée | Cantin 18/12 : « pour les caisses, on laisse ainsi ; on va revoir ça avec l'autre IA, avec ton document » ; aussi le plafond de la caisse exclusive dès ×2,5 (`CrateLuck` : les deux Épiques ne sortent plus) | Le document des chances pour l'autre IA (fin de la publication) ; options : garder, faire agir la chance sur la meilleure caisse (à simuler), montrer l'effet sur le poids dans la vue (écran de Clément) | Banc odds2 à mettre à jour selon la décision |
| Défense de la boutique | Pièges, caméras et radar, marquage de qui frappe, barre de PV de la vitre | `Traps`, `NewTraps`, `Cameras`, `CameraRadar`, `ShopDefenseMark`, `GlassHealthBar` | Cantin 10/12 (Clément 07/12 : défense plus tard) | Décider l'équilibre de la défense | T-570, T-571 et la liste de la défense |
| Renaissance | Bouton, écran et avertissement de la renaissance, bonus permanent | `Rebirth`, `RebirthBT`, `RebirthKeepAll`, `RebirthCashWarning` | Cantin 10/12 | Décider la règle (seul l'argent perdu, L-545) | T-605, T-635 |
| Crochetage (test d'habileté) | Cercle à arrêter pendant l'ouverture d'un colis, luck gagnée, habillage de Clément | `Lockpick`, `LockpickOnOpen` (et `LockpickSkin`, allumé mais sans effet seul) | Cantin 10/12 | Rien de technique ; habillage livré (L-749) | T-869 (L-912, rallumé dans le DEV le 15/12 ; T-718 et T-719 cités avant étaient faux) |
| Potions | Potions au sol, onglet Potions, tuiles PotionLuck et PotionTime ; deux secteurs de la roue donnent 5 min d'argent à la place ; depuis le 17/12 soir (Cantin, `WheelNoPotions`, DEV), « 30 MIN CASH » à leur place | `Potions` | Cantin 10/12 (Clément L-738) ; Cantin 17/12 : « je pense pas qu'on va remettre des potions » | Rien (lots de la roue faits) | T-701 |
| Boutique du bot | Boutique « Bot's Shop » et étapes du bot dans le tuto | `BotShop` | Cantin 10/12 | Rien de technique | T-700 |
| Cabine d'essayage | Cabine dans les boutiques et tuile de l'arbre | `FittingRoom` | Cantin 10/12 | Rien de technique | T-686 |
| « View all tiers » | Bouton et vue de tous les paliers de Speed dans la boutique Robux | `TrainingTierPicker` | Cantin 11/12 (« pas beau ») | UI de Clément (L-653) | T-618 |
| Vigiles de nuit | Vigiles et rondes de nuit. **Provisoire à la place** : à la tombée de la nuit, chacun rentre à sa boutique (`NightTeleportHome`, allumé : à éteindre quand ils reviennent) | `NightGuards`, `NightRoutes` | Cantin 11/12 (« en attendant de refaire les vigiles de nuit ») | Refaire les vigiles de nuit, points de ronde de Clément (L-679) | T-650 |
| Invisible (boost Robux, L-832) | Carte « Invisible 2min » de l’onglet Boosts (79 R$) : 2 min invisible aux autres joueurs et aux vigiles, de nouveau visible pour tous dès qu’il tient ou porte un objet ; aucun bouton à l’écran | `InvisibleBoost` (et `InvisibleBoostDev`) | Cantin 14/12 : « pour cette tâche-là, on va pas la sortir maintenant en prod. Tu la mets en réserve aux prochaines mises à jour » | Code en cours (lot invisible du 14/12), relecture profonde, fusion avec les deux interrupteurs à false ; créer le produit DEV et PROD hors vente ; icône `UI_Icon_Invisible` de Clément | À écrire à la fusion (deux joueurs : vu / pas vu, vigiles, objet pris) |
| Zone 7 | La zone 7 du couloir et ses 12 objets (dragon, renard, carpe…, L-785) | `Zone7` (false partout) | Cantin 15/12 (tri des tests ; L-867 : contenu de Clément d'abord) | Contenu de Clément (tapis, objets) pour rendre la zone atteignable (L-867), puis rééquilibrage si besoin (paliers L-820) | T-757 (ligne d'origine dans `docs/claude/notes/2026-12-15_tests-retires-2.md`) |

## 2. Outils de développement éteints (ne concernent pas les joueurs)

| Outil | Ce qu'il faisait | Interrupteur | Note |
|---|---|---|---|
| Prochain colis forcé | Commande d'admin `ForceNextUnbox` (vidéos) | `AdminForceUnbox` | Éteint avec la règle « DEV = PROD » ; à rallumer à la demande pour tourner une vidéo |
| Tuto sauté dans Studio | Pas de tuto au Play de Studio | `TutorialSkipInStudio` | Éteint : un Play de Studio a le tuto comme en PROD |

## 3. Idées et demandes en attente (pas encore codées)

- **Adapter le jeu pour console** (Cantin, 17/12 tard : « mets en réserve, pour se souvenir qu'il faut adapter le jeu pour console ») : manette (`UserInputService.PreferredInput` = Gamepad, Input Action System), navigation des écrans à la manette, tailles et zone sûre de la télé (10 pieds) ; Console est aujourd'hui décochée dans les appareils du jeu (L-934 : « pas encore adaptés »). Rien de codé. Test à rejouer à ce moment-là : T-733 (manette, console et VR), archivée dans `docs/Liaison-Historique.md`.

- **Difficulté des vigiles selon la zone** (Cantin, 14/12 : « réduire la difficulté des vigiles en fonction des zones […] zone 1, 2 […] je vais mieux te dire par la suite […] on reprendra ça quand j'aurai les crédits ») : simple note, rien de décidé ni de codé ; les détails viendront de Cantin.

- **Quick Grab et « vitre d'un coup »** (Clément 14/12, L-905 ; Cantin 14/12 : « pour le quick grab et vitre d'un coup, ça sera pour une prochaine mise à jour, tu la mets en réserve ») : deux achats Robux. Quick Grab = prendre un objet sans rester appuyé (amélioration Attack, seulement en Robux d'après L-905) ; vitre d'un coup = casser la vitrine d'un magasin d'un seul coup. À trancher à la reprise : achat permanent ou pour N coups, prix. Rien de codé.
- **Personnalisation du socle « best item » dehors** (Cantin 14/12, pour une prochaine mise à jour ; L-906 point 2) : rien de codé ; les likes de la boutique à côté du socle sont codés (`ShopLikes`, DEV).

- **Mode lent dans le HUD** (L-899, Clément 13/12 soir, « à faire après cette mise à jour ») : un bouton bascule qui fait marcher le joueur à la vitesse de la zone sûre (au lieu de sa vitesse entraînée), un second appui rend la vitesse normale ; bouton et icône par Clément quand on le lance ; côté code : la bascule, la vitesse lue dans `Config`, et une proposition pour le couloir (gardé ou coupé pendant une fuite).

- **Dézoom qui suit la taille de l'objet** (Cantin, 14/12 : « note pour une prochaine mise à jour : il faut qu'on puisse dézoomer encore plus, et plus l'item est gros, avec le poids, plus […] elle suive la grosseur de l'item ; il est tellement petit qu'on voit pas ce que c'est ; il faut que ça suive le poids proportionnellement ») : la distance de dézoom maximale de la caméra (et ce qui doit rester lisible avec un objet énorme) grandit avec la taille de l'objet tenu ou porté, donc avec son poids (`Config/Weight`, courbe de taille). Précision de Cantin (14/12) : ce qui est trop petit, c'est **toute l'UI de l'objet** (nom, poids, revenu, rareté au-dessus d'un objet énorme) : elle doit grandir proportionnellement à la taille de l'objet (son poids).

- **Offres Robux de Clément L-817 c et d** (Cantin, 14/12 : « je suis d'accord … ce sera pour le prochain [mise à jour], tu ne le fais pas maintenant, mais tu te le notes ») : « Lock 30 min » à 19 R$ et « casser la porte d'un coup » à 19 R$, offres selon l'endroit (lot offres-socle du plan du 14/12, après les lots Invisible et Admin v5 ; produits à créer hors vente au nom du groupe, relecture profonde).
- **Colis par zone** (L-758) : 20 modèles `BOX_Z<n>_<Rareté>` publiés par Clément ; le code se fait quand ils sont posés dans le DEV (Cantin, 11/12).
- **Rare Box de la roue** : même montée de zone que le fourgon, en plus lent ; V0 proposée le 07/12 : la laisser comme elle est.
- **Icônes des 9 badges** (L-763) : une par badge, par Clément, puis posées sur le Creator Hub.
- ~~**Lots de la roue** (L-753)~~ : fait le 17/12 soir (Cantin : « 30 MIN CASH » à la place des deux potions, `WheelNoPotions`).
- **Publication en un geste** : la PROD lit le profil et se nettoie seule au démarrage (proposé le 11/12).
- **Antivol plus long et Open Now à revoir** (Cantin, 11/12) : allonger l'attente avant qu'un objet se déverrouille (aujourd'hui `Config/ShelfOpen.AntiTheft` : Commun 5 s, Peu commun 10 s, Rare 20 s, Épique 30 s, Légendaire 1 min, Mythique 1 min 30, Secret 2 min, Divin 3 min). Open Now n'a que 2 prix, 19 R$ jusqu'à 1 min et 39 R$ jusqu'à 3 min : au-delà de 3 min, revoir les paiements Robux. Les produits coupés 8 min (59 R$) et 15 min (99 R$) existent encore (`Monetization.OpenNow.RetiredTiers`) : on peut les rallumer sans en créer de nouveaux. Nouvelles durées à décider avec Cantin.

- **Réserve du 17/12 soir (Cantin : le DEV devient la version de la prochaine publication)** — coupés dans le DEV comme en PROD (`X = false`, `XDev = false`), rien n'est effacé :
  - ~~**Boutique Robux v26**~~ **sortie de la Réserve le 17/12 soir** (Cantin : « la boutique V26 est correcte maintenant » ; Clément l'a laissée dans le DEV, v2707 ; `RobuxShopV26Fixes1612Dev` et `RobuxShopRaysOwnerDev` à true, `RobuxTierCardsV86` reste coupé comme le demande Clément) · avant : (D1, « réserve temporaire, la correction de la v26 reste prévue pour une prochaine mise à jour ») : `RobuxShopV26Fixes1612`, `RobuxTierCardsV86`, `RobuxShopRaysOwner` (n'existent qu'avec la v26 ; L-950 ouverte, boutique v7 remise dans le DEV : L-960). Les autres interrupteurs du lot D1 : décision de Cantin en cours (`agents/sortie-1712/reference-d1-d7-copie.md`).
  - **Offres qui s'ouvrent seules** (D2, « je souhaite limiter les sollicitations commerciales automatiques ») : `StarterPackAuto`, `AutoOfferQueue`, `FreeGiftAutoOpen`.
  - **Sondages admin** (D7, en attendant `UI_Poll` de Clément, T-867) : `AdminPollsTab`. Les titres (`AdminTitlesTab`) peuvent sortir seuls.
  - **Anciennes ouvertures** (remplacées par la v22b ; ne servent pas de repli, banc ref1712v22) : `RevealOnCrate`, `UnboxChestV5`, `UnboxCinemaV2`.
  - ~~**Caisse exclusive**~~ : sortie de la Réserve le 18/12 (Cantin : « tu réactives dans le dev et je teste l'achat réel ») ; `RobuxCrate`, `CrateEachReveal`, `CrateHoverPlaced` à true (DEV et PROD).
  - **Mise en scène d'ouverture L-768** (`UnboxCamera`, X et XDev à false) : coupée en PROD par la clé Configs `Feature_UnboxCamera = false` depuis le 13/12 ; repliée dans le code pour que le DEV soit comme la PROD.
  - **Monétisation : sortie de la Réserve le 17/12 tard** (Cantin : « la mise à jour monétisation, on va la faire maintenant ») : `ServerLuckLowPrices`, `LockOffersL901`, `LongLockFactor`, `BubbleSevenPaid`, `TreadmillLevelRobux`, `TreadmillAd` passés à `XDev = true` ; nouveau catalogue de Clément (L-950) en cours · avant : **Monétisation, pour une mise à jour dédiée avec la boutique v26 corrigée** (Cantin, 17/12 soir : « je valide le report des nouvelles fonctionnalités de monétisation à une prochaine mise à jour dédiée » ; avantages déjà achetés préservés, bulle ×7 gratuite gardée) : ~~`VipAndX2Boosts`~~ (sorti le 17/12 tard par Cantin : nouveau VIP +15 % et ×2 Cash / ×2 Speed 30 min, `VipAndX2BoostsDev = true`), `ServerLuckLowPrices`, `LockOffersL901` et `LongLockFactor` (ensemble : Quick Lock garde son effet tant qu'ils sont coupés), ~~`OfflineX2`~~ (sorti de la Réserve le 17/12 soir par Cantin : `OfflineX2Dev = true`, sort avec le DEV de référence, T-896), `BubbleSevenPaid` (créer `Bubble7` en PROD avant), `TreadmillLevelRobux`, `TreadmillAd`. Produits PROD à créer hors vente : `agents/sortie-1712/reference-d1-d7-copie.md`.

## 4. À demander à Clément (rappels pour Cantin)

Règle de Cantin (18/12) : « en réserve pour Clément » = une demande que **Cantin** fera lui-même à Clément ; le chef code la lui rappelle (quand il demande la Réserve, ou les demandes à Clément). Retirer la ligne quand Cantin dit l'avoir demandée.

- **Effet d'accomplissement au tapis** (Cantin 18/12) : quand la Speed atteint celle de la zone suivante (la barre du tapis qui dit « tu peux faire la zone N » est pleine), un petit effet d'accomplissement : confettis ou effet d'UI, pour montrer que la zone est réussie avec la Speed actuelle ; aujourd'hui on passe de la zone 2 à la zone 3 sans aucun effet. Rien d'exceptionnel demandé.
- **Écran pour offrir à un autre joueur** (Cantin 18/12) : l'écran de choix du joueur du cadeau Robux (`UI_GiftPicker` : liste des joueurs avec avatar, nom, « Already owned », bouton fermer ; le code a un repli gris jugé « dégueulasse ») ; s'il l'a déjà livré, le code le branche tout de suite ; le cadeau reste en Réserve jusque-là.
