# VFX-011 · Reframe et sharpen du brief v15 (15/12/2026)

Méthodes « reframe » et « sharpen » (plugin pstack) appliquées au brief v15 destiné à Astra. Brief réécrit : `prompt_vfx011_v15_sharp.md` (dossier temporaire de la session du Chef de projet).

**Lu avant d'écrire** : le brief v15 (mots de Clément du 15/12) ; `References/Jeux/Video_Clement_2026-12-14_oeuf_espace/` (`conducteur/conducteur.md`, `conducteur/comparaison.md`, `analyse_gemini_expert.md` sections 1 et plan final, `analyse.md` pour la jauge, planches `planche_ouverture_1.jpg` et `_4.jpg`, image `t02_0m02_jauge_appuyer.jpg`) ; images clés v21 `v21_cles_Or.jpg` et `v21_cles_Grosse.jpg` ; journal `VFX-011_ouverture_astra.md` (v11 à v14b) ; `_Vault/VFX/Roqer_savoir_faire_VFX.md` ; `_Vault/Savoir/Gouts_de_Clement.md` (ouverture, colis, son, VFX). Code lu, sans rien modifier : `Config/Unbox.luau` (`New.HitLuck`), `Config/ShelfOpen.luau`, `Config/Monetization.luau` (`Crate`), `Config/DisplaySize.luau`, `Shared/LuckTiers.luau`, les contrôleurs qui lisent `PolicyService`.

**Deux faits du code qui changent la lecture du brief**
- Aujourd'hui, la chance qui monte pendant les coups est **un affichage** : `Unbox.New.HitLuck` dit que l'objet est tiré avec la chance de base (décision de Cantin du 28/11, a526). Le tirage a lieu **avant** l'animation (journal v11 : « les gains sont fixés avant l'animation »).
- La caisse Exclusive (Robux) tire ses objets **à l'achat**, selon des cotes publiées (`Monetization.Crate`, `Odds`), derrière `PolicyService` (`ArePaidRandomItemsRestricted`). Son ouverture passe par la même scène que les colis offerts (`Unbox.RevealSpot`).

---

## A. Reframe

### 0. Trois problèmes que la description peut nommer

| Problème possible | Le terme qui le nomme | Le signe qui le distingue des autres |
|---|---|---|
| Une **mise en scène de révélation** d'un résultat déjà tiré (comme l'animation de tirage d'un gacha) | séquence de révélation, découpée par une **feuille de montage** (cue sheet) | Le résultat est connu avant la première image ; rien de ce que fait le joueur ne le change. |
| Un **mini-jeu de timing** qui modifie un tirage | **QTE** jugé par des **fenêtres de frappe** (PERFECT / GOOD / MISS), sous **autorité serveur** | Le résultat d'un tap arrive au serveur **avant** le tirage et entre dans son calcul. |
| Un problème d'**affichage honnête des probabilités** | **objets payants au hasard**, cotes réelles, **illusion de contrôle** | La scène montre des chiffres de chance et de cote, et elle sert aussi à une caisse achetée en Robux. |

**Le plus probable : le premier, avec le deuxième enfermé dedans.** Clément parle d'une « cinématique » et décrit ce qu'on voit. Astra ne travaille qu'en Edit. Le code tire l'objet avant l'animation. Mais les taps (« appuyer au bon moment pour augmenter la luck ») sont le seul endroit où le joueur agit : à cet endroit précis, il faut trancher entre le deuxième problème (le tap compte vraiment) et le troisième (il ne compte pas, donc la scène ne doit pas prétendre qu'il compte). Les termes ci-dessous servent les trois, classés par l'ampleur du changement qu'ils entraînent dans ce qu'on construit.

### 1. Les termes (12, du plus au moins structurant)

