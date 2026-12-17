# Suivi technique de Claude : critères sortis des fiches de Cantin (17/12)

Décision de Cantin (17/12) : un critère de calcul ou de logique (AUTO) ou d'intégration (INTÉGRATION) sans preuve ne reste pas dans ses fiches parce qu'un banc manque. Il passe ici, sous la responsabilité de Claude, avec sa priorité (P0, P1, P2 de CLAUDE.md, « Tests et sortie »). Fichiers : `suivi-technique.tsv` (une ligne par critère) et `applicable3.tsv` (fiches réécrites, à appliquer par le chef). Lecture seule ailleurs : la liaison n'a pas été modifiée.

## 1. Méthode et chiffres

- **Source** : les `lot-N.tsv` actuels (1 193 critères). Un critère AUTO ou INTÉGRATION est **prouvé** si un banc cité est SUCCES sur l'arbre `a9da30ee` (363 reçus : 358 SUCCES) ou sur l'arbre actuel `be683987`, et si le lot ne dit pas la preuve partielle. Sinon il est **sans preuve** : **314** (les 304 de verif2, plus 11 preuves que le lot disait partielles : T-469, T-540, T-584, T-390, T-780, T-803, T-806, T-813, T-857 ×2, T-858 ; écart de règle d'une unité sur le reste).
- **Réécriture** : 4 agents indépendants (45 à 48 fiches chacun), puis mon contrôle mécanique sur les 195 lignes : six rubriques dans l'ordre, « qui » identique (2 écarts voulus : T-681 n'avait pas de « qui » ; T-777, le 2e joueur ne sert plus), interrupteurs de la ligne d'origine présents, durée jamais plus longue, un vrai geste dans « Faire », aucune fiche RETIRER avec un critère HUMAIN ou CRITIQUE. Un contrôle par mots-clés de chaque critère HUMAIN ou CRITIQUE dans Observer n'a signalé que 3 lignes, que j'ai relues : sens gardé.
- **Reclassés en HUMAIN** (critère mal rangé, c'est en fait un regard : vrai appareil, rendu, son, fenêtre native de Roblox) : 15 en entier, une vingtaine en partie (la part mesurable reste ici). Exemples : T-427 (image après modération), T-820 (fenêtre native de favori), T-333 et T-426 (sons), T-332 (rendu du verre), T-489 et T-295 (vrai téléphone), T-897 (flèche dans le champ à la première image).
- **Je rends 4 fiches que les agents retiraient**, parce qu'il y faut un vrai joueur : T-071 (deux comptes réellement amis), T-072 (fenêtre d'invitation native, fiche gardée telle quelle), T-280 (vraie notification sur l'appareil), T-665 (monter à l'échelle : physique réelle du personnage).
- **Résultat** : **299 critères au suivi** (314 moins les 15 reclassés entièrement) : **14 critiques (P0)**, 173 P1, 112 P2. Les 91 critères CRITIQUES joués (achats, sauvegardes, C2) **restent tous chez Cantin**.
- **Priorités** : critique = argent, achats Robux, sauvegarde, perte ou doublon d'objet, accès admin (tri à la main des 61 lignes que les mots-clés proposaient) → P0. Sinon P2 pour ce qui ne change que l'aspect (texte, panneau, position, couleur, son, analytics), P1 pour le reste (règle de jeu, branchement, physique). Les P1 et P2 se font par mots-clés : à revoir quand on prend un groupe.

## 2. Critiques sans preuve (P0) : une preuve avant toute recommandation

Ce sont surtout des fonctions **déjà en PROD**. Pour elles, la preuve passe en tête du suivi technique et non avant un allumage. T-797 et T-858 sont éteintes en PROD : leur preuve doit précéder la recommandation d'allumage.

