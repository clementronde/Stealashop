# Lot vault2512 : l'arrivée du Fortune Vault (L-1050 point 16, lot 1 : la chute)

Statut : Codé · Vérifié auto (hors Studio). Rendu et coût dans Roblox : pas vus. Base : c0f0f2d6d. Rien poussé, pas de Studio.
Interrupteur : `VaultCutscene = false`, `VaultCutsceneDev = true`.

## Ce qui change pour le joueur (DEV)

- Une seconde avant, le serveur choisit la place, l'annonce (`VaultPosition`, `VaultZone`) et le jeu demande la rue à Roblox.
- Le coffre tombe de 90 studs, s'écrase à 1,25 s, la porte s'ouvre, l'or déborde, elle claque : fini à 2,95 s. Chacun le voit tomber s'il a le coffre chargé, même sans la caméra.
- Un joueur libre y est emmené par la caméra du camion ; un toucher, un clic ou une touche la passe. Un joueur occupé garde sa caméra.
- La porte ne prend aucun coup avant 2,95 s ; ceux qui regardent sont protégés comme pour le camion.
- Joueur arrivé en cours : le coffre là où il en est ; arrivé après : l'or déjà au sol, sans choc ni son.
- Coupé : posé d'un coup, frappé tout de suite. Seuls les deux attributs d'annonce s'ajoutent.

## Où c'est

| Fichier | Rôle |
| --- | --- |
| `src/client/Controllers/Truck/CoffreArrivee.luau` | module de Clément ; un seul bloc `ADAPT L-1050`, la ligne `--!strict` remplacée par `--!nocheck` |
| `src/client/Controllers/FortuneTowerController.luau` | joue la chute, le son du choc, cache la barre de PV jusqu'à la fin |
| `src/client/Controllers/TruckSceneController.luau`, `Truck/Scene.luau`, `Truck/Shots.luau` | la caméra du camion, avec les plans de l'événement qui arrive |
| `src/server/Services/FortuneTowerService.luau` | annonce, attributs, coups refusés, protection |
| `src/server/Services/Truck/SceneSafe.luau` | protection avec la durée de l'événement |
| `src/shared/Config/FortuneTower.luau`, bloc `Cutscene` | ce que la note demande de donner en plus au module |
| `Config/Features`, `Contract/Attributes` | interrupteur ; `VaultPosition`, `VaultZone`, `VaultSpawnedAt` |

Empreinte du module (fins de ligne LF, commit 1d57e2c5f) : `17b651d16103195ea3b9dd02ef8aa16634f2cd49eada5d540a4f0cfcd8ef3e80`. Le banc retire le bloc ADAPT et la recalcule.

Attributs du Workspace, pour l'équipe des annonces :
- `VaultZone` puis `VaultPosition` : une seconde avant l'arrivée ; retirés à la casse, à la fermeture, au départ. `VaultZone` est l'attribut `Zone` du repère, sinon la zone de `Config/FortuneTower`.
- Scène coupée, deux cas où ils arrivent en même temps que le coffre et pas une seconde avant : lancé à la main, ou déjà en retard sur son heure (il attendait la nuit, un camion, un deuxième joueur). L'annoncer avant l'aurait retardé d'une seconde, donc plus « exactement comme aujourd'hui » (le banc a123 le vérifie). Scène allumée, comme au DEV : toujours une seconde avant.
- `VaultSpawnedAt` : à l'arrivée, seulement si la scène est allumée.
- `EventTopService` écrit aussi `VaultZone` : même valeur quand `EventTop` est allumé ; coupé, il l'efface toutes les 0,5 s et le service la repose en un dixième de seconde. À simplifier chez eux s'ils touchent ce fichier.

## Deux pièges trouvés dans la note

- La note écrit `vue:Step(t)` ; le module attend `vue.Step(t)`. Avec deux-points, il recevrait la vue à la place du temps.
- `Scene` cherchait le modèle à moins de 5 studs de sa place : le coffre est encore à 61 studs de haut à 0,90 s, la scène se serait arrêtée. La distance est maintenant mesurée à plat ; pour le camion, rien ne change.

## V0 prises

1. **Côté de la caméra** (`Side = 1`) : la note ne dit pas de quel côté de la rue est `Z = -15`. Le camion le lit sur son repère ; celui du coffre regarde la rue, la lecture tombait au hasard. Pris : côté des gonds.
2. **Scène coupée, coffre lancé à la main ou en retard** : posé tout de suite, attributs au même instant (voir plus haut).
3. **Son du choc** : entendu par tous ceux qui ont le coffre chargé, pas seulement avec la caméra.
4. **Moins d'or** (30 pièces au lieu de 50) : au toucher et en ULTRA PERFORMANCE.
5. **Barre de PV cachée** pendant l'arrivée, comme celle du camion.
6. **Zone du modèle** : celle du repère aussi, pour que `VaultZone` ne change pas d'une seconde à l'autre. Le butin reste celui de la zone 6.

