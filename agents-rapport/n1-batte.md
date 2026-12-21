# Lot N1, coups de batte entre joueurs (Cantin 21/12)

**Statut : codé, vérifié auto, ÉTEINT** (`BatServerRewind = false`, `BatServerRewindDev = false`). Rien poussé.

## Cause (par le calcul et le banc, pas mesurée en jeu)
Quand le coup arrive, le serveur tient le frappeur en retard sur lui-même et la cible déjà plus loin que l'image frappée. Deux joueurs qui courent à 60 studs/s, vus à 5 studs l'un de l'autre, sont à environ 31 studs sur le serveur (ping 100 ms) : hors des 13 studs au plus de `BatReachV2`. Joueurs arrêtés : aucun écart.

## Ce qui est codé (interrupteur allumé)
- `Services/PvP/BatRewind` : places relevées par le serveur à chaque Heartbeat ; cible jugée là où le frappeur la voyait (ping + 0,12 s, 0,4 s au plus), frappeur avancé de 0,22 s d'après le chemin que le serveur l'a vu faire ; portée 7, cône et mur sur cette scène, sans la marge de `BatReachV2`.
- Règles du lot 4, zone safe, boutique, bouclier, objet porté : toujours sur la place présente. Bot inchangé.
- Client : `SwingBat` reste sans argument ; le son du coup part tout de suite chez le frappeur, une seule fois. Il peut sonner sur une cible que le serveur protège.
- Recharge : la gigue ne fait plus refuser un coup honnête (40 sur 40 avec 0,2 s de gigue), cadence moyenne toujours 1 par 0,8 s.

## Mesure (banc `batrewind`, réseau simulé, 45 à 140 studs/s, ping 0 à 250 ms)
| Joueurs en course | Avant | Après | Après, autres tirages |
| --- | --- | --- | --- |
| Vus touchés, refusés | 85 % | 23 % | 19 % |
| Vus ratés (plus de 8 studs), comptés | 6,5 % | 23 % | 22 % |
| Distance du frappeur à l'écran de la victime | 13 studs | 50 studs | 50 studs |

`WindowSeconds` a été réglé sur les premiers tirages (0,05 : 9 % / 31 % ; 0,035 : 15 % / 27 % ; 0,02 : 27 % / 21 % ; 0 : 39 % / 15 % ; retenu 0,025) ; la dernière colonne est une série non utilisée pour le réglage.

Hypothèses du banc : tampons de 0,12 à 0,32 s (montée) et 0,07 à 0,17 s (affichage), autour d'une seule mesure en Studio du 24/11 (0,34 s en tout). Les pourcentages dépendent de ces tampons : en vrai réseau, ils peuvent être différents.

## Pourquoi c'est éteint
Un des deux défauts baisse beaucoup, l'autre est multiplié par 3,5, et la victime se fait frapper de loin sur son écran, le reproche déjà fait au vigile (« attrape de hyper loin »). Ce n'est pas nettement meilleur des deux côtés.

## Question pour Cantin
Favoriser le frappeur (allumer) ou la victime (laisser éteint) ? Recommandation : essai à deux en DEV avec `BatServerRewindDev`, avant toute PROD. Un entre-deux possible, pas codé : plafonner le rattrapage en studs.

## V0
Retour 0,4 s au plus ; fenêtre ± 0,025 s ; saut de téléportation 10 studs + 1,5 × la marche ; avance de recharge tolérée 0,25 s ; valeurs dans `Config/Bat.Rewind`.

## Preuves (commit d8967edb)
- Banc `batrewind` (inscrit) : 61 vérifications, 0 échec ; 2 passes allumées, 1 coupée, 6 mutants rouges (retour, avance, borne, saut, cadence, son). Client menteur : ping gonflé, vitesse déclarée, téléportation, coups en rafale, rien de gagné au-delà du retour de 0,4 s.
- Voisins : `pvp2112`, `a503`, `a146` verts ; `l605` (1 échec), `a159` (12), `l800` (6), `tutodefend` (3) rouges à l'identique sur la base 26766c77.
- Typecheck A/B : 30 / 2 des deux côtés, aucune erreur nouvelle.

## Reste
La réponse de Cantin ; si allumé, un essai à deux joueurs réels (les tampons du banc sont supposés). Réglage : `UpSeconds`, `ViewSeconds`, `WindowSeconds`.
