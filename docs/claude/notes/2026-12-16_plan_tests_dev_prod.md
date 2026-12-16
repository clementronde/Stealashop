# Plan des tests DEV → PROD pour Clément (16/12)

Ce plan reprend chaque test de la liste « Tests à faire » qui te nomme (seul ou « Clément ou … »), soit 181 tests. Pour chacun, il dit s'il reste à faire, et dans quelle séance le jouer.

Sources lues :
- la liaison d'`origin/main` `fbc9e51e` ;
- le tri de Cantin du 15/12 et L-925, L-927 à L-931 ;
- `docs/claude/publications.md` et l'étude de publication du 13/12 ;
- `src/shared/Config/Features.luau` d'`origin/main`.

Fait sans Studio ni Play. **Rien n'est retiré de la liaison ici** : le Chef de projet retire les lignes après tes réponses.

## Règles appliquées

- **C2, précisée le 13/12.**
  - Argent, achats, sauvegardes et première minute du joueur : test humain avant la PROD.
  - Le reste : banc vert et accord de Cantin.
- **Règle des 7 jours (Cantin, 15/12).** Une fonction en PROD depuis 7 jours sans bug vaut un test passé. Elle ne vaut jamais pour l'argent, les achats ni les sauvegardes. Dates de retrait :
  - le **18/12** pour la sortie du 11/12 ;
  - le **20/12** pour la publication du 13/12 (code `9c40e2d2` et place copiée du DEV v2424).
- **Publier copie toute la place DEV.** La map courte (MAP-036), les statues réduites et les plaques retirées partent en PROD, quel que soit l'interrupteur.
- **Tes retours du 16/12 (L-929)** bloquent l'ouverture, le tuto, les améliorations, les récompenses, la boutique, l'admin et le tapis. Leurs tests attendent le correctif.

## En chiffres

| Classe | Tests | Ce que ça veut dire pour toi |
|---|---|---|
| Obsolète | 45 | Fonction remplacée ou retirée : dire « retire » |
| Sortira seul | 88 (17 le 18/12, 71 le 20/12) | Rien à faire, sauf si tu vois un défaut avant la date |
| Vérifiable sans Play par Claude | 6 | Claude lit la place ou le code |
| À jouer | 21 | 15 dans tes 3 séances sur PC, 2 à deux, 1 sur le jeu publié, 1 à la manette, 2 confiés à Cantin |
| Bloqué | 21 | Le code ou l'élément manque (ligne L- donnée) |

Sur les 21 tests à jouer, **17 conditionnent la PROD** : ils touchent un interrupteur `…Dev` à allumer à la prochaine publication, ou du contenu de la place qui partira avec elle.

**Séances : 3 séances sur PC (21, 22 et 16 min, environ 1 h en tout)**, plus une séance à deux (20 min) et 10 min sur un vrai téléphone.

## Les 5 tests les plus importants pour la PROD

1. **T-875, cinématique d'ouverture v22b.** Bloqué (L-929 point 7). C'est le cœur de la boucle et les chances affichées : test humain obligatoire.
2. **T-865 (avec T-778, T-779, T-813, T-419), le tuto.** Bloqué : refonte demandée (L-929 point 9). Première minute : test humain obligatoire.
3. **T-663, les murs invisibles de la map courte.** À jouer (S1). Ils partent avec la place, sans interrupteur : une chute hors de la map serait bloquante en PROD.
4. **T-866, les écrans `UiMatchMockups` (boutique v26, donc des achats).** Bloqué (L-929 points 3 et 4).
5. **T-874, l'interface fidèle aux prototypes.** À jouer (S3). Elle touche presque tous les écrans.

Juste après viennent T-843 (alerte de vol, à deux) et T-808 (inventaire plein).

## Avant de jouer

**Ce que Claude vérifie sans Play** (place DEV en Edit, lecture par MCP avec le jeton, rien de modifié) :
- **T-034** : remesurer à 844 × 390 tous les boutons des écrans du DEV. Le commit `bd463961` a agrandi 40 zones de toucher, mais L-924 en trouvait encore sous 44 px. Il ne te restera que le toucher sur un vrai téléphone.
- **T-318** : `DisplayStand_31` à `_38` et `CollectPad_31` sont cachés, et le code les montre au niveau 6.
- **T-391** : les 12 repères `NightPatrol` sont invisibles, et il n'y a plus de pièce vers y ≈ 600.
- **T-429** : les `UICorner` et le rouge des boutons de refus, écrans F2R compris.
- **T-472** : le code dit déjà « SELL » (`Config/Hub.luau:91`) ; reste à lire l'étiquette du stand dans la place.
- **T-807** : aucune `PlotDoor.NameSign` dans les 6 parcelles ni dans `PLOT_Shop`.

**Ce que Claude vérifie en plus, avant la séance 1 :**
- **Murs des zones 4 à 6.** T-663 dit « pas de mur au-delà de x 998 ». Claude vérifie si les murs couvrent la map courte.
- **Fortune Vault v3.** Elle doit être dans la place (posée dans le DEV v2403).
- **Version du jeu DEV publié.** Elle doit être celle de la place. Sinon, joue en Play dans Studio DEV.

**Matériel :**
- PC, casque, ton compte, jeu DEV.
- Le panneau admin, pour te donner de l'argent et des objets. GIVE ITEM marche, mais ses icônes et ses noms sont encore imparfaits (L-929 point 1).
- L'ouverture des colis est cassée (L-929 point 7) : passe par GIVE ITEM pour avoir des objets.
- **N'achète rien** : ferme chaque fenêtre d'achat Roblox sans payer.

## Séance 0 : réponses sans jouer (5 min, dans le chat)

1. Tu as validé Display le 16/12 : dis « retire » pour **T-205, T-341, T-330**.
2. Dis « retire » pour les **45 obsolètes** (classe « Obsolète » du tableau). Le Chef de projet les retire en un seul commit.
3. **Séances F1 (armes) et F2 (PNJ) de L-925.** Elles sont facultatives : leurs fonctions sont allumées en PROD depuis le 11/12 et sortent seules le 18/12 ou le 20/12. Cela contredit L-925, qui les prévoyait comme séances : à confirmer avec Cantin. Joue-les seulement si tu veux revoir ces fonctions.

