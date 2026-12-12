# Analyse : « [W4] +1 Évolution du tueur » (≈ 3 000 joueurs), vidéo du 12/12

- **Source** : `video_2229.mp4` (3 min 41 s, 1912 × 992, 30 i/s, avec le son), filmée par Clément dans la nuit du 12/12 sur un compte neuf (« Level 1, 0 Rebirths »). C'est donc un **premier lancement**. L'enregistrement commence à la fin de la carte-titre du boss : la première demi-seconde de l'intro manque.
- **Le jeu** : Roblox affiche « [W4👹] +1 Évolution du tueur », un titre traduit automatiquement. Le titre anglais serait « +1 Slayer Evolution » (non vérifié). Il appartient au groupe **Fluxzi** (vérifié, 715 k membres). C'est un « +1 » de frappe sur le thème des chasseurs de démons : on clique pour gagner de la Force, on franchit 17 étapes, et un boss final attend au bout.
- **Méthode** :
  - planches à 2 i/s pour la vue d'ensemble, 10 i/s pour l'intro, 30 i/s pour les mesures (une case = 33 ms) ;
  - couleurs lues au pixel, en hexadécimal ;
  - changements de plan détectés au seuil 0,1 ;
  - spectres pour le son.
- **Son** : je n'entends rien. **Tout ce qui touche au son est déduit des spectres.**
  - Le son de la capture est très faible (crête à −24 dB).
  - Il arrive **environ 100 ms après l'image**, et cet écart est le même partout (impact de l'intro, coups, casse). Il vient sans doute de la capture, pas du jeu.
- **Masqué** : une notification Windows apparaît de 52,1 à 58,4 s, en bas à droite. Elle est recouverte de noir dans les planches et les extraits.
- **Règle** : on reprend les techniques et les mesures. On ne reprend ni leurs personnages, ni leurs textes, ni leurs sons, ni leur logo, ni leur style anime (pinceau, kanji).

Fiches détaillées :
- [Fiche_VFX_epee.md](Fiche_VFX_epee.md) : le coup d'épée ;
- [Fiche_animation_debut.md](Fiche_animation_debut.md) : l'intro et l'arrivée dans le jeu.

## 1. Catalogue des moments

