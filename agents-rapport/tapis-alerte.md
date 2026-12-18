# Alerte de vol : sortie automatique du tapis (Cantin 18/12)

Statut : Codé, Vérifié auto (banc alerttapis), rien joué.
- `src/shared/TheftAlertLeave.luau` (logique, dépendances injectées) ; `PvPService.fireActiveAlert` : les 5 envois d'alerte active (intrus, vol en cours, réannonce) font d'abord `TrainingService.Stop(victime)` si en séance, puis envoient l'alerte (la batte arrive côté client comme avant).
- Interrupteur `TheftAlertLeavesTreadmill` / `Dev` = true (Features), lu à chaque alerte via LiveFeatures.On.
- `Stop` libère déjà le joueur (vitesse 0 rendue, rotation rendue, remontée bloquée jusqu'à sortir de la zone) : aucune poussée nécessaire, TrainingService non modifié. TheftAlertService (réannonce après fin de vol) non modifié : la victime est déjà descendue.
- Banc `tools/ironix/bancs/alerttapis-banc` : 16 vérifications, 0 échec, 3 mutants rouges. Non enregistré dans le lanceur (notes hors dépôt).
- Bancs voisins : tapisrythme, tapisscatter, l467tapis, alertclic, clicpose, refusedhit, invisible, hotbar, sleepguards verts ; volsave, treadmillgoal, carrynotlost, volsimple, tenuinfos rouges à l'identique sur la base.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- À jouer (ressenti) : victime sur le tapis, voleur dans sa boutique : elle descend, court, batte en main.
