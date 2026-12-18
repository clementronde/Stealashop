# L-953 · Arrivée du colis et placement partagé · 18 décembre

## Remise à Ironix

Importer uniquement Rendu.luau à la place du Rendu de ShelfOpen/V29. L’ancienne source dans le DEV en Edit correspondait au fichier de main avant ce changement. Le candidat conserve les signatures de pick, play et timeline. Aucun changement de durée, du tirage, du kit arcade, de la taille finale ou du calendrier des contacts. Le banc Chute.luau se lance hors Studio à côté de Rendu et de la PartitionArcade inchangée. Pour revenir en arrière, reprendre le Rendu du lot 61d9d632.

Le pied descend de 1,28 stud, avec une vitesse nulle au départ et à 0,32 s. Le petit rebond de 0,035 stud est terminé à 0,414 s, au début du pivot du couvercle. Pas de rebond en mouvement réduit. La visée suit la chute seule. La caméra conserve son mouvement de cadrage du couvercle. Les fondus de 0,35 s restent à la charge de FilmEaseWalls.

## Spectateurs

Oui à la même origine au sol, à la même orientation et au même temps du film en 3D. Conserver la caméra, le HUD et les occultations propres à chaque joueur. Ne pas dévoiler le résultat ni déclencher la casse avant 2,64 s. Le témoin doit voir le gain au même endroit que l’ouvreur à la révélation, sans recevoir ses commandes de crochetage. La pose du colis avant révélation peut être répliquée sans transmettre le gagnant.

Accord de direction pour RevealFilmBase si le serveur ne peut pas fournir directement une pose commune. Ce point remplace la réserve sur un nouveau Remote pour cette seule synchronisation. Une proposition finie, bornée et validée une seule fois par ouverture active de cet ouvreur. Contrôler boutique, proximité, plancher, orientation et temps côté serveur. Corriger ou rejeter les valeurs impossibles. Diffuser la pose canonique à tous, ouvreur inclus. En cas de retard ou d’absence, garder le repli serveur commun. Éviter tout recalage tardif après le début des contacts. Aucune autorité client sur les dégâts, la récompense ou le tirage.

## Observations

- DEV 131580149465482 ouvert en Edit, version indiquée 2750. V29-QTE, Z4, conservation des rayons et FilmEaseWalls présents. Aucune écriture dans la place. Rendu de départ comparé à main. Contrôle commun L-953 encore INCOMPLET sans fiche.
- Copie locale isolée de la carte, sans services de profil, modules de rendu et de casse issus du DEV, options reproduites pour le test. 246 chronologies et 60 trajectoires. Prise avec quatre confirmations simulées, coffre à 132 %, film de 4,003 s, quatre silhouettes puis tonneau. Pas de test réseau ni de saisie complète dans cette prise. Le mix Studio a été enregistré et écouté. Les sept sons chargent. Le contact ne comporte pas de coup dédié à 0,32 s et le couvercle masque le premier tic à 0,68 s. Kit conservé.
- Réserve visible à froid dans la lecture directe de Rendu hors hôte. Sur les quatre premières poses à 15 i/s le décor est seul, puis plusieurs silhouettes manquent. La lecture après Pick est complète. Réutiliser le parcours du premier tirage après connexion, notamment au tutoriel sans Pick, pour distinguer cette limite du banc d’un défaut du jeu. Ne pas lancer le chrono sur des modèles encore indisponibles.
- Mammoth Mart et RexCo. Données de 30 maillages du DEV utilisées uniquement en mémoire dans la copie. Brèche latérale sous impact local de 13 studs puis destruction totale forcée. Rôles ouvreur et témoin joués successivement. Modèle observateur absent à 2,63 s puis présent à 2,64 s. Débris sur la route, fumée et ouvrier visibles. 8 puis 634 pièces à transparence modifiée sur RexCo, 12 puis 721 sur Mammoth Mart. Aucun écart de transparence restant à 5 s de réparation. La denture visible en hauteur dans le plan reculé de Mammoth Mart appartient au RexCo opposé. Aucun essai à deux clients simultanés. La coïncidence de la pose reste à vérifier après raccord.
