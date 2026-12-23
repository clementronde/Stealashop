# Lot nuitouverte (23/12, L-1024) : la nuit, la rue reste ouverte

Interrupteur `NightStreetOpen` : X = false, XDev = true. Lu une fois au démarrage du serveur par `NightCycleService`, publié dans l'attribut `NightStreetOpen` du Workspace, que tous les autres lisent. Coupé : attribut absent, la nuit d'avant.

## Ce qui change pour le joueur
- La nuit, rien ne se ferme : pas de mur, pas de téléportation, pas de renvoi, aucun objet perdu. On entre, on sort, on braque comme le jour, avec les vigiles du jour (décidé par Cantin).
- Au passage du jour à la nuit, et de la nuit au jour : nouveau tirage de toutes les caisses des magasins PNJ, vitrines refaites. Un magasin occupé (vitrine en train d'être cassée, quelqu'un dedans, ouverture ou crochetage en cours, objet réservé, objet porté qui en vient) l'est dès qu'il se libère, une seule fois, même si deux passages ont lieu entre-temps.
- La nuit dure ses 2 minutes entières. **Aujourd'hui elle n'en dure qu'environ 15 s** : tout le monde étant renvoyé, la rue est vide et `EmptyCorridorRemaining` (15 s) la raccourcit. Le vrai cycle passe donc de 8 min 15 à 10 min.
- Coût : un magasin par pas de 0,1 s (12 magasins posés dans le DEV : 1,2 s), jamais deux dans la même image. Au repos, une lecture de champ par magasin tous les 0,1 s.

