# La poursuite et la capture des vigiles de « Steal a Shop » : le code au 06/12/2026

Fiche pour une IA extérieure qui ne voit pas le code. Tout ce qui suit a été **lu dans le code** de la branche `main`, commit `604ae58f`, sauf ce qui est marqué **[supposé]** (déduction non vérifiée en jeu), **[calculé]** (nombre tiré des formules de `Config`, pas mesuré) ou **[proposition]**. Les chemins partent de `src/`. « l. N » sans autre nom = ligne de `server/Services/GuardService.luau` (6 164 lignes) au commit `604ae58f`.

Demande de Cantin (chef du projet), 06/12, ses mots : « problème avec la poursuite encore, on peut faire demi-tour sans se faire attraper, donne toutes les infos pour l'autre IA, et j'ai aussi l'impression que lorsque l'on s'arrête le vigile peut nous toucher sans nous attraper ».

À lire avec :
- `docs/claude/notes/2026-12-06_vigile-pathing.md` : le **déplacement** (chemins, rayons, rotation, ronde, retour, coût serveur). Pas répété ici.
- `docs/claude/notes/2026-12-05_vigile-fonctionnement.md` : le jeu, le magasin, la détection, la jauge « ? ».
- `docs/claude/poursuite-vigile-dossier.md` (29/11) : historique, PROD contre DEV, défauts D1 à D20, mesures anciennes (T-306, T-326). Toujours juste sur l'essentiel ; ce qui a changé depuis est ici.

