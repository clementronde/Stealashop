# Tapis : bouger ou sauter fait descendre, à côté du tapis (24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. Interrupteur `TreadmillMoveExit` : éteint en PROD, allumé au DEV. Coupé, tout est comme avant.

## Ce que voit le joueur
- Sur le tapis, joystick, clavier, manette ou saut : il descend à l'image suivante, dans un petit bond d'un quart de seconde, et se retrouve debout à côté, hors de l'anneau vert. La caméra le suit, rien ne le téléporte. Un petit coup de joystick suffit.
- Il sort du côté où il pousse, puis continue dans cette direction. Côté occupé (mur, meuble, joueur, autre tapis, boutique d'un autre, vide, eau) : le côté libre le plus proche, 45° par 45°. Saut sans direction : à droite du tapis.
- Joystick toujours tenu : pas repris, même si un mur le renvoie à travers son tapis. Il lâche ou fait demi-tour, puis revient : il remonte tout de suite.
- Il arrive en marchant : il a 1 s pour lâcher, sinon il redescend.
- Plus aucune Speed après la descente, bulle en cours comprise. Un boost payé garde ses crédits restants, comme avant.
- Pendant l'étape du tapis du tuto : pareil. La consigne le renvoie au tapis, le temps déjà couru compte.
- Tapis amélioré, mort, vol, tapis retiré : rien ne change.

## Comment ça marche
- **Le client** cherche la place et déplace son propre personnage (`TrainingController`, `TrainingZone.exitPoint`). Aucune animation nouvelle.
- **Le serveur** reste maître : `TrainLeave` finit la séance. Il ne déplace personne et ne prévient pas l'anti-triche : le pas de côté tient dans la marge normale d'un joueur.
- **Pas de boucle** : après une descente, le serveur ne reprend le joueur que quand son client le redemande. Ce signal est `TrainTap`, déjà existant et sans effet hors séance : aucun remote ajouté. Le serveur vérifie ensuite la zone et le propriétaire comme toujours.
- **Descente demandée par le tuto** (`V7S.WalkOff`) : même pas de côté, grâce à un attribut du joueur, `TreadmillLeaves`, qui compte ces descentes. Le fichier du tuto n'est pas touché.
- **Réseau lent** : le serveur ne replace plus un joueur déjà bien placé par son client ; ce placement en retard ramenait sur le tapis un joueur déjà parti.

## V0 (`Config/Training.Treadmill.MoveExit`)
- 1 s pour lâcher (comme le tuto), 1 stud de marge hors de la zone, passage en 0,25 s, bond de 1,5 stud.
- En poussant vers l'avant, il passe par-dessus la console, et au travers des plus hautes : c'est le côté demandé, et il est libre devant.
- Aucune place autour de lui : il descend sur place, sans gain. Impossible aujourd'hui dans le hub.

## Vérifié
- **Place DEV, lecture seule** : la même recherche avec les 31 modèles de tapis, sur les 6 parcelles et dans 8 directions. Les 1 488 essais finissent du côté poussé.
- **Banc neuf `sortietapis`** : vrais contrôleur, service, géométrie et anti-triche, dans deux mondes séparés par 50 ou 300 ms.
  - Entrées : cinq, dans huit directions, boutique tournée de 0, 45 et 90°.
  - Tapis : six tailles, et les trois règles de zone.
  - Obstacles : quatorze, puis entouré de tous côtés.
  - Joystick tenu 25 s, caméra qui tourne, demandes en triple et en retard, tricheur, vraie `V7S.WalkOff`, mort, 3 images par seconde.
- **Coupé** : 63 286 images du même parcours comparées au commit de base, aucun écart (`BASE=7069940f`).
- **`sortietapismut`** : 25 mutants, un par règle, tous rouges.
- Typecheck : 28 et 1, comme avant.
- Bancs voisins : 14 SUCCES dans `.lancements-bancs/20261224-181527-15fc67e2` (`sortietapis`, `sortietapismut`, `tutosaut`, `tutov4`, `tapisneufs`, `bullegardee`, `bullegratuite`, `bulleseule`, `zone7prep`, `l825`, `a115`, `a180`, `a200`, `a454`). Gardés de mes lancements arrêtés, même code : 14 autres SUCCES (`a41-main`, `a65-sign`, `bullerythme`, `l608`, `tapisrythme`, `tapisscatter`, `tapissoncalme`, `a17-shelf`, `a600`, `ease`, `invisible`, `l843ferme`, `nuitmaison`, `tutonight`)

## Bancs à jouer sur l'ensemble fusionné
Pas joués ici, ou coupés cet après-midi par la charge du PC (`DELAI`, `INCOMPLET` : ni échec ni succès). Tous chargent au moins un de mes fichiers.
- **Tapis, bulles et tuto** : `a36 a205 a311 l806 l807 bulle1 bulle7 bullespayantes alerttapis treadmillgoal tierbtn tutov5 tutov7 tutocourt2212 dixminutes antitriche2212 menage2212`
- **Le reste** : `bugs1012 rouevraie t677 couloir serverluckstairs j2j7 playtime7 ragdollcap rondefluide a33 a47 a52 a50 a83 a97 a162 a166 a252 a232 a245 a250 f70c3 a294 a297 a277 a420 a426 a478 a489 a511 a596 a518 reglages storespeed argent253 promesses freegift firstheist l804 l788 l795 l821 indextool ragdollstate inventairestate questretry achats1312 l6record l6catalogue giftzone stowsave achatsdecisions robuxcrate hotbar l860 l828 carrynotlost l842 l881 l884 recicones sleepguards correctifs1412 sprintdepart l894 clement1412 likes vitrepnj recompenses1412 boutique1412 l911 indexf2r l467offres l467level giftvan hud1612 volsimple zonelight rewardsready t578 protocole1612 rewards1612 likesbot offlinex2 p1eco p1boutique p1divers ref1712preroll preroll1712 tenuinfos rewardsfill catalogue950 vigilevitre pc1712achatst761 cadeau gracefilm vigileretour nuitnettoie robuxweek streakdef coteobjet offres984 retour2212 vigiles2212 caisse5 caisse5voisins bandeau2212 bouclierachat topitems2212 correctifsvol revenge2212 correctifsargent vedette quetesplus argentmanque`

À 300 ms, une seconde déjà courue peut encore être payée pendant que la demande voyage : elle s'affiche juste après la descente. Rien ne s'ajoute ensuite.

## Textes « JUMP »
`TutoNoJump` les retire déjà au DEV, pendant et après le tuto. En PROD, l'allumer en même temps que `TreadmillMoveExit` : sans lui, « JUMP TO GET OFF THE TREADMILL » resterait à l'écran.

## Risque
Au tuto, un débutant qui garde le joystick poussé sur le tapis descend au bout d'une seconde, puis doit revenir. Avant, il restait en course sans le savoir. À regarder en premier au téléphone.

## À jouer (Cantin, DEV, 3 min, au téléphone puis au clavier)
- **Préparer** : `TreadmillMoveExit` est allumé au DEV. Aller à son tapis.
- **Faire** : monter, attendre 3 s, pousser à droite ; revenir ; pousser vers la boutique ; revenir ; sauter ; puis monter sans lâcher le joystick. Refaire l'étape du tapis sur un compte neuf.
- **Observer** : dehors à chaque fois, la Speed ne monte plus, il remonte en revenant.
- **Problème si** : la caméra saute, il reste sur l'anneau vert, il remonte tout seul, ou le tuto ne lui dit pas de revenir.
