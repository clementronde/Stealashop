# Vigile qui « se téléporte » quand il attrape (Cantin, 11/12) : enquête

Lecture du code seule (`main`, après `1d579c33`), sans Play. Chemins depuis `src/`. Les interrupteurs cités sont tous allumés en DEV (`…Dev = true`, `Config/Features.luau`) et éteints en PROD.

## 1. Verdict

### Cause la plus probable (certitude : élevée, environ 70 %, à confirmer par le relevé du §2)

**Le saut n'a pas lieu sur le serveur.** Il a lieu dans l'image du vigile que dessine le client du joueur poursuivi (`client/Controllers/GuardViewController.luau`), quand le « fantôme » de l'interception (`ChaseCloseInterceptDev`, `shared/ChaseClose.luau`) rencontre la projection en ragdoll (`GuardCatchRagdollDev` + `CatchThrowV2Dev`).

1. Chez le joueur poursuivi, le corps du vigile n'est pas affiché à sa vraie place. Le client décale le lien `Root` (Motor6D ou AnimationConstraint) entre le HumanoidRootPart et le corps. Dès que le joueur tourne, revient ou s'arrête près du vigile, l'image devient un fantôme, qui peut s'écarter du vrai vigile de `OffsetMin` = 10 studs, ou de 0,4 s de course, soit jusqu'à 30 à 40 studs (`Config/Chase.luau:570-571`). La plupart des captures arrivent justement là : demi-tour, arrêt, virage serré.
2. À la capture, le client voit `TargetUserId` passer à 0 (`GuardService.luau:1984`), `ChaseLaw` effacé (`:1927-1930`) et sa propre `WalkSpeed` passer à 0 (stun). Dans `stepClose` (`GuardViewController.luau:514-528`), il passe alors en **« caught »** et tient le fantôme `Close.HoldSeconds` = **1,5 s** (`Chase.luau:587`).
3. Pendant ce maintien, `ChaseClose.Step` (`shared/ChaseClose.luau:559-572`) appelle toujours `pursue` vers la **position actuelle du joueur** (`thief = mine.Position`, `GuardViewController.luau:534-546`), à la vitesse du duel `ChaseCloseSpeed`. Cet attribut reste publié après la capture : `Close.Reset` n'est appelé qu'au départ d'une poursuite (`GuardService.luau:3006`). Le plafond `OffsetMin` est désactivé pendant le maintien (`ChaseClose.luau:595`, `and not holding`).
4. Or, dans la même image du serveur, le joueur est **projeté en ragdoll** : environ 45 studs, jusqu'à 95-100 studs selon le relevé du 10/12, à 150-225 studs/s (`Guard/CatchRagdoll.luau:356-363`). **Le fantôme part donc à sa poursuite** pendant 1,5 s : le corps glisse en jouant `Catch`, sans animation de course. Pendant ce temps, le vrai vigile reste près de l'endroit de la capture : `stop`, puis `Close.Settle` pendant 0,6 s au plus vers une place prévue à la capture, et non vers le joueur projeté (`Guard/Close.luau:433-466`, `GuardService.luau:5299-5310`).
5. À la fin du maintien, l'écart restant (en gros 30 à 75 studs) **fond** à `max(ReturnSpeed 40, écart × ReturnRate 6)` studs/s (`ChaseClose.luau:620-631`). Cela fait 180 à 450 studs/s au départ, et 90 % du chemin en environ 0,35 s : **le vigile revient d'un coup à sa vraie place**. C'est la « téléportation », vue 1,5 s après la capture et seulement par le joueur attrapé.

**Pourquoi c'est un bug de conception** : le maintien a été écrit le 07/12 au soir (`bd4db932`) pour « le joueur immobilisé » : le fantôme « finit sa charge et reste au contact ; c'est le vrai vigile qui vient à lui (Settle) » (commentaire de `ChaseClose.luau:556-558`). Mais depuis le 03/12, le joueur attrapé n'est plus immobile : il vole sur 45 à 100 studs. Deux systèmes, chacun juste seul, se contredisent. Rien n'a touché ce chemin depuis : les correctifs du 10/12 (`37349301`, `f57e9c77`) portent sur le **vrai** vigile (vitesse de reprise, retour, fondu, direction de la projection).

**Quand cela n'arrive pas** : une capture en ligne droite, sans fantôme ni reste d'écart (`holding` exige `offX/offZ ≠ 0`). On a alors seulement le glissement court du §1 « autres causes », point (b). Comme les captures se font surtout en virage ou à l'arrêt, le saut paraît « toujours là ».

### Autres causes possibles, classées

