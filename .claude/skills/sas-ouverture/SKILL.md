---
name: sas-ouverture
description: Règles durables de Clément pour l'ouverture des caisses de Steal a Shop (cinématique, caisse, taps et LUCK, index qui défile, « 1 IN N », poids et titres de poids, mutations, rythme, caméra, textes animés, son de l'ouverture). À utiliser dès qu'on conçoit, filme, juge ou règle l'ouverture d'un colis (VFX-011, VFX-005, SON-010, BOX-001), ou qu'on écrit un brief pour Astra ou pour Cantin sur ce sujet.
---

# Ouverture des caisses : ce que Clément veut et refuse

C'est le sujet où il a refusé le plus de versions (essai 3b « AI slop », tour 6 « une catastrophe », v20 « 2 sur 10 »). Il veut : « il faut que moi, j'aie envie de rouvrir une boîte » (14/12). Source : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (lignes d'ouverture et de ressenti, 09/12 au 15/12) et `Stealashop/docs/claude/taches/VFX-011.md`. Les règles générales de VFX sont dans `aura-vfx`, celles du son dans `sound-design`, celles de l'UI dans `sas-ui`.

## Mise à jour

Chaque retour de Clément sur ce domaine s'ajoute ici dans le même tour (Toujours / Jamais / Validé, daté), en plus de sa ligne dans Gouts_de_Clement.md. Une nouvelle règle qui en contredit une ancienne la remplace.

## Références

- **Ouverture v22b validée le 15/12** (démo `tools/clement/colis_ouverture_v22_demo.luau`, film `Captures/2026-12-13_VFX011/v22b_film_Or.mp4`) **et ouverture validée par Clément (10/12), confirmée en PROD voulue le 11/12 : « Yes, this one »** : `References/VFX/Apercus/2026-12-10_ouverture_v5/essai4/v5_essai4.mp4` (et `cote_a_cote_essai4.mp4` avec la référence). Fiches : `_Vault/VFX/FX_Unbox_VFX005.md`, `_Vault/VFX/2026-12-10_Ouverture_v5_lecons.md`, `_Vault/UI/Textes_animes_ouverture.md` (style et animations de texte, valeurs sourcées), textures `FX/Ouverture_VFX005/Textures/fx_ids.csv`. On y regarde : le ressort sur la ligne du poids, les paliers 99 → 100 et 999 → 1 000, le halo or, COLOSSAL!, le trèfle à gauche de LUCK.
- **Référence du texte** : `References/VFX/Benchmarks/2026-12-09_ouverture_ref_mutation/` (`mutrationanimation.mp4` à partir de 1 min 33, `texte_reference_capture.webp`, `analyse/fiche.md`, `analyse/ressort_mesures.md`).
- **Référence « jeu de l'œuf lancé dans l'espace »** (« le sound design est top, les effets sont top, une tension palpable même sur une petite ouverture », 14/12) : `References/Jeux/Video_Clement_2026-12-14_oeuf_espace/` (`conducteur/conducteur.md`, `comparaison.md`, `analyse_gemini_expert.md`, `analyse.md`, planches d'ouverture, `t02_0m02_jauge_appuyer.jpg`). Qui fait une version **doit analyser lui-même la vidéo**, pas un résumé (14/12).
- **Référence « jeu à plus de 60 000 joueurs »** (14/12) : `References/Videos/2026-12-14_jeu_60k_ouverture/reference_clement_2026-12-14_1937.mp4`, extraits `Captures/2026-12-14_Analyse_60k/`, analyse `docs/claude/vfx/VFX-011_analyse_jeu_60k.md`, note `_Vault/VFX/Reference_jeu_60k_ouverture_2026-12-14.md` (bulles ×2, zooms ×2, level up, index qui défile, notifications).
- **Autres références aimées** : Casser et Voler (conteneur qui blanchit avec cadenas, particules au reveal, barres en fer qui se retirent, 30/11) ; Throw a Seed et Break and Steal an Egg (références pour le défilé et la teinte de l'écran) ; `References/Jeux/Jeu_oeufs_30k_2026-12-09/` ; `Videos/Benchmarks/2026-12-12_jeu_reference_oeufs/` et `_jeu_3k_CCU/` (VFX de l'épée, animation du début).
- **Journal des versions** : `docs/claude/vfx/VFX-011_ouverture_astra.md` (v1 à v21), démos `tools/clement/colis_ouverture_v15_demo.luau` et suivantes, films `Captures/2026-12-13_VFX011/`, sons `docs/claude/taches/SON-010.md`.
- **Leçons de versions** : `_Vault/VFX/2026-12-09_Ouverture_v4_lecons.md`, `..._tour6_critique_ChatGPT.md`.

## Toujours

### Méthode
- **Avant une nouvelle version : analyser soi-même la vidéo de référence** de Clément (séquences, timing, animations), **d'abord la copier telle quelle, puis l'interpréter** pour notre jeu (15/12). Méthode imposée sur l'essai 3b : vidéo, critique ChatGPT, on refait sans s'arrêter tant que ce n'est pas pareil (09/12).
- **Chaque brief à Astra contient le socle validé à garder** : « Pourquoi j'ai l'impression qu'on perd de la qualité avec les itérations » (15/12). Une note de ChatGPT ne vaut pas validation (ChatGPT avait noté 8,9/10 le tour 6 refusé, 09/12).
- **Faire la version dans la VRAIE map** (pas un prototype au sol qui bouge, v20, 15/12) et la juger en Play : « c'est l'impression que c'est pressé » ne se voit pas sur une planche (14/12).
- **Tout dans le vault** : chaque amélioration, bons points, choses à ne pas faire (`2026-12-09_Ouverture_v4_lecons`) ; chaque effet validé devient un `FX_*` dans les Assets (01/12).
- **Reprendre la v5 validée comme base** : texte, agrandissement, caméra, ressort ; les ajouts (v6 et suivantes) s'y ajoutent, ils ne la remplacent pas (13/12 : « reprendre les styles de texte du LAB, jamais ceux des anciennes ouvertures »).
- **Le son se juge dans Studio** : sur ce PC, les films sont muets (le son ne s'y enregistre pas) ; dire que le film est muet et faire écouter la démo dans Studio ; le son suit chaque battement visible (13/12, 14/12).

### Le déroulé voulu (14-15/12, v10 à v15)
1. **Cinématique sans le joueur** (15/12, remplace le perso qui ouvre la caisse avec `Unbox_Open` des 10-14/12) : la caisse se pose au sol, seule à l'écran ; le joueur n'apparaît pas ; validé dans la v22b.
2. La caisse s'anime **comme si quelque chose bougeait dedans**, scintille et craque ; la **luck monte par paliers** (×1 → ×1,4, pause, nouveau bump), jamais linéaire, avec un petit choc à chaque palier ; elle reprend nos échelles `LuckTiers` (13-14/12). Des moments où le joueur **tape au bon moment** pour l'augmenter ; **les taps augmentent réellement la chance** du tirage (jugés par le serveur), jamais une luck affichée qui ne compte pas (15/12, L-912). PERFECT / GOOD s'écrit **dessous**, sans remplacer LUCK ni le trèfle (15/12).
3. La caisse **grossit peu** (au plus ≈ +25 %, selon la taille de l'objet ; un tout petit objet coupe l'animation), **devient de plus en plus blanche juste avant de s'ouvrir** (blanc mat comme Casser et Voler, jamais dorée ni teintée, 15/12), puis s'ouvre : **couvercle qui se relève comme un vrai coffre**, charnière arrière, petit rebond, jamais coupé en deux ni cassé (13/12). Boîte ouverte **creuse, avec de la lumière dedans**, jamais pleine (14/12). Puis **la caisse s'en va** (se désagrège), **pour toutes les raretés**, et l'objet **ne reste pas posé dessus** (13/12).
4. **L'index défile** (13-15/12) : silhouettes **noires, sur place, qui se remplacent** (jamais une roulette d'objets en couleur : « entre pack et une roulette, bizarre, tu annules », 13/12), **par étapes** (défile → s'arrête sur un appât → le « 1 IN » monte → pause → repart), jamais linéaire, **croissant** du courant vers le rare (jamais un Secret puis un Commun ; un Commun = presque pas de défilé), plus long si l'objet est loin dans l'index ; la **rareté affichée monte avec l'index**. Faux arrêts silencieux d'environ 0,65 à 0,85 s dès Rare ; un seul long faux arrêt d'environ 1 s par défaut (14/12). Le défilé garde du temps d'écran (v9 : il fait 20 % de la durée en Commun, 42 % en Secret).
5. **Pendant le défilé, le « 1 IN » monte avec la chance de l'objet** (pas le poids). **Ensuite l'objet est posé, son poids monte et l'objet grandit avec lui**, avec le ratio du jeu (`Config/Weight`, `DisplaySize`), **par paliers (10 kg, 20 kg…) avec un bump à chaque palier**, et le « 1 IN » continue de monter (chance décuplée par le poids), puis la **mutation** le multiplie encore. Ordre : objet → poids → mutation (14/12, v10).
6. Révélation : l'objet **fait sa propre animation** (il grandit, tourne, se pose) ; il est **à la mesure de la caisse grossie** (jamais une caisse énorme puis un objet minuscule) ; le **poids affiché ne dépasse jamais le vrai poids** (il peut rester à 1 kg) mais le « 1 IN » monte toujours ; le **mot de taille (Big → Huge → Colossal…) suit le poids** (13-15/12). Le « 1 IN » **roule comme le poids** (valeurs intermédiaires, jamais d'images fixes 10 → 12 → 14) et se pose **juste sous l'objet** ; **aucune plaque** derrière lui (14-15/12).
7. Au-dessus de l'objet, dans cet ordre : **nom, mutations, poids, puis l'objet 3D, puis « 1 IN »** ; les textes **restent** affichés (15/12). On ne montre jamais le maximum de la chance : « ×3.40 LUCK », jamais « / ×5.00 » (10/12) ; on retire la trace des paliers (« ×1.40 / ×1.80 », 13/12).

### Rythme, caméra, effets
- **Durée selon la rareté** : « Épique jamais plus court que Rare » (14/12) ; une Commune courte, une Mythique longue et folle (13/12). Durées visées par l'analyse 60k : Common 4,2 s, Legendary 6,4 s, Secret 8,2 s ; v9 : 6,40 à 10,87 s selon la rareté. **« Beaucoup trop rapide »** (13/12), « pressé » (14/12), « trop rapide (4-8 s) » (15/12) : ne jamais raccourcir pour gagner du temps.
- **Pauses, bumps, moments de tension, faux départs, relâchement, révélation** : on doit avoir envie d'ouvrir et de voir l'objet (13/12). Hiérarchie nette par rareté (12/12).
- **Caméra** : pas trop loin (12/12), **plus haute, avec vue sur l'objet** (15/12), la caisse ne prend jamais tout l'écran ni ne recouvre les stats de l'objet (13/12) ; **zoom d'écran et petits flashs de bord** à chaque palier fort, comme quand on met un objet à l'abri dans la safe zone (14/12) ; **barres noires de cinéma** en haut et en bas pendant l'animation ; **teinte de l'écran selon la rareté**, plus sombre pour un objet sombre (à essayer, 14/12).
- **Effets** : vrais VFX natifs (pièces 3D, fragments, Neon, lumières, Beams, ParticleEmitters) ; éclairs sur la caisse qui la blanchissent (12/12) ; fumée et éclats du bois au démarrage des fragments, étincelles et rayons à la révélation. Paliers de poids : le compteur bute **juste avant un chiffre rond** (99, 999), l'objet **vibre** (sinus ±8 puis ±20 px), puis « bam » (flash, étoiles, texte qui gonfle), puis la montée reprend (10/12). **L'agrandissement fait ressort** : il rétrécit, regrandit, in et out, le texte du poids suit (10/12).
- **Le texte reprend le style validé** (`Textes_animes_ouverture.md`) : vrai TextLabel + UIGradient + UIStroke (jointure ronde) + ombre pleine ; Montserrat Heavy italique ; pile : petite ligne blanche (nom), gros mot crème → or à contour brun (rareté), ligne en couleur (poids puis taille), cote « 1 IN … » ; LEGENDARY! qui se réduit à COLOSSAL!. Vaut aussi pour le crochetage, les pops et SUPER LUCK! (10/12). **Luck avec le trèfle unique `FX_Clover_Single`, à gauche et collé à LUCK**, jamais l'icône à quatre trèfles (13/12, 15/12). Mutations : presque 1 chance sur 3 pendant Meteor Shower et Disco (12/12).
- **Sur l'écran de crochetage** (10/12, validé) : l'écran tremble au raté.
- **Pendant l'ouverture, le vigile ne campe pas à côté du joueur** : il passe sans le voir, et ne peut l'attraper qu'après (12/12).
- **Taille des caisses en crescendo par rareté** (BOX-001, 13/12) : commune ≈ 2,6 × 1,8 × 1,5 studs, puis ×1,17 / ×1,38 / ×1,63 / ×1,96 / ×2,38 / ×2,88 jusqu'à la secrète ; la Mythique beaucoup plus grosse que la Commune ; caisse creuse (08/12). La taille est portée par les modèles, pas par le code.

### Son de l'ouverture (SON-010, 14/12)
- **Il veut de la tension** : ticks qui **montent en hauteur par paliers et accélèrent** sous le défilement, **montée de tension**, **silence au faux arrêt**, **coup final selon la rareté**, paliers de poids et mutation qui montent. **Volume et vitesse (PlaybackSpeed) qui montent avec la tension**, chaque son calé sur l'événement visuel (« pas de changement d'intensité, ce n'est pas lié à ce qu'on voit »).
- **Toujours un fondu** de sortie (et d'entrée pour les nappes), même le silence du faux arrêt (fondu très court) : « les sons sont coupés net ».
- **Pendant le compteur : 2 ou 3 sons à la fois, chacun dans sa bande** (grave, médium, aigu), comme la référence ; ailleurs, un son par geste. C'est une **exception à « pas de couches, pas de note qui monte »** valable pour l'ouverture seulement.
- Défauts de la v10 non contredits : compteur et blanc réservés aux gros tirages, lumières qui baissent par étapes, musique coupée pendant le compteur.
- Les sons cités en référence : réactivité (chaque geste a une conséquence tout de suite), suspense (11 silhouettes en 2,2 s avec ralentissement), tics qui s'espacent pendant que la hauteur monte puis respiration avant la récompense (analyse 60k).
- **Hors bibliothèque Roblox** : seulement des **packs gratuits**, licence vérifiée (usage commercial, mise en ligne sur Roblox) ; dire le nom, le lien, la licence à Clément ; jamais extraits d'un jeu (14/12, 12/12).

## Jamais

- **Jamais de PNG ni de planche toon pour l'animation** : « c'est pas du tout des PNG qu'il faut utiliser pour les animations. C'est du VFX » (29/11) ; jamais de blanc plat posé sur la caisse qui se lit comme un bug (29/11) ; jamais de Highlight sur la caisse (29/11) ; jamais de formes Neon qui imitent un halo ni de sphères laides (12/12, 13/12 règle VFX-008).
- **Jamais d'arc tournant d'une seule couleur qui n'apparaît ni ne disparaît, ni d'éclair posé dans une colonne de lumière** (09/12, tour 6) ; jamais d'éclair ratés (12/12) ; **« les particules, c'est trop »** (14/12) : revoir leur design, moins de particules, moins « cheap » (15/12).
- **Jamais la version « cartes 2D » ni le carrousel 3D** (17/11) ; jamais une roulette d'objets en couleur (13/12) ; jamais voir ce qu'on a avant la fin : l'objet est noir, seulement à la fin sur le bon objet il se découvre en couleur (17/11).
- **Jamais « AI slop »** (09/12, essai 3b) ; jamais de caisse énorme puis un objet minuscule (13/12) ; jamais une caisse qui prend tout l'écran (13/12) ; jamais « l'objet qui bouge dans tous les sens » (12/12).
- **Jamais la caisse dorée ni teintée** : elle blanchit (15/12).
- **Jamais reprendre l'objet en main à la fin** (15/12, v20) ; jamais le sol qui bouge ; jamais l'objet qui reste posé sur la caisse (13/12).
- **Jamais un son seul sans changement de tonalité, sans tension, coupé net, ou sans lien avec ce qu'on voit** (14/12) ; jamais « Unbox_Suspense » (retiré v9) ; jamais des sons de bulles sur les coups du colis (L-386) ; **27 candidats de l'ouverture v12 : aucun retenu** (14/12), ne pas les reproposer tels quels.
- **Jamais un film muet présenté sans le dire** (le son s'écoute dans Studio) ; jamais valider sur la note de ChatGPT.
- **Jamais un « 1 IN » dans le mauvais sens** (v10 : le « 1 IN » ne suit pas le poids pendant le défilé) ; jamais un poids qui dépasse le vrai poids ; jamais une luck qui ne compte pas ; jamais montrer le maximum de chance.
- **Jamais lui faire attendre de devoir demander** : dès qu'une version est prête, elle lui est montrée (14/12).

## Validé

- **17/11** : « on ne doit pas voir ce qu'on a ; on doit voir le colis qui grossit en fonction de la chance… l'objet est en noir… seulement à la fin, sur le bon objet, il se découvre en couleur ; avec de belles particules ».
- **09/12** : le texte (petite ligne blanche, gros mot doré à contour brun, ligne verte, cote en gros italique) et l'agrandissement de la v4.
- **10/12** : **ouverture v5, essai 4 (VFX-005)** : ressort sur la ligne du poids, paliers 99 → 100 / 999 → 1 000 avec vibration, « bam », halo or continu, LEGENDARY! → COLOSSAL! ; `Unbox_Open` ; crochetage (maquette `L713_textes_ouverture.mp4`) ; textures `FX_UnboxTex_*` publiées au nom du groupe.
- **11/12** : « Yes, this one » = `v5_essai4.mp4` est l'ouverture voulue dans le jeu.
- **13/12** : l'ouverture d'Astra v1 « va dans le bon sens » (couvercle charnière, chance par paliers, son qui suit) ; la **v3** : index qui défile avec baits et « 1 IN » qui monte, caisse qui s'en va pour toutes les raretés ; luck au style de l'essai 4 avec trèfle à gauche.
- **14/12** : la **v7 d'Astra « plutôt nice »** (deux mains, couvercle qui résiste, bonds, fragments) ; v10 : « la police, c'est nice, le concept est plus nice ».
- **15/12** : **v15 « pas si mal »** (caisse qui bouge → lumière qui sort → ouverture → index lancé « comme dans l'espace »).
- **15/12 : ouverture v22b VALIDÉE** (Astra v15c + corrections : caméra plus haute, caisse qui blanchit, taps qui montent la LUCK avec PERFECT dessous, index croissant en silhouettes, affichage du LAB nom / rareté / poids, « 1 IN » qui roule sous l'objet, titres de poids, mutation Gold, flash sous les bandes noires). Démo `tools/clement/colis_ouverture_v22_demo.luau`, film `Captures/2026-12-13_VFX011/v22b_film_Or.mp4`, envoyée à Cantin (L-912). **C'est le socle validé à garder** dans tout brief suivant (avant elle : « toujours pas la bonne », 13/12 ; PROD « pire qu'avant », 12/12 ; v20 « 2 sur 10 », 15/12).
- **15/12** : les taps sont les **réussites du crochetage** (roue et aiguille du 10/12, au plus 4, +1,5 de vraie chance chacune, jusqu'à ×7), choix de Cantin validé par Clément ; la jauge verticale de la démo v22b n'est pas reprise.

## Check-list avant d'envoyer à Clément

1. J'ai **regardé moi-même la vidéo de référence** (œuf dans l'espace, jeu à 60k) et je cite ce que j'ai copié avant d'interpréter.
2. Le socle validé (essai 4 du 10/12 : texte, ressort, paliers 99 → 100, halo or ; et la **v22b du 15/12**) est **présent** ; rien de validé n'a régressé.
3. Le film est fait dans la vraie map (pas une planche) ; je dis qu'il est muet et que le son s'écoute dans Studio.
4. La durée est plausible (≥ ordre de grandeur de la v9 : 6 à 11 s selon la rareté), Épique ≥ Rare, **rien de « pressé »**.
5. La caisse devient **blanche** (jamais dorée), grossit **au plus ≈ +25 %**, s'ouvre en vrai coffre, est **creuse**, puis **s'en va** ; l'objet est à l'échelle de la caisse et fait sa propre animation.
6. L'index défile **en noir, sur place, par étapes**, croissant, avec faux arrêts ; **« 1 IN » dans le bon sens** (chance de l'objet, puis poids, puis mutation), qui roule, sans plaque derrière.
7. Le poids monte par paliers avec bump et vibration avant un chiffre rond ; le poids affiché ≤ le vrai poids ; le mot de taille suit.
8. Les textes reprennent **le style du LAB** ; trèfle unique à gauche de LUCK ; PERFECT / GOOD dessous ; aucun maximum affiché.
9. Le son : tension qui monte (tonalité, volume, vitesse), silence au faux arrêt, coup final par rareté, **fondus partout** ; 2 à 3 sons seulement pendant le compteur.
10. Caméra assez haute avec vue sur l'objet ; caisse jamais plein écran ; stats lisibles et non superposées ; zoom et flashs de bord aux paliers forts.
11. Pas de PNG plat, de Highlight, de forme Neon en faux halo, de sphère, de particule en excès.
12. Je dis ce qui n'est **pas vérifié** (écoute, Play téléphone, tirage serveur) et je ne dis pas « validé ».

## Arbitrages par la date (15/12)

- **Joueur invisible** : la cinématique sans le joueur (15/12, v22b validée) remplace « le perso ouvre la caisse » (13-14/12).
- **Qui grandit** : les caisses grandissent en crescendo selon leur rareté (BOX-001) ; pendant l'ouverture la caisse bouge, blanchit et s'ouvre ; après la pose, c'est l'objet qui grandit avec son poids (v22b validée).