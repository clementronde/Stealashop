# Zone 12 (Atlantide) ouverte dans le DEV, 3 objets (L-1028, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. PROD : rien ne change (`Zone12 = false`). Place DEV relue en Edit le 24/12, en lecture seule.

## À savoir avant d'ouvrir
**Une rareté absente ne retombe pas toujours sur celle du dessous.** Le Divin passe bien au Mythique. Mais l'Épique est la plus basse de la zone : sa part **monte** au Légendaire. C'est la règle écrite le 23/12, pas un bug, mais en zone 12 elle pèse lourd.

| Zone 12 | Colis du rayon | Objet qui sort |
| --- | --- | --- |
| Aujourd'hui | Légendaire 75,3 %, Mythique 24,7 % | Légendaire 80,7 %, Mythique 19,3 % |
| Complète | Épique 38,9 %, Légendaire 36,4 %, Mythique 24,235 %, Divin 0,465 % | Épique 50,2 %, Légendaire 32,8 %, Mythique 16,7 %, Divin 0,4 % |

| Objet | Rareté | Chance (chance de base) | Montré | Revenu de base |
| --- | --- | --- | --- | --- |
| Sea Turtle | Légendaire | 42,3 % | 1 IN 3 | 39,1 Qa/s |
| Diving Suit | Légendaire | 38,4 % | 1 IN 3 | 43 Qa/s |
| Submarine | Mythique | 19,3 % | 1 IN 6 | 977 Qa/s |

**Ce qu'un joueur y gagne**
- Le moins bon objet rapporte 39 Qa/s. Dans la zone complète, une ouverture sur deux donnerait 2 Qa/s ou moins : l'ouverture ordinaire vaut donc environ **20 fois plus** que prévu.
- La moyenne, elle, est 11 fois plus basse (221 Qa/s contre 2,5 Qi/s) : le Trident faisait presque tout.
- Face à la zone 11, la moyenne est 7 fois plus haute.
- Index : zone complète à 3 objets, donc **+$20Sx** après 6 ou 7 ouvertures en moyenne. Prime de Speed : 200T par rareté nouvelle, deux possibles.
- Cadeaux « zone suivante » et « meilleure zone » d'un joueur arrivé en 11 ou 12 : Mythique à 33 et 37 %, au lieu de 10 et 24 %.

**Conseil** : sans danger au DEV, mais pas de PROD avant au moins un Épique posé. Dès le premier, les chances normales reviennent toutes seules (vérifié). Les revenus des trois objets ne bougeront pas.

## Ce qui change au DEV
- On marche de la zone 1 au bout de la zone 12 (x 3055,6, mur « NEW ZONE IN » de `MapEnd_Z12`). 24 magasins PNJ, dont Coral Palace et Pearl Vault.
- Les six aperçus sont rangés en jeu, celui de la zone 12 compris. Index : en-tête turquoise, V0 du code.
- Ouverts avec la zone : tapis Turtle (niveau 31), trail Tide, Gold Trident (225 Sx).
- Inchangés : fourgon et camion arrêtés à la zone 6, Fortune Tower en zone 6, événements jamais plus loin que la zone d'un joueur présent.
- Effet connu : le seuil d'annonce d'un objet pour sa valeur passe de 98 à 977 Qa/s (× 10 par zone ouverte).

## Relevé de la place (Edit, 24/12)
- **Objets** : zone 7, 12 ; zone 8, 12 ; zone 9, 10 (manquent `SerpentDeMer`, `LoupGeant`) ; zone 10, 11 (`ScarabeeSacre`) ; zone 11, 9 (`ChevalEnArmure`, `Princesse`, `DragonDeGlace`), qui retrouve ses quatre raretés ; zone 12, 3.
- **Passage 11 vers 12** : sol jointif à x 2715,8, même hauteur ; une fois `MapEnd_Z11` rangé, rien de solide sur la chaussée. Les trottoirs de la zone 12 commencent 14 studs plus loin, un demi-stud de marche.
- **Les deux magasins** : 40 éclats, 10 emplacements, toutes les pièces du contrat, tags à poser justes, aucun script. Les 3 modèles : `PrimaryPart`, icône, aucun script.
- `MapEnd_Z9` contient maintenant le fjord, et `Fond` est un dossier vide : la ligne `LOOSE_ENDS` de `ZoneMapService` ne sert plus. Pas touchée.