| # | Cause | Où | Effet visible | Probabilité |
| --- | --- | --- | --- | --- |
| a | Fin de `ChaseFaceThief` à la capture : `restore` instantané du lien, l'avant du corps saute de « face au joueur » à l'avant du vrai vigile | `GuardViewController.luau:743-751` | Rotation sèche jusqu'à 180°, pas de déplacement | Moyenne (souvent visible, mais c'est une rotation) |
| b | Image freinée (`GuardView`) après la capture : si le vrai vigile n'est pas « derrière » le joueur, l'image suit le joueur projeté à `max(24, distance × 6)`, puis fond à `écart × 6` | `shared/GuardView.luau` (règles 3 et 4), `Display.ReturnSpeed/ReturnRate` (`Chase.luau:278-279`) | Glissade rapide de quelques studs | Faible à moyenne |
| c | Ragdoll : `Ragdoll.SetOwner(character, nil)`. Le personnage du joueur passe du client au serveur et saute chez lui vers sa copie du serveur, de `vitesse × (ping aller + tampon)` | `Guard/CatchRagdoll.luau:356` | En ligne, saut de 5 à 15 studs du joueur et de la caméra (tout le décor, vigile compris, semble bouger) ; presque nul dans Studio | Faible dans Studio, moyenne en ligne |
| d | `CatchPickUp` : `root.CFrame = CFrame.lookAt(...)` 0,2 s après l'impact, quand l'objet revole au rayon | `Guard/CatchPickUp.luau:367` | Rotation instantanée, chez tous les joueurs | Faible (rotation, et seulement sur un retour au rayon) |
| e | `Close.Settle` sur le serveur : le vrai vigile court 0,6 s au plus à la vitesse du duel pendant qu'il joue `Catch` | `GuardService.luau:5299-5310` | Glissade, chez les autres joueurs | Faible |
| f | Restes des bugs 2 et 3 du 10/12 (bond de reprise, effacement au retour) | `ChaseResumeCalm`, `GuardReturnThroughShutter` | Ne se voient qu'après une reprise de l'objet ou au retour, pas « quand il t'attrape » | Faible |

Écartés à la lecture :
- collision vigile ↔ joueur projeté : les groupes `Guards` et `Players` ne se touchent pas (`Guard/ClientView.luau:123`) ;
- objet tombé qui pousse le vigile : l'objet est ancré et sans collision ;
- `PivotTo` ou `SetNetworkOwner` sur le vigile à la capture : aucun ; ils n'existent qu'à l'apparition (`:5515-5528`) ;
- `root.CFrame` des lignes 7178 et 7407 : ronde, inspection et repérage seulement, rotation sur place.

## 2. Correctif proposé (non appliqué) et preuve

### Le plus petit changement (client seulement, une fonction)

Dans `GuardViewController.luau`, `stepClose`, pendant le maintien, donner au fantôme **la place du joueur au moment de la capture**, figée, au lieu de sa place actuelle :

```lua
-- à côté de entry.caughtAt (type Entry : caughtPlace: Vector3?)
if caught then
	if entry.caughtAt == nil then
		entry.caughtAt = now
		entry.caughtPlace = at          -- place du joueur quand la capture arrive chez lui
	end
else
	entry.caughtAt, entry.caughtPlace = nil, nil
end
...
thief = if held and entry.caughtPlace then entry.caughtPlace else at,
```

Le fantôme finit alors sa charge jusqu'au contact de l'endroit de la capture et s'y arrête, comme prévu au départ. `Close.Settle` amène le vrai vigile au même endroit, et l'écart qui fond après 1,5 s ne fait plus que quelques studs. Le serveur n'est pas touché, car il n'envoie jamais `hold`.

Interrupteur : à mettre derrière un nouveau `ChaseCatchHoldFix` / `ChaseCatchHoldFixDev`, lu avec `LiveFeatures.On`. Coupé, on garde exactement le comportement d'aujourd'hui.

Variante plus franche, si le maintien ne sert plus à rien avec le ragdoll : ne pas tenir du tout quand le joueur est projeté (Attachment `GuardKnockback` présent dans son HumanoidRootPart), et laisser l'écart fondre tout de suite. La caméra suit alors le joueur qui vole, et le retour se voit moins.

Pour (a) : au lieu de `restore` instantané quand `faceOn` tombe, ramener l'avant affiché vers l'avant réel à `TurnRate` (540°/s), comme pendant la poursuite.

### Preuve sans toucher au code

En Play Solo sur le DEV, jouer deux captures en demi-tour, d'abord avec `ChaseCloseInterceptDev` allumé, puis avec `/feature ChaseCloseInterceptDev off`. L'interrupteur est chaud (`LiveFeatures`) ; il faut le couper **avant** le départ de la poursuite. Si le saut disparaît quand il est coupé, la cause est confirmée.

