# Lot 3 : objets portés (Cantin 21/12)

Base d2e9d180. Statut : Codé · Vérifié auto (bancs, détail plus bas) · rien joué.

## 1. Transparence obligatoire : `CarryFadeForAll` / `…Dev` = true (allumé)
- Avant : seul le porteur voyait son gros objet translucide ; l'objet tenu en main était plein pour tous.
- Maintenant : un objet porté sur la tête (vol compris) ou tenu en main, d'échelle ×4 ou plus (`Weight.CarryFadeFromScale`,
  environ 90 kg), a 0,55 de transparence (`Weight.CarryFade`) chez tous les joueurs. Petit objet, objet au sol, objet exposé : pleins.
- Local à chaque client (`CarryController`), aucun travail par image. Un effet qui cache l'objet passe devant, le fondu revient après.

## 2. Option des réglages : `SettingsOthersRemoved` / `…Dev` = false (ÉTEINT, question à Cantin)
- **Constat** : aucune rangée ne montre ou cache les objets des autres. Les 11 rangées de `UI_Settings` ont été lues dans la place
  DEV ; la seule qui parle des autres est `OthersFxRow`, « OTHERS' TRAILS / Trails of other players », et elle marche : elle coupe
  les trails des autres. La phrase « elle ne fait plus rien » du brief est donc fausse pour elle.
- Codé quand même, éteint : allumé, le code cache la rangée et ignore l'ancienne valeur du profil (gardée, trails toujours montrés).
- **Question** : est-ce bien « OTHERS' TRAILS » qu'il faut retirer ? Oui : passer les deux lignes à true.

## 3. Vitesse et saut selon le poids : `CarryWeightPhysics` / `…Dev` = false (ÉTEINT, valeurs à valider)
`Config/Weight.CarryPhysics` : ×1 jusqu'à 5 kg, ×0,6 en vitesse et ×0,5 en hauteur de saut à 50 000 kg et plus (V0), courbe lissée.

| Poids | Vitesse | Saut |
| --- | --- | --- |
| 5 kg | ×1 | ×1 |
| 10 kg | ×0,99 | ×0,99 |
| 100 kg | ×0,90 | ×0,88 |
| 500 kg | ×0,80 | ×0,75 |
| 10 000 kg | ×0,63 | ×0,54 |
| 50 000 kg et plus | ×0,60 | ×0,50 |

S'ajoute au ×0,9 du portage. Plancher de poursuite (V0, `ChaseFloor = 1`) : dans le couloir, le poids ne fait jamais passer un
porteur sous la base du vigile de la zone (`Zones.PanelCarrySpeed`). Terrain perdu sur tout le retour, joueur juste au panneau :

| Zone | Base du vigile (studs/s) | Retour (studs) | Sans plancher, 500 kg | Sans plancher, 50 000 kg | Avec plancher |
| --- | --- | --- | --- | --- | --- |
| 1 | 40,3 | 47 | 12 | 31 | 0 |
| 2 | 55,4 | 97 | 24 | 65 | 0 |
| 3 | 70,5 | 162 | 40 | 108 | 0 |
| 4 | 85,6 | 242 | 60 | 161 | 0 |
| 5 | 100,8 | 331 | 83 | 221 | 0 |
| 6 | 124,6 | 442 | 110 | 295 | 0 |

- Conséquence du plancher : un joueur juste au panneau ne sent le poids que sur le saut, en zone safe et dans les magasins ; le
  ralentissement dans le couloir se sent d'autant plus qu'il est au-dessus du panneau.
- Objet volé à un joueur : vitesse fixe × le même facteur, sans plancher (44,8 → 26,9 studs/s à 50 000 kg) : la victime rattrape
  bien plus facilement. À trancher par Cantin avec les valeurs.
- Antitriche : lit `Humanoid.WalkSpeed`, donc la vitesse réduite ; code non touché. Tuto : code non touché.
- Objet seulement tenu en main (sorti de l'inventaire) : pas ralenti (V0).

## Preuves
- Banc neuf `portes` (`tools/ironix/bancs/portes-banc`, inscrit au lanceur) : vrais CarryService, StatsService, CarryController,
  SettingsController et SettingsService ; passe allumée, passe coupée (comme avant), 6 mutants qui rougissent.
- Objet porté hors du personnage (`CarryVisualOutside`, `Workspace/CarryVisuals/<UserId>`) : le fondu suit le tag `CarriedItem`, où que
  soit le modèle ; le banc couvre le sien et celui d'un autre, hors du personnage (`CarryVisualFind`) et dedans.
- Voisins verts : perf3, a203, a220, a426, storespeed, ease, couloir, reglages, hotbar, invisible, l755, carrynotlost, l795,
  mobileperf, a491. Sans vérification (désactivés) : a17-carry, a41-carry.
- Rouges à l'identique sur la base d2e9d180 : a312 (2), grosobjets (8, `HugeGrabNearFoot` attendu à false), a41-anim (le faux
  arbre du banc n'a pas `CarryVisualFind`).
- Typecheck A/B : 30 / 2 des deux côtés, aucune différence.
- Pas couvert par un banc : le rendu réel de la transparence, la réplication du saut en jeu, l'effet du poids en zone safe et en
  magasin (branche sans plancher de `StatsService.Refresh`).