| T | Critère | Fonction | Banc à étendre |
| --- | --- | --- | --- |
| T-071 | revenu des présentoirs ×1,15 avec un ami | bonus d'amis (en PROD) | a160 (+ a230) |
| T-092 | Admin Abuse ×2 revenus le samedi à 16 h, 30 min, chaque semaine | Admin Abuse (en PROD) | a167, a511 |
| T-136 | réserve : retrait, pose depuis la réserve, « Display Best » sans perte | réserve (en PROD) | a207, a203 |
| T-214 | achat ×2 Luck : bannière chez tous, minuteur 29:59 | `RobuxShop`, `ServerLuck` (PROD true) | a247, achats1312 |
| T-283 | achat d'un présentoir puis d'un niveau : construction lancée | boutique (en PROD) | a406 |
| T-318 | niveau 6 : DisplayStand_31 et CollectPad_31 construits | boutique (en PROD) | a427, a406 |
| T-384 | une mutation augmente bien le $/s | mutations (en PROD) | a528a, poids |
| T-474 | Skip du chargement : contrôles, tuto et gains hors ligne intacts | chargement (en PROD) | a532 |
| T-498 | cliquer en courant ne change pas le gain par seconde | tapis (en PROD) | a134, bullerythme |
| T-539 | achat et équipement des 21 armes | `WeaponsV2` (PROD true) | a513 |
| T-561 | portée d'achat du serveur inchangée | `SignAtUpgrade` (PROD true) | à écrire |
| T-756 | bulle payante : un clic, une seule fenêtre d'achat | `BubblesPaid` (PROD true) | bullespayantes, bulle7 |
| T-797 | roue en cours à la sortie : lot donné | `WheelRewardsCloseOnLeave` (PROD false) | l843ferme |
| T-858 | cartes « Soon » tant que les produits n'existent pas | `LockOffersL901`, `RobuxTierCardsV86` (PROD false) | boutique1412 |

**Critiques sans preuve par fonction** : 8 sur du code déjà en PROD sans interrupteur, 1 chacune pour `RobuxShop` et `ServerLuck` (T-214), `WeaponsV2`, `SignAtUpgrade`, `BubblesPaid`, `WheelRewardsCloseOnLeave`, et `LockOffersL901` avec `RobuxTierCardsV86` (T-858). Aucune ne touche la chaîne du tuto V7.

## 3. Groupes de vérifications, du plus risqué au moins risqué

Un groupe = un banc existant à étendre, ou une seule lecture de la place. Pas un banc par critère. Les T- de chaque groupe et le banc ligne par ligne sont dans le TSV.

