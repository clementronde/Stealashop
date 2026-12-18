# Luck P3 : tableau final pour Cantin (18/12)

Probabilités **exactes**, écrites par le banc `luckp3` avec les vrais modules du jeu (`TABLEAU=1 VARIANTES=on bash tools/ironix/bancs/luckp3-banc/run.sh <dépôt>`), interrupteur `LuckP3` allumé. Ce sont les nombres que le serveur tire et que la vue « Odds » affiche (le banc vérifie l'égalité aux bornes exactes).

Colonnes : sans boost ; ×2 (gamepass permanent) ; ×3 (dose 30 min) ; ×8 (Server Luck) ; ×48 (les trois ensemble) ; ×144 (avec un événement LUCK ×3). Sous Server Luck, le rayon lui-même s'améliore en plus (dernier tableau).

À lire : les lignes « Toute la rareté » montrent ce qui compte (la part de chaque rareté). Un objet d'une rareté moyenne peut baisser aux très gros cumuls : sa part part vers la rareté au-dessus, jamais vers le bas. Le banc contrôle, pour chaque zone, chaque colis, chaque palier de ×1 à ×144 (et au-delà) et chaque résultat de crochetage, que la chance d'avoir « telle rareté ou mieux » ne baisse jamais et monte vraiment.


## 1. Zone 3, colis Peu commun (le plus courant), 4/4 au crochetage

| Objet (rareté) | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| **Toute la rareté Commun** | 26,1 % | 19,8 % | 16,6 % | 10,3 % | 3,09 % | 1,03 % |
| Glass Ornament (Commun) | 7,49 % | 5,67 % | 4,76 % | 2,95 % | 0,89 % | 0,30 % |
| Stuffed Stocking (Commun) | 6,80 % | 5,16 % | 4,32 % | 2,68 % | 0,81 % | 0,27 % |
| Golden Bell (Commun) | 5,62 % | 4,26 % | 3,57 % | 2,22 % | 0,67 % | 0,22 % |
| Holly Wreath (Commun) | 6,19 % | 4,69 % | 3,93 % | 2,44 % | 0,73 % | 0,24 % |
| **Toute la rareté Peu commun** | 73,0 % | 78,2 % | 80,3 % | 81,3 % | 59,8 % | 34,6 % |
| Snowman (Peu commun) | 17,3 % | 18,5 % | 19,0 % | 19,3 % | 14,2 % | 8,20 % |
| Snow Globe (Peu commun) | 20,9 % | 22,4 % | 23,0 % | 23,3 % | 17,2 % | 9,93 % |
| Nutcracker (Peu commun) | 19,0 % | 20,4 % | 20,9 % | 21,2 % | 15,6 % | 9,02 % |
| Gift Sack (Peu commun) | 15,7 % | 16,8 % | 17,3 % | 17,5 % | 12,9 % | 7,46 % |
| **Toute la rareté Rare** | 0,94 % | 2,02 % | 3,11 % | 8,40 % | 37,1 % | 64,4 % |
| Crystal Snowflake (Rare) | 0,22 % | 0,48 % | 0,74 % | 1,99 % | 8,79 % | 15,3 % |
| Golden Reindeer (Rare) | 0,25 % | 0,53 % | 0,81 % | 2,19 % | 9,67 % | 16,8 % |
| Decorated Tree (Rare) | 0,27 % | 0,58 % | 0,89 % | 2,41 % | 10,6 % | 18,5 % |
| Santa's Sleigh (Rare) | 0,20 % | 0,44 % | 0,67 % | 1,81 % | 7,99 % | 13,9 % |

## 2. Zone 3, meilleur colis (Rare), 4/4 au crochetage

| Objet (rareté) | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| **Toute la rareté Commun** | 9,41 % | 7,37 % | 6,32 % | 4,23 % | 1,90 % | 1,13 % |
| Glass Ornament (Commun) | 2,70 % | 2,11 % | 1,81 % | 1,21 % | 0,54 % | 0,32 % |
| Stuffed Stocking (Commun) | 2,45 % | 1,92 % | 1,65 % | 1,10 % | 0,49 % | 0,29 % |
| Golden Bell (Commun) | 2,03 % | 1,59 % | 1,36 % | 0,91 % | 0,41 % | 0,24 % |
| Holly Wreath (Commun) | 2,23 % | 1,75 % | 1,50 % | 1,00 % | 0,45 % | 0,27 % |
| **Toute la rareté Peu commun** | 23,8 % | 18,6 % | 16,0 % | 10,7 % | 4,80 % | 2,85 % |
| Snowman (Peu commun) | 5,64 % | 4,42 % | 3,79 % | 2,54 % | 1,14 % | 0,68 % |
| Snow Globe (Peu commun) | 6,83 % | 5,35 % | 4,58 % | 3,07 % | 1,38 % | 0,82 % |
| Nutcracker (Peu commun) | 6,20 % | 4,86 % | 4,17 % | 2,79 % | 1,25 % | 0,74 % |
| Gift Sack (Peu commun) | 5,13 % | 4,02 % | 3,44 % | 2,31 % | 1,03 % | 0,61 % |
| **Toute la rareté Rare** | 66,8 % | 74,0 % | 77,7 % | 85,1 % | 93,3 % | 96,0 % |
| Crystal Snowflake (Rare) | 15,8 % | 17,5 % | 18,4 % | 20,2 % | 22,1 % | 22,8 % |
| Golden Reindeer (Rare) | 17,4 % | 19,3 % | 20,3 % | 22,2 % | 24,3 % | 25,0 % |
| Decorated Tree (Rare) | 19,2 % | 21,2 % | 22,3 % | 24,4 % | 26,8 % | 27,5 % |
| Santa's Sleigh (Rare) | 14,4 % | 15,9 % | 16,7 % | 18,3 % | 20,1 % | 20,7 % |

## 3. Mutations et poids, 4/4 (les mêmes dans toutes les zones et tous les colis)

| Mutation ou poids | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| Objets mutés (toute mutation) | 14,2 % | 17,1 % | 19,1 % | 25,1 % | 42,1 % | 58,4 % |
| Shiny | 6,00 % | 6,89 % | 7,47 % | 9,09 % | 13,0 % | 16,2 % |
| Gold | 3,00 % | 3,57 % | 3,95 % | 5,05 % | 7,90 % | 10,4 % |
| Neon | 2,00 % | 2,46 % | 2,78 % | 3,73 % | 6,39 % | 8,88 % |
| Diamond | 1,50 % | 1,91 % | 2,20 % | 3,11 % | 5,81 % | 8,54 % |
| Glitch | 1,00 % | 1,32 % | 1,55 % | 2,30 % | 4,70 % | 7,30 % |
| Hacked | 0,50 % | 0,68 % | 0,82 % | 1,27 % | 2,85 % | 4,68 % |
| Rainbow | 0,20 % | 0,28 % | 0,35 % | 0,57 % | 1,39 % | 2,40 % |
| Poids de 250 kg et plus | 6,39 % | 9,12 % | 11,2 % | 18,2 % | 40,0 % | 57,5 % |
| dont Huge | 4,90 % | 6,58 % | 7,77 % | 11,3 % | 18,9 % | 22,0 % |
| dont Colossal | 1,49 % | 2,52 % | 3,40 % | 6,87 % | 20,8 % | 34,9 % |
| dont Titan | 0,0091 % | 0,0170 % | 0,0243 % | 0,0556 % | 0,21 % | 0,39 % |
| dont Cosmic | 0,0030 % | 0,0057 % | 0,0081 % | 0,0185 % | 0,0695 % | 0,13 % |

## 4. Zone 3, colis Peu commun, 0/4 (ou sans la compétence)

| Objet (rareté) | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| **Toute la rareté Commun** | 31,4 % | 24,3 % | 20,7 % | 13,3 % | 4,63 % | 1,79 % |
| Glass Ornament (Commun) | 9,01 % | 6,98 % | 5,93 % | 3,82 % | 1,33 % | 0,51 % |
| Stuffed Stocking (Commun) | 8,19 % | 6,34 % | 5,39 % | 3,47 % | 1,21 % | 0,47 % |
| Golden Bell (Commun) | 6,77 % | 5,24 % | 4,45 % | 2,87 % | 1,00 % | 0,39 % |
| Holly Wreath (Commun) | 7,45 % | 5,77 % | 4,90 % | 3,16 % | 1,10 % | 0,42 % |
| **Toute la rareté Peu commun** | 68,0 % | 74,5 % | 77,5 % | 81,6 % | 69,5 % | 46,4 % |
| Snowman (Peu commun) | 16,1 % | 17,7 % | 18,4 % | 19,3 % | 16,5 % | 11,0 % |
| Snow Globe (Peu commun) | 19,5 % | 21,4 % | 22,2 % | 23,4 % | 19,9 % | 13,3 % |
| Nutcracker (Peu commun) | 17,7 % | 19,4 % | 20,2 % | 21,3 % | 18,1 % | 12,1 % |
| Gift Sack (Peu commun) | 14,7 % | 16,1 % | 16,7 % | 17,6 % | 15,0 % | 10,0 % |
| **Toute la rareté Rare** | 0,53 % | 1,15 % | 1,80 % | 5,06 % | 25,8 % | 51,8 % |
| Crystal Snowflake (Rare) | 0,12 % | 0,27 % | 0,43 % | 1,20 % | 6,13 % | 12,3 % |
| Golden Reindeer (Rare) | 0,14 % | 0,30 % | 0,47 % | 1,32 % | 6,74 % | 13,5 % |
| Decorated Tree (Rare) | 0,15 % | 0,33 % | 0,52 % | 1,45 % | 7,41 % | 14,9 % |
| Santa's Sleigh (Rare) | 0,11 % | 0,25 % | 0,39 % | 1,09 % | 5,57 % | 11,2 % |

## 5. Zone 3, meilleur colis (Rare), 0/4 (ou sans la compétence)

| Objet (rareté) | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| **Toute la rareté Commun** | 11,1 % | 8,84 % | 7,66 % | 5,24 % | 2,40 % | 1,44 % |
| Glass Ornament (Commun) | 3,18 % | 2,54 % | 2,20 % | 1,50 % | 0,69 % | 0,41 % |
| Stuffed Stocking (Commun) | 2,89 % | 2,31 % | 2,00 % | 1,37 % | 0,63 % | 0,37 % |
| Golden Bell (Commun) | 2,39 % | 1,91 % | 1,65 % | 1,13 % | 0,52 % | 0,31 % |
| Holly Wreath (Commun) | 2,62 % | 2,10 % | 1,82 % | 1,24 % | 0,57 % | 0,34 % |
| **Toute la rareté Peu commun** | 28,0 % | 22,4 % | 19,4 % | 13,3 % | 6,08 % | 3,64 % |
| Snowman (Peu commun) | 6,64 % | 5,30 % | 4,59 % | 3,14 % | 1,44 % | 0,86 % |
| Snow Globe (Peu commun) | 8,04 % | 6,42 % | 5,56 % | 3,80 % | 1,74 % | 1,04 % |
| Nutcracker (Peu commun) | 7,30 % | 5,83 % | 5,05 % | 3,46 % | 1,58 % | 0,95 % |
| Gift Sack (Peu commun) | 6,04 % | 4,82 % | 4,18 % | 2,86 % | 1,31 % | 0,78 % |
| **Toute la rareté Rare** | 60,9 % | 68,8 % | 73,0 % | 81,5 % | 91,5 % | 94,9 % |
| Crystal Snowflake (Rare) | 14,4 % | 16,3 % | 17,3 % | 19,3 % | 21,7 % | 22,5 % |
| Golden Reindeer (Rare) | 15,9 % | 17,9 % | 19,0 % | 21,3 % | 23,9 % | 24,7 % |
| Decorated Tree (Rare) | 17,5 % | 19,7 % | 20,9 % | 23,4 % | 26,2 % | 27,2 % |
| Santa's Sleigh (Rare) | 13,1 % | 14,8 % | 15,7 % | 17,6 % | 19,7 % | 20,5 % |

## 6. Mutations et poids, 0/4 (ou sans la compétence)

| Mutation ou poids | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| Objets mutés (toute mutation) | 10,8 % | 13,0 % | 14,5 % | 18,9 % | 31,3 % | 43,0 % |
| Shiny | 4,89 % | 5,62 % | 6,09 % | 7,41 % | 10,6 % | 13,2 % |
| Gold | 2,32 % | 2,76 % | 3,06 % | 3,91 % | 6,12 % | 8,05 % |
| Neon | 1,47 % | 1,81 % | 2,05 % | 2,75 % | 4,70 % | 6,54 % |
| Diamond | 1,05 % | 1,34 % | 1,54 % | 2,17 % | 4,07 % | 5,97 % |
| Glitch | 0,66 % | 0,88 % | 1,03 % | 1,53 % | 3,13 % | 4,85 % |
| Hacked | 0,32 % | 0,43 % | 0,52 % | 0,80 % | 1,80 % | 2,96 % |
| Rainbow | 0,12 % | 0,17 % | 0,21 % | 0,34 % | 0,83 % | 1,44 % |
| Poids de 250 kg et plus | 5,70 % | 8,14 % | 10,0 % | 16,4 % | 36,7 % | 53,9 % |
| dont Huge | 4,44 % | 5,99 % | 7,10 % | 10,4 % | 18,0 % | 21,6 % |
| dont Colossal | 1,25 % | 2,13 % | 2,89 % | 5,88 % | 18,4 % | 31,8 % |
| dont Titan | 0,0075 % | 0,0140 % | 0,0200 % | 0,0463 % | 0,18 % | 0,35 % |
| dont Cosmic | 0,0025 % | 0,0047 % | 0,0067 % | 0,0154 % | 0,0600 % | 0,12 % |

## 7. Zone 6, meilleur colis (Secret), 4/4

| Objet (rareté) | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| **Toute la rareté Rare** | 2,03 % | 1,61 % | 1,39 % | 0,94 % | 0,43 % | 0,25 % |
| Amphora (Rare) | 0,58 % | 0,46 % | 0,40 % | 0,27 % | 0,12 % | 0,0730 % |
| Spartan Helmet (Rare) | 0,48 % | 0,38 % | 0,33 % | 0,22 % | 0,10 % | 0,0603 % |
| Greek Column (Rare) | 0,53 % | 0,42 % | 0,36 % | 0,25 % | 0,11 % | 0,0663 % |
| Hermes' Winged Sandals (Rare) | 0,44 % | 0,35 % | 0,30 % | 0,20 % | 0,0919 % | 0,0548 % |
| **Toute la rareté Épique** | 3,55 % | 2,81 % | 2,43 % | 1,64 % | 0,75 % | 0,45 % |
| Spartan Armor (Épique) | 1,02 % | 0,81 % | 0,70 % | 0,47 % | 0,21 % | 0,13 % |
| Athena's Shield (Épique) | 0,93 % | 0,73 % | 0,63 % | 0,43 % | 0,19 % | 0,12 % |
| Medusa (Épique) | 0,84 % | 0,67 % | 0,58 % | 0,39 % | 0,18 % | 0,11 % |
| Parthenon (Épique) | 0,77 % | 0,61 % | 0,52 % | 0,35 % | 0,16 % | 0,0959 % |
| **Toute la rareté Légendaire** | 8,63 % | 6,83 % | 5,89 % | 3,99 % | 1,81 % | 1,08 % |
| Cerberus (Légendaire) | 2,87 % | 2,27 % | 1,96 % | 1,33 % | 0,60 % | 0,36 % |
| Trojan Horse (Légendaire) | 2,61 % | 2,06 % | 1,78 % | 1,21 % | 0,55 % | 0,33 % |
| Pegasus (Légendaire) | 3,15 % | 2,50 % | 2,15 % | 1,46 % | 0,66 % | 0,40 % |
| **Toute la rareté Mythique** | 22,3 % | 17,7 % | 15,3 % | 10,3 % | 4,69 % | 2,80 % |
| Zeus' Lightning Bolt (Mythique) | 22,3 % | 17,7 % | 15,3 % | 10,3 % | 4,69 % | 2,80 % |
| **Toute la rareté Secret** | 63,5 % | 71,1 % | 75,0 % | 83,1 % | 92,3 % | 95,4 % |
| Solid Gold Toilet (Secret) | 63,5 % | 71,1 % | 75,0 % | 83,1 % | 92,3 % | 95,4 % |

## 8. Rareté des colis mis en rayon sous Server Luck (zones 3 et 6)

| Zone, rareté du colis mis en rayon | Sans | Server ×2 | Server ×4 | Server ×8 |
| --- | --- | --- | --- | --- |
| Zone 3, Commun | 33,0 % | 27,0 % | 21,7 % | 17,1 % |
| Zone 3, Peu commun | 65,0 % | 70,2 % | 74,3 % | 77,4 % |
| Zone 3, Rare | 2,00 % | 2,85 % | 3,98 % | 5,47 % |
| Zone 6, Rare | 38,9 % | 29,9 % | 21,8 % | 15,2 % |
| Zone 6, Épique | 36,4 % | 36,9 % | 35,6 % | 32,7 % |
| Zone 6, Légendaire | 24,2 % | 32,4 % | 41,2 % | 50,0 % |
| Zone 6, Mythique | 0,42 % | 0,74 % | 1,24 % | 1,99 % |
| Zone 6, Secret | 0,0450 % | 0,0794 % | 0,13 % | 0,21 % |

## 9. Caisse exclusive (bonus multipliés, plus de saturation à ×2,5)

| Case | ×1 | ×2 | ×3 | ×8 | ×48 |
| --- | --- | --- | --- | --- | --- |
| Disco Ball (Épique) | 30,0 % | 10,0 % | 0 % | 0 % | 0 % |
| Golden Gramophone (Épique) | 30,0 % | 10,0 % | 0 % | 0 % | 0 % |
| Golden Rocket (Légendaire) | 25,0 % | 50,0 % | 55,0 % | 0 % | 0 % |
| Crystal Skull (Mythique) | 10,0 % | 20,0 % | 30,0 % | 60,0 % | 0 % |
| Neon Jukebox (Secret) | 4,00 % | 8,00 % | 12,0 % | 32,0 % | 52,0 % |
| Golden Planet (Divin) | 1,00 % | 2,00 % | 3,00 % | 8,00 % | 48,0 % |

Caisse exclusive : jusqu'à ×2,5 ce sont exactement les chances publiées ; au-delà, la version publiée restait bloquée à 0 / 0 / 62,5 / 25 / 10 / 2,5 quel que soit le boost. Avec la règle continuée, la meilleure case (Golden Planet) vaut 1 % × la chance du joueur : 8 % sous Server ×8, 48 % au cumul ×48, 100 % à partir de ×100. **C'est le point à regarder de près avant la PROD** (offre vendue 99 / 249 / 799 R$).