**Version jouée par Cantin** : inconnue. [supposé] Probablement `59cc8993`, juste avant `GuardNavV2` (en Studio, `604ae58f` écrit une ligne `[GuardNav]` à la fin de chaque poursuite ; le relevé transmis n'en montre pas). Entre les deux commits, seule la navigation change (section 2.8) : loi de vitesse, capture, affichage client et ragdoll sont identiques (fichiers comparés un à un). `main` est désormais le code que Cantin joue en DEV.

**Changé pendant la rédaction** : commit `5ac53d13` (Cantin, 06/12 : « mets 0,5 seconde » puis « il faut que ce soit direct »), `Guards.Stealth.CarryGrace`, l'attente avant que le vigile parte après la prise d'un objet, passe de **1,5 s à 0** : plus de grâce, le vigile part dès la prise (après son `Wait` d'1 s). C'est le seul changement de poursuite ou de capture jusqu'à `6070299c` (tête de `main` à la fin de la lecture) : `GuardService.luau`, `Config/Chase.luau` et les modules `Guard/` sont identiques à `604ae58f`, les numéros de ligne restent valables.

---

## 1. L'essentiel en 15 lignes

1. En DEV, poursuite « V3 » : une seule loi de vitesse, recalculée à chaque image, à partir de la marche du voleur et de l'écart jusqu'à sa position estimée.
2. Distance de croisière D = max(24 studs, 0,5 s × marche du voleur). Voleur au panneau ou au-dessus : le vigile tient D. Dessous : il rattrape (× 2 en DEV).
3. Le vigile ne lâche jamais : seuls la zone safe, la fin du portage, une capture déjà faite ou (nuit) la sortie du couloir l'arrêtent.
4. La capture est décidée par le serveur, sur ce que le joueur **a vu** : position reçue du voleur contre place du vigile un « retard » plus tôt (0,34 s + 2 × ping, au plus 0,6 s).
5. Portée : **3 studs** entre centres de `HumanoidRootPart` en DEV (`ChaseContactReach`), 4 en PROD. La capture « coincé » garde 4.
6. Trois règles en DEV : « vue » (contact vu), « croisé » (le voleur passe à 3 studs du vigile vu entre deux images), « coincé » (les deux immobiles 0,3 s, à 4 studs).
7. Voleur arrêté (moins de 2 studs/s) : le vigile arrive sans freiner, s'arrête net à 2 studs (élan coupé), puis la capture vient environ un retard plus tard.
8. Voleur qui avance : le vigile ne freine pas et vise au-delà de lui (0,5 s de sa fuite).
9. Chez le joueur poursuivi, l'image du vigile ne vient jamais, par son propre mouvement, à moins de 2 studs de lui, et sa marche est bloquée 0,6 s quand il touche cette image (2,25 studs).
10. Le vigile du DEV est 1,5 fois plus grand : torse de 3 studs de large, environ 6 bras compris. De côté, les corps se touchent jusqu'à environ 5 studs entre centres ; la capture en demande 3.
11. Demi-tour sans capture : le joueur passe à plus de 3 studs du centre du vigile vu ; ensuite la loi ne lui fait rien payer (le vigile retombe à sa base, souvent plus lent que lui).
12. Arrêt sans capture : le vigile reste « collé » au moins un retard avant la capture ; près d'un meuble, dans une allée étroite, ou si le voleur repart, la capture peut ne jamais venir.
13. Vitesse du vigile au choc à 0,0 : sur un voleur arrêté, le vigile a toujours été arrêté net avant la capture (et « coincé » exige qu'il soit immobile). La mesure, elle, est juste.
14. Conséquence : ces captures donnent toujours la plus petite projection du ragdoll (22,5 studs en l'air, du vigile vers le joueur).
15. Presque tout ceci n'existe qu'en DEV (interrupteurs `…Dev`) ; la PROD a la poursuite V2, des vigiles de taille 1 et une portée de 4 studs.

---

## 2. La poursuite pas à pas

### 2.1 Départ : qui part, et quand

| Déclencheur | Qui part | Délai avant la course | Code |
| --- | --- | --- | --- |
| Prise d'un objet sur le rayon, **DEV** (`ChaseOnTake`, avec `GuardAlert`) | le vigile de ronde du magasin, réveillé, que le voleur soit vu ou non | reste de la grâce `Guards.Stealth.CarryGrace` (**0 depuis `5ac53d13`**, 1,5 s avant), puis `Wait` de `Chase.StartDelay` = 1 s | `_ChaseOnTake` l. 6020-6043 ; `spawnGuard` l. 4474 ; `_WakePatroller` l. 4631-4672 |
| Prise, **PROD** | un vigile sort du `GuardSpawn` | `Wait` 1 s | `onCarryStarted` l. 5244-5298 |
| Jauge « ? » pleine, ou porteur vu dans le magasin (DEV) | vigile de ronde | `Wait` 1 s | `_AlertTick` l. 5650-5811, puis `ChaseIntruder` (l. 5461-5488) ou `spawnForCarrier` |
| Objet lié repris au sol | le vigile lié fait demi-tour | `Wait` 1 s, poursuite neuve | `retarget` l. 5131-5160 ; `onLinkedPickup` l. 5203-5242 |
| `SingleChaser` (DEV) | un seul vigile de jour par magasin : déjà sorti (`Wait`, `Chase`, `Catch`, `Follow`) = **personne d'autre** ; en train de rentrer = il fait demi-tour | `Wait` 1 s | `_SingleChaser` l. 5521-5564 |
| Vigile de nuit | celui qui repère (40 studs, cône de 45°) | `Wait` 0,5 s (`REACTION_DELAY`, l. 573) | `spot`, `update` |

- Délai total en DEV entre la prise et la course : grâce + 1 s, soit 1 s depuis `5ac53d13` (2,5 s avant) [calculé]. La grâce partait de la fin de la cinématique d'ouverture, au moment même de la prise d'office (`SetCarryGrace`, l. 6078-6089 ; à 0, elle n'est plus posée).
- **Aucune capture pendant `Wait`** : `update` ne lance `chaseStep` qu'en état `Chase` (l. 4294-4319).
- Cinématique d'ouverture du voleur (`RevealProtected`) : le vigile qui le vise est figé, élan coupé ; à la fin, il repasse par `Wait` 1 s (`WaitAfterReveal`, l. 4240-4284).
- Départ effectif : `startChase` (l. 2387-2437). En V3 : `chasePhase = "Law"`, attribut `ChaseLaw` posé sur le modèle (le client le lit), vitesse de la loi, ligne de sortie « poursuite V3 de X à V studs/s (écart, distance de croisière, sa marche) » (l. 2414-2416). Animation `Run`, ou `Sprint` au-dessus de 1,3 × sa vitesse de zone (animation seulement).

### 2.2 Un pas de poursuite (`chaseStep`, l. 3507-3749)

Appelé à chaque image du serveur (`Heartbeat`, environ 60 par seconde), dans cet ordre :
1. Tests d'abandon (l. 3509-3565, section 2.7).
2. Position estimée du voleur `targetAt` (l. 3572) et relevé de la place du vigile `seenAt` (l. 3578-3580).
3. Tests de capture (l. 3585-3650, section 3). Capture : `catch`, fin du pas.
4. Arrêts nets sur un voleur arrêté : `Imminent`, `Brake` (l. 3655-3667). Arrêté : fin du pas.
5. Vitesse : la loi (`distanceRuleStep`, l. 3669-3672).
6. Toutes les 0,05 s seulement : vue, point visé, chemin (l. 3674-3748).

### 2.3 La loi de vitesse V3

Calcul pur, `server/Services/Guard/ChaseLaw.luau` l. 57-95 (résumé fidèle) :

```lua
D      = max(HoldDistance, HoldSeconds * walk)          -- 24 studs ; 0,5 s
excess = gap - D
if excess > 0 and away < 0 then                         -- le voleur revient vers lui :
    excess *= 1 - clamp(-away / walk, 0, 1)            -- face à face, plus de surplus
end
back  = walk + ReturnGain * excess                      -- ReturnGain = 1,5 par seconde
floor = base
if walk > base then floor = walk + (base - walk) * Flee(away) end
top   = max(base, walk * (1 + ReturnSurplusFactor))     -- 3,5 × la marche
v     = clamp(max(floor, back), 0, top)
```

Les mots du relevé :
- **« sa marche »** (`walk`) : `Humanoid.WalkSpeed` du voleur, posée par le serveur, objet PNJ porté compris (× 0,9, `Balance.Carry.NPCBoxSpeedMultiplier`). Jamais une vitesse venue du client.
- **« écart »** (`gap`) : distance à plat entre la racine du vigile et `targetAt`.
- **`targetAt`** : position reçue du voleur + sa vitesse au sol (bornée à sa marche) × L, arrêtée 1 stud avant un mur (`Guard/ClientView.luau` l. 236-255). Les rayons de ce calcul ignorent personnages et vigiles : l'estimation peut passer « à travers » le vigile.
- **L, le retard** : min(0,34 + 2 × ping, 0,6) s (`ClientView.Lag`, `ClientView.luau` l. 225-233 ; `Chase.ClientView.BaseSeconds`, `MaxSeconds`, `Chase.LagPingFactor`). 0,34 s a été mesuré en Studio à ping nul (24/11).
- **« distance de croisière »** : D (écrite dans `guard.holdTarget`).
- **« vitesse »** : la `WalkSpeed` donnée au vigile. Sa vitesse réelle au sol peut être plus basse (obstacle, accélération du Humanoid).
- **`away`, la fuite** : part de la vitesse reçue du voleur qui l'éloigne du vigile, bornée à ± sa marche ; 0 s'il est « coincé » (l. 2258-2266).
- **`Flee`** : 0 si `away` < 0,5 × marche (`FleeLow`), 1 au-dessus de 0,9 × marche (`FleeHigh`), en ligne droite entre les deux.
- **`base`** : vigile de magasin = `Zones[z].PanelCarrySpeed`, la marche d'un porteur pile au panneau (`Chase.V3.PanelBase`, l. 2254-2257) ; vigile de nuit et policier = marche du voleur + 8 studs/s (ils attrapent toujours).

Puis, dans `_LawSpeed` (l. 2249-2314), dans cet ordre :
1. **Rampe** (`ChaseRamp`, DEV ; `Guard/ChaseRamp.luau`) : zone 3, sous le panneau, une fois la croisière stable : au moins marche + 15 × (1 − r), montée en 1 s. Zone 6 : le vigile vise un écart de 3,8 − 120 × (1 − r) studs au bord de la zone safe, **pour tout r**, aussi au-dessus du panneau (r = Speed affichée ÷ panneau).
2. **`ChaseCloseFactor`** (DEV) : si la Speed affichée est sous le panneau et v > marche : v = marche + 2 × (v − marche).
3. **Borne d'approche**, seulement sur un voleur qui avance (2 studs/s ou plus) et s'éloigne : v ≤ fuite + écart ÷ L (`ChaseLaw.Approach`). Il approche de moins en moins vite la place où le joueur se voit.
4. Jamais moins de `Chase.HoldMinSpeed` = 24.

La `WalkSpeed` est réécrite dès qu'elle change de plus de 0,05 (l. 2324-2331).

Ce que cela donne :
- Voleur plus rapide que la base, qui fuit droit : v = marche à l'écart D. Il se cale à D et y reste.
- Écart plus grand que D : retour rapide (l'écart en trop fond de moitié en environ 0,46 s).
- **Écart plus petit que D** (après un virage ou un demi-tour) : v retombe à la base. Base plus petite que la marche : le voleur regagne jusqu'à D.
- Voleur plus lent que la base (sous le panneau) : v = base, rapprochement constant base − marche (× 2 en DEV).
- Voleur qui s'arrête, ralentit ou revient : `Flee` = 0, donc v ≥ max(base, marche). **Pas de frein en arrivant** (décision de Cantin du 18/11, `Chase.ApproachSlowNear = false`, `Config/Chase.luau` l. 116).

Le relevé de Cantin, recalculé :

| Magasin (zone) | Marche | D | Écart | Vitesse lue | Calcul |
| --- | --- | --- | --- | --- | --- |
| Électronique (3) | 102,4 | 51,2 | 88,5 | 158,4 | 102,4 + 1,5 × (88,5 − 51,2) = 158,35 : le retour |
| Salle des coffres (6), 1re poursuite | 92,2 | 46,1 | 81,9 | 145,9 | 92,2 + 1,5 × 35,8 = 145,9 : le retour |
| Salle des coffres (6), 2e poursuite | 92,2 | 46,1 | 18,5 | 92,2 | retour 50,8 ; plancher = la marche (voleur pas en fuite à cet instant) |
| Supérette (1) | 28,8 | 24,0 | 21,8 | 28,8 | retour 25,5 ; plancher = base = marche = 28,8 |

Repères du DEV par zone, pour un porteur pile au panneau [calculé d'après `Config/Zones.luau` l. 222-231 et le commentaire de la table 2, l. 188-190 ; zones 2, 3 et 6 recoupées par `Guards.CatchRagdoll.V2.DefaultReference` = 41,6 et par le relevé de Cantin, 52,4 et 91,0] :

| Zone | Marche au panneau, sans objet | Base V3 (`PanelCarrySpeed`) | `GuardSpeed` (référence du ragdoll) | D au panneau, avec objet |
| --- | --- | --- | --- | --- |
| 1 | 32 | 28,8 | 26,8 | 24 |
| 2 | 44 | 39,6 | 41,6 | 24 |
| 3 | 56 | 50,4 | 52,4 | 25,2 |
| 4 | 68 | 61,2 | 63,2 | 30,6 |
| 5 | 80 | 72 | 74 | 36 |
| 6 | 98,8 | 88,9 | 91,0 | 44,5 |

Dans la partie de Cantin, en zone 3, sa marche (102,4) vaut environ deux fois la base du vigile (50,4) : en ligne droite il n'est jamais rattrapé ; seuls un arrêt ou un demi-tour peuvent le faire attraper [calculé].

En PROD (`ChaseV3` éteint) : poursuite V2, « retour doux » à 14 studs, rapprochement selon la Speed. Voir le dossier du 29/11, section 5.2.

### 2.4 Le point visé (V3)

Dans `chaseInSight` (l. 3298-3341). Nouveau point au plus toutes les 0,1 s (`CHASE_REAIM_INTERVAL`), ou dès que le précédent est atteint (2 studs). `MoveTo` redonné seulement si le point a bougé d'au moins 1 stud, ou toutes les 2 s.
1. **Pas de prédiction de trajectoire** : en V3, la vitesse du voleur est mise à zéro pour viser (l. 3689-3694). Le « point d'interception » devient `targetAt`.
2. **Voleur qui avance** (2 studs/s ou plus, `_LawMoving`, l. 3252-3258) : `_LawAim` (l. 3272-3296) vise au-delà de lui, sur la droite vigile → voleur, de 0,5 s × sa fuite (jusqu'à 51 studs à 102,4 de marche [calculé]). Moitié, quart, puis `targetAt` si ce point est en zone safe ou derrière un mur. Rien au-delà si le voleur revient vers lui. Raison (Cantin, 25/11) : sans cela, le Humanoid « arrivait » au point entre deux visées, freinait, et n'allait jamais plus vite que le voleur.
3. **Poteau fin** sur un flanc (`Sidestep`) : il vise d'abord à côté.
4. **Voleur arrêté** (moins de 2 studs/s) : `ClientView.StandOff` (`ClientView.luau` l. 342-370) vise 2 studs avant lui (3 en PROD) ; plus près, il reste sur place, élan coupé.
5. **`GuardNavV2`** (DEV) : si son corps n'a pas la place d'aller jusqu'au point visé, il vise le voleur lui-même (l. 3330-3335).

Caché (un des deux rayons de vue coupé) : chemin vers `targetAt`. Voir la fiche du déplacement, section 3.3.

### 2.5 Rythmes

| Quoi | Rythme | Où |
| --- | --- | --- |
| Abandons, tests de capture, relevé `seenAt` | chaque image | `chaseStep` |
| Arrêts nets (`Imminent`, `Brake`) | chaque image | `chaseStep` |
| Loi de vitesse | chaque image | `distanceRuleStep` |
| Ligne de vue, choix vue ou chemin | 0,05 s | `CHASE_STEER_INTERVAL` (l. 576) |
| Nouveau point visé | 0,1 s, ou point atteint | `CHASE_REAIM_INTERVAL` (l. 579) |
| Nouveau chemin (caché) | 0,3 s au plus | `Balance.Guard.PathRecomputeInterval` |
| Marche sur place (`GuardNavV2`) | chaque image, fenêtre de 0,5 s | `Nav.Track` |
| Retenue au contact (client) | chaque image du client | `GuardViewController` |

### 2.6 Le demi-tour du joueur (V3, DEV)

Cas de Cantin : voleur plus rapide que la base du vigile.
1. Le joueur fait demi-tour. Le serveur ne l'apprend qu'avec le retard montant, une partie de L : environ 0,22 s à ping nul d'après les réglages (`BaseSeconds` 0,34 − `DisplaySeconds` 0,12), 0,2 s à 67 ms de ping d'après le commentaire de `Config/Chase.luau` l. 314-315 [jamais mesuré à part].
2. **L'estimation saute** : la vitesse reçue pointe maintenant vers le vigile, et `targetAt` avance de vitesse × L dans ce sens (31 studs à 92 studs/s et L = 0,34 s [calculé]). Si l'écart est plus petit que marche × L, l'estimation passe **derrière** le vigile (`project`, `ClientView.luau` l. 236-251, rayons qui ignorent les vigiles) [calculé].
3. **Vitesse** : `away` négatif, donc `Flee` = 0 et plancher = max(base, marche) ; le surplus de l'écart s'efface. Face à face, le vigile court à max(base, marche) ; en biais, une part du surplus reste. Ils se rapprochent à environ deux fois la marche (depuis D, un croisement en environ 0,25 s, commentaire de `Config/Chase.luau` l. 314-316). Au-dessus du panneau, rien d'autre ne joue : ni borne d'approche (voleur qui revient), ni rampe (fuite nulle), ni `CloseFactor` (réservé au voleur sous le panneau).
4. **Point visé** : le voleur avance, donc **pas d'arrêt net** (`Imminent`, `Brake` sautés, l. 3655-3667) et pas de `StandOff`. `_LawAim` ne vise pas au-delà : le vigile vise `targetAt`. Si `targetAt` est passé derrière lui, il se retourne avant même d'avoir croisé le joueur [supposé : conséquence du point 2, jamais observée].
5. **Rotation** : `AutoRotate` du Humanoid, vers sa marche ; aucun pivot forcé en poursuite. Rien ne coupe son élan sur un voleur qui avance : lancé vite, il glisse avant de repartir dans l'autre sens [supposé : 4 à 5 studs de glissade vus à grande vitesse, commentaire l. 4244-4245].
6. **Croisement** : à chaque image, la règle « croisé » (`_LawCross`, l. 3488-3505) regarde l'écart « position reçue du voleur − place du vigile vue » entre l'image d'avant (0,25 s au plus) et celle-ci. Capture si ce segment passe à 3 studs ou moins de zéro (DEV), au même étage (10 studs), sans mur entre `seenAt` et le voleur. Le serveur le sait un retard montant après l'écran du joueur.
7. **Chez le joueur** : l'image du vigile ne s'approche pas à moins de 2 studs de lui par son propre mouvement ; le joueur, lui, peut entrer dans ce cercle. S'il passe à 2,25 studs ou moins du centre de l'image, sa marche est bloquée 0,6 s, puis 1 s sans nouvelle retenue.
8. **Croisement manqué** (plus de 3 studs) : le voleur refuit ; `Flee` remonte à 1, le plancher redevient la base ; l'écart est plus petit que D, donc le retour est sous la marche ; le vigile court à sa base. **Base plus petite que la marche : juste après le croisement, le vigile est plus lent que le voleur** ; l'écart remonte jusqu'à D, puis il le tient. Oui, la distance de croisière le fait rester derrière. Exemple de la zone 3 de Cantin : vigile à 50,4 contre voleur à 102,4 [calculé].
9. Sous le panneau (base plus grande que la marche) : le vigile regagne base − marche (× 2 en DEV) ; zones 3 et 6 : la rampe en plus.

### 2.7 Fin de poursuite

`chaseStep` appelle `giveUp` (l. 2625-2650) si : plus de cible ou de personnage ; cible déjà attrapée par un autre (`OneCatchAtATime`, l. 3520) ; nuit : cible hors du couloir ou ignorée (bouclier débutant) ; conducteur : plus le colis du camion ; intrus sans objet : 10 s ; porteur qui ne porte plus rien ; **position reçue du voleur en zone safe** (l. 3558-3561) ; vigile poussé en zone safe. Jamais pour une durée ni une distance (« poursuite sans fin », Cantin, 11/11).
- Ensuite : `Tired` (1,5 à 4 s), puis retour en marchant à 10 studs/s vers le `GuardSpawn` ; ronde reprise (DEV) ou fondu (PROD). Détail : fiche du déplacement, section 3.4.
- **Mur de nuit** : solide pour les vigiles et pour les rayons de vue (`NightCycleService.luau`, en-tête l. 26-28). Le vigile de jour n'a pas de règle d'abandon au mur ; un voleur qui a le passage le traverse, le vigile non, et il abandonne quand le voleur atteint la zone safe [supposé : il reste contre le mur jusque-là]. Les vigiles traversent les joueurs qui ont le passage (groupe `NightPass`, `ClientView.luau` l. 119-120).

### 2.8 Ce que `GuardNavV2` change à la poursuite (DEV depuis `604ae58f`)

Module `server/Services/Guard/Nav.luau`, valeurs `Config/Guards.Nav` (toutes V0). Interrupteur `GuardNavV2` (PROD éteint) / `GuardNavV2Dev` (allumé), à chaud (`/feature GuardNavV2Dev off`). Loi de vitesse, portée de capture, zone safe et détection : inchangées.
- **Passage du corps avant la ligne droite** (`Nav.Clear`, `Nav.luau` l. 224-252) : rayons à plat à deux hauteurs (genoux, 1,5 stud ; centre du corps), et pour chacune cinq rayons, au milieu et à ± 0,9 et ± 1,8 stud de côté (demi-largeur = torse + 0,3, soit 1,8 pour le grand vigile), ceux de côté raccourcis de 1,8 avant le point ; plus une boîte de 3,6 studs de large balayée des genoux à environ 6,5 studs de haut. En vue, la poursuite ne va droit sur le voleur que si ce test passe (`Nav.Gate`, `GuardService.luau` l. 3740-3745) ; sinon elle passe en détour (chemin).
- **Point visé remplacé par le voleur** quand le corps n'a pas la place d'y aller (point au-delà du voleur, à côté d'un poteau), l. 3330-3335.
- **Retour en ligne droite après 0,15 s dégagées** (`ClearHold`) : après un détour, la vue revenue ne suffit pas, il faut 0,15 s de passage libre continu.
- **Marche sur place** (`Nav.Track`, `Nav.luau` l. 336-421) : sur 0,5 s, en marche vers un point à plus de 2,5 studs, moins de 25 % du trajet que permettait sa vitesse = bloqué. Alors : chemin recalculé depuis sa position réelle, **ligne droite interdite 1,5 s** (`ForceTime`), 1 s au moins entre deux tentatives.
- **Sans chemin, plus de course droit dans un meuble** : `_NavMove` (l. 1423-1434) garde le `MoveTo` en cours s'il passe encore, **sinon il s'arrête** ; un calcul raté garde le tronçon déjà connu ; le suivant attend 0,6 s.
- **Caché seulement par ce que son corps traverse** (rideau, porte avec `GuardThroughShutter`) : tout droit, sans chemin (l. 3357-3366).
- Relevé dans la sortie de Studio, à la fin de chaque poursuite : `[GuardNav] …, poursuite (NavV2 allumé) : durée, bloqué, recalculs, demi-tours, poussées`.

Effets possibles sur les deux symptômes [supposé, jamais joué] : sur un voleur **arrêté contre un meuble**, le test du corps peut échouer et laisser le vigile arrêté à plus de 3 studs (section 3.6, point D) ; pendant un **demi-tour près d'un poteau ou d'un banc**, le détour et ses 0,15 s, ou une marche sur place, peuvent le faire hésiter. Les lignes `[GuardNav]` le diront.

---

## 3. La capture pas à pas

### 3.1 Conditions préalables, grâces, immunités, plafonds

- État `Chase` seulement : pas pendant `Wait` (1 s au départ et à chaque reprise), ni pendant la cinématique d'ouverture du voleur (vigile figé).
- Voleur avec un personnage, qui porte un objet (ou intrus dans ses 10 s), dont la **position reçue** est hors zone safe ; vigile hors zone safe.
- Pas déjà étourdi par une capture (2,4 s, `Balance.Guard.CatchStunDuration`) ; après la capture, l'objet tombé lui est réservé 2,4 s (`CarryService.Fail`).
- Nuit : voleur dans le couloir, pas ignoré. La potion d'invisibilité joue sur le repérage (vigile de nuit, lampe du vigile de jour), jamais sur une poursuite en cours.
- Tutoriel (`GetSpeedOverride`) : vitesse fixe, pas de loi V3, donc pas de règle « croisé » et les règles d'avant (« annoncée », arrêts nets toujours actifs).
- Plafonds : un vigile par voleur ; 3 en poursuite par magasin ; 6 sur le serveur ; en DEV, `SingleChaser` : un seul par magasin. 3e capture du même objet : il revole sur son rayon.

### 3.2 Les règles, dans l'ordre, à chaque image (l. 3566-3650)

```lua
local seenAt = ClientView.Seen(guard.root, player, now)    -- place du vigile il y a L s
local contactReach = min(ContactReach, catchDistance)      -- DEV 3 ; PROD 4
-- 1. « vue »
if InRange(seenAt, thief.Position, contactReach) then touch = CanTouch(seenAt, thief) end
-- 2. « coincé » (pas la nuit)
if StuckCatch and stuckCatchable(guard, thief, 4, now) and not touch
   and StuckSeen(seenAt à 4 studs) then touch = true end
-- 3. « croisé » (V3 seulement)
if law and _LawCross(guard, seenAt, thief, contactReach, now) and not touch then touch = true end
-- 4. hors V3 : gardée seulement si le joueur verra le vigile à 5 studs (4 en DEV) au plus
if touch and not law then touch = Announced(...) end
if touch then catch(guard, player) end
```

- **`InRange`** (`shared/CatchReach.luau` l. 45-48) : distance **à plat** entre les centres des deux `HumanoidRootPart` ≤ portée, et 10 studs d'écart en hauteur au plus (`AntiCheat.CatchVerticalReach`).
- **`CanTouch`** (`shared/CatchReach.luau` l. 69-82) : une des trois : rayon libre entre les deux centres ; rayon « en L » libre (voleur perché sur un meuble bas) ; centre du voleur dans une pièce solide. Les rayons ignorent personnages, vigiles et pièces sans collision ; le rideau et la porte restent des murs pour eux, même avec `GuardThroughShutter`.
- **`seenAt`** (`ClientView.Seen`, `ClientView.luau` l. 257-276) : le serveur garde la place de son vigile à chaque image et rend celle d'il y a L secondes. C'est « où ce joueur voyait le vigile quand il était à la position que le serveur reçoit maintenant ». Donc le vigile doit avoir été à portée **un retard plus tôt**.
- **« coincé »** (`stuckCatchable`, l. 3400-3475) : voleur qui n'a pas bougé de plus d'1 stud depuis 0,3 s (position serveur) ; vigile qui n'a pas bougé de plus d'1 stud sur les 0,3 dernières secondes ; à 4 studs (place **actuelle** du vigile) ; 3 studs de hauteur au plus ; puis ligne libre et vigile qui a parcouru moins de 25 % de ce que sa vitesse permettait, ou panneau de 0,75 stud au plus dont le nom commence par `Shelf` des deux côtés ; enfin `seenAt` à 4 studs. Jamais pour le vigile de nuit.
- **« croisé »** : section 2.6, point 6. Portée de 3 studs en DEV.
- Sortie du serveur : « … attrapé (règle) » pour toutes les règles **sauf « vue »** (l. 3622-3624), puis « … rattrapé » dans `catch` (l. 2857).

### 3.3 Les arrêts nets avant la capture

Seulement sur un voleur **qui n'avance pas** (moins de 2 studs/s, ou « coincé ») :
- **`Imminent`** (`ClientView.luau` l. 278-312) : capture attendue dans 0,12 s si le voleur continue tout droit, et vigile déjà à 3 studs de `targetAt` : il s'arrête.
- **`Brake`** (`ClientView.luau` l. 372-394) : vigile à 2 studs (DEV ; 3 en PROD) de `targetAt`, ou voleur arrêté que le vigile a dépassé et dont il s'éloigne ; rien entre eux. Il s'arrête.
- **`StandOff`** dans la visée (`ClientView.luau` l. 342-370) : 2 studs avant un voleur arrêté ; plus près, il s'arrête.
- S'arrêter = vitesse horizontale de sa racine mise à 0 (`halt`, `ClientView.luau` l. 190-193) et `MoveTo` sur sa propre place (`stop`, `GuardService.luau` l. 1274-1279), répété à chaque image.

Voleur qui avance (2 studs/s ou plus) : aucun de ces arrêts. Le vigile garde sa vitesse jusqu'au contact (choix d'a443 : à l'arrêt à 4,4 studs, il « piétinait » hors de portée, commentaire l. 3651-3654).

### 3.4 Côté client (joueur poursuivi seulement, V3)

- **Image freinée** (`shared/GuardView.luau`, `client/Controllers/GuardViewController.luau`) : le corps du vigile suit sa vraie place, sauf qu'il n'entre jamais, par son propre mouvement, à moins de 2 studs du joueur (`Display.MinGap`, DEV) ; à moins de 8 studs, il reste du côté « derrière » relevé de loin ; si le vrai vigile a dépassé le joueur, l'image l'attend derrière lui, puis rejoint sans saut. Les autres joueurs voient la vraie place. **Le serveur ne connaît pas cette image** : il juge sur la vraie place, un retard plus tôt.
- **Retenue au contact** (`GuardViewController` l. 197-233) : image à 2,25 studs ou moins (DEV ; 3,25 sans `ChaseContactReach`), même étage (6 studs) : la marche du joueur est mise à zéro chaque image, 0,6 s au plus, jusqu'à ce que la capture arrive (sa `WalkSpeed` passe à 0). Sans capture : il repart, et pas de nouvelle retenue pendant 1 s.

### 3.5 Les distances, et entre quoi

| Mesure | Entre quoi | DEV | PROD |
| --- | --- | --- | --- |
| Capture « vue » | voleur (reçu) et vigile il y a L s | 3 | 4 |
| Capture « croisé » | idem, balayé entre deux images | 3 | (pas en V2) |
| Capture « coincé » | voleur (reçu) et vigile (maintenant), et vu à 4 | 4 | 4 |
| Arrêt `Brake`, visée `StandOff` | vigile (maintenant) et voleur estimé | 2 | 3 |
| Arrêt `Imminent` | vigile et voleur estimé ; vigile vu dans 0,12 s et voleur | 3 | 4 |
| Image tenue (client) | image et joueur | 2 | (pas en V2) |
| Retenue au contact (client) | image et joueur | 2,25 | (pas en V2) |
| Hauteur | entre les centres | 10 ; image : 6 ; « coincé » : 3 | idem |
| Corps du vigile | torse ; bras compris | ± 1,5 ; ± 3 environ (`Config/Guards.luau` l. 15-16) | taille 1 (`GuardScale` éteint) |
| Corps du joueur | torse ; bras compris | ± 1 ; ± 2 environ [supposé : R15 standard] | idem |

Le centre de la racine du grand vigile est à environ 4,5 studs du sol, celui du joueur à environ 3 (`Config/Guards.luau` l. 67-69, `LightCone.DefaultRootHeight`).

### 3.6 Pourquoi un vigile peut toucher un joueur arrêté sans l'attraper

Déroulé d'un arrêt (V3, DEV) :
1. Le joueur s'arrête. Le serveur l'apprend un retard montant plus tard ; sous 2 studs/s, il le traite comme arrêté.
2. Loi : `Flee` = 0, donc vitesse au moins max(base, marche). **Il ne ralentit pas à la distance de croisière ni en arrivant** ; la borne d'approche ne vaut que pour un voleur qui avance.
3. Son point visé courant peut être jusqu'à 0,5 s × marche **au-delà** du voleur, jusqu'à la visée suivante (0,1 s au plus).
4. À 2 studs (ou à 3 si la capture est imminente), arrêt net, élan coupé, à chaque image.
5. Capture « vue » quand sa place d'**il y a L secondes** est à 3 studs : environ L après son arrivée (0,34 s en Studio, jusqu'à 0,6 s). Le dossier du 29/11 a mesuré environ 0,65 s entre l'arrêt du joueur et la capture (T-306, T-326).
6. Chez le joueur : image tenue à 2 studs derrière lui. Avec le vigile 1,5 fois plus grand, il reste moins d'un stud entre les torses [calculé, R15 standard : demi-épaisseurs 0,75 et 0,5] ; bras et mains en mouvement peuvent sembler toucher [supposé] : le joueur se voit « touché » pendant tout ce délai.

Mécanismes, du plus fréquent au plus rare :
- **A. Le délai voulu** (toujours) : points 5 et 6. La capture n'est jamais immédiate sur un voleur arrêté.
- **B. Portée plus petite que le corps** (DEV, toujours) : capture à 3 studs entre centres ; de côté, bras compris, les corps se touchent jusqu'à environ 5 studs ; de dos, à l'arrêt net de 2 studs, il reste moins d'un stud entre les torses.
- **C. Le joueur repart dans la fenêtre** (parfois) : la retenue au contact ne joue que si l'image est venue à 2,25 studs et hors des 1 s qui suivent une retenue sans capture. S'il repart avant que `seenAt` soit à 3 studs, pas de « vue » ; un pas de plus d'1 stud en 0,3 s remet « coincé » à zéro ; ensuite la loi le laisse refuir (base).
- **D. Le vigile ne peut pas venir à 3 studs** (parfois) : allées où son corps (3,6 studs) ou son chemin (5 studs) ne passent pas (liaison L-630 : réserve de 10 magasins, Banque ; certains colis de la Banque sont à 5 à 6 studs de la zone que son chemin atteint) ; « coincé » demande 4 studs, l'immobilité parfaite et un panneau `Shelf*` mince ou une ligne libre. Avec `GuardNavV2`, il s'arrête dès que son corps ne passe plus (2.8).
- **E. Rayon de contact coupé** (parfois) : `CanTouch` part de la racine du vigile, plus haute ; un meuble entre eux bloque la « vue » ; « coincé » ne passe qu'à travers un panneau `Shelf*`.
- **F. Dépassement** (rare, [supposé]) : visant au-delà du voleur, le vrai vigile peut le dépasser quand il pile ; il s'arrête (`Brake`, « dépassé »), revient ; pendant ce temps l'image attend derrière le joueur, « collée ». La capture vient quand même, souvent par « croisé ».

Ce qui **n'est pas** une cause : un ralentissement près du voleur (supprimé le 18/11) ; un délai de réaction en poursuite (il n'y en a pas, hors `Wait`) ; la hauteur (10 studs tolérés). La règle ne dépend pas de la vitesse du vigile (« seulement s'il fonce ») mais de celle du **voleur** : en mouvement, pas d'arrêt net ; à l'arrêt, arrêt net puis attente.

### 3.7 Après la décision, et la vitesse au choc à 0,0

`catch` (l. 2839-3021) :
1. **Première ligne** : vitesse horizontale réelle de la racine du vigile, `AssemblyLinearVelocity` (l. 2844). Avant tout `stop`, avant l'animation `Catch`. Aucun ancrage nulle part.
2. Fin de la poursuite, état `Catch`, arrêt, animation `Catch`, sortie « rattrapé ».
3. DEV (`GuardCatchRagdoll`, `GuardCatchRagdollOnly`) : pas d'éjection V3 ni d'écran « CAUGHT! » ; l'objet tombe là où était le voleur (ou revole sur son rayon : capture dans son magasin, ou 3e capture, en passant par la main du vigile) ; puis ragdoll (`Guard/CatchRagdoll.luau`).
4. Étourdi 2,4 s ; message « Caught! Recommended speed: X ».
5. Fin de `Catch` : en DEV, le vigile rentre, toujours lié à l'objet (demi-tour si quelqu'un le reprend).

**Pourquoi 0,0 à chaque capture.** La mesure n'est pas en cause : elle est prise avant tout arrêt. C'est le vigile qui était déjà immobile :
- capture « coincé » (Électronique, Supérette) : la règle **exige** que le vigile n'ait pas bougé de plus d'1 stud depuis 0,3 s ;
- capture « vue » d'un voleur arrêté (Salle des coffres, [supposé] : aucune ligne « attrapé (…) » citée, donc la règle « vue ») : `Brake`, `Imminent` ou `StandOff` l'ont arrêté net (vitesse mise à 0) au moins un retard avant la capture ;
- [supposé] en Studio, L (0,34 s) dépasse le temps de « coincé » (0,3 s) et sa portée est plus grande (4 contre 3) : sur un arrêt en terrain dégagé, « coincé » part souvent une image avant « vue ». L'étiquette « coincé, il n'avance plus » ne veut donc pas dire qu'un mur bloquait le vigile.
- Seules les captures d'un voleur **qui avance** (« croisé », ou « vue » sous le panneau) donnent une vitesse non nulle.

**Effet sur la projection** (`CatchThrowV2`, `Guard/CatchRagdoll.luau` l. 158-199, valeurs `Config/Guards.luau` l. 117-135) : rapport = vitesse au choc ÷ `Zones[z].GuardSpeed` (52,4 en zone 3, 91,0 en zone 6) ; rapport 0 = premier point : 22,5 studs en l'air sur sol plat, soit 75 studs/s à l'horizontale pendant 0,3 s, sommet environ 2,2 studs [calculé] ; direction : course du porteur s'il allait à 4 studs/s ou plus, sinon arrivée du vigile s'il allait à 1 stud/s ou plus, sinon « du vigile vers le joueur » : ici toujours la dernière. Les lignes `[CatchThrowV2]` qui suivent celles citées devraient dire « projection 75,0 studs/s » et « direction = du vigile vers le joueur » [calculé]. Toute capture à l'arrêt donne donc la même projection, la plus faible ; les autres points (45 et 67,5 studs) ne se voient que sur un voleur en mouvement. À noter : la référence est `GuardSpeed` (règle d'avant), pas la vitesse de la loi V3 qui suit la marche du voleur ; au-dessus du panneau, toute capture en mouvement atteint vite le plafond (67,5) [calculé].

---

## 4. Analyse des deux symptômes

### 4.1 Le relevé de Cantin, ligne par ligne

- **Électronique (zone 3)** : départ à 158,4 = le retour de la loi (2.3). Marche 102,4 contre base 50,4 : en ligne droite, jamais rattrapé. « attrapé (coincé, il n'avance plus) » : il s'est arrêté ; le vigile, arrêté net près de lui, l'a eu par la règle « coincé » (3.7). 0,0 au choc : vigile immobile ; référence 52,4 ; rapport 0 : projection minimale.
- **Salle des coffres (zone 6), 1re poursuite** : départ à 145,9 = le retour. « rattrapé » sans ligne « attrapé (…) » : la règle « vue » [supposé : ou ligne non citée]. 0,0 : arrêt net avant la capture, donc voleur arrêté [supposé].
- **Salle des coffres, 2e poursuite** : 92,2 à 18,5 studs = plancher à la marche ; [supposé] il venait de reprendre l'objet, le vigile lié a fait demi-tour. Base 88,9 sous sa marche 92,2 : jamais rattrapé en ligne droite, d'où « abandonne (zone safe) ».
- **Supérette (zone 1)** : marche 28,8 = Speed 0 avec l'objet ; base de la zone 1 = 28,8 : le vigile ne gagne jamais en ligne droite. Capture « coincé » : il s'est arrêté (ou un meuble l'arrêtait).

Les trois captures sont donc des captures **à l'arrêt**. Aucune capture « croisé » n'apparaît dans le relevé.

### 4.2 « On peut faire demi-tour sans se faire attraper »

Rappel : la règle voulue existe (Cantin, 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé »), mais elle est codée comme une **distance** (3 studs du centre du vigile vu), pas comme « demi-tour = capture ».

Causes, de la plus probable à la moins probable :
1. **Passage à côté, hors des 3 studs** [code]. « croisé » exige 3 studs entre le voleur reçu et le centre du vigile vu (`Config/Chase.luau` l. 629-636 ; l. 3585-3586, 3611-3614). Le vigile fait environ 6 studs de large bras compris (`Config/Guards.luau` l. 15-16) : passer à 3 à 5 studs de son centre ressemble à un frôlement, sans capture. La retenue au contact ne joue qu'à 2,25 studs de l'image (`Config/Chase.luau` l. 635) : le joueur n'est même pas ralenti. Un écart de côté suffit : la portée ne dépend ni du demi-tour ni de la vitesse.
2. **Un demi-tour raté ne coûte rien** [code, voulu par la loi]. Après le croisement, le voleur refuit : plancher = base, écart plus petit que D, donc vitesse = base (`ChaseLaw.luau` l. 86-95 ; `GuardService.luau` l. 2254-2257). Au-dessus du panneau, la base est sous la marche : le vigile est plus lent que lui juste après, et se recale à D. Son élan n'est pas coupé sur un voleur qui avance (l. 3655-3667).
3. **Le vigile ne suit pas un écart de dernière seconde** [supposé, déduit du code]. Il vise la position estimée, sans interception (vitesse mise à zéro, l. 3689-3694), nouveau point toutes les 0,1 s, `MoveTo` seulement si le point bouge d'1 stud, connaissance du demi-tour en retard ; face à face, ils se croisent en environ 0,25 s. De plus, l'estimation peut passer derrière lui (2.6, point 2) : il se retourne avant le croisement, et le croisement devient un dépassement lent.
4. **Rayon coupé au croisement** [supposé, rare] : un lampadaire, un banc entre `seenAt` et le voleur à l'image du croisement, et `CanTouch` refuse.
5. **`GuardNavV2`** [supposé, nouveau en DEV depuis `604ae58f`, absent du Play de Cantin s'il a joué `59cc8993`] : un objet dans le couloir de 3,6 studs du corps fait passer en détour (0,15 s de passage libre avant la ligne droite) ; une marche sur place interdit la ligne droite 1,5 s.

Pistes [proposition], sans code :
- **P1. Croisement à la largeur des corps.** Pour la seule règle « croisé », portée = demi-largeur du vigile + demi-largeur du joueur + marge (environ 4 à 5 studs avec le vigile 1,5 fois plus grand), éventuellement seulement quand le voleur revenait vers le vigile aux images d'avant. Ressenti : frôler le vigile = attrapé, comme l'attend Cantin. Équilibrage : le demi-tour ne passe plus qu'en le contournant franchement. Risque : le reproche « il attrape de loin » du 28/11 (raison des 3 studs) ; limité ici aux croisements, pas au vigile qui arrive de derrière.
- **P2. Le demi-tour se paie dans la loi.** Après un croisement (ou dès que le voleur revient vers lui à moins de D), garder le plancher à la marche du voleur pendant T s au lieu de retomber à la base ; et, face à face, viser le point d'interception de côté (vitesse réelle lissée, comme la V2) au lieu de la position estimée. Ressenti : vigile plus vif, qui se retourne et colle. Équilibrage : au-dessus du panneau, la fuite droite reste sûre, mais feinter ne rapporte plus d'avance ; sous le panneau, rien ne change.
- **P3. Ce qu'on voit = ce qui compte.** Retenue au contact à la même portée que la capture (2,25 → 3), pour que le joueur soit retenu chaque fois qu'une capture arrive, et jamais sinon ; et réduire l'écart entre corps et portée (taille du vigile, ou geste d'agrippe bras tendus au croisement, à demander à Clément). Ressenti : plus de « je l'ai traversé ». Équilibrage : aucun (affichage), sauf si la taille change.

### 4.3 « Quand on s'arrête, le vigile peut nous toucher sans nous attraper »

Causes, de la plus probable à la moins probable :
1. **Le délai voulu de la capture « vue »** [code, toujours]. Arrêt net à 2 studs, puis capture quand la place du vigile d'il y a L s est à 3 studs (`ClientView.luau` l. 257-276 ; `GuardService.luau` l. 3587-3590) : 0,34 à 0,6 s de « contact » visible, plus le retard avant que le serveur sache l'arrêt (environ 0,65 s mesuré de l'arrêt à la capture, dossier du 29/11). Avec le grand vigile, l'image à 2 studs semble **toucher** le joueur pendant tout ce temps (3.6, point 6).
2. **Le joueur repart dans cette fenêtre** [code ; fréquence supposée]. Retenue seulement si l'image est venue à 2,25 studs et hors de son délai de 1 s ; sinon un pas suffit : pas de « vue », « coincé » remis à zéro, puis la loi le laisse refuir.
3. **Le vigile ne peut pas venir à 3 studs** [code et carte]. Allées étroites (3,6 studs pour le corps, 5 pour le chemin, L-630), meuble entre eux (`CanTouch`), « coincé » trop strict (4 studs, immobilité parfaite, panneau `Shelf*` de 0,75 stud au plus ou ligne libre).
4. **`GuardNavV2` arrête le vigile trop tôt** [supposé, DEV depuis `604ae58f`]. Joueur près d'un rayon, d'un comptoir ou d'un poteau, abordé en biais ou dans un coin : la boîte de 3,6 studs ne passe pas jusqu'à lui (abordé de face, un joueur collé à un rayon reste joignable : côtés raccourcis de 1,8 stud) ; au bout du chemin, `_NavMove` arrête le vigile (l. 1423-1434), parfois à plus de 3 studs. À vérifier avec T-597 et `GuardNavCourse`.
5. **Dépassement** [supposé, rare] : le vigile visait au-delà du voleur, le dépasse, revient ; l'image attend derrière le joueur, collée, plus longtemps.

Pistes [proposition], sans code :
- **P4. Capture immédiate d'un voleur arrêté au contact réel.** Voleur à l'arrêt et vigile (sa place actuelle) à 3 studs, rayon libre : capture tout de suite, sans attendre `seenAt`. Justification : chez le joueur, l'image est déjà tenue à 2 studs, il voit donc déjà le contact. Ressenti : contact = capture, plus de « colle ». Risque : avec beaucoup de ping, un voleur qui s'arrête et repart aussitôt est attrapé un peu tôt. Équilibrage : s'arrêter coûte plus vite (dans l'esprit de la décision du 18/11).
- **P5. Une seule portée et une approche qui la garantit.** « vue » et « coincé » à la même portée pour un voleur arrêté ; `StandOff` sous cette portée avec une marge ; et avec `GuardNavV2`, dans les derniers studs d'un voleur arrêté et en ligne libre, test du corps allégé (torse seul, sans la boîte haute) pour qu'il vienne toujours à 2 studs. Ressenti : plus de « il est à côté de moi et rien ». Risque : le vigile qui se frotte de nouveau aux meubles ; garder « jamais à travers un mur » (`CanTouch`).
- **P6. Portée mesurée sur les corps** (boîtes du torse, bras compris ou non) et non entre les centres des racines : contact vu = capture, de dos comme de côté. Ressenti : juste et lisible. Équilibrage : bras compris, la portée de côté passe à environ 5 studs entre centres ; de dos, elle descend vers 1,5 à 2 studs (torses) ; à régler et à rejouer avec le test de la capture au contact (T-500). Côté carte : allées d'au moins 5 studs (L-630, Clément).

### 4.4 Comment trancher en jeu

- Studio : `workspace:SetAttribute("ChaseDebug", true)`. Chaque seconde : distance, vitesses, retard compensé ; à chaque capture : « vigile vu à X studs par le joueur (retard compensé Y ms) … (règle) » (l. 3625-3630, 3696-3734).
- **Aucune trace d'un croisement manqué** aujourd'hui. [proposition] Écrire dans la sortie l'approche la plus proche de `_LawCross` quand elle dépasse la portée (« croisement manqué à 3,8 studs ») : c'est la preuve directe du symptôme 1.
- `GuardNavV2` : lignes `[GuardNav]` (bloqué, demi-tours, poussées) ; comparer avec `/feature GuardNavV2Dev off` (à chaud).
- Gestes à rejouer, 2 fois chacun, en notant la règle et le délai : demi-tour en passant à 1, 3, puis 5 studs du vigile ; arrêt en rue dégagée, puis collé à un rayon, puis dans une allée étroite (réserve) ; arrêt puis départ après 0,2 s.

---

## 5. Interrupteurs et valeurs réglables

Lecture : `X` = partout (PROD comprise), `XDev` = jeux DEV, TEST et LAB (`Guard/Switch.luau`). « À chaud » = dans `Config/LiveFeatures.Hot` (changeable sans republier, `/feature Nom on|off`) ; sinon pris au prochain serveur.

| Interrupteur | PROD | DEV | À chaud | Effet sur la poursuite et la capture |
| --- | --- | --- | --- | --- |
| `ChaseV3` | éteint | allumé | non | Loi V3, « croisé », image freinée et retenue au contact chez le joueur ; éteint : V2 |
| `ChaseContactReach` | éteint | allumé | non | Portée 3 au lieu de 4 ; `StandOff` 2 ; `MinGap` 2 ; retenue 2,25 ; annonce 4 |
| `ChaseRamp` | éteint | allumé | non | Rampe : zone 3 sous le panneau, zone 6 marge visée au bord de la safe (tout r) |
| `ChaseCloseFactor` | éteint | allumé | oui | Rapprochement × 2 sous le panneau |
| `SingleChaser` | éteint | allumé | non | Un vigile de jour par magasin ; demi-tour de celui qui rentre |
| `ChaseOnTake` | éteint | allumé | oui | Le vigile part à toute prise, après la grâce |
| `GuardAlert`, `StoreStealth` | éteints | allumés | oui | Lampe et jauge ; `GuardAlert` est nécessaire à `ChaseOnTake`, `StoreStealth` pose la grâce `CarryGrace` (0 aujourd'hui) |
| `GuardDayPatrol` | éteint | allumé | oui | Le vigile qui part est celui de la ronde |
| `GuardScale` | éteint | allumé | oui (à l'apparition) | Vigiles 1,5 × : corps plus large que la portée |
| `GuardNavV2` | éteint | allumé | oui | Passage du corps, détour gardé, marche sur place (2.8) |
| `GuardThroughShutter` | éteint | allumé | non | Le corps traverse rideau et porte ; les rayons de capture, non |
| `GuardCatchRagdoll`, `GuardCatchRagdollOnly` | éteints | allumés | oui | Ragdoll au lieu de la poussée ; pas de mise en scène ; le vigile rentre |
| `CatchThrowV2` | éteint | allumé | oui | Projection selon la vitesse au choc (3.7) |
| `NoHitWhenCaught` | éteint | allumé | oui | Coup interrompu quand on est attrapé |
| `FullSpeedStick` | éteint | allumé | non | Manette et téléphone : stick hors zone morte = pleine marche ; éteint, stick à moitié = moitié de la vitesse, et la loi le voit « qui ne fuit plus » |
| `PvPChaseFeel` | éteint | allumé | non | Aucun vigile ; ressenti de poursuite chez un joueur volé |
| `NightCycle` | allumé | allumé | — | Vigiles de nuit, mur de nuit |

Valeurs (sans interrupteur sauf mention ; « DEV » = valeur avec `ChaseContactReach`) :

| Réglage | Valeur | Fichier |
| --- | --- | --- |
| `V3.HoldDistance`, `HoldSeconds` | 24 studs, 0,5 s | `Config/Chase.luau` l. 321-322 |
| `V3.ReturnGain`, `ReturnSurplusFactor` | 1,5 /s ; 2,5 (plafond 3,5 × marche) | l. 323-326 |
| `V3.FleeLow`, `FleeHigh` | 0,5 ; 0,9 | l. 327-328 |
| `V3.AimLeadSeconds` | 0,5 s | l. 343 |
| `V3.CloseFactor`, `PanelBase` | 2 ; vrai | l. 396, 370 |
| `V3.Ramp` | zones 3 et 6 ; Gain 15 ; 1 s ; zone 6 : AtPanel 3,8, Slope 120 | l. 377-392 |
| `V3.ContactHold` | Reach 3,25 (DEV 2,25), 0,6 s, délai 1 s | l. 350-355, 635 |
| `ClientView.BaseSeconds`, `DisplaySeconds`, `MaxSeconds` | 0,34 ; 0,12 ; 0,6 s | l. 204-209 |
| `ClientView.StandOff`, `ContactReach` | 3 (DEV 2) ; aucune (DEV 3) | l. 211, 222, 631-632 |
| `ClientView.StillSpeed` | 2 studs/s | l. 223 |
| `ClientView.Display` | MinGap 3 (DEV 2), HeightMax 6, SideRange 8, ReturnSpeed 24, ReturnRate 6 | l. 273-282, 634 |
| `ClientView.Contact.AnnounceMax` | 5 (DEV 4), hors V3 | l. 248, 633 |
| `LagPingFactor` | 2 | l. 154 |
| `StartDelay`, `WaitAfterReveal`, `OneCatchAtATime` | 1 s ; vrai ; vrai | l. 447-452 |
| `StuckCatch`, `StuckCatchTime`, `StuckMoveMax`, `StuckWallMax`, `StuckHeightMax`, `StuckThinPrefix`, `StuckProgressShare` | vrai ; 0,3 s ; 1 ; 0,75 ; 3 ; `Shelf` ; 0,25 | l. 464-480 |
| `HoldMinSpeed`, `ApproachSlowNear` | 24 ; faux | l. 116-118 |
| `Balance.Guard.CatchDistance`, `CatchStunDuration` | 4 ; 2,4 s | `Config/Balance.luau` l. 205-208 |
| `Balance.Guard.MaxPerStore`, `MaxActivePerServer` | 3 ; 6 | l. 202-203 |
| `Balance.Carry.NPCBoxSpeedMultiplier` | 0,9 | l. 232 |
| `AntiCheat.CatchVerticalReach` | 10 studs | `Config/AntiCheat.luau` l. 72 |
| `Night.CatchDistance` | 4 | `Config/Night.luau` l. 61 |
| `Guards.Scale.Size` | 1,5 | `Config/Guards.luau` l. 14 |
| `Guards.Stealth.CarryGrace` | **0** depuis `5ac53d13` (1,5 s avant) | l. 166 |
| `Guards.CatchRagdoll.V2` | AirTime 0,3 ; points (0,3 ; 22,5), (1 ; 45), (1,3 ; 67,5) ; seuils 4 et 1 studs/s ; relevé sous 3 studs/s, 2 à 8 s | l. 117-135 |
| `Guards.Nav` | marge 0,3 ; 2 rayons par côté ; boîte jusqu'à 1,45 × hauteur du centre ; ClearHold 0,15 s ; fenêtre 0,5 s, 25 % ; ArriveSlack 2,5 ; RetryDelay 1 s ; ForceTime 1,5 s ; FailRetry 0,6 s | l. 58-82 |
| Constantes de `GuardService.luau` | pilotage 0,05 s ; visée 0,1 s ; `AIM_MIN_CHANGE` 1 ; `AIM_REFRESH` 2 s ; `REACTION_DELAY` 0,5 s ; `KNEE_HEIGHT` 1,5 ; retour 10 studs/s ; `Tired` 1,5 à 4 s | l. 572-608 |

---

## 6. Glossaire

| Mot | Sens |
| --- | --- |
| **Stud** | Unité de longueur de Roblox ; un joueur fait environ 5 studs de haut, le vigile du DEV 1,5 fois plus |
| **Marche** | `Humanoid.WalkSpeed` d'un joueur, posée par le serveur (studs/s, échelle × 2 ; × 0,9 avec un objet PNJ) |
| **Panneau** | Speed conseillée d'une zone ; « sous le panneau » = joueur plus lent |
| **Base** | Vitesse propre du vigile en V3 : la marche d'un porteur pile au panneau de sa zone |
| **Écart** | Distance à plat entre le vigile et la position estimée du voleur |
| **Distance de croisière (D)** | Écart que le vigile tient derrière un voleur au panneau ou au-dessus |
| **Retard (L)** | Temps entre ce que fait le serveur et ce que le joueur en voit, aller et retour (0,34 à 0,6 s) |
| **Position estimée** | Où le joueur se voit : position reçue + sa vitesse × L |
| **`seenAt`** | Où le joueur voyait le vigile : sa place sur le serveur L secondes plus tôt |
| **Capture « vue », « croisé », « coincé »** | Les trois règles de capture du DEV (section 3.2) |
| **Arrêt net** | Vitesse du vigile mise à zéro d'un coup (`halt`) |
| **Image freinée** | Le corps du vigile affiché chez le joueur poursuivi, tenu à 2 studs au plus près, derrière lui |
| **Retenue au contact** | Le client bloque la marche du joueur 0,6 s quand il touche l'image du vigile |
| **Zone safe** | Le lobby des boutiques ; toute poursuite y finit |
| **Objet lié** | Objet volé rattaché au vigile de son magasin ; le reprendre fait revenir ce vigile |
| **V2, V3** | Les deux poursuites : V2 en PROD, V3 en DEV (`ChaseV3`) |
| **Interrupteur** | Ligne de `Config/Features` : `X` partout, `XDev` en DEV |
| **[supposé]**, **[calculé]**, **[proposition]** | Déduction non vérifiée en jeu ; nombre tiré des formules ; idée, pas du code |