**1. Autorité serveur (le moment où le tirage est engagé)**
- *Sens* : le serveur est la seule source de vérité ; le client ne fait que rapporter ses entrées, et il prédit leur effet pour masquer la latence.
- *Dans la description* : « appuyer au bon moment pour augmenter la luck ».
- *Où on l'emploie ainsi* : le modèle d'autorité serveur de Roblox, https://create.roblox.com/docs/projects/server-authority (le serveur est la seule source de vérité, les clients ne sont crus que sur leurs propres entrées, avec prédiction et correction).
- *Ce que ça permet de demander* : « le tirage se fait-il avant ou après les taps ? Si après : les temps des taps partent au serveur, qui les juge contre son propre calendrier, avec une tolérance, et plafonne le bonus. »

**2. Objets payants au hasard (paid random items)**
- *Sens* : règle Roblox pour tout tirage payé ; cotes réelles en pourcentage montrées avant la dépense, somme à 100 % ; ce qui augmente les cotes doit être expliqué avant l'achat et les cotes affichées doivent rester les vraies ; joueurs exclus par `PolicyService`.
- *Dans la description* : la scène s'applique aussi à la caisse Exclusive achetée en Robux.
- *Où* : https://create.roblox.com/docs/production/monetization/paid-random-items (cotes avant la dépense, pourcentages qui somment à 100 %, explication des augmentations de cotes, `ArePaidRandomItemsRestricted`). La page ne dit rien sur les animations elles-mêmes.
- *Ce que ça permet de demander* : « sur la caisse Exclusive, pas de tap qui prétend changer la chance, puisque l'objet est tiré à l'achat avec des cotes publiées ; ou bien une variante de la scène sans compteur de chance. »

**3. QTE (quick time event)**
- *Sens* : une action demandée au joueur peu après une consigne à l'écran, au milieu d'une cinématique. Critique classique : le regard quitte l'animation pour la consigne.
- *Dans la description* : « des tics où les gens doivent appuyer au bon moment ».
- *Où* : https://en.wikipedia.org/wiki/Quick_time_event (définition, et la critique de l'attention détournée de l'animation).
- *Ce que ça permet de demander* : « le repère de timing vit **sur la caisse** (la secousse est le temps fort), pas dans une jauge sur le côté qui tirerait le regard ; mesurer la distance à l'écran entre le repère et le centre de la caisse. »

**4. Fenêtre de frappe et jugement (hit window, judgement)**
- *Sens* : l'intervalle de temps autour du temps fort dans lequel un tap vaut PERFECT, GOOD, ou rien.
- *Dans la description* : « un tap au bon moment = PERFECT!, un tap moyen = GOOD!, raté = rien ».
- *Où* : osu!, https://osu.ppy.sh/wiki/en/Beatmap/Overall_difficulty : fenêtres en millisecondes, fonction de la difficulté (300 : 80 − 6 × OD ; 100 : 140 − 8 × OD ; 50 : 200 − 10 × OD). Au réglage le plus indulgent (OD 0) : ±80, ±140 et ±200 ms.
- *Ce que ça permet de demander* : « des fenêtres en ms, en constantes, et un banc qui envoie des taps à −200…+200 ms du temps fort et compare la classe obtenue à un tableau écrit à la main. »

**5. Préavis (preempt) et repère d'approche**
- *Sens* : le repère apparaît un temps fixe avant le moment où il faut taper, et converge vers lui ; le joueur lit le moment au lieu de le deviner.
- *Dans la description* : « un repère de timing clair montre quand taper ».
- *Où* : osu!, https://osu.ppy.sh/wiki/en/Beatmap/Approach_rate (l'objet apparaît à X − preempt ; preempt = 1 200 ms au réglage moyen AR 5) et https://osu.ppy.sh/wiki/en/Gameplay/Hit_object/Hit_circle (le cercle d'approche rétrécit ; on tape quand il recouvre la cible).
- *Ce que ça permet de demander* : « un préavis fixe, le même pour chaque tap, assez long pour lire le repère sur téléphone (V0 1,2 s) ; donc des temps forts espacés d'au moins le préavis. »