## Ce que Clément doit poser ou vérifier

- **Le repère `FortuneVaultSpawn_Repere` tourné vers le hub** (face avant −Z vers les joueurs qui arrivent). `tools/clement/zones/zone6_01_construire.luau`, ligne 1021, le crée sans rotation : le coffre montrerait son côté à la caméra et l'or partirait vers un magasin. Pas vérifié dans la place.
- `Zone = 6` sur ce repère (le script le pose déjà).
- L'aspect de `OutlineHighlight` dans le modèle (#040435, Occluded), comme il l'a écrit.
- Le côté de la caméra (V0 1).

## Preuves

- Banc `vault2512` : 4 098 vérifications, 0 échec (dont 3 564 images comparées du camion). Vrais services et contrôleurs.
  - Joueur proche, loin, dos au coffre, plus loin que lui, sur le côté : mêmes plans, caméra rendue dans son regard.
  - 11 raisons d'être occupé, avant et pendant l'annonce : caméra pas touchée, coffre tombé et posé à sa place.
  - 12 arrêts à 0,5, 1, 1,8 et 2,7 s (cassé, refermé, STOP, autre coffre, coup, mort, passé…) : caméra, HUD et marche rendus à l'image même.
  - Aucun dégât à 2,3 et 2,9 s ; le coup compte après.
  - Coffre automatique : même heure que le service d'avant, scène allumée ou coupée ; camion ou nuit pendant l'annonce : il attend.
  - Camion : 9 cas, image par image, sortie identique à celle du code de c0f0f2d6d.
- Mutants : 48 défauts, 48 rouges.
- Typecheck : 28 / 1, aucune erreur nouvelle.
- `camion2312-banc/mutants.sh` : quatre textes cherchés mis à jour (le code a bougé), aucune attente changée ; ces quatre-là relancés, rouges.
- Bancs voisins, tous verts sur l'arbre `src` du commit (b0d61bfd) :
  - coffre : a123, a130, l796v3, fvloot, admin1612 (et coupé), nuitouverte, correctifsvol, zone7dev ;
  - camion : camion2312, a27, a34, a42, a54, a68, a79, a80, a81, a92, a97, a425, a440, a516, admineventguards, eventloot, articulations ;
  - ce qui partage la caméra, le HUD, les remotes ou les événements : a154, a158, a192, a252, a312, a315, a503, hudmaskintent, scenes2412, evenements2512, discovolcan, l873, batte2512, ultraperf2512, tutodefend, portee.
- Dossiers des lancements : `C:\StealAShop\.lancements-bancs\20261225-113455-3f23ffac` (44 verts ; `vault2512mut` y est noté incomplet pour un mot de sa sortie, corrigé) et `20261225-115455-f2542346` (`vault2512` et ses mutants). Même arbre `src` dans les deux.
- `vault2512` et `vault2512mut` sont inscrits au lanceur commun. Le banc lit le code d'avant avec `git show c0f0f2d6d` : si la scène du camion change exprès un jour, le scénario `trace` rougira, c'est son rôle.

Ne démontre pas : le rendu, la vraie caméra, le chargement de la rue sur téléphone, le coût. Dans le banc, client et serveur partagent le même coffre.

Limite connue : un admin qui lance un camion et un coffre à moins de 5 s d'écart garde la bonne scène, mais le spectateur n'est plus protégé pendant la seconde. Impossible sans admin : l'un attend l'autre.

## Risque et essai

- Risque : P1 au pire (caméra ou coffre mal placés pendant 3 s) ; un filet rend tout à 3,45 s. Aucune fiche : ni achat, ni sauvegarde, ni récompense modifiés.
- **Voir tout de suite** : dans Studio, Play, profil sorti du tuto, mains vides, face à la rue. Panneau admin, EVENTS, « Fortune », GO : le coffre arrive une seconde après. Relancer remplace celui en jeu ; « FortuneOpen » l'ouvre, « FortuneSeal » le referme, STOP le retire. Sans panneau, barre de commande serveur : `workspace:SetAttribute("FortuneTest", true)`.
- Le DEV publié refuse cet événement (« Studio only for now. », `Config/Admin.OnlineEvents`).

## Question

Veux-tu pouvoir lancer le coffre depuis le panneau du DEV publié (téléphone compris) ? Aujourd'hui, Studio seulement.
