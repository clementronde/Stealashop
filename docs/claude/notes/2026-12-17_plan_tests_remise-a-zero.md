# Plan des tests après la remise à zéro du 17/12 (classement lu par le site RoundStone)

Décision permanente de Cantin du 17/12 tard. Cette note remplace, pour le site, le plan du 16/12 (`2026-12-16_plan_tests_dev_prod.md`) et le tri du 15/12 : le collecteur `tools/clement/roundstone/collect.py` lit la note « plan_tests » la plus récente ; une fiche absente d'ici retomberait sur le tri du 15/12. Chaque fiche active de la liaison y figure : colonne « Classe » = À jouer (le site la compte comme à jouer) ; colonne « Séance » = à qui elle est.

| T- | Sujet | Classe | Preuve ou raison | Conditionne la PROD ? | Séance |
|---|---|---|---|---|---|
| T-761 | Achats de la boutique Robux | À jouer | Achats et monétisation : risque critique non démontré par un banc | Oui | Cantin |
| T-644 | Boosts de chance achetés repris après arrêt et reconnexion | À jouer | Achats et monétisation : risque critique non démontré par un banc | Oui | Cantin |
| T-884 | Offres Robux en jeu | À jouer | Achats et monétisation : risque critique non démontré par un banc | Oui | Cantin |
| T-868 | Pub récompensée du tapis et pub de chargement | À jouer | Achats et monétisation : risque critique non démontré par un banc | Oui | Cantin |
| T-376 | Jeu TEST traité comme le DEV, achats coupés | À jouer | Achats et monétisation : risque critique non démontré par un banc | Oui | Cantin |
| T-863 | Récompenses versées une fois, au bon montant, gardées | À jouer | Récompenses : risque critique non démontré par un banc | Oui | Cantin |
| T-798 | Free Gift avec le vrai groupe Roblox | À jouer | Récompenses : risque critique non démontré par un banc | Oui | Cantin |
| T-636 | Arrêt du serveur et reconnexion | À jouer | Sauvegardes et données : risque critique non démontré par un banc | Oui | Cantin |
| T-792 | Ancien profil et achats déjà faits | À jouer | Sauvegardes et données : risque critique non démontré par un banc | Oui | Cantin |
| T-878 | Boîte aux lettres anonymisée | À jouer | Sauvegardes et données : risque critique non démontré par un banc | Oui | Cantin |
| T-649 | Vol entre deux joueurs, de la porte au dépôt, puis reconnexion | À jouer | Transactions et économie critique : risque critique non démontré par un banc | Oui | Cantin |
| T-794 | Inventaire plein et colis d'événements | À jouer | Transactions et économie critique : risque critique non démontré par un banc | Oui | Cantin |
| T-476 | Objets de sa boutique déplacés, puis reconnexion | À jouer | Transactions et économie critique : risque critique non démontré par un banc | Oui | Cantin |
| T-857 | Tuto d'un compte neuf jusqu'au bout | À jouer | Sécurité et fonctionnement indispensable : risque critique non démontré par un banc | Oui | Cantin |
| T-901 | Capture ou mort pendant le film d'ouverture | À jouer | Sécurité et fonctionnement indispensable : risque critique non démontré par un banc | Oui | Cantin |
| T-765 | Panneau admin | À jouer | Sécurité et fonctionnement indispensable : risque critique non démontré par un banc | Oui | Cantin |
| T-506 | Gel du serveur de 5 à 7 s à la tombée de la nuit | À jouer | Sécurité et fonctionnement indispensable : risque critique non démontré par un banc | Oui | Cantin |
| T-733 | Manette, console et VR | À jouer | Sécurité et fonctionnement indispensable : risque critique non démontré par un banc | Oui | Cantin |
| T-384 | Colis, poids et mutations | À jouer | Validation artistique de Clément | Non | Clément |
| T-521 | Gros objets, rendu seulement | À jouer | Validation artistique de Clément | Non | Clément |
| T-494 | Colis « ZONE N » du camion et du fourgon | À jouer | Validation artistique de Clément | Non | Clément |
| T-708 | Mur NEW ZONE | À jouer | Validation artistique de Clément | Non | Clément |
| T-322 | Statue du n° 1 | À jouer | Validation artistique de Clément | Non | Clément |
| T-355 | Feux d'artifice de la fuite | À jouer | Validation artistique de Clément | Non | Clément |
| T-763 | Défense de la boutique | À jouer | Validation artistique de Clément | Non | Clément |
| T-447 | Coups du perso, pas entre joueurs | À jouer | Validation artistique de Clément | Non | Clément |
| T-481 | `Collect` | À jouer | Validation artistique de Clément | Non | Clément |
| T-503 | Objet tenu pris par le bas | À jouer | Validation artistique de Clément | Non | Clément |
| T-528 | - T-528 | À jouer | Validation artistique de Clément | Non | Clément |
| T-529 | - T-529 | À jouer | Validation artistique de Clément | Non | Clément |
| T-536 | - T-536 | À jouer | Validation artistique de Clément | Non | Clément |
| T-632 | Objet de l'inventaire tenu en main, redressé | À jouer | Validation artistique de Clément | Non | Clément |
| T-681 | Nouvelles armes en main | À jouer | Validation artistique de Clément | Non | Clément |
| T-252 | Foule du braquage | À jouer | Validation artistique de Clément | Non | Clément |
| T-537 | - T-537 | À jouer | Validation artistique de Clément | Non | Clément |
| T-667 | - T-667 | À jouer | Validation artistique de Clément | Non | Clément |
| T-680 | - T-680 | À jouer | Validation artistique de Clément | Non | Clément |
| T-682 | - T-682 | À jouer | Validation artistique de Clément | Non | Clément |
| T-707 | Cri du pirate à la casse | À jouer | Validation artistique de Clément | Non | Clément |
| T-469 | Étiquette « ZONE N » | À jouer | Validation artistique de Clément | Non | Clément |
| T-505 | Taille selon le poids, variante A | À jouer | Validation artistique de Clément | Non | Clément |
| T-668 | - T-668 | À jouer | Validation artistique de Clément | Non | Clément |
| T-034 | Écrans et boutons d'au moins 44 px de haut | À jouer | Validation artistique de Clément | Non | Clément |
| T-261 | Survol et clic d'Equip dans les boutiques d'armes et d'auras | À jouer | Validation artistique de Clément | Non | Clément |
| T-291 | Textes en anglais | À jouer | Validation artistique de Clément | Non | Clément |
| T-299 | Annonce et panneaux des boutiques | À jouer | Validation artistique de Clément | Non | Clément |
| T-346 | Inventaire | À jouer | Validation artistique de Clément | Non | Clément |
| T-372 | Une fenêtre ouverte cache le reste de l'UI | À jouer | Validation artistique de Clément | Non | Clément |
| T-387 | Billets qui volent au compteur | À jouer | Validation artistique de Clément | Non | Clément |
| T-417 | Gerbes au clic | À jouer | Validation artistique de Clément | Non | Clément |
| T-427 | Images des offres | À jouer | Validation artistique de Clément | Non | Clément |
| T-429 | Boutons | À jouer | Validation artistique de Clément | Non | Clément |
| T-430 | Repasse de l'UI | À jouer | Validation artistique de Clément | Non | Clément |
| T-489 | Arbre d'améliorations sur téléphone | À jouer | Validation artistique de Clément | Non | Clément |
| T-491 | HUD et roue | À jouer | Validation artistique de Clément | Non | Clément |
| T-662 | - T-662 | À jouer | Validation artistique de Clément | Non | Clément |
| T-670 | Arbre de compétences sur téléphone | À jouer | Validation artistique de Clément | Non | Clément |
| T-717 | Dans le DEV, avec `Trails21Dev` allumé, ouvrir la boutique, onglet des trails. C | À jouer | Validation artistique de Clément | Non | Clément |
| T-775 | - T-775 · Écran de chargement C | À jouer | Validation artistique de Clément | Non | Clément |
| T-111 | Boutique en carré de 48 × 48 avec fond minimum | À jouer | Validation artistique de Clément | Non | Clément |
| T-283 | Construction de la boutique « en mode Lego » | À jouer | Validation artistique de Clément | Non | Clément |
| T-314 | Taille des objets exposés | À jouer | Validation artistique de Clément | Non | Clément |
| T-318 | Places de l'étage | À jouer | Validation artistique de Clément | Non | Clément |
| T-331 | Latence des plaques | À jouer | Validation artistique de Clément | Non | Clément |
| T-332 | Vitre de la porte de la boutique | À jouer | Validation artistique de Clément | Non | Clément |
| T-363 | Socle devant la boutique | À jouer | Validation artistique de Clément | Non | Clément |
| T-375 | Minimum de taille par rareté partout | À jouer | Validation artistique de Clément | Non | Clément |
| T-399 | Tapis Gold v3 et panneau du tapis | À jouer | Validation artistique de Clément | Non | Clément |
| T-418 | Boucles v2 des objets exposés | À jouer | Validation artistique de Clément | Non | Clément |
| T-456 | Sol et murs de la boutique sans scintillement | À jouer | Validation artistique de Clément | Non | Clément |
| T-462 | Mutations sur les objets texturés | À jouer | Validation artistique de Clément | Non | Clément |
| T-463 | Pose sur un présentoir | À jouer | Validation artistique de Clément | Non | Clément |
| T-496 | Tapis Casino | À jouer | Validation artistique de Clément | Non | Clément |
| T-515 | Panneau devant les boutiques des joueurs | À jouer | Validation artistique de Clément | Non | Clément |
| T-561 | Panneaux d'amélioration | À jouer | Validation artistique de Clément | Non | Clément |
| T-562 | Tapis tenu | À jouer | Validation artistique de Clément | Non | Clément |
| T-564 | Best item en noir | À jouer | Validation artistique de Clément | Non | Clément |
| T-621 | Objets pirates de la zone 2 | À jouer | Validation artistique de Clément | Non | Clément |
| T-633 | Badge de l'antivol | À jouer | Validation artistique de Clément | Non | Clément |
| T-665 | Échelle de l'étage de la boutique | À jouer | Validation artistique de Clément | Non | Clément |
| T-704 | Zones 3, 4 et 6 dans le DEV | À jouer | Validation artistique de Clément | Non | Clément |
| T-718 | Zone 5, l'Espace, dans le DEV | À jouer | Validation artistique de Clément | Non | Clément |
| T-295 | Hub en jardin | À jouer | Validation artistique de Clément | Non | Clément |
| T-325 | Contours « façon BD » dans le hub | À jouer | Validation artistique de Clément | Non | Clément |
| T-337 | Hub, zones au sol et classements | À jouer | Validation artistique de Clément | Non | Clément |
| T-390 | La nuit en DEV | À jouer | Validation artistique de Clément | Non | Clément |
| T-523 | Ombres coupées | À jouer | Validation artistique de Clément | Non | Clément |
| T-625 | Nouvel éclairage de jour « Adapte » | À jouer | Validation artistique de Clément | Non | Clément |
| T-640 | Zones 2 et 3 retouchées | À jouer | Validation artistique de Clément | Non | Clément |
| T-663 | Murs invisibles des bords | À jouer | Validation artistique de Clément | Non | Clément |
| T-664 | Jonction des zones 2 et 3 | À jouer | Validation artistique de Clément | Non | Clément |
| T-669 | Navires de la zone 2 | À jouer | Validation artistique de Clément | Non | Clément |
| T-780 | Pluies d'admin abuse | À jouer | Validation artistique de Clément | Non | Clément |
| T-800 | Boîte aux lettres bug ou idée | À jouer | Validation artistique de Clément | Non | Clément |
| T-801 | Pastilles d'événements v4 | À jouer | Validation artistique de Clément | Non | Clément |
| T-807 | Plaque des boutiques retirée | À jouer | Validation artistique de Clément | Non | Clément |
| T-818 | Annonces et Admin | À jouer | Validation artistique de Clément | Non | Clément |
| T-821 | Récompenses et icônes | À jouer | Validation artistique de Clément | Non | Clément |
| T-824 | Décompte du fourgon blindé | À jouer | Validation artistique de Clément | Non | Clément |
| T-835 | En zone 6 avec une arme faible | À jouer | Validation artistique de Clément | Non | Clément |
| T-837 | Écran UI_Upgrades v4 | À jouer | Validation artistique de Clément | Non | Clément |
| T-843 | Alerte de vol v4 | À jouer | Validation artistique de Clément | Non | Clément |
| T-845 | Boutique Robux, Détails des chances | À jouer | Validation artistique de Clément | Non | Clément |
| T-861 | Icônes des pastilles de boosts et d'événements | À jouer | Validation artistique de Clément | Non | Clément |
| T-862 | Bandeaux Next Zone et Unlock | À jouer | Validation artistique de Clément | Non | Clément |
| T-865 | Tuto v5 | À jouer | Validation artistique de Clément | Non | Clément |
| T-866 | Barres et écrans L-900 | À jouer | Validation artistique de Clément | Non | Clément |
| T-870 | Bulles payantes teintées | À jouer | Validation artistique de Clément | Non | Clément |
| T-875 | Cinématique v22b | À jouer | Validation artistique de Clément | Non | Clément |
| T-880 | Index v18c | À jouer | Validation artistique de Clément | Non | Clément |
| T-881 | Admin v10 | À jouer | Validation artistique de Clément | Non | Clément |
| T-885 | Carte Watch ad | À jouer | Validation artistique de Clément | Non | Clément |
| T-886 | Défilement direct du tuto | À jouer | Validation artistique de Clément | Non | Clément |
| T-890 | Récompenses et Upgrades | À jouer | Validation artistique de Clément | Non | Clément |
| T-333 | Son de l'amélioration de la boutique en mode Lego | À jouer | Validation artistique de Clément | Non | Clément |
| T-404 | Sons | À jouer | Validation artistique de Clément | Non | Clément |
| T-426 | Réglages | À jouer | Validation artistique de Clément | Non | Clément |
| T-666 | - T-666 | À jouer | Validation artistique de Clément | Non | Clément |
| T-303 | Tension du braquage | À jouer | Validation artistique de Clément | Non | Clément |
| T-405 | Flash de la ligne safe | À jouer | Validation artistique de Clément | Non | Clément |
| T-431 | Feux d'artifice plus bas | À jouer | Validation artistique de Clément | Non | Clément |
| T-438 | Carte ITEM SECURED et BB_Gain | À jouer | Validation artistique de Clément | Non | Clément |
| T-449 | ITEM SECURED et annonces | À jouer | Validation artistique de Clément | Non | Clément |
| T-176 | Objet énorme sur la tête | À jouer | Validation artistique de Clément | Non | Clément |
| T-334 | Musique du vol et alerte de vol | À jouer | Validation artistique de Clément | Non | Clément |
| T-385 | Titres, panneau admin, effet Diamond | À jouer | Validation artistique de Clément | Non | Clément |
| T-395 | Son de victoire du serveur | À jouer | Validation artistique de Clément | Non | Clément |
| T-450 | Gains | À jouer | Validation artistique de Clément | Non | Clément |
| T-710 | Retours du 11/12 | À jouer | Validation artistique de Clément | Non | Clément |
| T-747 | Reprise de session et cadeaux | À jouer | Validation artistique de Clément | Non | Clément |
| T-897 | Caméra du départ du tuto | À jouer | Validation artistique de Clément | Non | Clément |
| T-520 | Récompenses du jour, montants longs | À jouer | Validation artistique de Clément | Non | Clément |
| T-813 | Tuto v5.1 face à la planche | À jouer | Validation artistique de Clément | Non | Clément |
| T-879 | Admin v10 | À jouer | Validation artistique de Clément | Non | Clément |