**6. Paramètre de jeu qui pilote le son (game parameter, RTPC)**
- *Sens* : une valeur du jeu (ici la chance, puis le poids) poussée en continu vers le moteur audio, qui en déduit hauteur, volume, cadence des tics par des courbes.
- *Dans la description* : « la hauteur monte avec la luck et le poids ».
- *Où* : l'intégration Wwise pour Godot, https://github.com/alessandrofama/wwise-godot-integration/wiki/Setting-RTPC-Values (le code du jeu fixe la valeur d'un paramètre `RTPC` sur un événement, ou en global ; la page ne développe pas le sigle). Côté Roblox : `AudioPitchShifter` monte ou baisse la hauteur **sans changer la vitesse**, et `AudioAnalyzer` mesure volume et fréquences, https://create.roblox.com/docs/audio/effects.
- *Ce que ça permet de demander* : « une seule fonction chance → (hauteur, volume, intervalle des tics) et poids → (hauteur, volume), appliquée à chaque son ; la courbe en tableau dans le journal. »

**7. Séquence en données (cue sheet, timeline)**
- *Sens* : la cinématique est une liste d'événements datés (image, caméra, texte, son, fenêtre de tap) jouée par une seule horloge ; les trois cas sont la même séquence avec d'autres données.
- *Dans la description* : « c'est comme une cinématique » et les durées par cas.
- *Où* : Unity Timeline, https://docs.unity3d.com/Packages/com.unity.timeline@1.8/manual/index.html (outil pour créer du contenu cinématique, des séquences de jeu, des séquences audio et des effets de particules).
- *Ce que ça permet de demander* : « écrire la feuille de montage des trois cas **avant** le code, et pouvoir rendre la scène à n'importe quel instant t pour mesurer et photographier en Edit. »

**8. Zone sûre de l'écran (safe area)**
- *Sens* : la partie de l'écran libre de la barre Roblox du haut et des encoches.
- *Dans la description* : « le repère doit être lisible sur téléphone » ; les textes en haut, comme la référence.
- *Où* : https://create.roblox.com/docs/ui/on-screen-containers (`ScreenInsets` par défaut `CoreUISafeInsets` : les éléments restent hors de la barre du haut et des découpes d'écran ; recommandé pour une UI interactive).
- *Ce que ça permet de demander* : « mesurer en 844 × 390 et 667 × 317 que le trèfle, le compteur, le texte du haut et le repère de tap sont dans la zone sûre et sous les bandes noires ». Dans les images clés v21, le compteur « ×1.00 LUCK » est en haut à gauche, à l'endroit des boutons Roblox sur téléphone. La règle du projet dit aussi « rien d'important en haut de l'écran » : la référence met son unique texte en haut, il faut le mesurer.

**9. Seuil de flash (general flash threshold)**
- *Sens* : pas plus de trois flashs par seconde ; un flash est une paire de variations opposées de luminance d'au moins 10 % ; règle plus stricte pour le rouge saturé.
- *Dans la description* : implicite (scintillements, craquements, paliers, blancs).
- *Où* : WCAG 2.3.1, https://www.w3.org/WAI/WCAG21/Understanding/three-flashes-or-below-threshold.html.
- *Ce que ça permet de demander* : « compter les paires de variations de luminance plein écran par seconde sur les trois films ; viser ≤ 3 par seconde ». La Grosse de la référence enchaîne 4 paliers colorés à 0,37–0,40 s, plus la montée au blanc ; la v21 teint tout l'écran en violet à 20,0 s.

