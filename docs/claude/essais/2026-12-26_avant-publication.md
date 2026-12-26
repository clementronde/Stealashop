# Essais avant la prochaine publication (26/12/2026)

**Cantin, 26/12 dans la nuit : « on fait tout là, tu sors tout ».** Sept essais, environ 2 h. Tout se joue dans **Studio, place DEV** : chaque Play repart d'un joueur neuf, les achats Robux y sont gratuits, rien n'est sauvegardé. Une ligne qui rate reste éteinte en PROD, le reste part. Répondre « essai 1 bon », ou dire ce qui coince.

Remplace la partie « à jouer avant » de `2026-12-22_essais-cantin.md`. Le reste du dossier de publication est dans `docs/claude/publications/2026-12-23_prochaine-prod.md` (copie, nettoyage, retour arrière).

**Joués par Cantin le 26/12 : essais 1 à 5 et 7 bons, sauf Open Now (essai 2), la vengeance et le bouclier (essai 6), pas pu être joués : Claude les a vérifiés par les bancs et trois relectures (Open Now corrigé : le temps payé n'est plus jamais perdu si l'objet est volé pendant l'achat). La vengeance s'achète maintenant en essai d'équipe, sans Robux ; vrais achats : T-913 et T-915 après la sortie.**

## Essai 1 : nouveau joueur, seul (25 min)

- [ ] L'avatar casse l'écran de chargement, la caméra passe derrière lui, puis le tuto commence. Elle se rejoue à chaque retour dans le jeu. Si la casse ne se joue pas dans Studio (chargement trop lent), le dire. (`LoadingBreak`)
- [ ] Tuto jusqu'au bout sans blocage ; barre d'attente, explications de la batte, écran « YOU GOT A HOVERBOARD », « TUTORIAL COMPLETE! » à la toute fin. (`TutoHoverboardEnd`, `TutoRewardScreen`, `TutoWaitBar`, `TutoFixes2212`, `TutoWhy`)
- [ ] Le bouton E se voit et répond à chaque fois, de près comme de loin. (`PromptDynamic`)
- [ ] Le Hoverboard : l'écran dit « Your reward » et « Unlocks in 3 minutes! » ; à sa fermeture, l'image vole vers une case en bas à droite, avec son temps ; l'objet se pose dans la boutique ; après 3 min, l'annonce « HOVERBOARD UNLOCKED! ». Le Starter Pack ne vient qu'après. (`TutoGiftShown`, `StarterPackAfterGift`)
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
- [ ] Deuxième nuit survécue : les ailes de chauve-souris dans le dos, belles en marchant, en courant et avec un objet porté. (`NightWings`)

## Essai 5 : événements, au panneau admin (10 min)

Toujours choisir « This server ».

- [ ] Disco, puis Meteor Shower : les caisses tombent, chacun prend la sienne, tout s'arrête avec Stop. (`EventActions`, `EventDiscoReflections`, `EventDiscoReflectionsPhone`, `EventVolcano`, `EventMeteorDrops`, `EventZones`)
- [ ] Camion et coffre : la scène se passe d'un toucher, puis on joue normalement. (`TruckCutscene`, `VaultCutscene`)
- [ ] Les annonces en haut, puis l'icône en bas à droite avec le temps. (`EventTop`)
- [ ] Une fois, tout l'essai avec le simulateur de téléphone de Studio : rien ne couvre les boutons. (`AdminV16` compris)

## Essai 6 : les nouveaux achats (10 min, à deux pour la vengeance)

- [ ] Luck : la carte montre ×2, puis ×4 après l'achat, jusqu'à ×64, puis MAX ; le score LUCK de l'ouverture monte. (`LuckLadder`)
- [ ] Vengeance : B vole A ; A achète la copie ; il reçoit le même objet une fois, B garde le sien ; jusqu'à trois voleurs dans la liste. (`Revenge`, `RevengeList`)
- [ ] Bouclier : acheter 1 h, le panneau dit SHIELDED, B ne peut ni casser la porte ni prendre ; A casse la porte de B et lui prend un objet : son bouclier reste (Cantin, 26/12). Le dôme se voit autour de la boutique : cyan 1 h, or 24 h, violet 72 h. (T-915, `BaseShield`, `BaseShieldShop`, `BaseShieldDome`)
- [ ] Cadeau Robux : A offre 10 minutes d'argent à B, qui le reçoit une fois. (`RobuxGift`, `RobuxGiftPasses`)

## Essai 7 : zones 7 à 12 (20 min, compte admin : argent, Speed et Teleport)

- [ ] Passer dans chaque zone : la rue est fermée au bout, rien ne manque, le vigile bouge bien.
- [ ] Dans chacune : casser une vitrine avec une arme de la zone, prendre un objet, s'échapper, l'exposer.
- [ ] Acheter une arme de la zone 7 au stand ; son prix et sa force semblent justes. (`ZoneWeapons3`)
- [ ] Au bout de la zone 12, le mur annonce la suite pour le samedi 2 janvier.

## Neufs du 26/12, éteints pour les joueurs (5 min, quand tu veux)

Pas nécessaires pour cette sortie : ils partent seulement si tu les aimes.

- [ ] L'Index : une zone par page, à la molette, au doigt et à la manette ; un objet trouvé, un « ??? », CLAIM, l'onglet MUTATIONS. (`IndexV20`)
- [ ] À deux, dans la rue : la cible se plie sur la batte puis s'envole ; pareil en courant, contre un mur, et quand elle porte un objet. En zone safe, rien ne change. (`BatImpactFeel`)

## Impossible dans Studio

Studio ne garde pas les sauvegardes et n'est pas un vrai téléphone. Ces points partent allumés s'ils passent sur un jeu publié (le DEV), environ 25 min ; sinon ils restent éteints.

- [ ] ×2 hors ligne : quitter 10 min, revenir, attendre 70 s sur la fenêtre d'achat, acheter : l'argent doublé arrive une fois. (T-910, `OfflineDoubleFix`)
- [ ] BAT BAT : `/alarm` puis `/dawn` trois fois, quitter, revenir : l'arme est toujours là. (`NightBatBat`)
- [ ] Bouclier acheté : quitter 2 min, revenir : 2 min de moins.
- [ ] Cadeau du 2e jour : la case « Day 2 » montre le Ninja Sushi ; le prendre le lendemain du premier jour : l'objet arrive une fois. (`DailyDay2Item`)
- [ ] Anti-triche, une partie normale de 10 min : tapis, vol, coup de batte reçu, retour à la base. L'objet porté ne disparaît jamais sans raison. (T-912, `AntiCheat2212`)
- [ ] Au téléphone : arrivée, bouton E, panneau admin, réglage ULTRA PERFORMANCE. (T-903, T-911, `UltraPerf`)

## Prêt à s'allumer

79 fonctions passent à `true` d'un coup, sur la branche locale `sortie-2612` (pas poussée, rien de publié). `WeaponAnimsOnDemand` est obligatoire avec les 112 animations des armes 7 à 12. `MoneyFixes2212` : jamais de publication un dimanche soir.

## Ce qui ne peut pas encore partir

| Quoi | Ce qui manque |
|---|---|
| `ContextOffers` et ses offres | Vol rapide annulé, porte et vitrine d'un coup en réserve (Cantin, 26/12) |
| `HillEvent`, `QuestsPlus`, `CovetedItems` | Des pièces de Clément : sans elles, invisible ou forme grise du code |
| `AntiCheat2212` | Part avec cette sortie si T-912 passe (Cantin, 26/12) : déjà à `true` sur `sortie-2612`, à recouper si l'essai rate. Après la sortie : clé `Feature_AntiCheat2212` = false pour l'éteindre sans republier |
| `ProdProfileReset` | Outil d'admin, rien pour les joueurs. Peut s'allumer après la sortie, sans republier (clé `Feature_ProdProfileReset`) : T-905, T-906, puis déclarer `ProfileBackup_{UserId}` au Creator Hub |
| `AdminForceUnbox`, `BubbleTrigger`, `FallbackSignal`, `PerfDiag` | Outils d'essai, jamais en PROD |

## Produits Robux de la PROD (créés le 26/12, tous hors vente)

| Produit | Prix | Id |
|---|---|---|
| Passe « ×2 Luck (new) » | 19 | 2133098066 |
| Passe ×4 Luck | 49 | 2133560765 |
| Passe ×16 Luck | 199 | 2133463897 |
| Passe ×32 Luck | 399 | 2133022232 |
| Passe ×64 Luck | 799 | 2133415659 |
| Copie volée, Commun à Rare | 19 | 3752449856 |
| Copie volée, Épique et Légendaire | 49 | 3752449864 |
| Copie volée, Mythique et plus | 99 | 3752449870 |
| Bouclier 1 h, 24 h, 72 h | 19, 59, 119 | 3752449877, 3752449881, 3752449890 |

**Le jour même, dans cet ordre** (Claude le fait, place PROD ouverte dans Studio, après le « oui, publie ») :
1. juste avant de publier : l'ancienne passe 2130518376 devient « ×8 Luck » à **99 R$, jamais 19** ; mettre en vente les 3 copies volées et les 3 boucliers (tant que la version n'est pas sortie, rien ne les propose ; après, une offre affichée mais pas en vente ne s'achète pas) ; le produit Open Now à 99 R$ (3735790374) prend le nom « Open Now (24 min) » et la description « Open your box now (up to 24 min left) », prix inchangé (accord de Cantin, 26/12 ; déjà fait au DEV) ;
2. publier la copie, redémarrer les serveurs ;
3. renommer 2133098066 en « ×2 Luck », mettre en vente les 5 passes et les 18 cadeaux ;
4. une fois tous les anciens serveurs fermés : Lock 10 min et son cadeau hors vente (le bouclier les remplace), et les 9 produits de serveur.

Le code fait l'échange ×2 / ×8 tout seul quand `LuckLadder` s'allume. Une fois allumé en PROD, ne plus l'éteindre. Les images des 12 produits sont prêtes (`docs/claude/produits-prod-2026-12-26/`) : à mettre en DEV et en PROD, le ×8 compris, qui porte aujourd'hui celle du ×2.

## Après les essais

1. Claude passe à `true` ce qui est validé, relance les bancs, contrôle les écrans contre les réglages de la PROD, pousse. Cette version est figée.
2. Clément arrête toute pose dans le DEV (heure à lui donner).
3. Cantin enregistre une copie locale de la place ; Claude la nettoie (`_PREVIEW_ZONES`, `_INBOX_CLEMENT`, `MapBackups`, `L976_DEV_HubZ1`… ; garder tout `_ZonesAVenir`, zones 7 à 12, et `ReplicatedStorage/SAS61AudioDev`, les sons de l'ouverture : L-1057) et la contrôle ; Play d'une minute.
4. Cantin dit « oui, publie », publie la copie en PROD, puis redémarre les serveurs ; mises en vente : ordre du jour J plus haut.
5. T-908 (essai gratuit ×2 Cash) et un vrai achat, en PROD.
