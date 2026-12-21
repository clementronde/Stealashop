# Casse de vitrine : un coup vu compte (Cantin, 21/12, lot N2)

Base `6cbd7d10`, rien poussé. Interrupteur `WindowHitSmooth` / `WindowHitSmoothDev` = `true` (lu par Net au premier coup de
chaque joueur : pris au prochain serveur, pas à chaud). Banc : `tools/ironix/bancs/vitrecoups-banc`.

## Causes trouvées (reproduites au banc, interrupteur coupé)

1. **Débit.** `HitWindow` ne tolérait que 0,1 s d'avance. Quand le réseau retient un paquet 250 ms, 2 ou 3 coups arrivent
   ensemble et le serveur en jette : 17 perdus sur 465, tous dans les essais avec paquet retenu, aucun avec la seule gigue
   de 60 ms. La latence, même 250 ms, ne change rien à ce nombre. La porte d'une boutique avait le même défaut.
2. **Portée en courant.** La vitrine est visée au clic, le coup part 0,13 s après (0,3 s au plus) et le serveur juge la place à
   la réception : impact joué puis refusé à 100 studs/s (pas à 32 ni à 70 dans ces essais).
3. **Arrivée en courant.** Trop loin au clic, contre la vitre à l'impact : le geste passait dans le vide, sans coup envoyé.
4. **Barre de PV.** Elle attendait l'aller-retour du serveur (0,5 s de plus à 250 ms).

## Fait

- Débit : les coups arrivés trop tôt attendent leur tour (2 au plus, `SmoothDebt`) au lieu d'être perdus ; 5 par seconde et
  plafond des portes inchangés. Après un paquet retenu, un coup peut compter jusqu'à 0,4 s plus tard ; la barre le montre avant.
- Portée : places du joueur gardées 0,8 s par le serveur (`RewindSeconds`) ; coup reçu trop loin gardé 0,25 s au plus
  (`HoldSeconds`), puis tous les contrôles refaits. Zone safe, capture, mort, outil en main : jugés comme avant.
- Client : cible cherchée à l'impact si rien au clic ; barre de PV baissée à l'impact, soldée par les PV du serveur, coup jamais
  compté rendu après 1 s, jamais 0 d'avance.

Ces valeurs sont des V0 (`Config/Balance.Hit.Smooth`, `Net/Definitions`).

## Non prouvé

- Le `RateLimit` vu dans le Play du 18/12 : son journal n'a pas été retrouvé ; la cause 1 donne ce même refus, sans preuve que
  ce soit ce cas-là.
- La place du joueur en retard de 0,05 s sur le coup est une hypothèse du banc, pas une mesure en jeu.

## Limites

- Tricheur : 60 envois par seconde pendant 7 s donnent 36 coups, comme avant. Il peut frapper une vitre près de laquelle il
  était vraiment il y a moins de 0,8 s.
- Le chiffre de dégâts flottant attend toujours le serveur.
- Deux voleurs sur la même porte : le plafond commun de 8 coups par seconde reste.

## Preuves (vérifié auto, rien joué)

- Banc vitrecoups : 150 vérifications, 0 échec (allumé, coupé, 5 mutants rouges). Vrais Net, WindowService, HitController et
  WindowController ; effets de verre remplacés par un témoin.
- 28 bancs voisins contre la base : 12 verts des deux côtés, 14 rouges à l'identique, 2 rouges différents (a08, a284) : 2 et 1
  échecs de plus net, car le refus « trop loin » s'écrit jusqu'à 0,25 s plus tard et 2 des 15 coups simultanés comptent à leur
  tour. Interrupteur coupé, a08, a284 et a16 donnent les mêmes échecs que la base. Attentes de ces bancs non modifiées.
- Typecheck : 30 / 2 des deux côtés, aucune erreur ajoutée.

## Reste

- Ligne du lanceur à ajouter à la fusion : `"vitrecoups:$REPO/tools/ironix/bancs/vitrecoups-banc/run.sh:$REPO"`.