**10. Décalage de latence (offset)**
- *Sens* : le retard propre à l'appareil entre le moment voulu et le moment où le tap ou le son arrive ; les jeux de rythme le règlent par une calibration.
- *Dans la description* : « appuyer au bon moment », sur téléphone.
- *Où* : osu!, https://osu.ppy.sh/wiki/en/Client/Options/Offset_Wizard (calibration de l'« universal offset » de l'appareil quand les sons semblent décalés partout).
- *Ce que ça permet de demander* : « des fenêtres assez larges pour absorber la latence d'un téléphone, un seul endroit dans le code pour un décalage, et des mesures de vrais taps de testeurs avant de fixer les valeurs ».

**11. Illusion de contrôle (skill cues)**
- *Sens* : tendance à surestimer son influence sur un résultat de hasard, renforcée par des signes d'habileté (choix, compétition, adresse).
- *Dans la description* : « PERFECT! » et « plus de luck » sur un tirage.
- *Où* : https://en.wikipedia.org/wiki/Illusion_of_control (Ellen Langer, 1975 ; exemples des dés lancés plus fort pour un grand nombre et des billets choisis soi-même).
- *Ce que ça permet de demander* : « si le tap ne change pas le tirage, ne pas écrire qu'il augmente la chance ; s'il le change, montrer la chance vraiment utilisée ».

**12. Quasi-échec (near-miss)**
- *Sens* : un échec présenté tout près de la réussite, qui donne envie de recommencer.
- *Dans la description* : implicite ; c'est le « dernier perdant le plus rare » et le faux arrêt du conducteur.
- *Où* : https://en.wikipedia.org/wiki/Near-miss_effect (exemple de machine à sous, référence à Clark et al. 2009 ; la page note aussi que les résultats des études sont mitigés).
- *Ce que ça permet de demander* : « garder le quasi-échec sur les colis volés ; décider à part s'il reste sur la caisse payée ».

### 2. Trois champs voisins qui ont résolu la même forme de problème

**Jeux de rythme (osu!)**
- *Ce qui se transpose* : fenêtres en ms, préavis fixe, repère qui converge vers le temps fort, retour immédiat PERFECT / GOOD, calibration du décalage, temps fort annoncé par le son autant que par l'image.
- *Où l'analogie casse* : osu! a des centaines de notes sur une musique et un joueur qui s'entraîne ; ici, 3 à 5 taps dans une scène unique, pour un joueur qui n'a pas choisi un jeu de rythme. Le téléphone ajoute sa latence, le serveur la sienne si le tap compte.
- *Termes qui reviennent* : fenêtre de frappe, préavis, décalage, jugement.

**Machines à sous et gacha**
- *Ce qui se transpose* : la mise en scène de la révélation (ralentissement, arrêt, faux arrêt), des célébrations qui grandissent avec le résultat, le son comme récompense.
- *Où l'analogie casse* : ces procédés servent aussi à pousser à rejouer de l'argent. Notre public compte des mineurs. Une caisse est payée en Robux, les autres sont volées.
- *Termes qui reviennent* : quasi-échec, illusion de contrôle, et **pertes déguisées en gains** : un résultat inférieur à la mise accompagné d'une musique de victoire (Mike Dixon, université de Waterloo, https://uwaterloo.ca/news/what-does-winning-sound-you). Chez nous : une fanfare PERFECT et « luck » sur un Commun tiré d'une caisse payée.

