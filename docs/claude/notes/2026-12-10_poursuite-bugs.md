# Poursuite du vigile : bugs vus le 10/12 (vidéo de Cantin + journaux du Play)

Pour Cantin, et à donner tel quel à une autre IA pour un deuxième avis.

## Le jeu en deux lignes
Steal a Shop (Roblox, Luau, serveur autoritaire) : on casse la vitrine d'un magasin PNJ, on ouvre un colis, on prend l'objet et on fuit vers la zone safe ; un vigile (PNJ serveur, Humanoid, PathfindingService) poursuit le porteur et l'attrape au contact (projection en ragdoll, l'objet tombe ou revole sur son rayon).

## Constat principal : le DEV n'est pas la poursuite qui sortira
- En DEV, **36 interrupteurs** de poursuite et de vigile sont allumés en même temps (`…Dev = true` dans `src/shared/Config/Features.luau`) : loi V3, interception par « fantôme », rampe, contact élargi, freinage, regard corrigé, rondes, retour lissé, signes, décollage, arrêt à la sortie, recherche, capture en magasin, projection V2, poursuite jusqu'à la ligne de la zone safe…
- En PROD, à la sortie (branche `sortie/lot1-v2`), seuls `ChaseOnTake`, `GuardConeEdgeFix` et `ChaseRamp` (sans effet sans `ChaseV3`) sont allumés : **la PROD garde la poursuite d'avant ces essais**.
- Le Play du 10/12 a été joué avec un profil d'admin à **87,4 milliards de Speed** : la loi de la poursuite suit la vitesse du joueur, d'où un vigile à 75 à 139 studs/s (vitesse de zone 41,6). Ce n'est pas la condition d'un vrai joueur.

## Bugs relevés dans les journaux (DEV, zone 2, `STORE_Z2_NavireSud`)
1. **Demi-tours sans raison** : l'interception par « fantôme » (`ChaseIntercept`, `ChaseCloseIntercept`) s'engage et se lâche plusieurs fois par poursuite (« fantôme ENGAGÉ … écart de cap 53° à 90° », puis « LÂCHÉ ») ; le vigile court alors vers un point d'interception à 45° à 57° du joueur, puis revient : à l'écran, ce sont des changements de cap brusques.
2. **Vigile qui « se téléporte » après une capture** : quand le joueur reprend l'objet tombé, le même vigile repart aussitôt (« change de cible ») à **92 puis 139 studs/s** (rattrapage selon l'écart, avec la vitesse du joueur à 75,5) : il traverse l'écran en un instant.
3. **Retour à la réserve impossible** : après chaque capture, « pas de chemin jusqu'à la réserve (passage fermé), il s'arrête devant la porte », puis « s'efface en 0,6 s (retour trop long) » et réapparaît dans le magasin : vu du joueur, il disparaît et se téléporte. Cause probable : le rideau baissé après le vol ferme le passage que le pathfinding cherche.
4. **Projection à l'envers** : « direction = élan du porteur, écart de 162° avec du vigile vers le joueur » : le joueur est projeté vers le vigile ou derrière lui.
5. **Vitesse au contact** : 75,5 studs/s au choc pour une vitesse de zone de 41,6 (rapport 1,81) : la projection part à 225 studs/s (plafond).

## Ce qui marche
Le regard corrigé, la courbe du ragdoll (arrêt à 95 à 100 studs), l'objet qui revole sur son rayon à la 3e capture, le chemin calculé sans blocage (« bloqué 0,5 s, recalculs 13, ratés 0 »).

## Pistes
- **Pour la sortie** : jouer la poursuite telle qu'elle partira en PROD (mode « V1 candidate », test T-615) avec un profil à la Speed normale de la zone ; si elle convient, c'est elle qui sort.
- **Après la sortie, en DEV** : réduire l'empilement. Repartir d'une loi simple (cap vers la position reçue du joueur, chemin autour des rayons, vitesse = vitesse du joueur × facteur, plafonnée par zone), puis rajouter une couche à la fois, chacune jouée avant la suivante. Corriger d'abord les bugs 2 à 4, qui ne dépendent pas de la loi.
- **Question pour un deuxième avis** : vaut-il mieux une interception explicite (« fantôme ») ou simplement viser la position du joueur un peu en avance, bornée, sans changement brusque de cible ?
