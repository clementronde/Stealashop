# Lot 1, crochetage : « on appuie sur E et l'aiguille continue de partir » (Cantin 21/12)

**Statut : codé, vérifié auto.** Interrupteur `LockpickSnap` / `LockpickSnapDev` (true), coupé = relevé identique à la base `3f8cec58` (36 lignes comparées, client et serveur).

## Causes (prouvées par la passe `off` du banc, vrai code)
1. L'aiguille n'était arrêtée qu'à la réponse du serveur : elle tournait encore tout l'aller-retour.
2. L'heure envoyée était celle de la lecture de l'appui, une image après ce que le joueur voyait : 4,6° à 60 images/s et 13,8° à 20 images/s au 4e test, pour une grâce de 3°. Un appui vu dans le vert pouvait donc être refusé.
3. Au doigt et à la souris, l'appui partait au relâché (`Activated`).
4. Le test suivant repartait de l'angle où l'aiguille « serait » à la réception : saut visible.
5. L'heure était bornée à 0,3 s : trop court avec une image et de la gigue sur un aller de 250 ms.

## Correctif
- `LockpickController` : aiguille figée à l'angle de la dernière image, l'heure de cette image est envoyée ; appui dès le contact ; un appui par test ; arrêt à la limite du test ; le test suivant démarre à sa réception, à l'angle figé.
- `Shared/Lockpick` : le serveur juge toujours lui-même (jamais dans le futur, jamais avant le test, au plus `MaxLag`) et pose le test suivant depuis l'angle jugé. `OpenPick` et `LockpickSkin` inchangés, aucun module de Clément touché.

## V0 (`Config/Lockpick.OnOpen.Snap`)
`MaxLag` 0,7 s (avant 0,3) ; `MaxShift` 0,35 s ; `PressGuard` 0,15 s (double appui ignoré au départ d'un test, la zone n'y est jamais).

## Limites
- Un programme de triche qui appuie au bon moment réussit, comme avant : le client connaît la zone (déjà vu le 15/12, `LockpickServerTiming` non fusionné).
- « Too slow! » arrive environ 0,4 s plus tard (`MaxLag` plus long) ; l'aiguille est alors arrêtée.
- Au-delà d'environ 350 ms d'aller, l'aiguille peut encore sauter au test suivant.
- Crochetage de l'antivol (éteint) : inchangé.

## Preuves
- Banc neuf `crochetsnap` (inscrit au lanceur) : 187 vérifications, 0 échec ; aller 0, 50, 100, 250 ms avec gigue, 60, 30 et 20 images/s ; 7 mutants rouges.
- 13 bancs lancés sur `d878cc3a` : 8 verts ; `crochetage`, `v22fixes`, `crochetarbre`, `cinemav22`, `lotl1612` rouges à l'identique sur la base.
- `v22fixes` et `crochetage` tournent avec `LockpickSnap` coupé (ils attendent la borne de 0,3 s).
- Typecheck A/B : 30 / 2 des deux côtés, aucune différence (le brief annonçait 28 / 1 : écart déjà sur la base, dans `V29/Audio61` et `MonetizationService`).

## Reste
Fusion par le chef. En jeu, Cantin regarde : l'aiguille s'arrête net sur E, X et au doigt ; un appui vu dans le vert compte ; le test suivant repart de là où l'aiguille s'est arrêtée.
