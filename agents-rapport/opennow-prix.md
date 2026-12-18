# Open Now : prix affiché = palier ouvert (Cantin 18/12) — rapport

**FastOpen → Long Lock : OUI, la durée réelle a changé (avantage payé).** Avec `LongLockFactor` et `LockOffersL901` allumés
(PROD et DEV), `MonetizationService` (accroche `GetAntiTheftDelay`, ~l.4222) n'applique plus `DelayFactor = 0.5` aux
possesseurs de FastOpen : leur antivol d'objet est revenu à la durée normale (2× plus long qu'avant). Voulu par L-901, mais les
acheteurs de l'ancien Quick Lock ont perdu cet effet. À arbitrer par Cantin. Ce n'est pas la cause de l'écart de prix (le
facteur s'applique avant `UnlockAt`, que client et serveur lisent tous les deux).

## Cause
- Client (étiquette, `UnboxController` l.376) et serveur (`offerLockedSkip`) appliquent la même règle (`LockedSkipTier`) au
  même `UnlockAt` (attribut du modèle = `entry.UnlockAt` du profil, mêmes écritures dans `showItem` et `skipAntiTheft`).
  Aucun facteur appliqué d'un seul côté.
- Écart possible n° 1 (prouvé par banc) : au passage de 60 s, le client compte l'heure serveur (`GetServerTimeNow`) un peu
  en avance et l'étiquette est rafraîchie toutes les 0,1 s : elle passe à « ⏣ 19 » alors que le serveur, à l'arrivée de E,
  compte encore plus de 60 s et ouvre 39 R$ (145 cas sur 4 764 dans le balayage, sur la base).
- Écart possible n° 2 (lu dans le code) : l'étiquette d'un objet porté (`addHeldView`) et celle d'un billboard dont aucun palier
  n'est calculé gardent le texte posé par Clément (vraisemblablement « ⏣ 19 ») : prix montré sans rapport avec la fenêtre.
- Non établi : laquelle a joué sur la capture (je ne l'ai pas). Le `Publish-1812.rbxl` ouvert dans Studio n'a pas de
  `BB_AntiTheft.OpenNowPrice` (seulement ItemName, TimeLabel, LockIcon) : la capture vient d'une version où Clément l'a posé.
  Le temps affiché sur l'étiquette au moment de E départagerait (≈ 1:00 → cas 1 ; bien plus → cas 2).

## Correctif (Features.OpenNowPriceSync / OpenNowPriceSyncDev = true ; coupé = comme avant)
- `Config/Monetization` : `OpenNow.SyncMargin = 1`, `OpenNowPriceSyncOn()`, `LockedSkipTierOffered(remaining)` = le moins
  cher des paliers de `remaining` et `remaining - 1 s`. Prix et paliers inchangés.
- `MonetizationService.offerLockedSkip` : palier de `LockedSkipTierOffered`. La fenêtre n'est jamais plus chère que
  l'étiquette ; dans la seconde qui suit le passage à 60 s, elle peut ouvrir 19 alors que l'étiquette montre encore 39 (en
  faveur du joueur ; les 60 s du palier laissent au pire < 1 s d'antivol, absorbées par le temps de la fenêtre d'achat).
  Une égalité stricte dans tous les cas demanderait que le client envoie le palier vu (changement du remote OpenBox, hors
  périmètre).
- `UnboxController` : étiquette cachée sur un objet porté et quand aucun palier n'est calculé (jamais le texte de Clément).
  Rafraîchissement déjà toutes les 0,1 s (le prix change bien au passage du palier).

## Vérifié automatiquement
- Banc neuf `tools/ironix/bancs/opennowsync-banc` : 19/0 (balayage 4 764 cas autour de 60 s et 180 s, avec et sans FastOpen,
  décalages d'horloge 0 à 0,8 s, latences 0 à 0,2 s : 0 fenêtre plus chère ; hors marge affiché = ouvert = attendu indépendant
  sur 3 760 cas ; étiquette ⏣ 39 → ⏣ 19 à 60 s ; coupé = `LockedSkipTier` et le défaut d'avant se reproduit ; mutant
  `SyncMargin = 0` rouge ; sur la base 1447c3de le banc est rouge). Pas encore inscrit dans le lanceur (liste externe).
- Bancs voisins : opennowprice, opennowboutique, l467tapis, l467offres verts ; a520 (4 échecs) et l467level (25 échecs) rouges
  à l'identique sur la base 1447c3de (dettes antérieures).
- Typecheck A/B : ancien 28 / nouveau 1, identiques, aucune erreur nouvelle.

## À jouer (Cantin) — achat touché (C2)
Sans fiche obligatoire : la règle de prix est prouvée par banc. Observation en jouant : un objet Épique posé, attendre
l'étiquette « ⏣ 19 » puis E : la fenêtre doit être 19 R$ (« 1 minute »). Relecture profonde (achat) conseillée avant fusion.

Commit : `Code : Open Now, prix affiché = palier ouvert (OpenNowPriceSync, Cantin 18/12)` (non poussé).
