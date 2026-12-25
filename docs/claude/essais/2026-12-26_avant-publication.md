# Essais avant la prochaine publication (26/12/2026)

Cinq essais, environ 1 h 15. Tout se joue dans **Studio, place DEV** : chaque Play repart d'un joueur neuf, les achats Robux y sont gratuits, rien n'est sauvegardé. Une ligne qui rate reste éteinte en PROD, le reste part. Répondre « essai 1 bon », ou dire ce qui coince.

Remplace la partie « à jouer avant » de `2026-12-22_essais-cantin.md`. Le reste du dossier de publication est dans `docs/claude/publications/2026-12-23_prochaine-prod.md` (copie, nettoyage, retour arrière).

## Essai 1 : nouveau joueur, seul (25 min)

- [ ] L'avatar casse l'écran de chargement, la caméra passe derrière lui, puis le tuto commence. Si la casse ne se joue pas dans Studio (chargement trop lent), le dire. (`LoadingBreak`)
- [ ] Tuto jusqu'au bout sans blocage ; barre d'attente, explications de la batte, écran « YOU GOT A HOVERBOARD », « TUTORIAL COMPLETE! » à la toute fin. (`TutoHoverboardEnd`, `TutoRewardScreen`, `TutoWaitBar`, `TutoFixes2212`, `TutoWhy`)
- [ ] Le bouton E se voit et répond à chaque fois, de près comme de loin. (`PromptDynamic`)
- [ ] Le Hoverboard se débloque après 3 min et se pose ; le Starter Pack ne vient qu'après. (`StarterPackAfterGift`)
- [ ] Premier cadeau de temps de jeu à 1 min, pris une seule fois. Jamais deux fenêtres ensemble.
- [ ] Les prix des 15 premières minutes : dire où c'est trop long ou trop court. (`EarlyPrices`, `NewPlayerLuck`)
- [ ] Zone 2 : nom de la zone en haut, barre vers la zone suivante sur le tapis, rien ne se chevauche. (`TopBannerOrder`, `ZoneGoalV9`)
- [ ] Porter un objet lourd puis fuir : plus lent, mais on peut encore s'échapper. (`CarryWeightPhysics`)
- [ ] Un policier attrape : la scène de la cage, puis retour à la boutique avec les commandes. (`PoliceScene`)

## Essai 2 : achats, seul (10 min)

