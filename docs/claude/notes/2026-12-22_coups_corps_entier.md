# Animations du joueur, lot 1 : poings, ventouse, fuite (texte pour la liaison, sans numéro)

**Gestes validés par Clément le 22/12, sur le film tourné dans Roblox Studio** (« Les coups sont beaucoup mieux, bravo », « Les animations sont vraiment top »).
**Publié le 22/12, ID en bas.** Le film montre les coups corps entier, la course et le vendeur ; pas les 5 versions haut du corps, ni `Hit_Plunger_Swat_Full`.

## RÈGLE : la joie ne se joue QUE quand la vitre casse (mots de Clément : « il est content que quand la vitre se casse », « il n'y a pas un coup en plus »)
**Le joueur dont le coup casse la vitre fait la joie, sur ce coup-là. Personne d'autre, et à aucun autre moment.**
Les deux `*_Finish` contiennent le coup **puis** la joie. Marqueur neuf **`CheerStart`** (0,50 s) : avant, c'est un coup normal et son retour ; après, le bras se lève. `Cheer` (0,633 s) : bras en haut, pour le son et les effets.

1. **Au clic** : PV connus de la vitre ≤ dégâts du coup → `*_Finish`. Sinon, coup normal, sans joie.
2. **À `CheerStart`** : le serveur a-t-il confirmé que **ce joueur** a cassé **cette vitre** ? Oui : la joie continue. Non, ou pas encore : arrêter la piste, fondu 0,10 s. Aucun geste de joie, et ne rien jouer si `Cheer` tombe pendant le fondu.
3. **Un coup normal a cassé la vitre** (PV mal connus) : pas de coup en plus. Jouer `*_Finish` **à partir de `CheerStart`** (`GetTimeOfKeyframe("CheerStart")`), fondu 0,15 s. Bas du corps immobile seulement.
4. **Un autre joueur casse la vitre avant lui** : son coup est refusé par le serveur, donc pas de confirmation, donc pas de joie. L'autre fait la sienne.
5. **Plusieurs coups en même temps** : le serveur les traite un par un, un seul casse. Un seul joueur fait la joie, une seule fois.
6. **Clics répétés** : après un `*_Finish`, aucun nouveau coup du joueur avant `CheerStart` ; si la joie se joue, avant sa fin (marcher la coupe).

**À ajouter côté serveur** : `WindowBroken` n'envoie que `windowId` et `impactPoint`. Ajouter **le joueur qui a cassé** (`breakWindow` le reçoit déjà, `breaker`). `WindowHit` le donne, mais il n'est pas fiable : ne pas s'en servir pour décider.
**Test** : une vitre à 1 coup de casser, deux joueurs frappent ensemble : une seule joie. Frapper une vitre pleine : jamais de joie. Aussi avec 150 ms de réseau.

## Les 14 animations
Dossier `ReplicatedStorage/Assets/Animations/Player`, rig R15, priorité `Action`.

**Déjà en jeu, on remplace l'ID (haut du corps seul, pour le joueur en mouvement).**