## Qui lit la nuit, un par un
| Lecteur | La nuit aujourd'hui | Pourquoi | Rue ouverte |
| --- | --- | --- | --- |
| NightCycleService | mur, passage, téléportation, renvoi, rue vidée, nuit écourtée, vitrines à l'aube | rue fermée | rien de tout cela ; remise à neuf aux deux passages |
| StoreHeistService | rayons remplis ; caisse la plus rare annoncée à l'aube | rue fermée la nuit | remise à neuf aux deux passages, annonce après chacune |
| WindowService | — | — | `IsUnderAttack` (vitrine en train d'être cassée) |
| FeaturedStoreService | choisi à l'aube, effacé la nuit | nouveau tirage | posé après la remise à neuf de l'aube, dure jusqu'à la nuit |
| GuardService, CatchPickUp, NightRoutes | vigiles de nuit si `NightGuards` | rue fermée | jamais lancés, même si `NightGuards` est rallumé |
| TruckEventService | aucun camion, celui en jeu part à l'alerte | rue fermée | permis, garde sa durée de vie |
| ArmoredVanService | aucun départ, celui en route s'échappe | le mur coupe la route | part à son heure, finit son trajet |
| FortuneTowerService | aucune vitrine, refermée à l'alerte | rue fermée | permise, garde sa durée de vie |
| EventActionsService | pas de vague moins de 45 s avant la nuit, effacée à la nuit | rue fermée | permises |
| HillService | lancement refusé, manche arrêtée | rue fermée | permis |
| ItemRainService | pause | rue fermée | il pleut |
| PotionService | minuteur arrêté | rue fermée | continue |
| PasserbyService, WitnessService | retirés | L-117, rue vide | restent |
| WitnessCrowdController | pas de foule | idem | foule comme le jour |
| DisguiseService | refusé, déguisement terminé | rue fermée | permis |
| AdminService | camion et fourgon refusés | rue fermée | permis |
| TutorialService | « rentre », « la rue rouvre dans », tapis | rue fermée | consigne normale (`Late.phase` : toujours le jour) |
| UnboxService (StowRescued) | rapatriement du premier objet | téléportation | jamais appelé |
| LoadingScreen | astuce du mur | rue fermée | autre astuce |
| HudController | compte à rebours | — | inchangé |
| SkyController, AmbienceController, EventThemeController, CatchSceneController | ciel, sons, lumière, journal | ambiance | inchangés |
| ClientMotionController, ClientMotion | joue le mur | mur | rien à jouer, il ne bouge pas |
| TutorialV4Controller, TutorialV4, TutoReward | suivent l'indice du serveur | — | inchangés, plus jamais d'indice de nuit |
| BatService, GearService, BountyService, QuestService, TopItemsService, PvPService | seulement le bouclier débutant | — | inchangés |
| TelemetryService, Telemetry/Quit | étiquette Night | mesure | inchangés |
| AntiCheatService, CarryService, PlayerCollisionService, NpcAvoid, ClientView, DecorCollide | passage, renvoi | mur | inchangés, jamais sollicités |
| ContractChecker | compte le mur et les points | contrat | inchangé |

`HudController` et `AmbienceController` n'ont donc pas été touchés.

## Textes (anglais, V0 à valider)
| Avant | Rue ouverte |
| --- | --- |
| « Night has fallen: back to your shop! », « … the street is closed. », « … get back to the safe zone! » | « Night has fallen: every store is restocked! » |
| « Dawn: the street is open and the stores are full! » | « Dawn: every store is restocked! » |
| « The street is closed at night. » (renvoi, déguisement) | jamais envoyé |
| Astuce « At night a wall closes the street. Rob the stores before it rises! » | « Every store restocks at nightfall and at dawn. Be the first one in! » |
| « NIGHT FALLS IN 30s » | gardé, sauf pour un joueur en tuto |
Restent sans pouvoir s'afficher : départ du camion, Fortune Tower et fourgon « à cause de la nuit », colline « too close to night ».

## Choix du chef ou du lot, à confirmer
1. Vitrines refaites aussi à la tombée de la nuit (V0 du chef).
2. La caisse la plus rare est annoncée après chaque remise à neuf (avant : à l'aube seulement).
3. Magasin vedette : de l'aube à la nuit, comme aujourd'hui.
4. Témoins, passants et foule présents la nuit (Clément les avait retirés, L-117).

## Économie (`sim-v1/etudes/nuitouverte-2312/lance.sh`, 1 001 parties, 401 en zone 6 ; médianes)
Caisses mises en rayon par zone : 145 par heure aujourd'hui (nuit écourtée), 240 avec deux remises à neuf.
| | Vols | Argent gagné |
| --- | --- | --- |
| Débutant seul, 1re heure | 31,2 → 31,2 | ×0,93 |
| Débutant à 6 dans la même zone, 1re heure | 17,4 → 23,0 | ×1,97 |
| Zone 6 seul, 5 h | 67,0 → 67,5 par heure | ×1,00 |
| Zone 6 à 6 dans la même zone, 5 h | 20,2 → 22,3 par heure | ×1,26 |
Seul, un joueur ne vide jamais les 20 caisses de sa zone : rien ne change (×0,93 est dans l'écart entre parties, très grand la première heure). À six dans la même zone, ce sont les caisses qui manquaient. Avis : ne bouger aucune valeur ; à six, on se rapproche seulement de ce que gagne un joueur seul. Limites : six joueurs dans la même zone est le pire cas ; le simulateur ne compte ni les vols entre joueurs, ni les magasins occupés, ni les événements désormais permis la nuit.

## Preuves
- Banc neuf `nuitouverte` : monde (vrais services), vitrine, coupé, services, tuto ; 19 mutants. Inscrit au lanceur commun (`nuitouverte`, `nuitouvertemut`) : introuvable dans les autres arbres tant que le lot n'est pas fusionné.
- Tuto : 27 nuits, de la première seconde à la fin du tuto : aucune consigne de nuit, aucune étape en retard de plus de 3 s sur la partie sans nuit. Coupé : jusqu'à 151 s de retard.
- Voisins verts : nuitnettoie, nuitmaison, tutonight, murnuit, nuitgel, tutov7, dixminutes, vedette, colline, a27, a425, a130, a188, a88, a239, a254, a187, a532, abuseaction, passants2212, foule1612, evdecisions, admineventguards, vitrepnj. Typecheck 28 / 1.
- Bancs retouchés : `vedette` (rouge avant ce lot : il attendait `FeaturedStoreDev = false`) ; `abuseaction` (texte cherché par son mutant de nuit).
- Non prouvé : le ressenti, la charge d'un vrai serveur plein. Crochetage : couvert par la règle (ouverture en cours), pas rejoué.

## Pour Clément
- Rien à retirer. Inutiles avec la rue ouverte : `Map/Entry/NightWall` (baissé, ses panneaux « CLOSED AT NIGHT », « OPENS AT DAWN », « NIGHT GUARDS ARE OUT! » restent sous le sol) et les 14 points `NightPatrol`.
- Texte d'exemple de `UI_Loading.Root.Tip` : parle encore du mur ; remplacé par le code dès l'affichage.

## Essai au DEV (5 min)
Préparer : Studio, place DEV, Play. Forcer la nuit : panneau admin, événement `Night` (`Day` pour l'aube), ou barre de commande serveur `workspace:SetAttribute("NightSkipTo", "Night 60")`. Sur le DEV publié, `Night` et `Day` ne sont pas proposés (décision n° 9 du 13/12) : attendre le compteur, 8 min au plus.
1. Dans la rue, lancer la nuit : pas de mur, tu restes sur place, les caisses changent.
2. Voler la nuit : le vigile te poursuit, tu rentres avec l'objet.
3. Ouvrir une caisse et lancer `Day` pendant l'ouverture : elle finit, tu gardes l'objet ; le magasin se remet à neuf ensuite.
Problème si : objet perdu, caisse qui change sous tes yeux pendant une ouverture, message qui dit de rentrer.