| Temps | Écran | Ce qui se passe |
|---|---|---|
| 0:00 – 0:19,7 | Intro | Cinématique de 19 s : le boss final, le héros lancé contre lui puis renvoyé « ÉTAPE 17 → 1 » jusqu'au départ, titre de l'objectif, la carte vue de haut |
| 0:19,2 – 0:19,7 | Jeu | Fondu d'entrée de 0,5 s, avec le HUD déjà en place. La barre du boss du serveur et les chevrons au sol arrivent à 0:19,9 |
| 0:19,9 – 0:26,5 | Tuto 1 | « Prenez votre personnage ! » : cadre jaune sur un présentoir, main qui pointe, chevrons jaunes au sol |
| 0:27 – 0:35 | Tuto 2 | « Entrez dans le couloir ! » : le cadre entoure la porte « Étape 1 · Force recommandée 10 » |
| 0:36 – 0:42 | Tuto 3 | « Battez les démons ! » : premier ennemi (30 PV), chiffres de dégâts, Force de 1 à 22 |
| 0:42,5 – 0:45,5 | Tuto 4 | « Prenez votre victoire ! » : une pastille au sol « +1 Victoire » |
| 0:46 – 0:55 | Tuto 5 | « Entraînez-vous ici ! » : mannequin en bambou, « 22 / 30 Force », premiers coups d'épée |
| 0:55 – 0:59,6 | Tuto 6 | « Renaissance ! » : fenêtre « Actuel ×2 ▷ Après la renaissance ×4 », avec ce qu'on perd et ce qu'on garde |
| 0:59,7 – 1:03,6 | Tampon | « TUTORIEL TERMINÉ ! » sur des rayons, « Ta victoire t'offre ta première aura ! ». Les offres « x2 Force » et « x2 Victoires » apparaissent à droite |
| 1:00,6 – 1:12 | Récompenses du jour | La fenêtre s'ouvre seule sous le tampon : 7 jours, le Jour 7 en arc-en-ciel. À 1:09, le Jour 1 réclamé dévoile un dé, puis « Prochaine récompense dans 01:29:27 » |
| 1:12,5 – 1:16 | Entraînement | Coups sur le bambou, « CHOP! », « CRITICAL! +8 » |
| 1:16,5 – 1:32,5 | Boutique | Œuf en vedette, Game Pass, zones ×40 à ×800, personnages, packs, bouton « Cadeau ! » pour un ami |
| 1:33 | Palier | « LEVEL 4! » avec des confettis |
| 1:35 – 1:52 | Titres | Rouleau de hasard ; « NOUVEAU TITRE ! » avec rayons à 1:41 |
| 1:49,5 | Événement | « AKAZA VAINCU ! » : le serveur a battu le boss, le prochain arrive dans 4:00 |
| 1:53 – 1:58 | Auras | « NOUVELLE AURA ! » avec rayons à 1:56 ; grand flash blanc à 1:58,5 |
| 2:09,5 – 2:12,5 | Améliorations | 4 lignes « actuel → suivant », avec leur prix |
| 2:14 – 2:16 | Familiers | Grille avec raretés, bonus de ×1,25 à ×3 |
| 2:16,5 – 2:34 | Récompenses communautaires | 3 étapes : like, favori (fenêtre de Roblox), groupe (fenêtre de Roblox) ; barre 1/3 ; bouton RÉCLAMER |
| 2:36 – 2:45 | AFK | — |
| 2:46 – 3:00 | Entraînement | Combo jusqu'à « X29 HITS » ; « BRISÉ ! » et « BREAK BONUS! +403 » à 2:47,3 ; coup spécial avec bandeau à 2:55 |
| 2:49 – 2:52,5 | Boutique du boss | Onglets, monnaie du boss |
| 3:02,5 | Mondes | 4 mondes, dont 3 verrouillés |
| 3:06 – 3:09,5 | Renaissance 2 | Tampon « RENAISSANCE 2 ! » ; la Force retombe à 56 |
| 3:13 – 3:14,5 | Réglages | Volumes, « Réduire les effets », « Rejouer les cinématiques des boss » |
| 3:16 – 3:20 | Monde | Panneaux flottants « X1 / X3 / X10 / X40 Force » au-dessus des zones d'entraînement |
| 3:24 – 3:36 | Étapes 2 à 4 | Dash spécial, « DÉBLOQUÉ Étape 2/3 », puis la mort à l'étape 4 |
| 3:37 – 3:38 | Mort | « Tu es mort ! » : compte à rebours de 6 s, « Réanimer » (Robux) ou « Non », puis retour au départ |

La première minute, mesurée depuis la prise en main (0:19,7), face aux cibles du plan BENCH-OEUFS (A) :

| Étape | Chez eux | Nos cibles |
|---|---|---|
| Première action réussie (prendre le personnage) | ≈ 7 s | < 10 s |
| Premier ennemi battu | ≈ 21 s | premier colis ouvert < 25 s |
| Première récompense ramassée | ≈ 24 s | objet mis en sécurité < 40 s |
| Tuto fini et première aura | 40 s | objet exposé < 60 s |
| Cadeau du jour réclamé | ≈ 49 s | — |

## 2. Pourquoi ce jeu marche (5 raisons)

**La boucle, telle qu'on la voit** :
1. On frappe un mannequin pour gagner de la Force. Les zones d'entraînement vont de ×1 à ×40.
2. On bat les démons d'une étape, ce qui rapporte des victoires.
3. Les victoires paient les améliorations.
4. On fait une renaissance : la Force repart de zéro, avec un multiplicateur deux fois plus grand.
5. Les titres, auras et familiers, tirés au hasard, multiplient encore la Force.
6. On passe à l'étape suivante.

Par-dessus, un boss du serveur revient toutes les 4 min environ.