### Relevé temporaire, à retirer après

Dans `GuardViewController.luau`, `stepEntry`, Studio seulement :
- garder `entry.image` de l'image d'avant ;
- si l'image bouge de plus de `max(3, vitesse du vigile × dt × 1,5)` studs en une image, écrire :
  `[VigieTP] saut de X studs en une image | fantôme engagé=… holding=… releasing=… | écart image–vrai vigile=… | t depuis capture=…`.
- dans `stepClose`, toutes les 0,25 s pendant `held` : `[VigieTP] maintien t=… écart fantôme–vrai vigile=… fantôme–joueur=… vitesse=…`.

**À lire dans la sortie (client)** : si l'hypothèse est juste, la ligne « saut » tombe 1,5 s (±1 image) après la capture, avec `holding` qui vient de passer à faux et un écart de 30 à 75 studs. L'écart grandit pendant le maintien, comme la distance de projection (lignes `[CatchThrowV2] premier contact avec le sol à N studs` du serveur). Avec le correctif, il doit rester sous 5 studs et aucune ligne « saut » ne doit sortir.

---

## 3. Dossier pour une autre IA (autonome, à copier tel quel)

### Le jeu

Steal a Shop est un jeu Roblox en Luau `--!strict`, avec un serveur qui décide de tout. On casse la vitrine d'un magasin PNJ, on ouvre un colis, on prend l'objet et on fuit jusqu'à la zone safe. Un vigile (PNJ du serveur, rig R15 à l'échelle 1,5 avec `Model:ScaleTo(1.5)`) poursuit le porteur. Au contact, il l'attrape : le joueur est projeté en ragdoll, l'objet tombe, et le vigile rentre au magasin.

### Le vigile

- **États** (`GuardService.luau`, 8 200 lignes) : `Patrol` (ronde dans le magasin, WalkSpeed 10), `Wait` (1 s avant de partir), `Chase`, `Catch`, `Tired`, `Return` (retour à la réserve, puis reprise de la ronde), `Follow` (garde un objet tombé), `Fade` (fondu de 0,6 s). Il existe aussi une recherche au dernier endroit vu (`GuardLostSearch`, dans la ronde) et une course sur un intrus sans objet (`GuardStoreCatch`).
- **Déplacement** :
  - `Humanoid:MoveTo` sur un point visé, recalculé toutes les 0,05 à 0,1 s ;
  - `PathfindingService` si la vue est bloquée (recalcul au plus toutes les 0,3 s) ;
  - « Nav V2 » : test de passage du corps par rayons, détours.
