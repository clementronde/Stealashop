# Lot N7 : série de vols et meilleur défenseur de la semaine (Cantin 21/12)

Statut : **Codé · Vérifié auto**. Rien poussé, rien joué. Base `6cbd7d10`.

## Fait

- **Série de vols** (`StealStreak` allumé) : `StealStreakService` + `Config/StealStreak`. +1 à chaque objet rapporté d'un magasin,
  d'un camion ou du fourgon, et à chaque objet volé à un vrai joueur et déposé. Retour à 0 : coup de batte reçu (bot compris),
  capture (vigile, policier, conducteur, agent de sécurité, piège de boutique), mort. Attributs du joueur `StealStreak` et
  `StealStreakTier` (1, 2, 3).
- **Aura de la série** (`StealStreakAura` ÉTEINT) : `StealStreakAuraController`, étincelles provisoires ; cachée pour un joueur
  déguisé ou invisible, et avec les effets visuels coupés.
- **Meilleur défenseur** (`WeeklyDefenseBoard` allumé) : stat `WeeklyDefense`, « TOP DEFENDER WEEK », sur le modèle de TOP ROBUX.
  1 point : voleur frappé dans sa boutique, casseur de sa porte frappé, voleur frappé en fuite avec son objet, objet repris au sol.
  Au plus 1 point par voleur toutes les 5 min. Rien en serveur privé.

## V0 à confirmer par Cantin

- Paliers 3 / 5 / 10. La série n'est pas sauvegardée : elle repart à 0 quand on quitte.
- Fortune Tower, pluie d'objets et vols au bot ne comptent pas dans la série ; un vol raté sans coup (nuit) ne la casse pas.
- Tout coup de batte casse la série. Si le coup léger en zone safe du lot 4 passe par `BatService.OnHit`, il la casse aussi :
  un joueur pourrait casser une série dans le lobby. À trancher.
- Classement sans récompense de rang (comme TOP ROBUX). Agent de sécurité et pièges ne donnent pas de point.
- Triche restante : un ami complice rapporte au plus 12 points par heure ; la limite est par serveur.

## À demander à Clément

- `FX_StealStreak_1`, `_2`, `_3` dans `ReplicatedStorage/Assets/FX` : des Attachments (avec leurs effets) posés sur des pièces
  nommées comme le corps R15 ; de plus en plus fort (3, 5 et 10 vols). Sans script. Puis allumer `StealStreakAura`.
- Un panneau de classement du hub comme TOP ROBUX WEEK (tag `Leaderboard`), attribut `Stat = "WeeklyDefense"`, titre
  « TOP DEFENDER WEEK » ; statue du n° 1 facultative (`LeaderboardStatue`, même attribut). Tant qu'il manque, les points se
  comptent mais rien ne s'affiche.

## Accroches

Aucune ligne dans les fichiers des autres lots : `WeeklyLeaderboardService` enveloppe `RobRules.Recover` après `PvPService.Init`.
Bancs inscrits au lanceur : `streakdef`, `streakdefmut`.

## Preuves

- Banc `streakdef` : 178 vérifications, 0 échec (on, off, valeurs livrées) ; `streakdefmut` : 10 défauts posés, 10 vus.
  Les événements de batte, de vigile et de vol entre joueurs y sont tirés par le banc, pas joués par les vrais services.
- Voisins verts : robuxweek, robuxweekmut, giftvan, giftzone, l6record, adminv6b, t578, a409, a430, a161, cadeau.
- Typecheck : 30 / 2 des deux côtés, aucune erreur nouvelle.