| Groupe | Crit. | P0 / P1 / P2 | Comment | Fiches principales |
| --- | --- | --- | --- | --- |
| A. Critiques (argent, achats, objets) | 14 | 14 / 0 / 0 | une assertion par critère dans le banc du système (tableau ci-dessus) ; mutant sur une copie pour T-071, T-092, T-498 et T-756 | section 2 |
| B. Tuto et première minute (chaîne V7) | 24 | 0 / 16 / 8 | étendre tutov5, tutov4, l821, tutoarrows : aucune fenêtre d'achat seule pendant le tuto (T-776), « +X Speed! » après le tapis (T-776), GO TO THE BOX sans GO INSIDE (T-857), pas de « Sneak into the store! » à deux comptes (T-813), flèches d'un vieux profil (T-501) ; **à faire avant la version candidate V7** | T-776, T-857, T-813, T-501, T-778 |
| C. Intégrations Roblox (jeu publié seulement) | 11 | 0 / 9 / 2 | aucun banc hors Studio possible : journaux lus par Claude pendant un parcours ordinaire de Cantin, sans geste en plus ; Creator Hub (T-293, T-758, T-772) lors d'une visite groupée | T-293, T-350, T-758, T-772, T-806, T-833 |
| D. Vigiles, poursuite, nuit | 30 | 0 / 21 / 9 | étendre a590, l616, storespeed, trot, safeline | T-534, T-580, T-584, T-608, T-675 |
| E. Ouverture, objets, poids, mutations | 50 | 0 / 29 / 21 | étendre a203, roll, l894, a528a, a105 (ForceNextUnbox donne le cas d'entrée) | T-384, T-610, T-657, T-841 |
| F. Tapis, bulles, vitesse | 19 | 0 / 13 / 6 | étendre bullerythme, l914, treadmillgoal (avec `/bubble N` pour un cas en jeu) | T-557, T-626, T-870 |
| G. Boutique du joueur, PvP, verrou | 38 | 0 / 25 / 13 | étendre doorbreaker, vitreferme, l800, l823 ; 23 critères sans banc proche : un banc « boutique » commun | T-748, T-763, T-799, T-651 |
| H. Admin, interrupteurs, événements | 13 | 0 / 9 / 4 | étendre l804, giftvan, adminv5 | T-805, T-806, T-761 |
| I. Place et map (lecture MCP en Edit) | 80 | 0 / 35 / 45 | **un seul script de lecture de la place DEV** : positions, murs, collisions, panneaux au sol, géométrie des parcelles ; les relevés en Edit déjà faits ne comptaient pas comme preuve : les rejouer en script avec un attendu écrit | T-663, T-664, T-736, T-617, T-745 |
| J. Interface, textes, sons | 20 | 0 / 16 / 4 | étendre l741, sons1412, freegift ; 6 à écrire | T-051, T-060, T-426, T-541 |

Ordre conseillé : A, puis B (avant la version candidate du tuto V7), puis le script MCP du groupe I (80 critères d'un coup), puis D à H au fil des corrections des composants (P1), et J ou P2 à la prochaine intervention.

## 4. Questions de Cantin, avec preuve

- **T-778 (pose de l'objet) : RETIRER.** Avec `TutorialV4` allumé (chaîne v4 à v7, `TutorialV7Dev = true`), la grosse invite « Put it down to unlock it! » n'est plus créée et l'anneau n'apparaît qu'en mode pose (`TutorialGuideController.luau`, en-tête et `updatePlace` : `updateInvite(wanted and not v4)`). La ligne d'objectif v7 (`v7Display`, `PlaceFloorItem`) dit le geste. Critère encore pertinent repris dans **T-857** (« en mode pose, l'anneau se voit au sol de ta boutique ») ; la logique de l'anneau en mode pose passe au suivi (groupe B, tutoguide).
- **T-779 (« SMASH! ») : RETIRER.** `smashOn()` rend faux dès que `TutorialV4` est allumé (`TutorialGuideController.luau:252`) : le repère ne s'affiche jamais dans la chaîne V7. Il est remplacé par le guidage v4 à v7 (flèche, rectangle, consigne), regardé dans T-857 et T-897. Critère marqué « sans objet » au suivi.
- **T-744 : fiche courte gardée** (2 min, CRITIQUE sauvegarde). Correction : « DEV, compte neuf » ne permet pas de sauter un jour (`RewardTest` refusé hors Studio). Préparation écrite pour Studio sur la place DEV, avec un profil jetable `Player_-1`.
- **T-777 : fiche courte gardée** (2 min, un seul compte). Les trois règles sont prouvées par l824 (50 vérifications). Reste le regard C2 sur la première minute et le message de la batte. Elle se joue dans la séance du tuto.
- **T-765 : retirée des commandes, réduite aux droits et au ciblage** (2 min, deux joueurs). Les commandes sont prouvées par l797 (79 vérifications : ×1000 une seule fois, méga lock de 10 s à 24 h et porte refusée, méga force, titre OWNER donné puis retiré, admin hors liste refusé A3, autres joueurs intacts L5, F5, K9). Le service refuse un admin hors liste, mais le vrai panneau et la sélection de la cible dans l'UI ne sont pas couverts. Accès admin indu = P0 : on garde le geste.
- **T-736 : RETIRER des tests humains, mais pas par la règle des 7 jours.** (1) Date fausse : la fonction n'était pas dans la sortie du 11/12. `c7eafa51` n'est pas ancêtre de `77f4c030`. Elle est partie avec la publication du **13/12** (`9c40e2d2`, `DepositInsideOnly = true`) : sa règle des 7 jours tomberait le 20/12, pas le 18/12. (2) Elle est actuelle : `PvP/DepositInside.luau` n'a qu'un commit, et rien n'a changé dans PvP depuis `9c40e2d2`. (3) Risque P1, sans perte : un refus laisse l'objet porté, sans perte ni doublon. Le pire cas est un voleur gêné, ou un dépôt derrière la boutique comme avant. (4) La seule chose non prouvée est la géométrie réelle (depotdedans tourne sur une fausse parcelle). Une lecture MCP du mur du fond, de `StageDepth` et de `Floor_2` des vraies parcelles, rejouée dans depotdedans, la prouve sans Play : groupe I, P1.
- **T-334 : critères de T-161 rendus** (V0 de verif2, décision 1 encore à confirmer par le chef). Ils avaient disparu le 08/12 (`4d435357`). Fiche à deux, 6 min : musiques, sirène, alerte lisible, aucun bandeau de zone par-dessus, rattrapage à l'Adrénaline. **T-355** est inchangée : elle attend la décision « coder ou Réserve » sur les effets de T-367.

## 5. Doutes à trancher (agents et moi)

- Retraits limites (le regard pourrait compter) : T-534 (traverser la foule), T-675, T-676 (fondu du rayon), T-684, T-829 (bouton ×10 qui saute au survol : P2), T-430 (repasse UI de Clément), T-663 et T-664 (murs et jonction, prouvables par le script MCP du groupe I). Si Cantin ou Clément veut garder un de ces regards, la ligne d'origine se remet telle quelle.
- T-833 et T-806 : rien ne prouve le passage réel entre deux serveurs (groupe C). T-506 : la capture MicroProfiler est sortie avec le gel serveur, alors que seul un humain peut la faire sur un serveur publié. Si Claude ne la lit pas dans les journaux, il faut la remettre dans « Faire ».
- Préparations corrigées par les agents : ForceNextUnbox est allumé en DEV et TEST depuis `a641d2ad`. `/bubble N` (BULLE-1) remplace les préréglages `/prep` jamais codés (T-626, T-756, T-870). La nuit reste forçable en Studio seulement.
- Incohérences déjà connues, passées au suivi : T-541 (3 coups de disqueuse contre 2 dans a538), T-610 (plafond ×16 contre ×160), T-087 (nombre de flashs).

## 6. Compte final (fiches de la liste « Tests à faire » après ce tri)

| | Fiches | Minutes |
| --- | --- | --- |
| Liste actuelle | 345 | ≈ 1 083 |
| `applicable3.tsv` | 195 lignes : 153 réduites, 42 retirées | |
| **Après application** | **303** | **≈ 877 (−19 %)** |
| Cantin seul | 177 | ≈ 465 |
| Clément seul | 76 | ≈ 227 |
| Cantin ou Clément, ou les deux | 50 | ≈ 185 |

- **Intervention personnelle de Cantin : 227 fiches** (177 à lui seul, plus 50 partagées). **Clément : 126** (76 et les 50 partagées).
- Les minutes additionnent les fiches une à une (durée écrite, sinon `min_apres` du lot pour 55 fiches à l'ancien format). Jouées en parcours (7 séances, verif2), elles se recouvrent. Le temps réel d'une version importante reste le budget d'environ 70 min du texte de référence, plus les séances de Clément.
- Le gain est modeste (−19 %) pour deux raisons. Les 152 fiches sans critère technique sans preuve n'ont pas bougé. Et les 91 critères CRITIQUES restent joués (C2). La règle des 7 jours (18/12 et 20/12) retirera encore les fiches de visuel et de confort des fonctions en PROD.