- **Vitesse** : une loi par image (« V3 »). La croisière est D = max(24 studs, 0,5 s × marche du voleur) ; la vitesse vaut marche du voleur + 1,5 × (écart − D), avec un plafond. Toutes les vitesses réelles sont multipliées par 1,7. Les vitesses de zone vont d'environ 40 à 75 studs/s.
- **Physique** : le serveur possède le vigile (`HumanoidRootPart:SetNetworkOwner(nil)` à l'apparition). Il n'y a aucun `PivotTo` ni `CFrame` de position pendant la poursuite ou la capture.
- **Capture jugée sur ce que le joueur a vu** (`Guard/ClientView`) : le serveur garde l'historique des places du vigile et prend celle d'un retard compensé plus tôt, 0,34 s et plus. Il attrape quand cette place est à 3 studs ou moins de la position reçue du joueur, sans mur entre eux. Le vrai vigile, lui, est souvent plus loin, puisqu'il n'est pas freiné par ce retard.
- **Affichage chez le joueur poursuivi seulement** (`GuardViewController`, client) :
  - le HumanoidRootPart reste à la place répliquée ;
  - le corps est décalé en écrivant le lien `Root` (`Motor6D.C0`, ou le `CFrame` de l'Attachment d'une `AnimationConstraint`) ;
  - règle 1, image freinée : l'image ne passe jamais devant le joueur et reste à 2 studs derrière lui ;
  - règle 2, fantôme d'interception : quand le joueur tourne, revient ou s'arrête, l'image court vers le point d'interception de SA course, telle qu'elle est chez lui sans retard, jusqu'à 10 à 40 studs du vrai vigile. Le serveur rejoue le même fantôme avec les positions reçues et juge la capture sur lui ;
  - quand rien ne tient plus l'écart, il fond à max(40, écart × 6) studs/s.
- **À la capture** (`catch`, `GuardService.luau:3464`) :
  - `TargetUserId` passe à 0, `ChaseLaw` est effacé, `MoveTo(sa place)`, l'animation `Catch` part ;
  - l'objet tombe ;
  - le joueur passe en ragdoll : Motor6D coupés, `PlatformStand`, propriétaire réseau = serveur, projection de 45 à 100 studs à 150-225 studs/s, 0,3 s en l'air ;
  - stun de 2,4 s (WalkSpeed 0) ;
  - côté serveur, `Close.Settle` amène pendant 0,6 s le vrai vigile à la place où le fantôme devait finir ;
  - côté client, le fantôme est « tenu » 1,5 s, puis l'écart fond.

### Correctifs déjà tentés, et pourquoi ils n'ont pas suffi

| Date | Correctif | Limite |
| --- | --- | --- |
| 24/11 (a433, a443) | Image freinée chez le client ; retenue de la marche au contact ; éjection | Crée l'écart image ↔ vrai vigile |
| 07/12 (a450, ChaseCloseIntercept) | Fantôme ; `Settle` ; maintien de 1,5 s | Prévu pour un joueur immobile, alors que le ragdoll le projette |
| 08/12 (ChaseCloseSmooth, GuardReturnSmooth) | Moins d'oscillation du fantôme ; retour sans saccade | Ne touche pas la capture |
| 10/12 (ChaseResumeCalm, GuardReturnThroughShutter, CatchThrowForward, T-677) | Plus de bond à la reprise de l'objet ; plus d'effacement en route ; projection jamais vers le vigile ; projection depuis la place jugée | Tous portent sur le **vrai** vigile du serveur, alors que le saut est dans l'image du client |

### Extraits clés

```lua
-- shared/ChaseClose.luau:559-572 — maintien : le fantôme poursuit le joueur actuel
local holding = false
if input.hold == true and not state.engaged and positive(input.speed) then
	holding = state.holding or state.offX ~= 0 or state.offZ ~= 0
end
...
pursue(cfg, fx, fz, state.vx, state.vz, speed, step, px, pz, pvx, pvz, if holding then 0 else state.omega, standOff(cfg))
-- :595  if off > most and not holding then   -- pas de plafond d'écart pendant le maintien
-- :625  local melt = math.max(cfg.ReturnSpeed, off * cfg.ReturnRate) * step   -- retour 40 ou écart × 6 studs/s
```

```lua
-- client/Controllers/GuardViewController.luau:519-528, 534-536
local caught = (humanoid ~= nil and humanoid.WalkSpeed <= 0) or (not chasing and holdBound and now < holdUntil)
...
held = caughtAt ~= nil and now - caughtAt <= number(cfg.HoldSeconds, 0)   -- 1,5 s
ghost, engaged = ChaseClose.Step(state, cfg, now, dt, { thief = at, ... hold = held })   -- at = position ACTUELLE du joueur projeté
```

```lua
-- server/Services/Guard/CatchRagdoll.luau:352-363 — même image que la capture
humanoid.PlatformStand = true
Ragdoll.SetOwner(character, nil) -- le serveur simule le vol
launchV2(character, body, velocity, ...)   -- 150 à 225 studs/s à l'horizontale
```

### Questions à poser

1. « D'où peut venir un saut de position du vigile, vu seulement par le joueur attrapé, environ 1,5 s après la capture, sachant que le client affiche le corps décalé de son HumanoidRootPart, que ce décalage poursuit le joueur pendant un maintien de 1,5 s alors que le joueur est projeté à 45-100 studs, puis fond à écart × 6 studs/s ? Mon diagnostic tient-il ? »
2. « Faut-il garder l'affichage décalé côté client, en écrivant les liens `Root`, ou changer d'approche ? Par exemple Server Authority de Roblox, avec prédiction client ; ou un vigile piloté par `AlignPosition`/`AlignOrientation`, ou par CFrame côté serveur, au lieu de `Humanoid:MoveTo` ; ou un modèle client du vigile (copie locale animée) pour le seul joueur poursuivi ? Avantages et risques de chacun pour 6 joueurs et 12 à 24 PNJ. »
3. « Comment raccorder proprement l'image d'un PNJ décalée côté client et sa vraie place quand un événement serveur (capture, ragdoll) arrive avec un retard ? Faut-il un maintien figé, une fusion à vitesse bornée, ou une fusion masquée par un effet (poussière, coupe de caméra) ? »
4. « Passer le personnage d'un joueur au serveur (`SetNetworkOwner(nil)`) pendant un ragdoll fait-il sauter son personnage chez lui en ligne ? Faut-il plutôt laisser le client simuler le vol avec une vitesse imposée et un contrôle d'anti-triche ? »
5. « Avec 30 interrupteurs de poursuite allumés ensemble (loi V3, rampe, fantôme, image freinée, retenue, interception, recherche, ragdoll…), quelle base minimale recommandes-tu pour une capture sans saut, et dans quel ordre rajouter les couches ? »