| Nom | Durée | Boucle | Marqueurs |
| --- | --- | --- | --- |
| `Hit_Fists_Jab`, `Hit_Fists_Hook` | 0,40 s | non | `Impact` 0,133 s |
| `Hit_Plunger_Stick` | 0,40 s | non | `SwingStart` 0,067 s, `Impact` 0,133 s, `Stick` 0,167 s, `Release` 0,20 s (elle se décolle ; 0,267 s aujourd'hui), `SwingEnd` 0,267 s |
| `Hit_Plunger_Jab`, `Hit_Plunger_Swat` | 0,40 s | non | `SwingStart` 0,067 s, `Impact` 0,133 s, `SwingEnd` 0,20 s |
| `CarryRun` | 4,80 s (0,40 s avant) | oui | aucun |

**Neuves, corps entier : le coup normal, à l'arrêt. Noms proposés.**

| Nom | Durée | Boucle | Marqueurs |
| --- | --- | --- | --- |
| `Hit_Fists_Jab_Full`, `Hit_Fists_Hook_Full` | 0,40 s | non | `Impact` 0,133 s |
| `Hit_Plunger_Stick_Full`, `Hit_Plunger_Jab_Full`, `Hit_Plunger_Swat_Full` | 0,40 s | non | comme les versions haut du corps |
| `Hit_Fists_Finish` | 1,07 s | non | `Impact` 0,20 s, `CheerStart` 0,50 s, `Cheer` 0,633 s |
| `Hit_Plunger_Finish` | 1,07 s | non | `SwingStart` 0,10 s, `Impact` 0,20 s, `SwingEnd` 0,30 s, `CheerStart` 0,50 s, `Cheer` 0,633 s |

**Vendeurs des 4 comptoirs du hub : on remplace l'ID de `Animations/Idle`. Aucun code à changer.**
`Vendor_Idle` : 6,00 s, boucle, priorité `Idle`, sans marqueur. Seul le raccord est corrigé : les bras sautaient de 30° à chaque tour. Il est dans le film ; Clément n'en a rien dit en particulier.

## La demande qui compte : jouer le corps entier
Clément a validé des coups où tout le corps frappe : genoux, bassin, épaules, puis un dernier coup avec une joie. Posé sans code, le haut du corps seul perd les jambes, le dernier coup et 0,4 à 0,5 stud de portée. **On ne livre pas cette version : les ID du haut du corps se posent en même temps que ce code.**
Presque tout existe déjà : `MovingKickSwap` remplace un coup debout par un autre quand le joueur bouge. Il suffit de l'étendre.

1. **Contrat** : ajouter les 7 noms neufs, `Loop = false`, `Marker = "Impact"`, **sans** `UpperBodyOnly`.
2. **`Config/Tools`** : poings → `Hit_Fists_Jab_Full`, `Hit_Fists_Hook_Full` (`Hit_Fists_Kick` sort de la liste, son objet reste). Ventouse → `Hit_Plunger_Stick_Full`, `Hit_Plunger_Jab_Full`, `Hit_Plunger_Swat_Full`.
3. **`AnimFeel.MovingKick.Replace`** : chaque nom `*_Full` → le même nom sans `_Full`. À l'arrêt : corps entier. En mouvement : haut du corps, comme aujourd'hui.
4. **Dernier coup** : `Hit_Fists_Finish` ou `Hit_Plunger_Finish`, selon la RÈGLE du haut de ce texte. Si le joueur part pendant la joie : l'arrêter, fondu 0,15 s. S'il bougeait déjà : version haut du corps.
5. **`AnimFeel.Hitstop`** : 0,04 s pour les `*_Full` ; 0,20 s pour les deux `*_Finish`, piste à vitesse 0,07, pas figée net.
6. **`AnimFeel.Run.MaxRate` : 2** au lieu de 3. Un voleur court à 44,8 studs/s : aujourd'hui 10 rebonds par seconde, ça vibre ; à 2, 7,5. Prix : à pleine vitesse, le haut du corps n'est plus calé sur les jambes.

**C'est réussi si** : à l'arrêt, les genoux plient et le bassin tourne à chaque coup ; en marchant, les jambes marchent toujours ; un coup lancé à l'arrêt puis une marche ne fait pas glisser les pieds ; le dernier coup s'arrête net puis lève les bras ; rien ne change pour les autres outils.

## Prendre et poser
Validés par Clément le 22/12 (« pour prendre et poser les objets, c'est vraiment beaucoup mieux »). Texte et publication à part : `Guards/Anims_Grab_Place_2026-12-22/TEXTE_POUR_CANTIN_prendre.md`.

## Ventouse molle (choix de Clément le 22/12, transmis par le Chef de projet : version B, avec bouffée d'air)
Une coupelle à os remplace la pièce `Head` de `TOOL_Ventouse`. Même silhouette, même texture. Outil entier : 1 437 triangles sur 1 500. **Pas encore importée dans Studio** : essai prévu dans le LAB.
- **À chaque `Impact`** : jouer `Splat` (0,60 s, sans boucle, priorité `Action`) sur l'`Animator` de la ventouse, depuis le début. Il faut un `AnimationController` dans l'outil : nous le posons avec le modèle.
- **Au même `Impact`** : `FX_VentouseAir`, `Emit(18)`, une fois, à plat sur la vitre au point touché. 24 grains au plus par joueur. Coût calculé, pas encore mesuré sur téléphone.
- Pour les autres joueurs : seulement à moins de 60 studs.
- Retirer l'éclat jaune de la ventouse : il cache la coupelle.

## Portée : à quelle distance placer le joueur
Le code ne place jamais le joueur : il frappe d'où il est, jusqu'à 8 studs. Distances du centre du perso à la vitre pour que l'outil la touche juste à l'`Impact` :

| Coup | Corps entier | Haut du corps seul |
| --- | --- | --- |
| `Hit_Fists_Jab` / `Hook` / `Finish` | 3,1 / 2,7 / 3,6 studs | 2,6 / 2,4 / sans objet |
| `Hit_Plunger_Stick` / `Jab` / `Swat` / `Finish` (coupelle écrasée) | 4,5 / 4,9 / 4,4 / 5,3 studs | 4,0 / 4,4 / 3,9 / sans objet |

Proposition : si le joueur est à l'arrêt et à 1 stud au plus de la bonne distance, le glisser à cette distance dans les 0,10 s avant l'`Impact`. Plus loin, ne rien faire, comme aujourd'hui. Il ne doit jamais traverser un mur ni quitter la zone de frappe.
À défaut, une seule distance : **4,4 studs** pour la ventouse à l'arrêt.

## En attente d'un choix de Clément (dossier `en_attente`, à ne pas publier)
- `Hit_Plunger_FinishStick` (1,27 s ; `Impact` 0,20 s, `Release` 0,467 s, `Cheer` 0,833 s) : au dernier coup, elle reste collée 0,27 s, le corps tire, et la vitrine casse au `Release`. Il lui manque `CheerStart` : à ajouter s'il est choisi. Remplacerait `Hit_Plunger_Finish`, avec un arrêt de 0,10 s.
- `CarryIdle` (2,40 s, boucle, haut du corps). **Le film validé le montre entre « prendre » et « poser »**, mais il n'est dans aucune commande : aujourd'hui le jeu garderait l'ancien. Un oui de Clément suffit pour l'ajouter.



## ID publiés au nom du groupe (Clément, 22/12)
| Nom | ID |
|---|---|
| `Player_CarryRun` | 89281626380675 |
| `Player_Hit_Fists_Finish` | 72764610559656 |
| `Player_Hit_Fists_Hook` | 124712079239524 |
| `Player_Hit_Fists_Hook_Full` | 93720795275655 |
| `Player_Hit_Fists_Jab` | 106577483044888 |
| `Player_Hit_Fists_Jab_Full` | 76093246306843 |
| `Player_Hit_Plunger_Finish` | 93760952008348 |
| `Player_Hit_Plunger_Jab` | 104264853981572 |
| `Player_Hit_Plunger_Jab_Full` | 139079559766631 |
| `Player_Hit_Plunger_Stick` | 82394482798950 |
| `Player_Hit_Plunger_Stick_Full` | 94029129973926 |
| `Player_Hit_Plunger_Swat` | 76905776866840 |
| `Player_Hit_Plunger_Swat_Full` | 125475459538604 |
| `Vendor_Idle` | 129018575520006 |