## Séance 1 : couloir et map (PC, jeu DEV, 21 min)

Lieu : le couloir des zones 1 à 6, puis le tour de toute la map. Prends une arme en main.

| # | Test | Ce que tu fais | Ce qui doit se voir |
|---|---|---|---|
| 1 | T-663 (7 min) | Fais le tour du hub puis du couloir court, en longeant tous les bords, en courant et en sautant | Tu ne tombes nulle part et tu ne sors pas de la map. Aucun mur invisible ne bloque une parcelle, un tapis ou une entrée de magasin. Note l'endroit de chaque souci (zone, objet voisin) |
| 2 | T-810 (2 min) | Recule loin d'une vitrine, puis avance | Le panneau (nom, Strength, Speed) apparaît 2 fois plus loin qu'avant. Dis si c'est assez |
| 3 | T-823 (5 min) | Pars à 25 studs d'une vitre, approche, frappe, recule. Casse une vitre qui a des reflets | La barre arrive vers 20 studs, petite et pâle, puis grossit, posée sur la vitre au point visé. « -1 » à chaque coup, fondu en reculant. Les reflets partent avec le verre et reviennent. Juge seulement le rendu : Cantin a validé le reste |
| 4 | T-876, partie vitrine (2 min) | Frappe une vitrine | Paillettes bleutées, freinées, sans fondu, comme le prototype |
| 5 | T-874, partie RUN! (1 min) | Prends un objet après la casse | « RUN! » s'incline vite (2 allers-retours par seconde) et revient vite |
| 6 | T-839 (4 min) | Casse la Fortune Vault. En Play dans Studio DEV, tu peux aussi mettre l'attribut `FortuneTest` à "Open" | La porte part, puis la façade, les murs et le toit, tous vers l'extérieur. Rien ne tombe sur les étagères. Les morceaux se couchent et s'effacent vers 3 s. Un seul son, pas de halo. Dis si la vitesse et le fondu te vont |

## Séance 2 : ta boutique et ton tapis (PC, casque, jeu DEV, 22 min)

Rejoins le jeu au moins 5 minutes après la fin de la séance 1, pour avoir l'écran hors ligne.