1. **La première minute est écrite.**
   - L'intro de 19 s montre le but (le boss) et la carte.
   - Le tuto donne ensuite 6 consignes en 40 s, chacune avec un cadre posé sur la cible.
   - À 1:00, le joueur a déjà pris un personnage, battu un ennemi, ramassé une victoire, frappé, fait une renaissance et gagné une aura. Puis les cadeaux du jour s'ouvrent.
2. **Chaque clic paie tout de suite.**
   - Les coups tombent toutes les 0,30 s.
   - Chaque coup donne un arc blanc, un flash sur la cible, des étoiles, un chiffre, le compteur de coups, la Force qui défile, des éclats et un son.
   - Cela fait **20 à 25 retours par seconde**.
3. **Il y a toujours un chiffre suivant.** Les étapes affichent leur « Force recommandée ». Il y a aussi une barre de niveau, des panneaux ×1 à ×40 dans le monde, la renaissance « ×2 ▷ ×4 » et les améliorations « actuel → suivant ».
4. **Beaucoup de collections, mais un seul rituel pour les dévoiler.** Titres (38), auras, familiers, dés : chaque gain arrive avec le même tampon (rayons qui tournent, « NOUVEAU … ! », rareté, bonus).
5. **Des raisons de rester et de revenir.**
   - Un boss du serveur revient toutes les 4 min environ, avec un compte à rebours et un bouton JOIN.
   - Les récompenses du jour s'ouvrent dès la fin du tuto, avec le gros lot du Jour 7 bien en vue.
   - Un cadeau communautaire se gagne en 3 étapes, et des pastilles rouges signalent ce qui attend.
   - Les offres Robux sont là où elles servent : réanimer à la mort, passer l'attente du boss, packs de Force dont la taille suit la progression. Leurs prix ne sont que des exemples, pas nos valeurs.

## 3. Écran par écran

### 3.1 L'intro
Le détail est dans [Fiche_animation_debut.md](Fiche_animation_debut.md). En bref :
- 15 plans en 19 s, soit 1,3 s par plan ;
- des barres noires de 10 % en haut et en bas ;
- une image d'impact : 1 image blanche, puis 4 images en noir et blanc contrasté ;
- un compteur « 17 → 1 » pendant le vol en arrière ;
- un flash d'atterrissage à 66 % pendant 100 ms, puis le titre de l'objectif ;
- pour finir, un fondu au noir de 0,57 s et un fondu d'entrée de 0,5 s.

### 3.2 Le tuto : un cadre sur la cible
**Chez eux**
- Images : `images/00m21s5_tuto_prendre_perso.jpg`, `images/00m29s0_tuto_cadre_porte.jpg`, `images/00m38s5_tuto_battre.jpg`. Extrait : `extraits/tuto_0m19-1m03.mp4`.
- **Une seule consigne à la fois**, en jaune `#F4EE36` avec un contour sombre. Elle fait environ 3,3 % de la hauteur et se place juste au-dessus du cadre.
- **Le cadre suit la cible à l'écran** (présentoir, porte, ennemi, mannequin) et grandit quand on s'en approche. Il mesure 110 × 155 px autour du présentoir à 0:21,5, et couvre 72 % de la largeur autour de la porte à 0:29.
- **Le bord** : 2 px blancs, 4 px jaune-orange `#F4A426`, 2 px sombres (environ 0,8 % de la hauteur en tout). Les coins sont à peine arrondis.
- **Dehors, un voile noir d'environ 60 %** : le même sol est 59 à 64 % plus sombre hors du cadre. Dedans, l'image reste intacte.
- **Une main blanche** pointe la cible.
- **Des chevrons jaunes en 3D** vont au sol, du joueur à la cible.
- **Pas de bouton « Suivant »** : l'étape se valide par l'action. Une nouvelle consigne arrive toutes les 5 à 8 s.

**Pourquoi ça marche** : le joueur ne lit presque rien, il voit **où** aller. Le voile éteint tout le reste.