- [ ] Open Now sur un objet Légendaire ou plus : prix affiché = prix payé, il s'ouvre une fois. (T-913)
- [ ] Caisse exclusive : cinq objets, 60, 25, 10, 4 et 1 % ; objet reçu = objet montré. (T-907, `ExclusiveCrateFive` ; une fois en PROD, ne plus l'éteindre)
- [ ] « 10 Minutes of Cash » : l'argent arrive une fois, la carte PURCHASED montre le même montant. (T-909, `PurchasedCard`)
- [ ] Acheter une arme trop chère : la petite boutique Cash s'ouvre avec les packs qui suffisent ; en acheter un. (`CashShortOffer`)
- [ ] Se faire attraper en zone 2 : la petite boutique Speed ou l'offre du palier suivant ; en acheter un. (`SpeedPackOffer`, `SpeedOfferNextTier`, `SpeedOfferAllZones`)
- [ ] Rater une vitrine trop dure, puis remplir ses présentoirs : l'offre arrive au bon moment, une seule, et se ferme. (`WeaponOfferOnFail`, `DisplayOfferOnFull`)

## Essai 3 : à deux, vol et défense (20 min)

- [ ] B vole A : écran de victoire chez B, alerte et « WANTED » chez A, la croix quand B sort. (`StealWin`, `WantedList`, `WantedFade`)
- [ ] À deux sur le même objet : le premier qui appuie et tient l'emporte ; l'objet n'existe qu'une fois. (`StealFirstCome`)
- [ ] A verrouille avec B dedans : écran de duel, 15 s, puis la fuite. (`LockDuelIntro`, `LockChase`)
- [ ] A frappe le dernier voleur : le home run court, chacun retrouve sa caméra et ses commandes. (`HomeRunScene`, `HomeRunLastThief`, `HomeRunShort`)
- [ ] Coups de batte en courant vite, et à travers sa propre vitre : pas de coup entendu qui ne touche pas. (`BatServerRewind`, `BatSeenHit`, `HitThroughOwnGlass`)
- [ ] Bonus de rareté : A vole un objet d'une rareté neuve pour B et le lâche, B le ramène ; B gagne la Speed, A rien. (T-904)

## Essai 4 : la nuit, à deux (10 min)

Écrire `/alarm` ou passer la nuit au vrai rythme ; `/dawn` finit la nuit.

- [ ] La rue reste ouverte, personne n'est téléporté, les magasins se remplissent. (`NightStreetOpen`)
- [ ] L'alarme en panne chez A, B essaie de voler ; à l'aube, le bon verdict et le titre une seule fois. (`NightQuests`)
- [ ] À l'aube, l'annonce du magasin du jour. (`FeaturedStore`)

## Essai 5 : événements, au panneau admin (10 min)

Toujours choisir « This server ».

- [ ] Disco, puis Meteor Shower : les caisses tombent, chacun prend la sienne, tout s'arrête avec Stop. (`EventActions`, `EventDiscoReflections`, `EventDiscoReflectionsPhone`, `EventVolcano`, `EventMeteorDrops`, `EventZones`)
- [ ] Camion et coffre : la scène se passe d'un toucher, puis on joue normalement. (`TruckCutscene`, `VaultCutscene`)
- [ ] Les annonces en haut, puis l'icône en bas à droite avec le temps. (`EventTop`)
- [ ] Une fois, tout l'essai avec le simulateur de téléphone de Studio : rien ne couvre les boutons. (`AdminV16` compris)

## Ce qui s'allume sans essai à part

- `WeaponAnimsOnDemand` : **obligatoire** ; la copie contient les 112 animations des armes 7 à 12, et sans lui d'autres animations ne se joueraient plus. Déjà joué par Claude avec les 14 armes.
- Affichage ou manette seulement, bancs verts : `TruckGuide`, `ZoneCalmMoments`, `PressedTabText`, `PadFixes2412`.
- `MoneyFixes2212` : essai du receleur passé (25/12). Jamais de publication un dimanche soir.

## Ce qui reste éteint à cette publication

| Quoi | Pourquoi |
|---|---|
| `Zone7` à `Zone12`, `ZoneWeapons3`, `ZoneAmbience` | La zone 7 ouvre après le mur du 02/01 |
| `LuckLadder` | Cinq passes à créer en PROD d'abord |
| `RobuxGift`, `RobuxGiftPasses` | Cantin, 18/12 : « on le met pas en prod » |
| `Revenge`, `RevengeList`, `BaseShield`, `ContextOffers`, `ContextDoorSmash`, `ContextWindowSmash`, `ContextQuickGrab` | Produits Robux pas créés en PROD |
| `ProdProfileReset`, `OfflineDoubleFix`, `CovetedItems`, `AntiCheat2212`, `UltraPerf` | Il faut quitter et revenir, un jeu en ligne ou un vrai téléphone : pas testable dans Studio |
| `NightBatBat` | Trois nuits gagnées et la sauvegarde ; à la suivante |
| `StealStreakAura`, `HillEvent`, `QuestsPlus` | Pièces de Clément pas posées |
| `ThiefBounty`, `CelebrationCountdown`, `SeenEdgeSignal`, `WindSway` | Pas demandés pour cette sortie ; le compte à rebours de fête ne sert plus après le 31/12 |
| `AdminForceUnbox`, `BubbleTrigger`, `FallbackSignal`, `PerfDiag`, `UnboxAudio61` | Outils et sons d'essai, jamais en PROD |

## Après les essais

1. Claude passe à `true` ce qui est validé, relance les bancs, contrôle les écrans contre les réglages de la PROD, pousse. Cette version est figée.
2. Clément arrête toute pose dans le DEV (heure à lui donner).
3. Cantin enregistre une copie locale de la place ; Claude la nettoie (`_PREVIEW_ZONES`, `_INBOX_CLEMENT`, `MapBackups`, `L976_DEV_HubZ1`… ; garder `_ZonesAVenir/Zone_7`) et la contrôle ; Play d'une minute.
4. Cantin dit « oui, publie », publie la copie en PROD, puis redémarre les serveurs.
5. T-908 (essai gratuit ×2 Cash) et un vrai achat, en PROD.