| # | Test | Ce que tu fais | Ce qui doit se voir |
|---|---|---|---|
| 1 | T-712, T-229, T-874 hors ligne (4 min) | À l'arrivée, regarde l'écran hors ligne, puis presse Displays | Les éléments arrivent en cascade et l'icône d'argent se balance. Le bouton violet ×10 est le plus visible sans cacher le montant ni CLAIM ; prix et ×10 lisibles (ne l'achète pas). Displays ouvre bien l'écran, et la pastille de l'inventaire est lisible |
| 2 | T-796 (3 min) | Marche sur une plaque d'argent, puis pose un objet | Le compteur défile, avec les billets et le son comme avant. Plus de gros « +$X » au-dessus de toi, plus de « +$X/s » à la pose. **Dis si tu gardes les deux retraits** : le premier n'était pas dans ta demande. Les billets qui volent au compteur (T-387) restent |
| 3 | T-864 (2 min, casque) | Reste 1 min sans rien faire dans ta boutique, puis marche sur une plaque | Aucun son `Cash_Collect` aux rentrées passives. La plaque garde son son |
| 4 | T-870 (4 min) | Sur ton tapis, attends ou fais apparaître par l'admin des bulles ×10, ×20, ×50, ×100 | ×10 violet et ×20 rouge, immobiles. ×50 et ×100 arc-en-ciel, qui tournent (un tour en 4 s). Avec « animations réduites », rien ne tourne. Dis ce que tu penses des couleurs, de la vitesse et du liseré doré |
| 5 | T-876, partie boutique (3 min) | Regarde un objet sous antivol (statue, bouteille), puis cours sur un tapis Gold | Le badge est collé à l'objet. Un éclat et une pièce d'or à chaque gain. Dis si c'est trop chargé avec une bulle ×N (L-922 point 9) |
| 6 | T-808 (6 min) | Remplis l'inventaire à 30 objets (GIVE ITEM). Puis : ouvre un colis, prends un objet de pluie ou de camion (admin), réclame une récompense, reprends un objet d'un présentoir | À chaque fois : « INVENTORY FULL! » rouge au centre, « Display or sell an item » dessous, un son d'erreur, une seule fois par essai. Dis si la taille, la place, la durée (2,4 s) et le son te vont |

## Séance 3 : écrans et admin (PC, casque, jeu DEV, 16 min)

| # | Test | Ce que tu fais | Ce qui doit se voir |
|---|---|---|---|
| 1 | T-874 (7 min) | Change d'onglet dans l'inventaire et les récompenses. Tire le curseur des réglages. Vends au receleur (Deal, puis No way). Ouvre un écran F2R. Survole l'icône de l'inventaire. Regarde un « +$ » de gain | Les cartes sortent puis rentrent. Le rond du curseur grossit à ×1,35 avec son halo, et le clic part au lâcher. Les choix du receleur reviennent un par un. Les écrans F2R se balancent en 3 allers-retours amortis. Le « +$ » s'efface en 1,6 s. Saute les améliorations (cassées, L-929 point 4) |
| 2 | T-426 (2 min, casque) | Dans les réglages, glisse MUSIC puis SOUND EFFECTS, puis fais défiler la liste vite | Un petit tic doux à chaque cran, un peu plus aigu en montant, jamais criard. Les tics ne se chevauchent pas |
| 3 | T-881 (4 min) | Ouvre l'admin, choisis une cible, lance un sondage, regarde ses boosts et la fenêtre RESET. Puis ouvre la boutique | Les textes sont en deux couleurs comme ta maquette (« TARGET : » vert, nom blanc). Aucune carte Server Luck n'a de bouton cadeau |
| 4 | T-417 (3 min) | Clique un achat de la boutique (ferme la fenêtre Roblox sans acheter), puis Display Best, Equip Best, Shop, Index et Upgrades | Les icônes Robux partent, puis de petits présentoirs, puis le logo d'Equip Best. Les icônes des boutons partent et restent visibles pendant que la fenêtre s'ouvre |

## À part

### À deux : toi et Cantin, ou un 2e compte (jeu DEV, 20 min), conditionne la PROD

**T-843**
- Ce que vous faites : l'autre joueur te vole un objet exposé, puis tu casses une vitrine pendant l'alerte.
- Ce qui doit se voir :
  - « HIT THEM! », le pseudo du voleur, l'icône et le $/s de l'objet, sans chrono ;
  - le bloc POLICE : « POLICE », puis « 9s » sur deux lignes, rouge à 3 s ;
  - le bandeau passe sous le bloc POLICE et remonte quand la police part.

**T-445**
- Ce que vous faites : cassez le fourgon à deux, pendant la séance fourgon de Cantin (T-781).
- Ce qui doit se voir :
  - la jauge en 6 paliers ;
  - l'annonce « Armored van broken: Zone N boxes! » ;
  - 12 colis, ouvrables par les deux joueurs.
- Interrupteurs concernés : `ArmoredVanSpawnFix`, `VanTooWeak`, `VanCountdown`, `VanRouteEnd`.

**Facultatif** (ces tests sortent seuls le 18/12 ou le 20/12) : T-176, T-288, T-299, T-334, T-385, T-395, T-449, T-450.

### Vrai téléphone et iPad (10 min)

- **T-034**, après la mesure de Claude : touche chaque petit bouton signalé (Rewards, Invite et Settings du HUD, les Close, DailyClaim…). Chaque bouton doit répondre du premier coup. Ce test conditionne la PROD pour les écrans du DEV.
- **Facultatif :**
  - T-775 : écran de chargement C. Le SKIP fait au moins 44 px et arrive après 5 s, l'enseigne est entière.
  - T-275 et T-291.
- **T-419** viendra avec le nouveau tuto (bloqué).

### Autres cas

- **Jeu DEV publié, T-427.** Après la publication de l'icône Long Lock (L-901), ouvre la fenêtre d'achat de chaque gamepass et de chaque produit, sans acheter : la nouvelle image doit être partout. Ce test ne conditionne pas la PROD (ce sont les produits du DEV) ; refais le même coup d'œil sur la PROD après publication.
- **Manette, T-292.** Le bug de l'invite Y « Unlock display » n'est pas corrigé : à rejouer après le correctif de Cantin. Ne conditionne pas la PROD.
- **Pour Cantin, T-384 et T-747.** Ils touchent l'argent et les sauvegardes.

### Séances facultatives de L-925 (elles sortent seules)

**F1, armes (PC, couloir, 15 min) : T-517, T-527, T-528, T-529, T-536, T-661, T-681.**
- Ce que tu fais : donne-toi chaque arme par l'admin, cours en frappant, frappe fort, reste immobile.
- Ce qui doit se voir :
  - l'outil sur l'épaule à l'arrêt ;
  - des coups lourds lisibles ;
  - le manche dans la main ;
  - les bonnes icônes.

**F2, PNJ (PC, zones 1 à 6, 15 min) : T-453 (le policier), T-483, T-537, T-667, T-680, T-682, T-707, T-711.**
- Ce que tu fais : casse une vitrine dans chaque zone.
- Ce qui doit se voir :
  - le vigile et les témoins au thème de la zone ;
  - le passant pirate qui tangue ;
  - le cri à la casse ;
  - le policier qui court.

**Délai :** dis tout défaut avant le 18/12 (sortie du 11/12) ou le 20/12 (publication du 13/12). Sinon, la ligne part.

## Bloqués : ce qui attend

- **Futur A, ouverture : T-875.** Attend L-929 point 7 et la v22b (L-912, L-920).
- **Futur B, tuto : T-865, T-778, T-779, T-813, T-419.** Attend la refonte demandée en L-929 point 9. Test humain obligatoire (première minute).
- **Futur C, écrans F2R : T-866, T-871, T-880, T-879, T-801, T-821, T-837, T-845, T-862.** Attend L-929 points 1 à 6, et L-930 pour l'Index v19 (T-880 est à réécrire).
- **Futur D, autres :**
  - T-322 : L-901, `Statue.Height` 18 à passer à environ 10 ;
  - T-333 : L-384, son `Shop_BuildClick` pas branché ;
  - T-404 : L-464, pas de réponse de code ;
  - T-481 : L-526, `Collect` pas codé ;
  - T-491 : L-535, à réécrire ;
  - T-800 : L-805 et L-929 point 10, écran Feedback pas branché.

## Points d'attention pour la prochaine publication (pas des tests pour toi)

La place DEV part en entier, ce qui emporte :
- la map courte (T-663) ;
- les statues réduites, alors que le code garde `Height` = 18 (T-322) ;
- les plaques retirées : allumer `PlotSignRemoved` dans la même publication (T-807) ;
- les boîtes aux lettres, alors que l'écran Feedback n'est pas branché (T-800).

## Tableau de classement (181 tests)

Ordre du tableau : à jouer, bloqués, Claude, sortira seul, obsolètes.
- **« Conditionne la PROD »** : un interrupteur `…Dev` à allumer à la prochaine publication, ou du contenu de la place qui partira avec elle.
- **« Séance »** : S0 à S3, F1, F2, À deux, Téléphone, Futur A à D.

| T- | Sujet | Classe | Preuve ou raison | Conditionne la PROD ? | Séance |
|---|---|---|---|---|---|
| T-229 | Pastille et Displays | À jouer | `UI_Offline` refait dans le DEV (`UiMatchMockups`) : vérifier que Displays l'ouvre toujours | Oui (`UiMatchMockups`) | S2 |
| T-292 | Jouer à la manette | À jouer | Bug connu non corrigé (invite Y « Unlock display ») : la règle des 7 jours ne joue pas | Non | Manette |
| T-384 | Colis, poids et mutations | À jouer | Touche l'argent ($/s) : jamais par la règle des 7 jours ; à confier à Cantin | Non (en PROD) | Cantin |
| T-417 | Gerbes au clic | À jouer | Gerbes posées (L-477), jamais vues en Play ; à voir sur la boutique v26 renommée (v2641) | Oui (`UiMatchMockups`) | S3 |
| T-426 | Réglages | À jouer | Sons du curseur en PROD depuis le 06/12, mais `ProtoFidelityUi` change le curseur (rond ×1,35) : à réécouter avec T-874 | Oui (`ProtoFidelityUi`) | S3 |
| T-427 | Images des offres (jeu publié) | À jouer | Seul le jeu publié montre les images ; après la publication de l'icône Long Lock (L-901) | Non (produits du DEV) ; même coup d'œil sur la PROD après publication | Jeu publié |
| T-445 | Fourgon blindé V2 | À jouer | Fourgon V2 en PROD, mais bug signalé (le fourgon n'apparaît pas toujours : T-781) ; à jouer avec la séance fourgon de Cantin | Oui (correctifs `ArmoredVanSpawnFix`, `VanTooWeak`…) | À deux |
| T-663 | Murs invisibles des bords (tour de la map) | À jouer | La map courte du DEV (MAP-036, v2429-v2443, arches L-924) part avec la place, sans interrupteur | Oui (contenu de la place, `ShortCorridor`) | S1 |
| T-712 | Écran hors ligne : bouton ×10 | À jouer | Bouton d'achat Robux (pas de règle des 7 jours) et `UI_Offline` refait dans le DEV | Oui (`UiMatchMockups`) | S2 |
| T-747 | Inventaire, cadeaux, prix (L-770) | À jouer | Sauvegarde, cadeaux, prix : argent et sauvegardes ; le tri le donne à Cantin | Non | Cantin |
| T-796 | Plus de gros « +$X » (pose et plaque) | À jouer | Ta réponse du 15/12 : retirer le « +$X/s » de la pose (`PlaceIncomeFlyOff`) ; le gros « +$X » des plaques (`CollectCashFlyOff`) aussi retiré : à garder ? | Oui (`PlaceIncomeFlyOff`, `CollectCashFlyOff`) | S2 |
| T-808 | Inventaire plein | À jouer | Banc l842 vert ; rendu et son à juger | Oui (`InventoryFullAlert`) | S2 |
| T-810 | Panneaux des magasins vus de plus loin | À jouer | Banc vert ; « assez loin ? » se juge à l'œil | Oui (`StoreInfoFar`) | S1 |
| T-823 | Barre de PV sur la vitre | À jouer | Cantin a validé tout sauf la hauteur (corrigée 88204fbd, 90d94ed1) ; reste ton coup d'œil | Oui (`WindowHPOnGlass`, `WindowGlintsHide`) | S1 |
| T-839 | Casse de la Fortune Vault | À jouer | Modèle v3 posé dans le DEV v2403, casse codée le 14/12 (L-796), banc l796v3 vert | Oui (`FortuneVaultBreak`) | S1 |
| T-843 | Alerte de vol v4 et bloc POLICE | À jouer | Banc l898 vert ; il faut un 2e joueur | Oui (`TheftAlertV4`) | À deux |
| T-864 | Encaissement automatique silencieux | À jouer | Banc sons1412 vert ; écoute au casque | Oui (`PassiveIncomeSilent`) | S2 |
| T-870 | Couleur des bulles payantes | À jouer | Banc l914 vert ; couleurs à juger | Oui (`BubblePaidTints`) | S2 |
| T-874 | Interface fidèle aux prototypes | À jouer | Banc fideliteui vert ; sauter les améliorations (L-929 point 4) | Oui (`ProtoFidelityUi`) | S3 (+ S1, S2) |
| T-876 | Effets du monde (prototypes) | À jouer | Banc fidelitemonde vert ; réponds au passage à L-922 point 9 | Oui (`ProtoFidelityWorld`) | S1, S2 |
| T-881 | Admin v10 en deux couleurs, boutique sans cadeau | À jouer | Admin validé le 16/12 (L-929) ; reste : deux couleurs et Server Luck sans cadeau | Oui (`AdminF2R`, `UiMatchMockups`) | S3 |
| T-322 | Statue du n° 1 | Bloqué | L-901 : `Config/WeeklyLeaderboard` Height = 18, à passer à ≈ 10 pour les socles réduits (v2443) | Oui : la place réduite part avec la publication | Futur D |
| T-333 | Son du mode Lego | Bloqué | L-384 : `Shop_BuildClick` pas branché (`Config/ShopBuild.PopSound` = "UI_Click") | Non | Futur D |
| T-404 | Sons | Bloqué | L-464 sans réponse de code dans la liaison (coup avec RUN!, volumes en 4 étages pas appliqués) ; tics de l'ouverture : T-875 | Non | Futur D |
| T-419 | Tuto sans le son (vrai téléphone) | Bloqué | L-929 point 9 : tuto à refaire plus simple (« un enfant de 8 ans ») | Oui, strict (première minute) | Futur B |
| T-481 | Animation Collect (encaissement) | Bloqué | L-526 : `Collect` absent de `Contract/Animations` et du code | Non | Futur D |
| T-491 | HUD : « + » de l'argent, pilule, roue | Bloqué | L-535 : « + » pas branché, page Argent absente de la boutique v26, « Spins left » absent du code ; à réécrire | Non | Futur D |
| T-778 | Tuto : anneau pour poser l'objet | Bloqué | L-929 point 9 (refonte du tuto) ; banc tutoguide vert | Oui, strict (`TutorialPlaceGuide`) | Futur B |
| T-779 | Tuto : « SMASH! » sur la vitre | Bloqué | L-929 point 9 (refonte du tuto) ; banc tutoguide vert | Oui, strict (`TutorialSmashHint`) | Futur B |
| T-800 | Boîte aux lettres bug ou idée | Bloqué | L-805 et L-929 point 10 : écran Feedback pas branché ; boîtes aux lettres à publier avec la map | Oui (`FeedbackKind`) | Futur D |
| T-801 | Pastilles d'événements v4 | Bloqué | L-929 points 1 et 2 : icône qui reste après STOP, pastilles des boosts à déplacer, texte coupé ; icône Luck validée | Oui (`EventPillsV4`) | Futur C |
| T-813 | Tuto v4 (rendu) | Bloqué | L-929 point 9 ; ta part = le rendu, après le passage tactile de Cantin | Oui, strict (`TutorialV4`…) | Futur B |
| T-821 | Récompenses : coches et icônes 3D | Bloqué | L-929 point 5 : texte noir derrière les cases Daily et Playtime | Oui (`RewardsIcons`) | Futur C |
| T-837 | Améliorations : étiquette BEST | Bloqué | L-929 point 4 (boutons invisibles, textes en désordre) ; BEST à brancher (L-801) | Oui (`UpgradesBestTag`) | Futur C |
| T-845 | Free Gift (pilule) et titres des chances | Bloqué | L-929 point 3 : défilement des chances bloqué ; pilule du Free Gift validée le 16/12 | Oui (`LikePopupButtons`, `ChanceHeadingTitles`) | Futur C |
| T-862 | Bandeaux Next Zone et Unlock | Bloqué | L-929 point 6 : Next Zone ne lit pas la vitesse actuelle, fenêtre d'achat | Oui (`NextZoneTreadmillOnly`, `UnlockBannerAction`) | Futur C |
| T-865 | Tuto v5, 4 défauts corrigés | Bloqué | L-929 point 9 (refonte du tuto) | Oui, strict (`TutorialV5Fix`) | Futur B |
| T-866 | Barres du code et écarts L-900 | Bloqué | L-929 points 3 et 4 (boutique, améliorations) ; barres du tuto avec la refonte | Oui (`UiMatchMockups`, `BarsHpStyle`) | Futur C |
| T-871 | Index F2R (v18) | Bloqué | L-930 : Index v19 validé, code à adapter puis renommage | Oui (`IndexF2R`) | Futur C |
| T-875 | Cinématique v22b en jeu | Bloqué | L-929 point 7 : ouverture refusée le 16/12 (PERFECT/GOOD après le tap, caméra trop près, décor qui disparaît, sons) | Oui, strict (`UnboxCinemaV22` ; chances) | Futur A |
| T-879 | Panneau admin v10 (commandes) | Bloqué | L-929 point 1 (POLLS, GIVE sans icônes, ABUSE, STOP) et L-927 (noms coupés dans GIVE) ; rendu PLAYERS validé le 16/12 | Oui (`AdminF2R`) | Futur C |
| T-880 | Index v18c renommé | Bloqué | L-930 : v18c remplacée par la v19 (plus de CLAIMED ni de rareté, prix de zone à droite) ; ligne à réécrire | Oui (`IndexF2R`) | Futur C |
| T-034 | Écrans et boutons d'au moins 44 px de haut | Claude sans Play | Remesurer en Edit à 844 × 390 (MCP) tous les boutons après bd463961 (40 zones de toucher agrandies, L-924) ; le toucher réel : vrai téléphone, à part | Oui (écrans du DEV) | Claude, puis Téléphone |
| T-318 | Places de l'étage | Claude sans Play | Lire dans la place `DisplayStand_31` à `_38` et `CollectPad_31` cachés, et le code qui les montre au niveau 6 ; le rendu Lego est en PROD | Non | Claude |
| T-391 | Rue et ciel sans repères de travail | Claude sans Play | Lire les 12 repères `NightPatrol` (Transparency 1) et chercher des pièces vers y ≈ 600 (inbox vidée, 1f70ae38) ; « vigiles de nuit » en Réserve | Non | Claude |
| T-429 | Boutons | Claude sans Play | Relire par MCP les `UICorner` et la couleur des boutons de refus des écrans du DEV (F2R compris) ; SKIP du tuto n'existe plus | Oui (écrans du DEV) | Claude |
| T-472 | Stand du prêteur « SELL » | Claude sans Play | Code déjà vu : `Config/Hub.luau:91` PawnShop = "SELL" (87932bd6) ; lire l'étiquette du stand dans la place DEV | Non (part avec la publication, sans interrupteur) | Claude |
| T-807 | Plaque NameSign retirée des boutiques | Claude sans Play | Lire par MCP l'absence de `PlotDoor.NameSign` dans les 6 parcelles et `PLOT_Shop` (1f70ae38) ; banc l858sign vert | Oui : `PlotSignRemoved` doit s'allumer dans la même publication que la place sans plaque | Claude |
| T-252 | Foule du braquage | Sortira seul (18/12) | `WitnessCrowd` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-303 | Tension du braquage | Sortira seul (18/12) | `HeistTension`, `HeistNoTimer` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-334 | Musique du vol | Sortira seul (18/12) | `StealMusic` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | À deux (facultatif) |
| T-346 | Inventaire | Sortira seul (18/12) | `InventoryScreen` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-372 | Une fenêtre ouverte cache le reste de l'UI | Sortira seul (18/12) | `PanelFocus` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-385 | Titres, panneau admin, effet Diamond | Sortira seul (18/12) | `PlayerTitles` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | À deux (facultatif) |
| T-395 | Son de victoire du serveur | Sortira seul (18/12) | `ServerWinSound` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | À deux (facultatif) |
| T-405 | Flash de la ligne safe | Sortira seul (18/12) | `SafeLineFlash` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-415 | Anciens écrans et arbre | Sortira seul (18/12) | Même chose que T-489 (`SkillTreePhoneZoom`) ; partie « anciens écrans » dépassée (tri du 15/12) | Non (déjà en PROD) | — |
| T-489 | Arbre d'améliorations sur téléphone | Sortira seul (18/12) | `SkillTreePhoneZoom` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-503 | Objet tenu pris par le bas | Sortira seul (18/12) | `HeldItemHandGrip` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-505 | Taille selon le poids, variante A | Sortira seul (18/12) | `HugeWeightSize` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-537 | Passants à caddie (zone 1) | Sortira seul (18/12) | `Passersby` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | F2 (facultative) |
| T-632 | Objet de l'inventaire tenu redressé | Sortira seul (18/12) | `HeldItemLevel` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-666 | Sons des bulles et de la peau de banane | Sortira seul (18/12) | `TreadmillRhythm` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | — |
| T-682 | Passant au caddie qui se retourne | Sortira seul (18/12) | `Passersby` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | F2 (facultative) |
| T-707 | Cri du pirate à la casse | Sortira seul (18/12) | `PasserbyShoutOnBreak` true depuis la V1 (tri du 15/12) | Non (déjà en PROD) | F2 (facultative) |
| T-111 | Boutique en carré de 48 × 48 avec fond minimum | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : boutique 48 × 48 (tri Q1) | Non (déjà en PROD) | — |
| T-176 | Objet énorme sur la tête | Sortira seul (20/12) | Code a220 (novembre) en PROD | Non (déjà en PROD) | À deux (facultatif) |
| T-205 | Bouton Display | Sortira seul (20/12) | En PROD ; « Display » validé par toi le 16/12 (L-929) : retirable dès ton mot | Non (déjà en PROD) | S0 : dire « retire » |
| T-261 | Survol et clic d'Equip (boutique d'armes) | Sortira seul (20/12) | Survol a308 en PROD | Non (déjà en PROD) | — |
| T-272 | Barre de PV des vitrines par paliers | Sortira seul (20/12) | a284 en PROD ; nouvelle barre sur la vitre : T-823 | Non (déjà en PROD) | — |
| T-275 | Changement rapide d'objet en main | Sortira seul (20/12) | a276 en PROD | Non (déjà en PROD) | Téléphone (facultatif) |
| T-276 | Foule figée hors de l'écran | Sortira seul (20/12) | a281 en PROD | Non (déjà en PROD) | — |
| T-283 | Construction de la boutique « en mode Lego » | Sortira seul (20/12) | Mode Lego a406 en PROD | Non (déjà en PROD) | — |
| T-288 | Intrus projeté à travers une vitre | Sortira seul (20/12) | `ShopGlassThrow` true depuis le 13/12 (9c40e2d2) | Non (déjà en PROD) | À deux (facultatif) |
| T-291 | Textes en anglais | Sortira seul (20/12) | a412 en PROD | Non (déjà en PROD) | Téléphone (facultatif) |
| T-295 | Hub en jardin | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : hub en jardin (tri Q1) | Non (déjà en PROD) | — |
| T-299 | Annonce de l'aube et panneaux des boutiques | Sortira seul (20/12) | `DawnBoxAnnounce`, `ShopInfoSafeZone` true depuis la V1 | Non (déjà en PROD) | À deux (facultatif) |
| T-314 | Taille des objets exposés | Sortira seul (20/12) | `DisplayRaritySize` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-325 | Contours « façon BD » | Sortira seul (20/12) | `BdOutlinesHub` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-330 | Bouton Display sur téléphone | Sortira seul (20/12) | a471 en PROD ; « Display » validé le 16/12 : retirable dès ton mot | Non (déjà en PROD) | S0 : dire « retire » |
| T-331 | Latence des plaques | Sortira seul (20/12) | `PadPredict` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-332 | Vitre de la porte de la boutique | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : vitre de la porte (tri Q1) | Non (déjà en PROD) | — |
| T-337 | Hub, zones au sol et classements | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : hub, zones au sol, classements (tri Q1) | Non (déjà en PROD) | — |
| T-341 | Display | Sortira seul (20/12) | Display en PROD ; validé le 16/12 (L-929) : retirable dès ton mot | Non (déjà en PROD) | S0 : dire « retire » |
| T-354 | Equip Best dans l'ordre | Sortira seul (20/12) | `EquipBestOrder` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-363 | Socle devant la boutique | Sortira seul (20/12) | `RarestFloat` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-375 | Minimum de taille par rareté partout | Sortira seul (20/12) | `RaritySizeEverywhere` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-387 | Billets qui volent au compteur | Sortira seul (20/12) | `GainFlyToCounter` true depuis la V1 (les billets restent, L-925) | Non (déjà en PROD) | — |
| T-390 | La nuit en DEV | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : nuit ; « vigiles de nuit » en Réserve (tri Q1) | Non (déjà en PROD) | — |
| T-399 | Tapis Gold v3 et panneau du tapis | Sortira seul (20/12) | Tapis Gold v3 dans la place PROD ; effets du Gold : T-876 | Non (déjà en PROD) | — |
| T-418 | Boucles v2 des objets exposés | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : boucles v2 des objets (tri Q1) | Non (déjà en PROD) | — |
| T-430 | Repasse de l'UI | Sortira seul (20/12) | HUD et onglets (L-475) en PROD ; auras et REBIRTH dépassés ; HUD +15 % PC à faire (L-929, toi) | Non (déjà en PROD) | — |
| T-431 | Feux d'artifice plus bas | Sortira seul (20/12) | Feux v1334, `SecuredFireworks` true | Non (déjà en PROD) | — |
| T-438 | Carte ITEM SECURED et BB_Gain | Sortira seul (20/12) | a507 en PROD ; poids juste vu dans T-449 | Non (déjà en PROD) | — |
| T-440 | Le propriétaire ne traverse plus ses vitres | Sortira seul (20/12) | `OwnerSolidWalls` true depuis la V1 | Non (déjà en PROD) | — |
| T-447 | Coups du perso, pas entre joueurs | Sortira seul (20/12) | `StrikeFeel` true depuis la V1 | Non (déjà en PROD) | — |
| T-449 | ITEM SECURED et annonces | Sortira seul (20/12) | a521 (corrigé a534) en PROD | Non (déjà en PROD) | À deux (facultatif) |
| T-450 | Gains | Sortira seul (20/12) | a524 et éclat L-503 en PROD | Non (déjà en PROD) | À deux (facultatif) |
| T-453 | Robot et policier | Sortira seul (20/12) | Policier en PROD ; robot : `Bodyguards` false (Réserve) | Non (déjà en PROD) | F2 (facultative) |
| T-456 | Sol et murs de la boutique sans scintillement | Sortira seul (20/12) | `ShopBackPieceOffset` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-462 | Mutations sur objets texturés | Sortira seul (20/12) | `MutationTextureTint` true depuis la V1 | Non (déjà en PROD) | — |
| T-463 | Éclat de pose ×2 | Sortira seul (20/12) | Éclat v1504, `DisplayPlaceMoment` true | Non (déjà en PROD) | — |
| T-469 | Étiquette « ZONE N » | Sortira seul (20/12) | `BoxZoneTag` true depuis la V1 | Non (déjà en PROD) | — |
| T-483 | CallPolice v2 et PickUp v2 | Sortira seul (20/12) | Nouveaux ID posés v1544 (28/11), dans la place PROD | Non (déjà en PROD) | F2 (facultative) |
| T-490 | Inventaire : compteur et liseré | Sortira seul (20/12) | `InventoryScreen` true ; compteur codé (`InventoryController.luau:52`) | Non (déjà en PROD) | — |
| T-496 | Tapis Casino | Sortira seul (20/12) | `TreadmillCasino` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-515 | Panneau BB_ShopInfo devant les boutiques | Sortira seul (20/12) | `Config/PvP.ShopPanelForward` = 6 depuis le 29/11 | Non (déjà en PROD) | — |
| T-517 | Coups en course et outils sur l'épaule | Sortira seul (20/12) | `ToolIdle`, `MovingKickSwap` true depuis la V1 (séance « armes » de L-925 facultative) | Non (déjà en PROD) | F1 (facultative) |
| T-523 | Ombres coupées | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : ombres (zones 3 à 6 refaites dans le DEV : coup d'œil en S3) (tri Q1) | Non (déjà en PROD) | — |
| T-527 | Coups lourds | Sortira seul (20/12) | Coups lourds au contrat, `WeaponsV2` true ; partie ouverture dépassée (T-875) | Non (déjà en PROD) | F1 (facultative) |
| T-528 | Batte et marteau (armé, coup sec) | Sortira seul (20/12) | `SwingBat`, `Hit_Hammer_*` au contrat, `WeaponsV2` true | Non (déjà en PROD) | F1 (facultative) |
| T-529 | Masse et hache : manche et avant-bras | Sortira seul (20/12) | `Hit_Sledge_*`, `Hit_Axe_*` au contrat, `WeaponsV2` true | Non (déjà en PROD) | F1 (facultative) |
| T-536 | Ventouse, poêle, ancre, tronçonneuse | Sortira seul (20/12) | `Hit_Plunger/Pan/Anchor/Chainsaw_*` au contrat, `WeaponsV2` true | Non (déjà en PROD) | F1 (facultative) |
| T-561 | Panneaux d'amélioration | Sortira seul (20/12) | `SignAtUpgrade` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-562 | Tapis tenu | Sortira seul (20/12) | `TreadmillLock` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-564 | Best item en noir | Sortira seul (20/12) | `BdOutlinesRarest` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-621 | Objets pirates de la zone 2 | Sortira seul (20/12) | Objets pirates dans la place PROD ; dis seulement si longue-vue et tonneau doivent bouger plus | Non (déjà en PROD) | — |
| T-625 | Nouvel éclairage de jour « Adapte » | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : éclairage « Adapte » (tri Q1) | Non (déjà en PROD) | — |
| T-633 | Badge de l'antivol | Sortira seul (20/12) | `AntiTheftTag` (badge collé : T-876) true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-640 | Zones 2 et 3 retouchées | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : zones 2 et 3 (DEV changé : coup d'œil en S3) (tri Q1) | Non (déjà en PROD) | — |
| T-661 | Idle sur l'épaule | Sortira seul (20/12) | `ToolIdleOwnPoses` true depuis la V1 | Non (déjà en PROD) | F1 (facultative) |
| T-664 | Jonction des zones 2 et 3 | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : jonction x 592 (bougée dans le DEV par MAP-036 : T-663) (tri Q1) | Non (déjà en PROD) | — |
| T-665 | Échelle de l'étage de la boutique | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : échelle de l'étage (tri Q1) | Non (déjà en PROD) | — |
| T-667 | Passant pirate (zone 2) | Sortira seul (20/12) | `PassersbyZ2` true depuis la V1 | Non (déjà en PROD) | F2 (facultative) |
| T-669 | Navires de la zone 2 | Sortira seul (20/12) | Contenu de la place PROD du 13/12 : navires (zone pirate allégée dans le DEV v2440 : coup d'œil en S3) (tri Q1) | Non (déjà en PROD) | — |
| T-670 | Arbre de compétences sur téléphone | Sortira seul (20/12) | `SkillTreeV2` et corrections téléphone (v2167) en PROD | Non (déjà en PROD) | — |
| T-680 | Vigiles à thème | Sortira seul (20/12) | Vigiles à thème (L-723, 10/12) dans la place PROD | Non (déjà en PROD) | F2 (facultative) |
| T-681 | 14 nouvelles armes : icônes et tenue | Sortira seul (20/12) | `WeaponsV2` true depuis la V1 | Non (déjà en PROD) | F1 (facultative) |
| T-704 | Zones 3, 4 et 6 dans le DEV | Sortira seul (20/12) | `ItemsChristmasSpace`, `ItemsPrehistoGreece` true ; icônes de l'Index : T-880 | Non (déjà en PROD) | — |
| T-710 | Retours du 11/12 (L-755) | Sortira seul (20/12) | Points 2 à 4 en PROD (`UnboxOddsCountUp`, `CarryWeightLabel`) ; point 1 : T-875 | Non (déjà en PROD) | — |
| T-711 | Témoins à thème zones 2 à 6 | Sortira seul (20/12) | Témoins à thème posés v2167 (L-742), dans la place PROD | Non (déjà en PROD) | F2 (facultative) |
| T-717 | Icônes des trails | Sortira seul (20/12) | `Trails21` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-718 | Zone 5 dans le DEV | Sortira seul (20/12) | Objets de la zone 5 en PROD ; icônes de l'Index : T-880 | Non (déjà en PROD) | — |
| T-775 | Écran de chargement C (vrai téléphone, iPad) | Sortira seul (20/12) | Écran C (v2275) dans la place PROD ; astuce et Step encore à coder (L-819) | Non (déjà en PROD) | Téléphone (facultatif) |
| T-780 | Pluies d'admin abuse | Sortira seul (20/12) | `AdminAbuseThemes` true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-818 | Pluie de trèfles, annonces, GIVE | Sortira seul (20/12) | `AdminL880`, allumé le 13/12 true en PROD (tri du 15/12) | Non (déjà en PROD) | — |
| T-133 | Boutique Robux et règles des boutons | Obsolète | Boutique v2 remplacée par la v26 (`UiMatchMockups`, L-915) : voir T-866, T-881 | Non | — |
| T-254 | Rendu des effets d'UI | Obsolète | Effets d'UI de novembre repris par T-874 (`ProtoFidelityUi`) et T-866 | Non | — |
| T-257 | Effets de tes nouveaux boutons, rejoués par le code | Obsolète | Effets Framewisp repris par T-874 | Non | — |
| T-260 | Ouverture et fermeture des écrans, animations d'UI | Obsolète | Plusieurs écrans visés n'existent plus ; animations d'écrans dans T-874 | Non | — |
| T-271 | Son de fin d'ouverture | Obsolète | Son de l'ancienne ouverture ; la cinématique v22b passe avant (T-875) | Non | — |
| T-277 | Survol des cartes de la boutique Robux | Obsolète | Cartes de la boutique v2 ; boutique v26 (L-915), survol du ×10 dans T-829 | Non | — |
| T-279 | Index > MUTATIONS | Obsolète | Index refait : v19 validée le 16/12 (L-930) | Non | — |
| T-294 | Tailles et arbre | Obsolète | (1) remplacé par T-341 (3 lignes), (2) Index v19 (L-930), (3) arbre dans T-670 | Non | — |
| T-298 | Onglets de MUTATIONS de l'Index | Obsolète | Onglets MUTATIONS de l'ancien Index ; Index v19 (L-930) | Non | — |
| T-301 | Rayon et reflets de la boutique Robux | Obsolète | Reflets de la boutique v2 ; v26 testée dans T-866 | Non | — |
| T-304 | Ouverture d'un colis | Obsolète | Ancienne ouverture ; T-875 | Non | — |
| T-323 | Défilement des classements de la semaine | Obsolète | Défilement repris par T-771 (`LeaderboardTop100`, Cantin) | Non | — |
| T-324 | Poser un objet sans carré | Obsolète | Pose d'un clic, T-855 (`ClickToPlace`, Cantin) | Non | — |
| T-327 | Bande jaune à « RUN! » | Obsolète | Ancienne ouverture ; à noter dans T-875 : pas de bande jaune à RUN! | Non | — |
| T-335 | Coups sur le colis | Obsolète | Coups d'outil retirés par L-725 ; T-875 | Non | — |
| T-340 | Annonces | Obsolète | Annonces refaites (`TheftAlertV4`, `EventPillsV4`, `AdminAnnounceBig`) : T-843, T-844, T-801 | Non | — |
| T-344 | Trailer de lancement v4 | Obsolète | Pas un test du jeu : trailer v4 remplacé par la v7, chantier suspendu le 10/12 | Non | — |
| T-408 | Offre d'entrée | Obsolète | Plus d'offre pendant le tuto (T-776) ; Starter Pack dans T-883 | Non | — |
| T-412 | Boutique Robux v3 | Obsolète | Boutique v26 sans onglets (L-915) | Non | — |
| T-414 | Récompenses et inventaire | Obsolète | Récompenses v23 : T-863, T-821 | Non | — |
| T-437 | Panneau admin sur TEST | Obsolète | Admin refait (F2R, T-879) ; potions en Réserve | Non | — |
| T-439 | Fenêtres et récompenses | Obsolète | Repris par T-865, T-866, T-670 ; Index v3 remplacé | Non | — |
| T-441 | Objet muté et pesé | Obsolète | Rendu dans T-875 ; même $/s vérifié au banc a512 | Non | — |
| T-443 | Roue payante | Obsolète | Roue refaite (T-688, Cantin) ; chances = `Config/Wheel`, bancs chancesvraies et a511 | Non | — |
| T-478 | Récompense d'Index par objet | Obsolète | Index v19 : récompense par zone (L-930) | Non | — |
| T-479 | Index | Obsolète | Index v19 (L-930) | Non | — |
| T-482 | Animation Alert du vigile | Obsolète | L-931 (16/12) : le vigile ne réagit plus à la casse (au plus un « ? ») ; `Alert` absent de `Contract/Animations` (L-526 jamais codé) | Non | — |
| T-486 | Textes à 11 px et rien de coupé | Obsolète | Écrans remplacés (Index v19, récompenses v23) ou en Réserve (rebirth) | Non | — |
| T-487 | Choix d'UI posés | Obsolète | Récompenses v23, rebirth en Réserve | Non | — |
| T-497 | Vigiles | Obsolète | Vigiles à thème : T-680 | Non | — |
| T-514 | Jambes pendant la prise et le portage | Obsolète | Déjà dans T-517 | Non | — |
| T-519 | Caisse exclusive du hub | Obsolète | Caisse exclusive en Réserve (`RobuxCrate` = false, Cantin 14/12) | Non | — |
| T-524 | Compteur de luck et voile de rareté | Obsolète | T-875 (LUCK et PERFECT) | Non | — |
| T-525 | Carte de l'objet à l'ouverture | Obsolète | T-875 (index, « 1 IN », poids, mutation) | Non | — |
| T-531 | Colis gagné à la roue (6778acb2) | Obsolète | T-841 (Cantin) et T-875 | Non | — |
| T-559 | Luck par paliers | Obsolète | T-875 | Non | — |
| T-560 | Colis proportionnel | Obsolète | T-875 (caisse qui blanchit et grandit) | Non | — |
| T-662 | Images de zone de l'Index (téléphone) | Obsolète | Index v19 : icône de zone (L-931) | Non | — |
| T-668 | Révélation VFX-005 | Obsolète | Validé (2281a79f) puis remplacé par T-875 | Non | — |
| T-702 | Ouverture du colis | Obsolète | T-875 et T-869 | Non | — |
| T-714 | Récompenses de connexion J2 / J7 | Obsolète | J7 = Dragon Egg (T-863) | Non | — |
| T-753 | Mise en scène de l'ouverture | Obsolète | T-875 ; garde-fous dans T-754 | Non | — |
| T-767 | Ouverture | Obsolète | T-875 ; joué par Claude le 14/12 | Non | — |
| T-804 | Ouverture du colis v2 | Obsolète | La v22b passe avant la v2 (`RevealController.luau:2724`) : T-875 | Non | — |
| T-840 | Ouverture v5 (capot, luck) | Obsolète | T-875 pour les rayons ; caisse, camion, colis offert : T-841, T-842 (Cantin) | Non | — |
