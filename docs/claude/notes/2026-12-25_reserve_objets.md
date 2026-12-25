# Réutiliser les objets temporaires (object pooling), 25/12

**En bref.** Une petite réserve d'objets réutilisés vaut la peine pour les impacts sur la vitre, les chiffres de dégâts et les gains du tapis. Pas pour tout le jeu. Le plus gros coût d'un coup sur la vitre est sans doute ailleurs : `GeometryService:FragmentAsync`, à mesurer d'abord sur un vrai téléphone.

**Méthode.** Lecture seule. Analyse faite sur une copie du code vieille de 13 jours, puis fichiers principaux revus sur `origin/main` le 25/12 au soir : ces objets y sont toujours créés puis détruits à chaque usage (`ShatterController`, `DamageNumberController`, `GainController`, `MarkerSounds`). Les cadences et les gains sont estimés, aucun profil n'a été fait.

## Où créer une réserve, par gain attendu au téléphone
Pire cas supposé : 6 joueurs, 5 coups par seconde chacun, au même endroit.

| N° | Quoi | Où | Cadence estimée | Gain | Piège |
|---|---|---|---|---|---|
| 1 | Paillettes, nuage, éclair d'un coup | `ShatterController` | 180 objets/s | Fort | tween de la lumière |
| 2 | Chiffres de dégâts | `DamageNumberController` | 150/s, 16 visibles | Fort | fondu, échelle, décalage |
| 3 | Cubes de verre | `ShatterController` | 60 à 150/s | Moyen à fort | transparence, taille |
| 4 | « +X » du tapis | `GainController` | 6 à 20/s | Moyen à fort | une connexion ajoutée à chaque usage |
| 5 | Sons de vitre | `ShatterController` | 60/s | Moyen | `Ended`, hauteur |

À laisser : éclats de casse, billets, particules d'UI, pluies d'événement, colis, objets portés, vigiles (rares, ou trop d'état). Déjà réutilisés : contours, chevrons, cônes des vigiles, cartes d'inventaire, passants.

## Règles
- Un seul petit module (`Take`, `Give`, remise à zéro), derrière un interrupteur ; coupé, l'objet est détruit comme aujourd'hui.
- Un numéro par prise : un minuteur en retard ne doit jamais reprendre un objet déjà resservi.
- Retirer `Debris` sur ces objets, sinon il détruit un objet resservi.
- Ordre le plus sûr : cubes de verre (60 au plus), particules et éclair (24 par sorte), chiffres de dégâts (16).
- Encore plus simple, à faire d'abord : garder en mémoire la recherche du son et du modèle, refaite à chaque coup.

## Avant de coder
MicroProfiler sur un vrai téléphone, 6 joueurs sur une vitre. Si `FragmentAsync` domine, l'alléger d'abord. Ensuite, comparer interrupteur allumé et coupé.