**Montage de cinéma et principes d'animation**
- *Ce qui se transpose* : caméra immobile quand le contenu parle, une coupe cachée sous un blanc, silence avant le coup, anticipation avant l'action, feuille de montage.
- *Où l'analogie casse* : un film se voit une fois, l'ouverture se rejoue des centaines de fois. Il faut un Commun court ou passable et des durées qui dépendent des données (poids, cote). Le QTE casse le spectateur passif.
- *Termes qui reviennent* : **anticipation** (préparer le public à l'action, https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation), feuille de montage, QTE.

### 3. Ce que Clément n'a pas dit, mais qui compte

1. **Le tap compte-t-il vraiment ?** Le code tire l'objet avant l'animation, et le bonus des coups est un affichage (a526). Avec des taps « pour augmenter la luck », il faut choisir :
   - **(A) tap réel** : le serveur tire après les taps ;
   - **(B) tap pour le spectacle** : sans prétendre changer la chance.

   Sur la caisse Exclusive, l'objet est tiré à l'achat : un tap n'y peut rien.
2. **Triche.** Si le tap compte, un tricheur fera toujours PERFECT. Il faut un bonus petit et plafonné, et des temps jugés par le serveur avec une tolérance.
3. **Le regard.** Un repère sur le côté vole l'attention à la caisse (critique du QTE). La référence met sa jauge à côté du joueur, avant la scène, pas pendant le craquement.
4. **La 20ᵉ ouverture.** Un Commun de 10 s avec des taps obligatoires à chaque fois. La référence propose « appuyer pour passer » à partir de la 5ᵉ ouverture. Avec des taps, passer et taper se disputent le même doigt.
5. **Le cadre.** La caisse entre dans le champ en tombant (« entière visible tout le temps » ne vaut qu'à partir de l'atterrissage). L'objet grandit jusqu'à `DisplaySize.GrowthFor` : il peut sortir du cadre ou passer sous le texte du haut.
6. **Zone sûre et bandes** sur téléphone (terme 8) ; v21 met le compteur à l'endroit des boutons Roblox.
7. **Flashs** (terme 9) : paliers colorés rapprochés, blancs plein écran, teinte violette plein écran.
8. **Le jeu autour.** 10 à 25 s sans avatar à l'écran, dans un couloir où l'on se frappe et où passent les vigiles : protection du joueur, retour des commandes (côté Cantin ; `GuardBlindDuringUnbox` existe déjà).
9. **Deux nombres différents.** « ×N LUCK » est une **entrée** du tirage. « 1 IN N » est la **rareté du résultat** (l'inverse de sa probabilité : objet, puis objet et poids, puis mutation). Le 1 IN monte avec le poids parce qu'un objet lourd est plus rare, pas parce que la chance augmente.
10. **Le téléphone** : 10 à 20 émetteurs par geste au plus (note Roqer), et rien qui traîne après la scène.

### 4. La description réécrite avec ces mots

Une **séquence de révélation** sans avatar : caméra fixe, bandes noires, une feuille de montage par cas (Commun ≈ 10 s, Or ≈ 14 s, Grosse ≈ 25 s, rythme du conducteur de la référence).

1. **Arrivée.** La caisse chute dans le champ et se pose : impact, petit rebond, poussière, puis le silence de la référence.
2. **Anticipation interactive.** À chaque secousse, scintillement ou craquement, le multiplicateur « ×N LUCK » monte par paliers (un seul trèfle).
   - Les secousses sont des **temps forts de QTE**. Un **repère d'approche** posé sur la caisse apparaît avec un **préavis** fixe. Le tap est jugé par des **fenêtres** PERFECT / GOOD (raté = rien).
   - Selon le point d'engagement retenu avec Cantin, le résultat du tap entre réellement dans le tirage côté serveur, ou il ne fait que célébrer sans prétendre changer la chance.
   - Sur la caisse Exclusive, les cotes publiées restent les vraies.
3. **Révélation.** Le couvercle se soulève d'un bloc, la caisse éclate. La roulette des silhouettes de l'Index défile, chacune avec sa rareté et sa cote. Le **quasi-échec** tombe sur le dernier perdant. L'objet apparaît dans ses vraies couleurs, puis son nom.
4. **Escalade du poids.** L'objet posé grandit par paliers (`DisplaySize`), avec un ressort. Le poids monte jusqu'au vrai poids. La **cote du résultat** « 1 IN N » monte avec lui jusqu'à la valeur `ItemOdds`. Un seul texte à la fois.
5. **Son.** Il est piloté par **paramètres** (chance, puis poids) : hauteur, volume et cadence suivent ces valeurs. Une voix par événement, des fondus, des silences avant les temps forts.

Tout reste lisible et sûr sur téléphone : textes et repère dans la **zone sûre**, repère d'au moins 44 px, au plus 3 **flashs** par seconde.

---

## B. Sharpen

### 1. Ce qu'un très bon professionnel ferait ici, et que le brief ne demande pas

- **Trancher le point d'engagement avant toute image** : tap réel (tirage après les taps, jugé par le serveur, bonus plafonné) ou tap de spectacle (sans mot « luck » qui ment). Traiter la caisse Exclusive à part.
- **Écrire la feuille de montage des trois cas avant le code** : temps forts des taps, préavis, fenêtres, silences, sons, caméra, textes. Puis **animer sur le son** : on fixe les temps forts sonores, l'image se cale dessus.
- **Construire la scène comme des données jouées par une seule horloge**, rendue à n'importe quel instant, pour que chaque affirmation se mesure à une image précise en Edit.
- **Prototyper les choix concurrents et les mesurer** : deux ou trois formes de repère, deux cadrages, deux dessins des flashs. Garder ce qui passe les seuils, recommander, laisser le goût à Clément.
- **Penser à la 20ᵉ ouverture** : règle pour passer, Commun court, et une option de mouvement réduit et de flashs atténués.
- **Régler les fenêtres sur de vrais taps** de testeurs sur téléphone, pas à l'estime.
- **Faire relire la conformité** de la caisse payée.

### 2. La matière la plus brute, au lieu de ce qui a déjà été digéré

- La vidéo source `video.mp4` (30 i/s, son du jeu) sur les trois segments 0:01.6–0:12.3, 0:45.7–0:59.8 et 4:24.1–4:50.0, et les WAV par geste de `conducteur/son/sons_distincts/`, plutôt que `conducteur.md`. Plutôt aussi que `analyse_gemini_expert.md`, qui dérive de 1,5 à 2 s et invente des valeurs (ses propres réserves).
- Pour le repère de tap : les images brutes de la jauge (`t02_0m02_jauge_appuyer.jpg`, `t03_0m02_PARFAIT.jpg`, `r02_2m10_jauge_TRIPLE_THROW.jpg`), pas une description.
- Nos propres films `Captures/2026-12-13_VFX011/v21_film_{Commun,Or,Grosse}.mp4`, pour mesurer l'écart.
- Les vraies valeurs du jeu : `Config/Weight`, `DisplaySize.GrowthFor`, `ItemWeight.ScaleFor` et `SizeMutationFor`, `ItemOdds.OneIn`, `Shared/LuckTiers`, `ShelfOpen.LuckTable`, `Unbox.New.HitLuck`. Et les vrais modèles `BOX_*` et `ITM_*` du DEV.
- Les mots exacts de Clément (`Gouts_de_Clement.md`, 14 et 15/12), pas un résumé.
- Plus tard : les horodatages bruts de vrais taps sur téléphone (temps du tap moins temps fort prévu), relevés par des testeurs. Ils n'existent pas encore.

### 3. Méthodes et outils qu'il emploierait

- **Feuille de montage** en tableau, une ligne par événement : temps, image, caméra, texte, son, fenêtre de tap. Puis une **séquence en données** en Luau, une horloge `os.clock()`, une fonction qui pose la scène à l'instant t.
- **Banc de jugement** : taps simulés de −200 à +200 ms par pas de 10 ms autour de chaque temps fort. Les classes attendues sont écrites à la main d'après le tableau des fenêtres, jamais recalculées par la fonction testée.
- **Cadrage mesuré** : `Camera:WorldToViewportPoint` sur les 8 coins de la caisse et de l'objet, à chaque palier de poids, pour 844 × 390 et 667 × 317. Rectangle de la zone sûre et de la barre du haut (`GuiService`), s'il est lisible en Edit.
- **Lisibilité du repère** : taille en pixels (≥ 44 px), contraste avec les pixels du fond pris sur capture, distance au centre de la caisse.
- **Flashs** : luminance moyenne plein écran image par image (captures à 30 i/s sur les fenêtres de flash, ou calcul depuis la courbe de transparence du voile), comptage des paires de variations ≥ 10 % par seconde.
- **Son, sans écouter** : `AudioAnalyzer` (pic, RMS, spectre) sur le bus, FFT des WAV de la référence (déjà fait en v14). Instant d'attaque de chaque son contre son événement visuel. Hauteur qui monte avec la chance (`AudioPitchShifter` ou `PlaybackSpeed`). RMS des silences. Nombre de voix. Niveau nul à chaque arrêt. `AudioPlayer:GetWaveformAsync` est listé dans l'API (signature seulement, comportement en Edit à vérifier).
- **VFX selon Roqer** : `ParticleEmitter:Emit` avec `Drag`, `Beam`, `PointLight` dont la portée grandit pendant que la luminosité tombe. Compte des émetteurs et des particules vivantes par phase.
- **Test humain** : vraies ouvertures sur deux téléphones dans le jeu TEST, avec relevé des écarts de taps (Cantin et testeurs).

### 4. Ce qui, en dehors de toi et moi, montrera que c'est juste

- **La référence elle-même comme étalon** : temps des phases à ±1 image (33 ms), attaques sonores à ±33 ms et jamais en retard sur l'image, mêmes silences.
- **Les mesures automatiques passées**, chiffres à l'appui :
  - fenêtres justes sur le banc de taps ;
  - caisse et objet au plus gros dans le cadre ;
  - textes et repère dans la zone sûre ;
  - au plus 3 flashs par seconde ;
  - couleur de l'objet final non noire sur l'image rendue (pas seulement dans les propriétés) ;
  - au plus 3 voix et des fondus partout ;
  - budget de particules tenu.
- **De vrais joueurs sur de vrais téléphones** : la répartition PERFECT / GOOD / raté sur le jeu TEST, qui doit tomber dans la cible que Clément aura choisie.
- **Après la sortie** : taux de réouverture, temps entre deux ouvertures, taux de « passer », relevés par des événements d'analytique. C'est le « j'ai envie de rouvrir » de Clément, mesuré.
- **La règle Roblox écrite** pour la caisse payée : cotes avant l'achat, cotes vraies affichées.

---

## Liens ouverts et confirmés, liens retirés

**Confirmés le 15/12** (page ouverte, terme employé dans ce sens) :
- Roblox : `server-authority`, `paid-random-items`, `ui/on-screen-containers`, `audio/effects`.
- osu! : `Overall_difficulty`, `Approach_rate`, `Hit_circle`, `Offset_Wizard`.
- Wikipedia : `Quick_time_event`, `Illusion_of_control`, `Near-miss_effect`, `Twelve_basic_principles_of_animation`.
- Autres : W3C WCAG 2.3.1 ; Unity Timeline ; wiki `wwise-godot-integration` (RTPC) ; actualité de l'université de Waterloo (pertes déguisées en gains).

**Retirés, faute d'avoir pu les lire** :
- Clark et al. 2009 en direct (PMC derrière une vérification anti-robot, PubMed sans contenu, Cell en 403) : remplacé par la page Wikipedia qui le cite.
- Dixon et al. 2010, PDF de Waterloo (404) : remplacé par l'actualité de Waterloo.
- Reid 1986 (Springer derrière connexion, PDF illisible).
- Aide Wwise sur les RTPC (403).
- Documentation FMOD (page rendue en JavaScript, texte inaccessible).
- Page RTPC de Microsoft Flight Simulator (corps non atteint).
- Pages de classe `ScreenGui`, `Enum.ScreenInsets` et `AudioAnalyzer`, qui n'ont pas de description : remplacées par les guides Roblox ci-dessus.