**Chez nous** (L-840, plan BENCH-OEUFS A)
- Notre tuto est une bulle bleue en bas, avec un SKIP gris (`References/UI/_Notre_jeu/Revue_UI/UI_Tutorial_EventBanner_pc.png`). Elle dit **quoi faire**, pas **où aller**.
- On ajoute à `UI_Tutorial` un cadre de mise en avant. Les noms ci-dessous sont proposés : ils sont à annoncer dans la liaison avant de construire.
  - `Spotlight` : une Frame transparente avec `UICorner` à 6 %. Son `UIStroke` noir de 4 000 px, à Transparency 0,4, fait le voile à trou (astuce déjà vérifiée chez nous).
  - `Border` : une Frame enfant, avec un `UIStroke` jaune de 4 px.
  - `Hand` : une ImageLabel, avec notre propre main.
  - `Label` : un TextLabel jaune, contour `UIStroke` en ScaledSize vers 0,09.
- Le code (Cantin) cale le cadre, avec 8 % de marge, sur la boîte de la cible à chaque image : vitrine du Mini Mart, colis, ligne SAFE ZONE, socle vide.
- On garde `FX_Tutorial_Arrow`, mais on en fait une **file de chevrons** qui va du joueur à la cible.
- Une consigne correspond à une action : casser la vitrine, ouvrir le colis, prendre l'objet, rentrer à la SAFE ZONE, poser l'objet, encaisser.
- Aucune offre Robux pendant le tuto (plan A).

### 3.3 Les coups d'arme
Voir [Fiche_VFX_epee.md](Fiche_VFX_epee.md).

### 3.4 Le tampon « TUTORIEL TERMINÉ ! » et les autres révélations
**Chez eux**
- Images : `images/00m59s8_tuto_termine.jpg`, `images/01m41s5_nouveau_titre.jpg`, `images/01m56s0_nouvelle_aura.jpg`, `images/03m06s8_renaissance2.jpg`. Planches : `mesure_30ips_tuto_termine_0m59s2.jpg`, `mesure_5ips_rayons_rotation.jpg`.
- La fenêtre précédente disparaît d'un coup, entre 0:59,667 et 0:59,700.
- **L'emblème et le texte naissent à environ 55 % de leur taille et atteignent 100 % en 4 à 5 images (0,15 s)**, sans dépassement visible.
- **Derrière, un soleil de rayons crème tourne lentement**, à 15 à 20° par seconde (un tour en 20 s environ). C'est une estimation, faite en comparant les angles d'une image à l'autre.
- **Le texte** est en dégradé jaune → orange, avec un gros contour brun foncé. Les capitales font 6,5 % de la hauteur. Deux lignes de sous-texte arrivent 0,7 s plus tard.
- **Le tampon reste 3,9 s** (0:59,7 → 1:03,6) et sort en 0,2 à 0,3 s environ.
- **La fenêtre suivante s'ouvre dessous** à 1:00,6, soit 0,9 s après le tampon : il n'y a aucun temps mort.
- **Le même rituel revient pour tout** : titre, aura, renaissance, dé du jour. Rayons, « NOUVEAU … ! », nom, rareté, bonus.

**Pourquoi ça marche** : le joueur reconnaît « j'ai gagné » avant même de lire.

**Chez nous** (plan D, UI-015)
- Une seule recette de tampon pour tout ce qui se gagne : fin du tuto, palier de Speed, objet nouveau dans l'Index, récompense réclamée, renaissance.
- Proposition : un ScreenGui `UI_Stamp` avec :
  - `Rays` : une ImageLabel avec nos propres rayons, que le code fait tourner à environ 18° par seconde ;
  - `Icon`, `Title`, `Subtitle`.
- Les tweens :
  - entrée : `UIScale` de 0,55 à 1 avec `TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)` ;
  - tenue de 3,5 s ;
  - sortie : `UIScale` vers 0,8 avec un fondu, en 0,2 s.