## Trouvé en mesurant : deux trous sur les côtés de la rue (pour Clément)
Mesuré sur les boîtes de collision, pas joué. Un joueur (2 studs de large) peut sortir derrière le décor, des deux côtés, puis tomber après z ±170.

| Jonction | Trou | Réparation |
| --- | --- | --- |
| 11 / 12 | x 2712,3 à 2715,8 (3,5 studs), entre la tour du château et la zone 12 | allonger `Z11R_Col_bords_fin_n` et `_s` jusqu'à x 2715,8 |
| 10 / 11 | x 2390,8 à 2394,8 (4 studs), devant la tour de l'arche | allonger `Z11R_Col_arche_tour_n` et `_s` jusqu'à x 2390,8 |

Ils ne viennent pas de cette ouverture : celui de 10 / 11 est au DEV depuis le 23/12, et l'autre faisait déjà 3,1 studs avec le mur de la zone 11. Les jonctions 7 à 10 et la fin de la zone 12 sont fermées.

## Il manque encore à la zone 12 (rien ne bloque)
9 objets ; `Guard_Z12` (en attendant, le vigile de la zone 6) ; `FX_Trail_Maree` et l'icône du trail Tide (ruban de repli) ; `UI_Icon_Treadmill_Turtle`.

## Preuves
- **Commit `1bcd9e55`** : `zone7dev` 264, `zones8a12` 7 770, `armes812`, `zone7prep`, `zone7`, `unlockv5`, `tapisneufs`, `publicationpaires`, `giftzone`, `chancesvraies`, `l748`, `portee`, `indexf2r` : 13 succès. `Validation : OUI pour l'arbre src d0e14a8c… = commit 1bcd9e55 (13 SUCCES)`, dossier `.lancements-bancs/20261224-135523-1bcd9e55`.
- **Typecheck** : 28 / 1 avant comme après, aucune différence.
- `zone7dev` joue la place du 24/12 et garde celle du 23/12 ; `zones8a12` joue les deux listes d'objets, avec 300 000 tirages en zone 12 comparés aux chances montrées, et lit `Config/Features` tel quel : zone 12 ouverte au DEV, fermée en PROD.
- **Mutants** : les 18 de `zone7dev` et les 25 de `zones8a12` rouges, dont deux neufs (`monte` : la part de l'Épique perdue ; `ferme` : `Zone12Dev` coupé). Huit de `zones8a12` arrêtent le banc au lieu de rater une vérification.
- `portee` vérifie la limite des événements avec les zones 7 à 11 ouvertes, et le fourgon avec les zones 7 à 12.

**Pas prouvé** : la rue marchée en vrai, la poursuite, le rendu des trois objets en main et exposés, le téléphone.

## Fiche d'essai (5 min, seul, Play dans Studio sur la place DEV)
- **Préparer** (panneau Admin) : `GiveSpeed` 1T, 10T, 100T, 1Qa, 10Qa, 100Qa, 1Qi, 10Qi dans l'ordre (chaque don est limité à 10 fois la Speed) ; `GiveWeapon` GoldTrident ; onglet Teleport, zone 11.
- **Faire** : 1. marcher de la zone 11 au mur du fond de la 12. 2. Casser les deux vitrines, ouvrir un colis dans chacune, en rapporter un. 3. Ouvrir l'Index sur la zone 12.
- **Observer** : aucun mur entre 11 et 12, compte à rebours au fond ; seulement la tortue, le scaphandre ou le sous-marin ; Index à 3 objets, en-tête turquoise.
- **Problème si** : bloqué vers x 2716, un cube de couleur à la place d'un objet, un colis Épique ou une autre rareté que Légendaire et Mythique en zone 12.
- **Déjà vérifié auto** : chances, « 1 IN N », revenus, Index, fin de rue, PROD fermée.
