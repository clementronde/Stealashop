---
name: sas-modeles-map
description: Règles durables de Clément pour les objets 3D, caisses, armes, vigiles et PNJ (modèles), tapis, magasins, zones, rues, décor et map de Steal a Shop (style studs et voxel, Meshy, Blender, salles identiques, zones courtes, pas de fausses portes). À utiliser dès qu'on crée, retouche, publie ou range un modèle ITM_, BOX_, TOOL_, ENV_, STORE_, un tapis, un magasin, une zone ou un élément de map, ou qu'on écrit un brief à ChatGPT, Meshy ou Blender sur ces sujets.
---

# Modèles 3D et map : ce que Clément aime et refuse

Source : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (sections « 3D, objets, map » et lignes de map, objets, colis, vigiles de l'UI par erreur), `Stealashop/CLAUDE.md` (budgets de triangles, noms du contrat) et les mémoires du Chef de projet. Les noms et tags du contrat sont dans `src/shared/Contract/` : on les change seulement après annonce dans la liaison. Les animations des vigiles sont dans `sas-animation`.

## Mise à jour

Chaque retour de Clément sur ce domaine s'ajoute ici dans le même tour (Toujours / Jamais / Validé, daté), en plus de sa ligne dans Gouts_de_Clement.md. Une nouvelle règle qui en contredit une ancienne la remplace.

## Références

- **DA** : `_Vault/DA/Notre_DA_validee.md` (quoi imiter, quoi éviter, avec images), `_Vault/DA/Voxel_et_studs.md`, recettes `_Vault/Savoir/Recette_3D_objets.md` et `Recette_Map.md`, pièges `Pieges_3D_import.md`.
- **Objets** : `_Vault/Modeles/Objets_Z1.md` à `Objets_Z6.md`, planches validées `Items/Z7_Japon/planche_Z7_12_objets.jpg` et les planches `planche_Z3_noel_12_objets.jpg`, `planche_Z4_12_objets.jpg`, `planche_Z5_12_objets.jpg`, `planche_Z6_12_objets.jpg`.
- **Armes d'index** : échelle validée `Items/Armes_Index/Echelle_2026-12-10/Echelle_tailles_armes.png` (+ `echelle.json`).
- **Colis** : `Boxes/Zones/planches_2026-12-11` (14 dessins validés), `_Vault/Modeles/Colis_et_caisse.md`, `_Vault/Colis/`, caisse exclusive `Boxes/ExclusiveCrate/`.
- **Magasins** : `Captures/2026-12-10_MAP016_rex_v17b/` (Rex validé), `ids_mammoth_v11.csv`, `ids_rex_v17b.csv`, navire court v7_court300 (MAP-033, validé le 12/12), `References/Map/Benchmarks/2026-12-09_zone4_prehistoire/`.
- **Zones** : `Captures/2026-12-01_Zone1_Marche/` (barre de qualité), `References/Map/Zones/Zone5_extraterrestre/pistes/` (piste refusée), `_Vault/Map/` (notes, archives du nettoyage), `_Vault/Modeles/Vigiles_et_PNJ.md`, `Captures/2026-12-10_vigiles_remix/` (vigiles validés), tapis `_Vault/Modeles/Tapis.md` et `Training/Treadmill/`.
- **Références de jeu** : Snipe for Animals, Throw Food for Animals, Break and Steal Egg (longueur des zones, positionnement) ; Lasso (anneau au sol).
- Budgets de triangles et pivots : `Stealashop/CLAUDE.md` (objet ≤ 2 000, colis ≤ 300, outil ≤ 1 500, magasin ≤ 12 000 / 15 000 ; pivot bas centre ; face avant vers la rue).

## Toujours

### Style et objets
- **Studs et voxel** : base en studs et en blocs (« j'aimais bien le rendu voxel », 24/11), comme la caisse exclusive (20/11) ; ombrage en L pour tous les tenons (29/11) ; jouet de collection réaliste pour les objets v5 (07/12). Le décor des zones est **lisse, sans tenons, en formes à facettes triangulaires** (style ROUNDED du prompt du 25/11), comme la zone 1 (09/12) ; les **sols sont en tenons dès la zone 3** (11/12).
- **Recette des objets** : concept par planche ChatGPT (5 vues + palette) avec 2-3 objets v5 joints, puis **Meshy aux réglages de la v5 (t2.5 + n1)** ; textures Meshy n1 + métal et rugosité à la main (« Mélange ok », 02/12). Animaux et créatures en Claude Design (07/12). **Meshy toujours annoncé avec son coût et accordé par Clément** (ex. « OK, 216 max », « 500 max », « 300 max ») ; **une zone à la fois**, montrée avant la suivante (10/12). Après le lancement, essayer la forme seule à 5 crédits (11/12).
- **Chaque zone a des objets de son thème**, jamais des objets d'une ancienne ville recasés (« J'aurais préféré des items en lien avec noël », 10/12). Les 12 de Z3 Noël, Z4 Préhistoire, Z5 Espace, Z6 Grèce et Z7 Japon sont validés et publiés ; raretés = `Config/Items` (raretés des planches suivent Config).
- **Aucun socle ni support** sous un objet exposé (« Évite de mettre des supports quand pas besoin », 24/11) ; couper le support dans Blender d'abord, « no stand » dans les prompts ; un plot n'existe que dans les boutiques (30/11). Soucoupe : couper les 4 petits pieds (10/12).
- **Une seule version visible par objet** (30/11) ; objets finis directement dans `Assets/Items/Zone_<n>` (pas d'inbox) avec DRY_RUN.
- **Objets « vraiment volés »** : un objet reconnaissable qui donne envie ; l'alien dans le bocal est dedans, pas collé dehors (10/12) ; les objets demandés par les joueurs (Diamant, Rubis) sont à placer dans une zone qui colle (12/12).
- **Armes** : **hiérarchie des tailles** (la longueur suit la taille réelle : parasol 5,00 > … > lanterne 2,90 studs en main, échelle validée 10/12) ; planche ChatGPT puis Meshy ; les modèles Blender ne servent que de forme de référence. Les 15 armes d'index sont toutes à faire (10/12).
- **Taille des objets : celle du code** (la règle × 3,06 × 2,5 du 02/12 fut refusée par Cantin le 06/12).
- **Colis** : caisse **creuse** (parois, rebord, fond plus sombre ; jamais un bloc plein sous le couvercle, 08/12) ; blanc mat `SmoothPlastic #F3F1EC` (29/11) ; **taille en crescendo selon la rareté** (13/12, voir `sas-ouverture`) ; **une caisse de zone par rareté** (BOX_Z1 à Z6, 20 publiées le 11/12) ; formes simples ratées par Meshy (300 triangles froissent le bois à cordes) : à la main dans Blender, sans crédit (11/12). Zone pirate : les vrais colis pirates, plus de caisses grises carrées (12/12).
- **Matières qui se lisent** : « sur la planche c'est du cuir, chez nous ça fait très plastique » (09/12) ; vraies textures (cuir cousu, fourrure, os, tuiles, briques) demandées à ChatGPT (PNG raccordables ou zip) ; un magasin à thème ne reste jamais en plastique.
- **Publication** : modèle du Creator Store vidé de ses scripts ; publication au nom du groupe RoundStone Studio par Clément avec le code qu'on lui donne (« tu me donnes les codes pour importer », 25/11) ; code avec le chemin complet entre guillemets.

### Vigiles et PNJ
- **Style Roblox des 6 anciens vigiles** : R15 en blocs + accessoires `ACC_` (garde anglais « très bien »), remixés par thème : boucher Z1, capitaine pirate avec perroquet Z2, Père Noël Z3, Cro-Magnon à massue Z4, astronaute Z5, hoplite Z6 ; samouraï Z7 (10/12, 12/12). **Les avatars générés (personnages sculptés) sont refusés** : ils sortent du style.
- Passants en R15 réduit (lutin ≈ 3,2 studs) ou en blocs (pingouin ≈ 2,3 studs) (08/12). **Figurants immobiles retirés** (12/12) ; revoir les PNJ perdus après chaque raccourcissement de map (13/12).

### Magasins PNJ
- **Un magasin à thème se modélise dans Blender** (maillages publiés au nom du groupe puis assemblés, comme le navire de la zone 2), il ressemble à la planche validée (09/12). Jamais une approximation en Parts. Méthode : planches de construction (plusieurs vues) par ChatGPT, critique de chaque rendu, base **Meshy fidèle de face** puis reprise Blender jugée **à hauteur des yeux d'un joueur** (10/12, Rex v17b).
- **Même salle creusée partout** : « Il ne doit plus jamais y avoir cette erreur » (09/12). La salle de référence est identique dans toutes les zones (celle du navire et de la zone 1) ; **magasins plus petits depuis le 12-13/12** (×0,6, MAP-036) : la salle reste identique entre elles, on la mesure à ± 0,5 avant chaque livraison, et on **n'utilise plus 112,5 × 157,5 comme cible** (remplace celle du 10/12).
- **Le magasin est au milieu de la longueur de sa zone** (entre ses deux `ZoneGate`, 09/12). Vitrine au bord de la route (|z| = 64) ; rien au-delà de la route ; trottoir rangé en sauvegarde (13/12).
- **Intérieur au thème, rien devant la vitre sauf les présentoirs des colis** (10/12) : une allée centrale de l'entrée au fond, puis 2 rangées à gauche et 2 à droite dans le sens de la profondeur, les 10 `ShelfSlot` sur ces 4 rangées, décor contre les murs ; **des plots/présentoirs, pas des étagères** en zone 1 (13/12 remplace « 4 rangées d'étagères » du 10/12) pour que les caisses se voient. Le navire (zone 2) sert de modèle d'intérieur (tonneaux, coffres au trésor, ancres).
- **Un magasin à thème ne domine jamais le couloir** : « Ça parcourt tout le couloir… fais-le plus petit… qu'on voie que c'est un bec » ; le Rex v17b s'arrête 15 studs avant le milieu de la rue (10/12). La taille passe avant le pourcentage de la planche.
- **Vitres : bleu partout** (« Laisse bleu », 10/12) ; vitre un peu plus opaque (≈ 0,35 de transparence) avec de vrais reflets blancs en diagonale, colis visibles derrière, **bleu `#7CC0FF`** (13/12) ; repère SMASH! qui pulse (L-827) ; **la vitre est la seule entrée** : les joueurs doivent la comprendre comme la cible.
- **Un magasin fermé** montre dans combien de temps il rouvre (billboard `BB_StoreReopen`, « OPENS IN » seulement).
- **Navire de la zone 2** : raccourci à 288 (v7_court300) validé ; vitre centrée par rapport au bateau (13/12) ; la vraie porte noire bouchée.
- **Boutique du joueur** : plus de garde-corps autour du trou de l'étage ni sur l'échelle, trou bien plus grand (12 × 6,2) pour redescendre (12/12) ; plaque « <pseudo> Shop » retirée (13/12) ; boîte aux lettres de feedback bleue à porte crème et drapeau rouge, devant la porte de **chaque** boutique, plus loin et à gauche du tapis vu de l'intérieur (12-13/12) ; boutique « tout le tour en verre transparent, sauf la porte cassable » (17/11).
- **Fortune Vault** : la casse fait tomber murs, plafond et portes vers l'extérieur ; il reste le sol, les étagères, les caisses, les lingots ; les morceaux disparaissent ensuite (13/12, v3 validée).

### Tapis
- **Un objet connu, lisible à sa silhouette, un motif répété** (tête + rambardes) ; lot 1 : Base, Bronze, Silver, Supermarket validés (28/11). Un tapis montré à côté de la galerie avant les 5 ; tapis voxel à notre emprise, sans bande ni rouleau.
- **Une zone au sol tout autour du tapis : dès qu'on entre dedans, on court** (12/12) ; **seulement le contour d'un anneau**, jamais un cercle plein (13/12) ; panneaux Speed / Strength devant les magasins plus grands, textes plus grands, au sol et tournés vers le joueur (12-13/12).

### Zones
- **Une zone à la fois avec repasse complète** (caché derrière, rien devant les vitres, z-fighting, brume, textes IA, 01/12) ; la zone 1 « grande » est la barre de qualité ; chaque zone reprend **la DA de la zone 1** (seul le thème change, 07/12).
- **Pas de fond au bout des zones** : le couloir continue ; **seule la dernière zone a un mur gris à 30 % d'opacité avec le compte à rebours** de la prochaine zone (10/12). Zone 7 = Japon (12/12).
- **Zones courtes** (12/12 nuit, 13/12) comme Snipe for Animals et Throw Food for Animals : progression 115 / 190 / 205 / 220 / 235 / 250 (MAP-036 piste 2 validée) ; couloir de 2 437 à 1 215 studs ; porte du hub sur toute la largeur de la rue, la première vitrine visible tout de suite, jamais cachée par le mur de la zone sûre ; **rien ne dépasse à gauche et à droite de la route** (13/12). (Remplace les longueurs du 08/12 : 160, 370, 410…)
- **Pas trop d'éléments** : grappes nettes (un grand repère + 2-3 petits), sol vide entre elles, jamais un semis de petits objets (09/12).
- **Un monument est visible depuis la chaussée** (tester par rayons avant de le poser).
- **Zone 1 : ne jamais recolorer** (murs, plafond, sol, lumières) : « Elle était bien, fallait juste retirer des étagères » (10/12) ; l'état de référence est map035 (DEV v2163) + Ambient neutre chaud `#B8A898` ; pour corriger une teinte, demander d'abord.
- **Map propre et performante** (11/12) : retirer prototypes, tests, bâtiments autour, pièces cachées, assets rangés hors de la map ; **murs invisibles** au plus près de l'emprise (`Map/LimitesInvisibles`), refaits après chaque raccourcissement ; aucun trou de sol ; revoir le z-fighting de toute la carte (13/12). Ce qui pourra resservir : .rbxm + note dans le vault.
- **Zones du hub au sol** : un seul anneau lumineux net et doux, à la couleur de la zone (armes rouge, roue violet…), comme Lasso (11/12) ; les panneaux de zone au sol.
- **Éclairage des salles** : `Lighting.Ambient` neutre chaud `#B8A898` (10/12) ; la nuit garde `NightAmbient` du code.

## Jamais

- **Jamais un tapis voxel du moteur folk présenté sans concept validé** (21/12) : le fourgon blindé ArmoredTruck, noté 9/10 par Astra, est jugé « horrible » par Clément. Le concept se fait d'abord avec ChatGPT, et Clément le valide avant toute fabrication. Une note d'IA ne remplace pas son œil.
- **Jamais un objet iconique méconnaissable** (21/12) : le marteau de Thor doit être le Mjölnir qu'on reconnaît tout de suite (tête rectangulaire massive, manche court avec lanière), pas une forme en T.
- **Jamais de fausse entrée** : porte décorative, « OPEN 24/7 », élément qui ressemble à une porte, même sur les bateaux (12/12, 13/12) ; la Part `Door` du contrat reste invisible. Des joueurs ont quitté le jeu pour avoir tenté d'entrer par la porte décorative.
- **Jamais de magasin en Parts pour un thème** (09/12) ; jamais « les magasins ne ressemblent pas aux images » ; jamais un crâne low-poly refait sommet par sommet en 11 passes (REX v11, « catastrophique », 10/12) : changer de méthode.
- **Jamais de tenons sur le décor des zones** ni de rondins décalés, d'ancre en rectangles croisés, de palmiers en WedgeParts, de rochers en boîtes empilées (09/12, 08/11).
- **Jamais 231 PNG posés sur le sol des rues** (« immonde », 28/11) ; « revoir » = corriger l'existant (passages piétons, flaques), pas ajouter des couches.
- **Jamais de plots isolés dans un magasin** (« ça fait pas magasin »), de piliers qui tiennent à rien, de ressaut au pied des façades (29/11) ; jamais de socle sous un objet exposé (24/11).
- **Jamais refaire un objet Meshy validé** ni 25 versions d'un même lingot ou téléphone ; jamais le dragon en briques (30/11).
- **Jamais des objets d'une ancienne ville dans une nouvelle zone** (10/12) ; jamais un décor en panneau, montagne ou fond qui ferme une zone (10/12).
- **Jamais de tapis en pièces Studio trop nus ou trop complexes**, ni Cardboard (« on ne comprend pas ce qu'il raconte », 28/11).
- **Jamais un monument qui traverse le couloir** (Rex v15, 10/12) ni un magasin qui sort de la route.
- **Jamais de gabarit gris pour un navire** (« on ne voit pas que c'est un bateau », 06/12) ni le Kenney Holiday Kit : reprendre la DA de la zone 1 (07/12).
- **Jamais de vitre presque transparente** (proposition de la DA refusée, 10/12).
- **Jamais de piste « trop cheap »** : piste A v2 de la zone 5 (10/12) ; ne pas lui remontrer un rendu de gabarit plat ; zones 5 et 6 « beaucoup moins travaillées que les anciennes » (10/12).
- **Jamais de feuillage touffu modélisé** : le pack d'arbres Yasu (08/11) ; les palmiers = maillages Blender validés (09/12).
- **Jamais de Meshy sans accord de coût** ; jamais de modèle publié sur un compte perso (au nom du groupe seulement).
- **Jamais de script dans un modèle animé** ni de Highlight dans un prototype du Workspace (29/11).
- **Jamais de dossier ou de magasin recoloré sans demande** (10/12) ; un écran de DA vu et aimé ne se touche plus.
- **Jamais changer les coups d'une arme pour une pose d'attente** (10/12, ANIM-001).

## Validé

- **21/12** : animaux de la zone 9 Viking en **low poly à facettes, couleurs plates**, faits par la chaîne TikTok (ChatGPT écrit le prompt de la planche multi-vues puis la génère ; `_Vault/Modeles/Recette_animaux_studs_TikTok.md`) : corbeau à l'anneau d'or, serpent de mer en S à tête de proue, loup à crinière de glace. Même chaîne pour tous les animaux du jeu (« all animals »).
- **21/12 : objets Viking (zone 9)** : chope d'hydromel, corne à boire, pierre runique, bouclier rond, casque, hache, drakkar, valkyrie, en style « miniature de collection » (`Items/Zone_9_Viking/planches/`). Les animaux (corbeau, serpent, loup) sont à revoir.
- **Objets** : caisse exclusive en studs (20/11), recette v5.2 (02/12), objets de Z3 Noël, Z4 Préhistoire, Z5 Espace (alien bocal v2), Z6 Grèce, Z7 Japon (12/12, 12 objets, publiés) ; armes : échelle de tailles (10/12).
- **Colis** : 14 dessins (11/12), 20 colis de zone publiés, tailles v2 (13/12).
- **Magasins** : Banque (29/11), immeuble et arbre en briques de `_PROTO_VIDEO_MAP` v2 (29/11), MAMMOTH MART v11 publié (10/12), REX & CO. v17b publié (10/12, « Franchement, le T-Rex c'est top »), navire court (12/12), Fortune Vault v3 (13/12).
- **Vigiles remixés** (« Yes, put them in », 10/12).
- **Map** : zone 1 map035 (10/12), plan v2 (13/12, « Yes, launch it »), nettoyage de la DEV (11/12), murs invisibles (« bons », 13/12), tapis lot 1 (28/11).
- **Palmiers** Blender, importés par lui (09/12). **Pack Yasu** (08/11).

## Check-list avant d'envoyer à Clément

1. Le thème est reconnaissable à la silhouette (pas de plastique) : matières lisibles (cuir, os, bois) ; jugé à hauteur d'yeux d'un joueur à côté d'un R15 (≈ 5 studs).
2. Style cohérent avec la zone 1 : studs ou facettes lisses selon l'objet, pas de tenons sur le décor, pas de semis de petits éléments.
3. Aucun socle, aucun support, une seule version visible par objet.
4. Taille de la salle mesurée (identique à celle des autres magasins, ± 0,5), magasin au milieu de la zone, vitrine au bord de la route, rien devant la vitre sauf les présentoirs.
5. Aucune fausse porte ni détail qui ressemble à une entrée ; la vitre est lisible comme cible.
6. Rien ne dépasse du couloir ; le magasin ne domine pas la rue ; les murs invisibles couvrent la nouvelle emprise ; aucun trou de sol, aucun z-fighting.
7. Noms, tags, pivot, face avant vers la rue, triangles dans le budget ; caisse creuse ; raretés lues dans `Config`.
8. Aucune zone existante validée n'a été recolorée ni déplacée sans demande.
9. Pas de Meshy lancé sans coût annoncé et accordé ; le code d'import est donné avec le chemin complet entre guillemets.
10. J'ai comparé à la planche validée (et à la barre de qualité de la zone 1) et je dis ce qui reste à regarder en jeu.