- Ce n'est pas une fenêtre : notre règle « fenêtre ouverte = HUD caché » ne s'applique pas, et nos 0,33 s validées pour les fenêtres (`Config/UiMotion`) ne changent pas.
- Un seul son, court et grave, à choisir dans SON-008.

### 3.5 Les récompenses du jour, ouvertes à la fin du tuto
**Chez eux**
- Images : `images/01m03s0_tuto_termine_sur_recompenses.jpg`, `images/01m09s0_recompense_jour1.jpg`. Extrait : `extraits/tuto_termine_recompense_jour_0m59s5-1m12.mp4`.
- La fenêtre s'ouvre **seule**, et le Jour 1 est déjà prêt (« Réclamer »).
- Il y a 7 cases. Le **Jour 7 occupe deux rangées**, sur un fond arc-en-ciel, avec « Possible SECRET x160 ». La case du Jour 2 dit « Revenez demain ! ».
- Quand on réclame, le gain grandit au centre avec des rayons et des confettis. La case prend une coche verte, puis un compte à rebours s'affiche jusqu'à la prochaine récompense.

**Pourquoi ça marche** : le joueur reçoit un cadeau vers la 50ᵉ seconde, et il voit déjà le gros lot du 7ᵉ jour.

**Chez nous**
- `UI_Rewards` existe (Daily sur 7 jours), mais il **n'est pas en PROD** (checklist P0 « free rewards »).
- Le Day 7 en arc-en-ciel animé est déjà demandé (retours UI du 28/11).
- À reprendre :
  - l'ouverture automatique à la fin du tuto (question 5) ;
  - la révélation avec le tampon de la section 3.4 ;
  - le compte à rebours jusqu'à la prochaine récompense.

