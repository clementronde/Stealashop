# Actions de DISCO et de METEOR SHOWER (L-1023, `EventActions`)

## Ce qui change pour le joueur (DEV seulement : `EventActions = false`, `EventActionsDev = true`)

- **DISCO** : à 10 s, 2 min et 3 min 50, une boule se place au-dessus d'une rue tirée au hasard (chaque zone ouverte à son tour, zone 7 comprise) et lâche une caisse par joueur présent. Elles restent 75 s.
- **METEOR SHOWER** : aux mêmes heures, 1 à 3 météores (1 pour 2 joueurs) tombent dans une rue. Un coup retire 1, quelle que soit l'arme : 30 coups par joueur présent, partagés. Cassé, un météore laisse une caisse à chacun de ceux qui l'ont frappé au moins 5 fois. Pas cassé en 60 s, il part.
- Une caisse par joueur et par vague, 3 vagues par lancement. Chaque caisse est de la zone de son joueur (la plus haute braquée ; étiquette « ZONE N » dès la zone 2) et ne s'ouvre qu'à un joueur de cette zone : personne ne prend celle d'un autre.
- Le reste comme une caisse de camion : maintien, objet porté, batte ; ni vigile de jour ni témoin.
- Mutation Meteor : nom affiché **LAVA** (l'Id ne change pas ; `EventMutations` reste éteint).

## Règles tenues par le serveur

- Coups : comptés après les contrôles de WindowService (outil en main, 10 studs, 5 coups par seconde).
- Arrivé après le début d'une vague (autre serveur, retour) : rien pour cette vague. Les vagues ont la même heure sur tous les serveurs : changer de serveur ne rapporte rien.
- Nuit, fin du thème, arrêt ou relance par l'admin, interrupteur coupé : tout est retiré. Pas de vague la nuit ni à moins de 45 s de la nuit ; elle n'est pas rattrapée. Joueur parti : sa caisse fermée part aussi.
- Place : la rue entre les deux magasins d'une zone, à 15 studs des façades, sol libre ; jamais en zone safe ni dans un volume de magasin.

## Choix pris (V0)

1. **« Ils libèrent une caisse » lu comme une caisse par participant**, pas une seule pour tous : sinon ceux qui aident n'ont rien. À confirmer par Clément.
2. Objet de la rareté de la caisse (`ExactRarity`, comme la Fortune Tower) : la chance ne joue que sur le poids et les mutations, aucun « ×N LUCK » montré. Sans cela, 4 caisses valaient 7,9 min de revenu à un débutant (P90 91 min). Conséquence : METEOR SHOWER (chance ×1,5) ne change pas la rareté de ses propres caisses, alors que sa bannière dit « every shelf box ».
3. Ces caisses ne comptent pas dans la série de vols (`StealStreak.NotThefts`), comme la pluie d'objets.
4. Météores et boule sans collision : ils ne bloquent et ne coincent personne.

## Économie (simulateur, `etudes/abuseaction-2312/lance.sh`, 101 parties, jeu DEV)

Valeur de 3 caisses au prix du receleur, en minutes du revenu normal du joueur ; à côté, 3 caisses volées dans un magasin de sa zone.

| Joueur | Revenu | DISCO, médiane (P90) | METEOR ×1,5, médiane (P90) | Magasin, médiane (P90) |
| --- | --- | --- | --- | --- |
| Débutant, zone 1 | 30 $/s | 2,7 min (27,9) | 3,3 min (45,4) | 2,5 min (25,7) |
| Débutant, zone 2 | 1,2K $/s | 1,2 min (16,9) | 1,5 min (23,3) | 1,0 min (13,1) |
| Zone 3 | 230K $/s | 0,2 min (2,1) | 0,2 min (3,1) | 0,1 min (1,6) |
| Zone 6 | 20T $/s | 0,0 min (0,1) | 0,0 min (0,1) | 0,0 min (0,0) |

La limite « quelques minutes » est tenue en médiane, pas au P90 en zones 1 et 2 : un objet très lourd vaut autant quand il sort d'un magasin. Exposés plutôt que vendus, ces objets n'avancent pas l'arrivée dans la zone suivante (médiane de 0 à −4,6 min : jouer l'événement prend le temps d'autre chose ; P90 de +1,3 à +12,8 min).

## Preuves

- Banc neuf `abuseaction` : 62 contrôles allumé, 4 coupé, 9 mutants attrapés (inscrit au lanceur). Vrais services de caisses, de coups et de pluie ; nuit et thème simulés.
- Voisins verts : `a188` et `petitsmonde` (pluie), `a42` et `a425` (camion, fourgon), `l791` (thèmes admin), `correctifsvol`, `nuitnettoie`, `coteobjet`. Après la dernière retouche (une annotation de type dans ItemRainService), relancés : `abuseaction`, `a188`, `petitsmonde`.
- Typecheck : 28 / 1, aucune erreur nouvelle.
- Place DEV lue en Edit : deux magasins face à face par zone, zones 1 à 7, mêmes dimensions. Aucun Play.

## Hors de ma liste

- `StoreHeistService.openRefusal` : une ligne (`EventGate`), sans effet sur les autres caisses.
- `ItemRainService.FindSpotIn` : la recherche de place de la pluie, avec une zone voulue ; la pluie garde son chemin.
- `Config/StealStreak.NotThefts` : un préfixe. Banc `coteobjet` : « Meteor Soda » devient « Lava Soda » (copie `.avant-abuseaction`).

## Pour Clément

Dossier : `ReplicatedStorage/Assets/Events` (celui du camion). Absents aujourd'hui : une boule grise de 24 studs et un rocher de 10 studs faits par le code, au DEV et en Studio seulement. Dès que le modèle est là, il est pris.

- `ENV_Event_DiscoBall` : Model, pivot au **centre** de la boule ; posé à 45 studs au-dessus de la rue.
- `ENV_Event_Meteor` : Model, pivot **en bas au centre** ; environ 10 studs de large, à frapper à la main. Le code le fait tomber en 2,5 s. Attributs `MeteorHits` et `MeteorMaxHits` posés dessus pour sa barre de vie.
- `ENV_Event_Volcano` : pas encore lu ; même dossier proposé.
- Aucun script dedans. À la casse, le météore disparaît d'un coup : l'effet de casse reste à faire.

## Téléphone

Au plus 7 objets en même temps en DISCO (1 boule, 6 caisses), 9 en METEOR SHOWER (3 météores, 6 caisses). Chute et déplacement joués par le client (`ClientMotion`), vol des caisses par le serveur comme au camion. Hors événement : une lecture d'attributs toutes les 0,5 s sur le serveur, rien sur le client.

## À regarder en jeu

Panneau admin du DEV, onglet ABUSE, ligne DISCO ou METEOR SHOWER, THIS SERVER, durée vide (6 min). Rien n'a été joué : à voir surtout la place des caisses dans chaque zone (zone 7 comprise : mêmes dimensions que les autres dans la place, lue seulement), 30 coups par joueur (trop ou pas assez), et la chute des météores.
