# Besoin code : la réponse au moment du geste (vitrine, bulle, plaque)

Pour Cantin, 25/12/2026. Code lu : `origin/main` 28a0b281. **Proposition, L-1062 : pas encore validée par Clément.** Valeurs proposées = V0, à mettre dans `Config`. Un interrupteur par lot, avec sa variante `…Dev`, éteint en PROD tant qu'aucun humain n'a testé. Rien ne change dans l'économie ni dans ce que décide le serveur.

## Ordre conseillé
1. **Lot 1, bulle** : le plus petit changement.
2. **Lot 2, plaque**.
3. **Lot 3, vitrine** : attend que Clément ait écouté les sons.
4. **Lot 4, vibration**.

## Lot 1. Bulle (`BubbleController`, `Config/Bubbles`, `TreadmillRhythmController`)
| Quoi | Aujourd'hui | Voulu |
|---|---|---|
| Son de la prise | `playPop` dans `leave(view, true)`, après `BubbleGone Claimed` | dans `claim`, au clic, **bulles gratuites seulement** ; une seule fois |
| `Client.Claim.Time` | 0,1 s | 0,06 s |
| Écrasement (`Squash`, 0,05 s) | après le serveur | enchaîné après `Claim`, sans attendre |
| « ×N » et foulées | au `×N` du serveur, puis au crédit suivant | visibles dès la fin de l'écrasement ; les gains restent ceux du serveur |
| Buste | 0° | penché de 12°, 15° ou 18° selon ×2–4, ×5–7, ×10 et plus |

- **Refus ou pas de réponse** (`ClaimTimeout`, 1,5 s) : la bulle revient sans son, « ×N » s'efface.
- **Clic trop tôt** : le serveur a un âge minimal de 0,4 s. Garder le clic et l'envoyer à 0,4 s, sinon le « pop » mentirait.
- Bulle payante : inchangée, le son reste au reçu.
- Buste : une seule animation `TreadmillRun` v2 (12°) fournie par nous ; dis-nous si tu préfères ajouter l'angle par le code ou recevoir trois animations.
- Ne pas rallumer le tic `Train_Gain` (`TreadmillGainSoundOff` reste allumé).

## Lot 2. Plaque (`DisplayController.animatePlate`, `GainController`, `Config/Vfx.CollectPad`, `Config/CashFlash`)
| Quoi | Aujourd'hui | Voulu |
|---|---|---|
| Flash et enfoncement de la plaque | au remote `CashCollect` | au contact prévu (`CashFlash.Predict`), en même temps que le son ; le remote qui suit dans `ConfirmWindow` ne les rejoue pas |
| Départ des billets | après le remote | au contact |
| Trajet du premier billet | 80 + 40 + 220 = 340 ms | 60 + 0 + 180 = 240 ms |
| Compteur | premier billet, puis 0,2 s | pareil, **jamais avant la hausse de `Cash` du serveur** |
| Son à l'arrivée des billets | aucun | aucun |

- Refus du serveur : la plaque remonte, le compteur ne bouge pas.
- Nombre de billets : d'après le montant affiché sur la plaque ; s'il n'est pas lisible, 5.
- `Collect` : nous livrons une v2 (marqueur `Collect` à 0,10 s) ; même nom, nouvel ID.

## Lot 3. Vitrine (`MarkerSounds`, `ShatterController`, `DamageNumberController`, `Config/AnimFeel`, `Config/Shatter.Hit`)
| Quoi | Aujourd'hui | Voulu |
|---|---|---|
| Bruit du coup | `HitWindow_Impact` ou `HitWindowHeavy_Impact`, plus `Glass_Hit` | **un seul** : `Weapons/<Id>_Hit` s'il existe, sinon le choc commun d'aujourd'hui |
| `Glass_Hit` à chaque coup | oui | non, si Clément valide à l'écoute |
| `PitchMax` (si `Glass_Hit` reste) | 1,35 | 1,15 |
| Arrêt des coups légers | 0,04 s | 0,04 s, puis 0,06 s sous un tiers des PV ; jamais plus (contact 133 ms, coup suivant 200 ms) |
| `Hit.FlashTime`, `Hit.FlashBrightness` | 0,18 et 4 | 0,08 et 2 |
| `Hit.Puff`, `PuffLowEnd` | 5 et 2 | 0 et 0 |
| Chiffre de dégâts de ses propres coups | au remote `WindowHit` | au marqueur `Impact`, avec les dégâts déjà prévus pour la barre de PV ; le remote ne le rejoue pas |

- Coup prévu puis refusé : retirer le chiffre. Coup déjà connu comme refusé (`RefusedHit`) : aucun chiffre.
- Les chiffres des autres joueurs restent au remote.
- Poids des coups lourds, casse, « SMASHED! » : inchangés.

## Lot 4. Vibration (nouveau, client seulement)
Aucune vibration dans `src` aujourd'hui. Objet Roblox : [`HapticEffect`](https://create.roblox.com/docs/en-us/reference/engine/classes/HapticEffect.md), type `Custom`, `SetWaveformKeys`.

| Moment | Durée | Force |
|---|---|---|
| Coup sur la vitre | 25 ms | 0,35 |
| Vitre cassée | 80 ms | 0,8, puis 0 |
| Bulle prise | 15 ms | 0,25 |
| Plaque encaissée | 20 ms | 0,3 |

- Réutiliser un objet par moment, sans en créer à chaque coup.
- Coupée si `Settings.VfxReduced`, `GuiService.ReducedMotionEnabled` ou CAMERA SHAKE éteint. Pas de nouvelle ligne dans les réglages.
- Seulement pour ses propres gestes.
- Forces et durées à sentir en main : les téléphones Android varient beaucoup.

## Tests humains à prévoir
- Cantin : bulle refusée, bulle prise tout de suite, plaque reprise en moins d'une seconde, coup refusé par le serveur, réseau lent (200 ms et plus).
- Clément, vrai téléphone : 27 coups d'affilée en zone 2 (le bruit lasse-t-il ?), 5 plaques de suite, bulles ×2 puis ×10, vibration, puis tout avec CAMERA SHAKE éteint.
