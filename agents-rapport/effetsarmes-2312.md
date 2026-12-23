# Lot effetsarmes, 23/12 (L-993, L-1016)

**Pour le joueur** : quand son arme touche une vitre, sa matière jaillit du bout (lave, étincelles, glace, piquants…), en plus de l'effet commun (creux, verre, paillettes, éclair, son, secousse). Le marteau de lave goutte aussi pendant le geste ; la disqueuse éclaire 0,3 s. Les coups des autres se voient en version légère, sans lumière, à moins de 100 studs (limite déjà en place).

**Code** : `Controllers/WeaponFx/WeaponHitFx.luau` (neuf : `ShatterController` compte déjà environ 180 variables locales sur 200) ; accroches dans `ShatterController` ; `HitController` inchangé ; `Contract/Models` (préfixe facultatif `FX_Hit_`) ; une ligne dans `Contract/Attributes` (hors liste, signalée) ; `Features.WeaponHitFx` / `WeaponHitFxDev` = true, lu à chaque coup.

**Noms lus** : modèle `Assets/FX/FX_Hit_<ToolId>`, attributs `Contact`, `Duration` ; émetteurs `EmitCount`, `EmitCountLow`, `Delay`, `OnGlass` ; lumière `Peak`, `Time`, `Flicker` ; `Swing`, `Ground` ; images `FX_Hit*` (préchargées).

## Écarts voulus avec la fonction de la note
Nombres, durées, lumière, orientation et seuils (0,35 s ; 6 studs ; 0,02 stud) repris tels quels. En plus :
- arme rangée ou changée pendant le geste, ou mort : rien (la note jouait l'effet de la nouvelle arme, et les gouttes pouvaient rester allumées) ;
- copie retirée quand l'arme quitte la main, à la mort et au départ, après `Duration` ; VISUAL EFFECTS sur OFF : tout de suite ;
- limite de 0,35 s gardée d'une arme à l'autre ;
- lave collée effacée aussi quand la vitre casse trop loin pour avoir des éclats.
V0 : 1,5 s si un modèle n'a pas de `Duration`.

## Contrôle des 19 modèles (place DEV, en Edit, lecture seule)
Conformes : `Root` en PrimaryPart, ancrée, invisible, sans collision ; `Contact` et `Duration` partout ; tous les émetteurs éteints (Rate 0, sauf les gouttes : 15) avec leurs deux nombres ; aucun script ; aucun émetteur verrouillé à sa pièce. Totaux égaux à la note : lave 35/16, disqueuse 39/17, piolet 22/12, cactus 22/11. `OnGlass` : `Runs` (lave). `Swing` : lave. `Ground` et `Glow` : disqueuse.
Écarts : lave `Duration` 1,21 au lieu de 1,20 (sans effet) ; **Machete n'a pas de modèle** (effet commun seul, comme les poings) ; `FishBone`, `SailAxe`, `GoldKhopesh`, `MorningStar`, `GoldTrident` à venir.

## Coût
Aucun travail par image. Au plus une copie par joueur (plus celles qui finissent, 1,21 s au plus). Par coup sur téléphone : 9 à 17 particules selon les 19 armes, aucune lumière. 10 images préchargées.

## Preuves
Lancement `20261223-123449-81da74c5`, validé pour l'arbre `src` du commit 81da74c5 : 9 SUCCES (effetsarmes 135 dont 8 mutants rouges, vitrine2112 137, vitrecoups 150, coups2212 201, refusedhit 127, sonpass 69, fidelitemonde 72, l796v3 71, a436 30). Typecheck 28 / 1, aucune erreur neuve. Faux Roblox : le rendu réel n'a pas été vu, aucun Play. ContractChecker pas relancé dans Studio. Porte du bot : lue dans le code (parcelle ordinaire, propriétaire 0), pas jouée au banc.

## Questions et choses à regarder
- **Clément** : la note dit que l'effet s'AJOUTE à l'effet commun, L-993 dit « à la place de ». Appliqué : ajouté. « À la place » retirerait, pour les armes qui ont un modèle, les 24 paillettes, le petit nuage, l'éclair et les mini-éclats du coup ; le creux, le son et la secousse sont à trancher.
- **Clément** : un effet pour la Machete ?
- **En jeu** : lave et disqueuse, clics rapides, bout de l'arme sur la vitre à l'arrêt et en courant, coup d'un autre joueur, porte d'un joueur et du bot (même chemin que l'effet commun).
- Pas branché : camion et vitres des présentoirs (cibles d'événement, sans effet de verre aujourd'hui).
- L'effet commun garde son propre éclair à chaque coup (jusqu'à 5 par seconde), comme avant : la limite de 3 par seconde vaut pour la lumière de l'arme.

## Suite, 23/12 au soir : choix de Clément (L-1016)
L'effet propre **remplace** les 24 paillettes et le petit nuage communs. Restent : creux, bouts de verre, éclair bref, son, secousse. Même interrupteur `WeaponHitFx` ; coupé = tout comme avant. Ceci remplace « en plus de l'effet commun » et la question correspondante plus haut ; `FX_Hit_Machete` arrivera, rien à coder.

Paillettes et nuage gardés quand l'effet propre ne se joue pas sur ce coup (le sien ou celui d'un autre) : arme sans modèle ou modèle pas encore chargé, modèle sans particules, version légère à 0 particule, poignée absente, arme changée pendant le geste, erreur dans l'effet.
Sans effet propre ni paillettes, comme avant ce lot : VISUAL EFFECTS sur OFF (le réglage coupe aussi l'effet commun) ; joueur à plus de 100 studs (aucun effet de coup).
Pas détecté : modèle présent mais image pas encore téléchargée ; elles sont préchargées au démarrage.