### 3.6 Le cadeau communautaire en 3 étapes
**Chez eux**
- Image : `images/02m28s0_recompenses_communaute.jpg`. Extrait : `extraits/recompenses_communaute_2m16-2m35.mp4`.
- La fenêtre dit « Fais les 3 étapes » :
  1. aimer le jeu (case à cocher, sur l'honneur) ;
  2. mettre le jeu en favori (fenêtre de Roblox « Article préféré ») ;
  3. rejoindre la communauté (fenêtre de Roblox du groupe).
- En dessous : une barre de 0/3 à 3/3 et un bouton RÉCLAMER. La récompense s'affiche à gauche : un familier et 2 lancers de dé gratuits.

**Pourquoi ça marche** : 3 clics donnent 3 cases vertes. Les fenêtres officielles de Roblox rassurent, et chaque favori ou nouveau membre fait monter le jeu.

**Chez nous** (UI-013, UI-015, L-783, L-845)
- Même forme : 3 lignes (Like, Favorite, Join group) avec nos boutons validés.
- Le favori et le groupe passent par les fenêtres officielles de Roblox (`AvatarEditorService` pour le favori, `GroupService` pour le groupe ; à vérifier par Cantin). Le like ne se vérifie pas : c'est une case sur l'honneur, comme chez eux.
- La récompense est une valeur de jeu : c'est à Cantin de la fixer. Pour le favori, vérifier d'abord les règles de Roblox (L-845).

### 3.7 Le HUD
**Chez eux** (images `00m21s5_tuto_prendre_perso.jpg`, `00m29s0_tuto_cadre_porte.jpg`, `00m59s8_tuto_termine.jpg`)
- **Rail de gauche** :
  - en haut, un grand bouton BOSS SHOP (11,8 % de la largeur × 10,8 % de la hauteur) ;
  - dessous, 4 rangées de 2 boutons carrés, chacun d'environ 5,3 % × 10,6 %, avec 1,5 % d'écart ;
  - le nom de chaque bouton est en blanc contouré (2 à 2,5 % de la hauteur), posé sur le bas de l'icône ;
  - une pastille rouge « ! » marque ce qui attend.
- **En bas à gauche** : 3 monnaies, avec une icône et un chiffre (environ 4 % de la hauteur).
- **En haut au centre** :
  - la barre du boss du serveur (38 % × 5,5 %), orange `#EEAF4C` sur gris `#504E5A` ;
  - à côté, un bouton vert `#87D65E` « SKIP » avec un prix en Robux, qui devient « JOIN » quand le boss arrive.
- **En bas au centre** :
  - « Multiplicateur : x2 » en jaune (2,2 %) ;
  - la Force avec une icône d'épée (4,5 %) ;
  - la barre de niveau (43 % × 6 %) ;
  - 3 packs Robux de Force (orange, violet, rouge). Leurs quantités grandissent avec la progression : « +7 / +28 / +110 » à 0:21, puis « +13 / +56 / +220 » à 0:59,8.
- **En bas à droite** : une compétence (« E »), verrouillée jusqu'au niveau 2.

**Pourquoi ça marche** : le chiffre qui compte, la Force, est au centre et en gros. Tout le reste est rangé à gauche.

**Chez nous**
- Notre HUD est validé : on n'y touche pas.
- À reprendre seulement : les pastilles (plan F), et des packs dont la taille suit la progression (même idée que nos offres selon l'endroit, ECO-001).
- Leur barre du boss en haut de l'écran ne se reprend pas telle quelle : notre règle dit « rien d'important en haut de l'écran ».

### 3.8 Améliorations, renaissance, mort
- **Améliorations** (`images/02m10s5_ameliorations.jpg`)
  - **Chez eux** : 4 lignes, chacune « valeur actuelle → valeur suivante » avec le prix à droite :
    - Vitesse 42 → 42,5 ;
    - Santé 100 → 120 ;
    - Taux d'entraînement x1 → x2 ;
    - Chance du titre x1 → x2.
  - **Chez nous** : c'est exactement le plan G et UPG-001 (`UI_Upgrades` à poser).
- **Renaissance** (`images/03m06s8_renaissance2.jpg`, planche `mesure_30ips_tuto_termine_0m59s2.jpg`)
  - **Chez eux** : « Actuel ×2 ▷▷ Après la renaissance ×4 », puis une phrase : « La renaissance remet à zéro : Force. Tu gardes tes victoires, personnages, auras, titres et améliorations. » Le progrès s'affiche en barre (« Force 20 / 2K »).
  - **Chez nous** : `UI_Rebirth` existe. On y ajoute la ligne « ce que tu perds / ce que tu gardes », avec les valeurs de `Config/Rebirths`.
- **Mort** (`images/03m37s5_mort_reanimer.jpg`, extrait `extraits/mort_reanimer_3m35-3m41.mp4`)
  - **Chez eux** : « Tu es mort ! », un cœur ailé, un compte à rebours de 6 s, la question « Réanimer ici et continuer le combat ? », un bouton arc-en-ciel « Réanimer » (Robux) et un bouton rouge « Non ».
  - **Chez nous** : l'équivalent serait à l'écran « attrapé » (`UI_Caught`) : garder l'objet contre des Robux. C'est une décision de jeu (question 6).

### 3.9 Réglages
- **Chez eux** : volumes Général, Musique et Effets ; « Couper tous les sons », « Réduire les effets », « Rejouer les cinématiques des boss », « Refuser les invitations ».
- **Chez nous** : vérifier que notre mode performance coupe aussi les étoiles et les éclats des coups (voir la fiche VFX). Ajouter « Replay intro » si l'intro se fait.

### 3.10 Sons (déduits des spectres, à écouter)

| Événement | Temps | Ce que montre le spectre | Écart son – image |
|---|---|---|---|
| Début de l'intro | 0 – 1,85 s | silence total | le son démarre 0,9 s après le cri |
| Course, saut | 1,85 – 3,4 s | grave, avec deux notes vers 330 et 880 Hz | — |
| Éclats sur la lame | 3,3 – 4,0 s | petits tics aigus (vers 7,8 kHz) | — |
| Impact | 4,85 s | coup sur toute la bande | +50 ms |
| Vol en arrière | 5,0 – 9,6 s | souffle qui monte | — |
| Atterrissage | 9,6 – 9,7 s | gros fracas sur toute la bande | +100 à 200 ms |
| Après l'atterrissage | 9,8 – 11,0 s | note tenue vers 400 Hz | — |
| Titre | 14,6 → 14,8 – 15,0 s | montée, puis coup | ≈ +100 ms |
| Fin de l'intro | 15 – 18,5 s, puis 18,6 – 19,1 s | musique (300 à 1 000 Hz), puis silence | — |
| Jeu | dès 19,2 s | musique du jeu : basse tenue vers 300 Hz, notes vers 650 Hz | — |
| Clics d'UI | ex. 48,7 et 49,2 s | traits fins et très courts | — |
| Chaque coup | 3 par seconde environ | bruit sourd de 200 à 300 Hz, plus une note courte qui descend de 900 à 700 Hz | +90 à 190 ms |
| Casse « BRISÉ ! » | 2:47,45 | souffle sur toute la bande, avec une queue qui descend pendant 2 s | +150 ms |
| Coup spécial | 2:55,0 – 2:55,3 | deux salves très claires, jusqu'à 12 kHz | +50 ms |
| Les plus forts | 0:41 (premier ennemi), 2:55, 3:23 – 3:29 (étapes), 3:39 – 3:41 (mort, retour) | niveau moyen le plus haut | — |

Spectres : `images/spectres/spectre_intro_00-20s.png`, `spectre_premiers_coups_48s5-52s5.png`, `spectre_combo_brise_special_166-178s.png`.

**À écouter par Clément**, dans la vidéo d'origine (les extraits sont muets) :
- 0:00 – 0:20 ;
- 0:49,5 – 0:53 ;
- 0:59,5 – 1:12 ;
- 2:46 – 2:58 ;
- 3:35 – 3:41.

### 3.11 Rythme
- **Entraînement** : un coup toutes les 0,30 s (8 coups mesurés de 2:53,2 à 2:55,4, et 9 de 3:10,1 à 3:12,2). Chaque coup donne 7 à 8 retours, soit **20 à 25 retours par seconde**.
- **Tuto** : une nouvelle consigne toutes les 5 à 8 s.
- **Gains visibles** : tuto à 0:59,7, dé du jour à 1:09, « LEVEL 4! » à 1:33, titre à 1:41, aura à 1:56. Cela fait **5 révélations dans les 2 premières minutes de jeu**.

## 4. Ce qu'on reprend, par ordre d'effet

| # | À reprendre | Pourquoi | Où chez nous |
|---|---|---|---|
| 1 | **Cadre sur la cible, voile à 60 %, une seule consigne, file de chevrons** | La première minute décide si le joueur reste | L-840, plan A, `UI_Tutorial`, `FX_Tutorial_Arrow` |
| 2 | **Un paquet de retours à chaque coup** : arc blanc de 0,2 s, flash de la cible, étoiles, éclats, chiffre, un son grave | Frapper est notre verbe principal : vitrine, porte, colis | L-580 (`SwingStart` / `SwingEnd`), L-827 (SMASH!), `Config/Shatter`, `Config/HitFeedback`, SON-008 ; voir la fiche VFX |
| 3 | **Un seul tampon de révélation**, et des écrans qui s'enchaînent sans temps mort (fin du tuto, puis cadeau du jour) | Le joueur reconnaît le gain, et les retours ne s'arrêtent pas | Plan D, UI-015, free rewards en PROD (P0) |
| 4 | **Le cadeau communautaire en 3 étapes**, avec les fenêtres de Roblox | Peu coûteux, et chaque favori ou nouveau membre fait monter le jeu | UI-013, UI-015, L-783, L-845 |
| 5 | **L'intro du premier lancement** : environ 12 s, avec un bouton pour passer, qui finit sur la SAFE ZONE face aux magasins | Elle donne le but (la zone 6) et apprend la carte | L-840 ; voir la fiche animation |
| 6 | **« actuel → suivant » partout**, et une ligne « tu perds / tu gardes » sur la renaissance | La progression se voit d'un coup d'œil | UPG-001, plan G, `UI_Rebirth` |
| 7 | **Des pastilles rouges** sur ce qui attend | Elles ramènent le joueur vers les écrans gratuits | Plan F |
| 8 | **« Réduire les effets » et « Replay intro »** | Le jeu reste fluide sur téléphone, et le joueur reste maître | `UI_Settings` |

**Ce qu'on ne reprend pas** :
- la barre du boss en haut de l'écran (notre règle) ;
- le HUD laissé derrière les fenêtres (notre règle : fenêtre ouverte = HUD caché) ;
- les gros lots de dés payants (pas de pari payant sans Clément) ;
- leur style anime, leurs personnages, leurs textes, leurs sons.

## 5. Ce qui fait « pro » chez eux, et « IA » chez nous

**Chez eux**
- **Une seule famille de textes** : titres en dégradé avec un gros contour sombre, consignes en jaune contouré, chiffres accompagnés d'une icône. C'est la même de l'intro au HUD.
- **Une seule chose importante à la fois** : voile à 60 % autour de la cible, tampon au centre, et le reste attend.
- **Des durées courtes et franches** : arcs de 0,2 s, tampons de 0,15 s, flashs de 1 à 3 images. Rien ne flotte ni ne tremble sans raison.
- **Chaque chiffre a un sens de lecture** : il défile, ou il dit « actuel → suivant », « ×2 ▷ ×4 ».
- **Aucun temps mort** : l'écran suivant s'ouvre sous le tampon.
- **Des petits soins** : « Réduire les effets », « Rejouer les cinématiques », « Revenez demain ! » sur le Jour 2, un compte à rebours de 6 s sur la réanimation.

**Chez nous** (d'après `Revue_UI/UI_Tutorial_EventBanner_pc.png` et la comparaison du benchmark des œufs)
- Le tuto est une bulle en bas, du même poids que le reste, avec un SKIP gris. Elle ne montre pas où aller.
- Sur le même écran, la bannière ADMIN ABUSE, le minuteur de la nuit, la bulle et le rail ont tous la même importance.
- Les coups n'ont encore ni traînée (L-580 en attente) ni étoiles. Le son reste notre plus gros retard (3/10, plan B).
- Les gains ne se dévoilent pas (plan D) : il n'y a pas de rituel commun.

## 6. Questions pour Clément
1. Veut-on une intro au premier lancement ? Si oui, d'environ 12 s avec un bouton pour passer, ou de 19 s comme eux ? Sinon, le tuto démarre tout de suite.
2. Qui est le héros de l'intro : notre mascotte (le voleur masqué) ou l'avatar du joueur ?
3. L'arc des coups : blanc pour toutes les armes, comme eux, ou teinté selon l'arme ? Et faut-il d'abord une version sobre, puisque le slash C a été jugé trop anime le 05/12 ?
4. Veut-on un compteur de coups « x12 » près de la vitrine ?
5. Les récompenses du jour doivent-elles s'ouvrir seules à la fin du tuto ?
6. Écran « attrapé » : faut-il une offre pour garder l'objet contre des Robux ? (décision à prendre avec Cantin)

## 7. Fichiers
- `images/` : 25 images clés, nommées par leur temps (`00m50s1_arc_coup_zoom_x2.jpg`, `02m47s37_brise.jpg`…).
- `images/planches/` :
  - `vue_001` à `vue_037` : la vue d'ensemble à 2 i/s, 6 s par planche ;
  - `intro_10ips_01` à `07` : l'intro à 10 i/s ;
  - `mesure_30ips_*` : 12 planches de mesure à 30 i/s ;
  - `mesure_5ips_rayons_rotation.jpg` : la rotation des rayons ;
  - `ecrans_cles_mosaique.jpg` : 12 écrans clés.
- `images/spectres/` : 3 spectres.
- `extraits/` : 12 extraits muets en 1280 px, dont 3 ralentis ×4 (un coup, la casse, le coup spécial).
