# VFX-011 · L’ouverture du colis
> **Version à relire — [v10](#v10)** · [Mesures de la référence](#analyse-de-la-référence-œuf-astra-1412). Les anciennes versions sont conservées pour comparaison.

**Astra · 13 décembre 2026 · proposition à juger en mouvement dans le DEV**

**Le geste à garder** est celui des mains qui tirent et du couvercle qui résiste. Au premier coup, on voit le jour entre les rabats. Sur les gros gains, la caisse fait croire qu’elle a cédé, se referme et reste immobile un instant. À la vraie rupture, les deux moitiés partent de chaque côté. Le regard est déjà là où apparaît l’objet.

| Repère pour Clément | Commun témoin | Mythique témoin | Secret témoin |
|---|---:|---:|---:|
| Premier contact | 1,267 s | 1,267 s | 1,267 s |
| Première image en couleur de l’objet | 2,617 s | 5,627 s | 7,177 s |
| Fin de la présentation | 3,267 s | 6,627 s | 8,177 s |

[Démo Luau](../../../tools/clement/colis_ouverture_v11_demo.luau) · [Relevé des 405 images du DEV](VFX-011_images_DEV.csv) · [Prises du banc](../../../../StealAShop-Art/Captures/2026-12-13_VFX011/)

## 1. Ce qui se passe dans le magasin

J’ai comparé le **film Commun** du 13 décembre à la **source ouverte aujourd’hui dans Studio**. Le film permet de dater les images. Les contrôleurs disent quels sons et textes ils demandent. La piste stéréo ne permet pas de retrouver un SoundId avec certitude. La version exacte du client filmé, le plan reçu du serveur et les options du joueur ne sont pas connus.

Le CSV donne une ligne par image décodée, en partant de 0, avec l’horodatage du MP4, la phase, l’image, le texte lisible, les sons associés à la phase, le niveau RMS du mix et la moyenne RVB. Les descriptions sont regroupées par mouvement. Les niveaux couvrent l’intervalle jusqu’à l’image suivante, avec une cellule vide en fin de piste. Le film dure 15,067 s avec des intervalles irréguliers. Diviser le numéro d’image par 30 décale les raccords.

### Le film, seconde par seconde

Les temps sont ceux du fichier `Captures/2026-12-13_VFX009_DEV/ouverture_commun.mp4`. La caméra quitte le HUD vers 0,80 s. Pendant l’ouverture, on distingue le nom du joueur, son titre OWNER et la signalétique. Je ne peux lire ni chance, ni cote, ni carte du gain dans cette prise. Les mentions entre parenthèses décrivent ce que prévoit le code.

| Images | Début en s | Geste, image et caméra | Texte prévu et son demandé |
|---|---:|---|---|
| 0–16 | 0,000 | Vue de jeu gênée par le décor. | HUD, avant la séquence. |
| 17–27 | 0,800 | La caméra traverse le rayon, se dégage et rejoint le colis. | HUD masqué. Aucun bruit de glisse dédié à cette entrée dans la séquence Open. |
| 28–49 | 1,200 | Carton orange encore à droite. Le joueur se penche puis serre les mains. Repère joint 01. | Rareté et `×… LUCK` attendues. `Unbox_Open` est ici le nom d’une animation. |
| 50–56 | 1,967 | Les mains tirent, le couvercle se soulève, l’image s’éclaircit à 2,000. | Début de `Unbox_Rattle` 9113721238. Aucun impact dédié dans `Sounds.Actions.Open`. |
| 57–76 | 2,200 | Le couvercle retombe. La caméra s’aligne, le bras est repoussé au bord. | Poids et cote sur le panneau de caisse, chance sur le compteur. Cliquetis en boucle. |
| 77–95 | 2,967 | Poussée claire puis caisse presque plein cadre vers 3,3–3,5. Repère 02. | `Unbox_OddsTick` 15675032796 si la cible de chance augmente et que le texte est visible. |
| 96–114 | 3,633 | Repli, flash à 3,933 puis éclair violet coupé en haut. | `Unbox_TierNote` 15675043410 seulement lors d’une vraie montée de rareté. La couleur violette seule ne la prouve pas. |
| 115–138 | 4,300 | Nouveau gros plan. Voile or à 4,900, carton encore fermé. Repère 03. | Le poids peut devenir une classe au sommet. Le cliquetis se poursuit. |
| 139–148 | 5,133 | Disparition du carton, carrés projetés, fumée à gauche. Recul rapide. Barres noires franches vers 5,233. | Effacement du panneau. `Unbox_Burst` 9114016128, `Unbox_Smoke` 9116405618 et `Unbox_Open` 9125724621 au même événement. |
| 149–185 | 5,467 | Ombre 1 entre les débris. Étoiles à 6,167, deuxième forme rectangulaire lisible vers 6,500. La caméra recule encore. | Cote `1 IN …` prévue. `Unbox_Silhouette` 9116406610 à chaque passage. |
| 186–241 | 6,800 | Formes 3 à 7 à 6,800 / 7,333 / 7,833 / 8,233 / 8,567. Volumes noirs, fumées de part et d’autre, parcelle de parquet importante. | Même son répété, vitesse demandée ×1,12 à ×1,36. Cote croissante si les données le permettent. |
| 242–249 | 8,800 | La vraie canette s’immobilise en noir. | Huitième passage ×1,42 et `Unbox_Suspense` 9120286081. |
| 250–253 | 9,100 | Silhouette blanche au centre. | Maintien de la cote. Fin de l’attente. |
| 254–261 | 9,233 | Colonne or, onde blanche, flash chaud, canette en couleur. Repère 04. | Nom, rareté, gain et éventuels attributs sur la carte. `Unbox_UpgradePop` 15675055424 + `Unbox_Confetti` 9116384485 + `Reveal_RarityLow` 9126073001. |
| 262–272 | 9,533 | La lumière décroît. Le gain grandit et les débris retombent. | `Reveal_GrowSmall` 9117297453 si classe Small, cohérente avec cette prise. |
| 273–297 | 9,933 | Deuxième flash de sommet. À 10,300, la canette se lit enfin sans voile. | Carte maintenue. Les fins des sons précédents peuvent encore jouer. |
| 298–304 | 10,867 | Retour du HUD, retrait des barres, reprise de caméra. | `Reveal_Land` 9113535217 si Small et `UI_Whoosh` 15675024286 au retour local. |
| 305–404 | 11,133 | Retour vers la rue. | Jeu courant, hors ouverture. |

### Comment lire les autres raretés dans le DEV

Chemin étudié pour un rayon PNJ avec un plan, sans crochetage. `RevealController.beginUnbox` transmet la scène à `Reveal/Unbox.Begin`. `UnboxController` pilote aussi le crochetage et les chaînes. `ShelfOpenController.startSession/updateOpening/startReveal` dispose d’une autre présentation fondée sur les attributs du rayon, rabats 0,6 s et `UI_Click` 15675059323, puis pop et confettis selon le cas. Je ne cumule pas les deux chronologies. `LockpickOnOpen` et `UnboxAisleCamera` sont désactivés dans les valeurs lues.

**Temps relatifs au début de la scène.** Intro de 0,6 s, puis `Unbox_Open` 77342955189651. Le marqueur Impact est à l’image 20 sur 40 à 30 i/s. Le repli sans marqueur donne 0,600 + 0,5 × 40/30 = 1,267 s. `onImpact → momentFort → startSwell` lance la croissance dès ce contact. La fin de l’animation arrive plus tard.

`UnboxPlan.crateWindow` utilise le plus grand côté du modèle à l’échelle finale et la hauteur initiale de la caisse. Si le côté est illisible ou inférieur à 1,5 stud, coupe à 0,9 s, sans tenue. Sinon, fenêtre de 1,7 à 6 s. Dans la formule suivante, chaque terme est borné entre 0 et 1.

- Poids P = log10(max(kg, 1)) / log10(1 000).
- Taille S = (côté / hauteur − 1) / 2. La cible visuelle reste entre ×1 et ×3.
- Rareté R = (ordre − 1) / 7. Le diviseur tient compte de Divine, huitième entrée de Config.
- Durée = 1,7 + 4,3 × (0,4 P + 0,3 S + 0,3 R). La tenue ajoute 0,25 s ou 0,60 s avec un mot de taille. Le compteur peut retarder le sommet tant qu’il monte. Les paliers de caisse se répartissent selon le plan, sept au plus.

| Rareté finale | Contribution de R en s, hors coupe | Défilement normal mesuré par le module | Repli sans défilement d’objets¹ | Son de rareté et SoundId |
|---|---:|---:|---:|---|
| Commun | 0 | 3,612 | 0,60 | Reveal_RarityLow 9126073001 |
| Peu commun | 0,184 | 3,612 | 1,05 | Reveal_RarityLow 9126073001 |
| Rare | 0,369 | 3,612 | 1,50 | Reveal_RarityLow 9126073001 |
| Épique | 0,553 | 3,612 | 1,95 | Reveal_RarityMid 15675043410 |
| Légendaire | 0,737 | 3,612 | 2,40 | Reveal_RarityHigh 9116395085 |
| Mythique | 0,921 | 3,612 | 2,85 | Reveal_RarityHigh 9116395085 |
| Secret | 1,106 | 3,612 | 3,30 | Reveal_RarityHigh 9116395085 |

¹ Fenêtre des silhouettes classiques = (ordre − 1) × 0,45 + 0,60. Ajouter dans les deux parcours 0,35 s après la rupture et 0,10 s de blanc. Divine n’a pas d’objet à montrer.

Appel direct en Edit de `UnboxPlan.roll(rollWindow(ordre), false, 2)`. Les huit départs relatifs sont 0 / 0,670 / 1,297 / 1,851 / 2,324 / 2,715 / 3,032 / 3,282 s. La pose dure 0,33 s. Avec feinte, la config prévoit 0,25 de probabilité de demande, une pause de 0,58 s, un sursaut de 0,20 s avec `Unbox_Kick` 9113974103 et deux ou trois passages supplémentaires. Le plan forcé à deux donne 4,692 s. `setupRoll` peut abandonner la feinte, puis le défilement, faute de cotes compatibles. Aucune garantie qu’un quart des ouvertures vues aient une feinte.

Après la couleur, `AfterReveal` vaut 0,30 s. Dans le parcours de repli sur caisse, `Logic.fallback` place le sommet à +0,40 s du début de Grow. La tenue avant Land dépend de la classe physique. Small, Large, Colossal donnent respectivement 0,9 / 1,1 / 1,6 s. `Reveal_GrowLarge` 9119816710 et `Reveal_GrowColossal` 9126102694 remplacent GrowSmall. Large garde le son de pose ordinaire, Colossal utilise `Reveal_LandColossal` 9113222322. Si le plafond casse, `Ceiling_Crash` 9120957463 puis `Ceiling_Debris` 9114220835 à +0,25 s. Retour caméra configuré sur 0,8 s. Les marqueurs réels priment quand une piste est jouée.

## 2. Ce qui casse le plaisir de rouvrir

| Constat | Où regarder dans le DEV | Correction prioritaire |
|---|---|---|
| Le personnage tire, puis le carton masque le geste et la place des textes. Sur la deuxième image jointe, il couvre environ 92 % de la largeur. | `Reveal/Unbox.poseBox` 968–999 et `placeCounter` 3893, `RevealController.crateBoard` 1538–1559, `cinemaLayerV2` et `updateCamera`. Le point d’accroche du compteur monte avec la caisse et le panneau se décale encore de 3,3 studs. | Projeter les huit coins **et** réserver deux lignes en haut. Le DEV lu contient déjà `CrateFit.Back` après la couche cinéma, activé via `RewardsUnboxTidyDev`. Il vise 55 % de largeur au-delà de 60 %, 75 % de hauteur au-delà de 80 %. Pas de preuve qu’il était actif dans le film. Vérifier le client avant de corriger deux fois. |
| Le couvercle retombe puis le colis disparaît d’un bloc. Le regard saute d’une très grande boîte à une toute petite forme. | `Reveal/Unbox.burst` 2247–2259 appelle `dropBox`. `Reveal/UnboxCinema.On` 530–566 et `shotV2` changent de cible. `Cinema.Camera.Screen` passe par 9,8 %, 8,8 %, 7 % au défilement, puis 6,8 % au reveal, avant ajustement de distance. | Écarter les vrais battants. Conserver l’axe, rejoindre le volume de l’ombre pendant leur vol, arrêter le mouvement quand le nom arrive. |
| Même attente sur un Commun et un Secret, même quand les silhouettes se ressemblent. La deuxième tarde à se lire de 6,167 à 6,500. | `UnboxPlan.rollIntervals/slowRoll`, `New.ItemRoll.Slow`, `Reveal/Unbox.setupRoll` et `showRollItem`. Huit étapes et `Squeeze=false` imposent le même minimum pratique. | Aller droit à l’objet sur les deux premières raretés. Une à trois silhouettes intermédiaires ensuite. Réserver la feinte au couvercle, avant la révélation. |
| Le premier effort n’a pas de frappe propre. Des sauts du compteur restent muets, puis tout joue ensemble. | `onImpact` 2495 cherche une entrée Open absente. `climbTo` 1317 joue un tic par nouvelle cible, `stepCounter` 3941 fait pulser les paliers sans demander ce tic. `showRollItem` 2094 ajoute 6 % de vitesse par passage. `burst` 2320, `RevealController.fire` 1753 et `onReveal` 1681–1683 empilent les sons. | Un seul départ par geste, vitesse fixe. Fermer le son précédent avant chaque accent. Laisser respirer la dernière image fermée. |
| Le premier flash annonce l’objet, le second le délave encore. | `RevealGrow.On/playEvent/Top`, `Reveal/Unbox.OnReveal`, `UnboxCinema.On` et `RevealController.fire`. Les moments Reveal et Top peuvent éclairer deux fois le même gain. | Diriger les éclairs vers la caisse. Une impulsion derrière l’objet, ses couleurs au premier plan, tenue sans nouveau flash d’écran. |

**Inventaire.** Les neuf références de `RevealVfx.Fx` existent, dont Ambient, TierColumn, RevealColumn, WeightStep, WeightFlash, WeightMilestone, SideColumns, SizeClass et RadialGlow. Les modèles Hit, Burst, Puff, Reveal et Tier existent aussi. Aucun modèle nommé `FX_Unbox_Silhouette` ou `FX_Unbox_Overexpose` trouvé sous Assets. Le code colore déjà le modèle et peut émettre Puff séparément. `BB_UnboxOdds` et `BB_Reveal` existent, `BB_RevealCrate` est absent et `crateBoard` se replie sur le panneau de gain. `StarterGui/UI_Unbox` ne contient que `EdgeGlow`. Les cadres cinéma manquants peuvent être créés côté client. Ces écarts ne prouvent pas la cause du texte invisible.

Les `BOX_` génériques ont deux battants avec pivots. Le DEV a aussi les vingt caisses de zone. `BoxModel.Pick` gère leur priorité. Les outils et déchets dans `Assets/Unbox` appartiennent aux autres séquences. `RarityHalo` traite le porté et l’exposition, `CosmeticFx` les cosmétiques du personnage. Je n’attribue pas la lueur violette des pieds à l’ouverture. Les sources lues donnent `RevealOnCrateDev` et `UnboxCinemaV2Dev` actifs, leurs valeurs générales inactives. `GuardBlindDuringUnbox` est déjà vrai dans les deux colonnes du DEV lu, contrairement à la photo antérieure de VFX-009. Aucun constat direct sur le serveur PROD.

## 3. Partition V11

### Principe de lecture

Le tableau donne les **temps absolus en secondes depuis la sortie du rayon**, arrondis au millième pour recaler le montage. Les lettres renvoient à la partition et aux sons du § 4. Chaque ligne représente un exemple déterministe du banc. Le haut du tableau du § 1 résume les durées. En production, la rareté gagnée, le poids, les changements de caisse, la chance et la cote restent ceux du serveur.

| Rareté et témoin | Poussées après Impact | Fausse ouverture | Blocage final | B · rupture | H · début des ombres | T · couleur | Pose | Fin |
|---|---|---:|---|---:|---:|---:|---:|---:|
| Commun · "67" Can · 1 kg | aucune | — | 1,917–2,167 | 2,167 | 2,517 | 2,617 | 3,017 | 3,267 |
| Peu commun · Pirate Parrot · 5 kg | 2,217 | — | 2,217–2,467 | 2,467 | 2,817 | 2,917 | 3,317 | 3,567 |
| Rare · Kraken · 20 kg | 1,942 / 2,617 | — | 2,617–2,867 | 2,867 | 3,217 | 3,567 | 3,967 | 4,217 |
| Épique · Medusa · 100 kg | 2,142 / 3,017 | — | 3,017–3,267 | 3,267 | 3,617 | 4,297 | 4,697 | 4,947 |
| Légendaire · Pegasus · 500 kg | 1,917 / 2,567 / 3,217 | — | 3,217–3,467 | 3,467 | 3,817 | 4,747 | 5,147 | 5,747 |
| Mythique · Zeus’ Lightning Bolt · 1 000 kg | 1,975 / 2,683 / 3,972 | 3,392 | 3,972–4,347 | 4,347 | 4,697 | 5,627 | 6,027 | 6,627 |
| Secret · Solid Gold Toilet · 2 500 kg | 2,123 / 2,979 / 3,835 / 5,272 | 4,692 | 5,272–5,647 | 5,647 | 5,997 | 7,177 | 7,577 | 8,177 |

| Battement | Colis, personnage et effet | Caméra et texte | Son |
|---|---|---|---|
| 0–0,600 · Sortie | Le carton saute vers le joueur, le R15 attend de profil, mains libres. | Trois quarts, léger rapprochement. Laisser de l’air entre le dessus et le cadre. | A |
| 0,600–1,267 · Prise | Les mains passent sur le couvercle. La caisse se comprime juste avant la traction. | Début de `×… LUCK` sans maximum. Garder les mains visibles. | Silence des effets d’ouverture après la glisse. |
| 1,267 · Impact | Les deux battants remontent autour de leurs vraies charnières. Le joueur se redresse. Poussière scintillante brève. | Premier ressort vertical, chiffre et boîte ensemble. Le poids entre sous la chance. | B1 |
| Chaque poussée | Le corps du colis s’élargit, s’étire et se repose plus gros. Le R15 recule avec la largeur. Dès Rare, deux éclairs fins touchent les côtés. | Un arc dans un seul sens, FOV 70. Petit déplacement vertical amorti, chance et poids suivent la poussée. | B2 par poussée, aucun tic supplémentaire. |
| Feinte éventuelle | Les battants s’ouvrent largement et se rabattent, éclaircie entre les deux. Le joueur reste en retrait. Aucun faux objet gagné. | La valeur se bloque pendant 0,58 s. Le dernier coup suit le faux départ. | C puis silence. |
| Blocage | La caisse blanchit, la serrure reste contrastée si elle existe. Frémissement puis arrêt de pose sur 1/24 s ou 2/24 s. | L’orbite s’achève. 99 avant 100 et 999 avant 1 000 dans les deux essais correspondants. | Fin de B2 écourtée si nécessaire, aucune nouvelle attaque. |
| B | Les battants filent latéralement avec deux Trails. Le corps s’efface vers le bas. Recul du R15 puis retrait local du cadre. Étoiles, onde en particules, reflet et faisceaux derrière. | Même axe vers le centre en 0,35 s. Poids final pendant les 0,10 premières secondes, disparition de la chance. | D |
| H | Formes de l’Index en noir, brève impulsion verticale, puis blanc mat sur le gagnant pendant 0,10 s. | Cadre centré. `???` et cote réelle en bas. Le rythme détaillé suit. | E sur chaque leurre. C au blocage de la vraie ombre à partir d’Épique. |
| T | Le vrai modèle prend sa couleur d’un seul coup. Léger rebond de pose. Les étoiles s’écartent à gauche et à droite. | Nom crème, rareté or, poids, cote fixe. Arrêt de l’orbite, aucun nouveau voile sur la texture. | F |
| T + 0,400 | Le modèle est stable. Les particules s’éteignent. La carte reste lisible jusqu’à la fin. | Si `ItemWeight.SizeMutationFor` renvoie une taille, remplacer le poids par son mot rose. En jeu, rendre la main via le contrôleur existant. | G |

| Rareté | Formes intermédiaires et départs, en s | Gagnant noir | Blanc puis cote témoin |
|---|---|---|---|
| Commun | Aucune | — | 2,517 · 1 IN 10 |
| Peu commun | Aucune | — | 2,817 · 1 IN 30 |
| Rare | Perroquet 3,217 | — | 3,467 · 1 IN 560 |
| Épique | Canette 3,617 | 3,867 | 4,197 · 1 IN 16 |
| Légendaire | Canette 3,817, Méduse 4,067 | 4,317 | 4,647 · 1 IN 21 |
| Mythique | Méduse 4,697, Pégase 4,947 | 5,197 | 5,527 · 1 IN 250 |
| Secret | Méduse 5,997, Pégase 6,247, foudre 6,497 | 6,747 | 7,077 · 1 IN 3.6K |

**Choix de montage et origine des chiffres.** Le banc plafonne `crateWindow` par `New.V5.Charge[rareté]` (0,9 / 1,2 / 1,6 / 2 / 2,2 / 2,5 / 3,8 s). Cette réutilisation de la grille V5 est ma proposition. Le DEV actif calcule sa fenêtre comme au § 1. La feinte V11 s’ajoute seulement aux deux grands essais. Elle emprunte `FeintPause` et se place avant le dernier coup. Les deux blocages viennent de `RevealVfx.Milestones` (0,25 et 0,375 s). Les ombres empruntent `ItemRoll.Slow.MinInterval` (0,25 s) et `Land` (0,33 s). Pose et tenue utilisent `Crate.ItemGrow`, `PlainHold` et `TopHold`. Aucun délai de serveur, taux ni interrupteur modifié.

Les poids sont les minima des entrées 1, 3, 5, 7, 9, 10 et 11 de `Weight.Tiers`. Ils servent à montrer une plage étendue. Un Secret n’implique aucun poids précis. Pour la chance, même base `ShelfOpen.LuckTable[1]`, exemple `hitsDraw` sans série, gains groupés sur les coups par `hitsFinal`. Pour les cotes, `ItemOdds.OneIn(id, nil)` puis `UnboxPlan.oddsText`, sans mutation ni multiplicateur de session. Ces cotes de catalogue ne sont pas les probabilités d’un rayon particulier. Le banc garde sa caisse de rareté fixe et présente les objets à une dimension maximale de quatre studs pour comparer leurs silhouettes. En jeu, prendre le plan et l’échelle réelle et déplacer la caméra. Au changement effectivement reçu, échanger la caisse à la compression via `swapBox`, conserver le pied et donner le seul son B2 à ce changement.

**Typographie.** Police Montserrat Heavy italique, rotation nulle, dégradé vertical à trois points et contour rond de 12 % du corps. Ombre pleine par copie sœur. Nom 40, rareté 68 (#FFF9CF, #FADF9F, #F4C579, contour #482500), poids 45 selon `WeightColors`, taille 69 rose, cote 45 sans ombre. Le ressort de `WeightSpring` donne +25 %, retour, +10 % puis repos. Rareté finale ×1,7 vers ×1 en Back Out sur 0,33 s. On garde l’italique et le rythme de L713. Les libellés montrés dans le jeu suivent le catalogue anglais du DEV.

## 4. Conduite sonore proposée en muet

Tous les candidats viennent de `ReplicatedStorage/Assets/Sounds`. Les sept clones ont passé `ContentProvider:PreloadAsync`, `IsLoaded` et le contrôle de `TimeLength` dans le DEV. **Aucune écoute effectuée.** Durées sources mesurées à vitesse 1. Les fenêtres utiles et les volumes Roblox sont des propositions de départ, à juger en jeu. Le banc stocke ces données dans les attributs `Geste01…` de `SonsMuets`. Il ne lance aucune lecture.

| Geste | Chemin relatif et SoundId | Source en s | Fenêtre utile en s | Volume proposé |
|---|---|---:|---|---:|
| A · sortie | Unbox/Unbox_BoxSlide · 9113578540 | 0,699 | 0,600 | 0,28 |
| B1 · mains | Unbox/Unbox_Kick · 9113974103 | 0,297 | 0,280 | 0,57 |
| B2 · rebond | Unbox/Unbox_Kick · 9113974103 | 0,297 | 0,280, dernier coup limité à 0,208 du Peu commun au Légendaire | 0,43 |
| C · verrou puis arrêt | UI/Clicks/UI_Click_Tick · 88442833509532 | 0,034 | 0,034 | 0,31 |
| D · désolidarisation | Unbox/Unbox_CrowbarCrack · 9120962912 | 1,109 | 0,350 | 0,68 |
| E · nouvelle ombre | Unbox/Unbox_OddsTick · 15675032796 | 0,133 | 0,167 à sa vitesse existante ×0,8 | 0,22 |
| F · apparition | Reveal/Reveal_Land · 9113535217 | 1,179 | 0,400 | 0,52 / 0,56 / 0,60 / 0,64 / 0,68 / 0,72 / 0,76 dans l’ordre des sept raretés |
| G · récompense posée | Cash/Cash_Collect · 17208319162 | 0,900 | 0,250 jusqu’à Épique, 0,600 ensuite | 0,33 |

Un canal exclusif pour l’ouverture. Couper la fin **dans** le créneau du geste, sans chevauchement ni accélération des notes. Au dernier coup, préserver le blanc avant la rupture. Ne pas couper la musique globale. Le son de caisse enregistreuse est un essai de ponctuation, sans crédit de monnaie. S’il laisse croire à un encaissement ou sonne aigu, laisser la pose silencieuse. Avant intégration, Clément écoute les attaques et fins coupées à volume égal. Une durée chargée ne valide ni le timbre ni la netteté du début du fichier.

## 5. Banc laissé dans le DEV

`Workspace/_PROTO_VFX011_ASTRA` à **(3200, 80, 3300)**, emplacement vérifié libre avant construction. Dernier essai Mythic, 441 descendants. Sélectionner le dossier dans Explorer pour le retrouver. Aucun dossier de préversion nécessaire dans Assets.

| Chemin sous le dossier | Contenu |
|---|---|
| `Decor` | Copies du sol, mur, deux bandes et trois rayons de la supérette. Teintes assombries localement pour dégager le contour de l’objet. |
| `Colis` | `BOX_Common`, `BOX_Uncommon`, `BOX_Rare`, `BOX_Epic`, `BOX_Legendary`, `BOX_Mythic`, `BOX_Secret`. Deux Trails sur les battants de la variante jouée. Les sept caisses reprennent leur place après lecture complète. |
| `Rig_Player` | Copie R15 colorée et animation `Unbox_Open` clonée, 1,333 s chargées. Le banc utilise `Animator:StepAnimations` et la fraction d’Impact de Config. |
| `Objets` | `ITM_Z6_FoudreDeZeus` et ses modèles de passage `Ombre_Z6_Meduse`, `Ombre_Z6_Pegase`, `Ombre_Z6_FoudreDeZeus`. Les ombres sont cachées au repos. |
| `Effets` | Origine invisible, attaches, huit ParticleEmitter dont Bolt1, Bolt2, Stars, Glitter, Shockwave, GoldBurst et deux Sparkles4, trois Beam Envelope et un PointLight. Les textures viennent de RevealColumn et Ambient. |
| `SonsMuets` | Sept Sound à volume zéro et douze repères de montage pour le Mythique. |

**Rejouer.** Dans le DEV en Edit, envoyer le fichier entier à `execute_luau`. Le premier retour avec `DRY_RUN = true` décrit le montage sans écriture. Pour jouer, passer la variable à false dans la copie envoyée, renseigner `RARETE` et laisser `ARRET = nil`. Utiliser par exemple `ARRET = "feinte"` en Mythic pour une photo. Le délai technique de libération est de 25 s. Finir par une lecture entière pour retrouver les sept colis rangés. La garde accepte aussi l’univers LAB demandé, sans essai dans cet univers. Un dossier homonyme sans la signature Astra est conservé.

**Contrôles effectués.** Lecture complète des sept variantes à partir du fichier livré dans le DEV, puis comparaison des repères sonores, vérification des sons chargés et muets, des collisions, des scripts et des matériaux. Aucun script, Highlight, matériau Neon ou collision dans les clones contrôlés. Le contrôle final de l’arborescence ne retrouve qu’une racine de prototype dans Workspace. UI temporaire détruite, `ShowDevelopmentGui = true`. Caméra contrôlée séparément dans `Workspace.Camera`, Fixed, position (−44,4 · 3,8 · 202), orientation initiale et FOV 70. Aucun Play, enregistrement de place ni publication.

**Images.** Huit JPEG issus directement de `screen_capture`, rangés sous `StealAShop-Art/Captures/2026-12-13_VFX011/`. Les numéros 01–02 montrent le Commun, 03–04 la montée et la feinte Mythique, 05 les battants Légendaires, 06–07 les révélations Mythique et Secret, 08 la pose de Pégase. Ces vues proviennent des itérations de cadrage. Le MCP omet le ScreenGui de CoreGui. Les propriétés de ses lignes ont été contrôlées dans Studio, par exemple `Pegasus / LEGENDARY! / HUGE! / 1 IN 21`. Pas de film avec le texte ni de validation visuelle de sa composition finale. L’exécutable FFmpeg du PATH était inaccessible et la demande d’autorisation a échoué. Les planches de lecture proviennent de PyAV, déjà installé. Aucune capture du bureau.

## 6. À transmettre

| Cantin · intégration | Clément et équipe visuelle |
|---|---|
| Conserver l’autorité du serveur sur le plan, la chance et le gain. Brancher le départ sur Impact. Vérifier les délais serveur, la fin de protection du joueur, la reprise de mouvement et le retour HUD avant de raccourcir. | Valider le contact des mains sur les différentes caisses, les deux charnières et la réaction du verrou. Contrôler aussi les vingt variantes de zone. |
| Adapter `UnboxPlan`, `Reveal/Unbox` et `UnboxCinema` au nombre de passages retenu. Réutiliser les données de `rollRise` et du compteur. Assurer le cadrage en allée, les textes dans la zone sûre, le mode mouvement réduit et le nettoyage à l’interruption. | Régler le blanchiment mat, les éclairs latéraux, le reflet, les étoiles et les Trails. Valider les textes sur téléphone et PC. Couper les FX secondaires sur petits appareils avant de sacrifier la lecture. |
| Une voix d’ouverture, un déclencheur par geste, sans ajout automatique de fumée, confettis ou note de rareté. Traiter séparément le plafond et les spectateurs. | Écouter en aveugle les sons candidats, notamment le craquement et la ponctuation finale. Juger le rythme sur plusieurs Communs de suite puis un gros gain. |

**Restent à éprouver en jeu.** L’ouverture au milieu des rayons, les petits écrans et le plafond, une véritable montée de rareté, les latences du plan, le contact avec le vigile, la perception des sons et l’envie de rouvrir. Aucun de ces points ne peut être validé par un arrêt en Edit.

### Texte de liaison prêt à coller

> Cantin, on propose de garder Unbox_Open et de faire partir la réaction de caisse sur Impact. Dans le film Commun, la rupture arrive à 5,133 s et la couleur à 9,233 s. Le calcul actuel donne 3,612 s de défilement sans feinte du Commun au Secret. Le banc Astra passe directement au gagnant en Commun et Peu commun, puis ajoute un à trois leurres selon le rang. En Mythique et Secret, le couvercle s’entrouvre et se referme avant le dernier coup. À la rupture, les deux battants libèrent le centre. La cote accompagne les silhouettes, puis le nom et le gain restent fixes. Merci de vérifier CrateFit avec les lignes de texte, de garder les chiffres du plan serveur et d’aligner la fin côté serveur, la protection vigile et le retour des commandes. Pour le son, une voix exclusive par geste, avec une vraie coupure avant la rupture. Les repères sont dans Workspace/_PROTO_VFX011_ASTRA/SonsMuets. On prend en charge les battants, FX, textes et l’écoute. Démo Edit dans tools/clement/colis_ouverture_v11_demo.luau et chronologie dans docs/claude/vfx/VFX-011_ouverture_astra.md. Rien de cette proposition n’est branché au jeu.

### Sources de travail

- Mission, règles Studio et contrat d’animation, SON-009, VFX-005/009, BOX-001, ANIM-003, fiches sound-design et aura-vfx, deux notes VFX-005 du dépôt, démos v5 à v10 et essai LAB v4.
- Accueil du vault, goûts de Clément, recettes et pièges son et Studio, VFX, critiques v4, essais v5, textes animés et L713. Casser et Voler pour les éléments détachables, œufs des 9 et 12 décembre et BENCH-OEUFS pour les poussées, jeu 3k et vidéo 2310 pour la retenue avant l’impact. Vidéos v4 à v6, essai 4 du 10 décembre, film Commun et quatre vues jointes.
- MCP Studio, place 131580149465482. Trois contrôleurs et leurs sous-modules Reveal, ShelfOpen et Unbox, configurations Unbox, ShelfOpen, Rarities, Reveal, Features, Items et Weight, modules UnboxPlan, OpenLuck, BoxModel, ItemWeight, ItemOdds, RarityHalo et CosmeticFx. Inventaire direct de Boxes, Items, Unbox, FX, Sounds, UI et du mannequin. Les références ont servi à étudier les gestes et le rythme. Aucun fichier d’un autre jeu n’a été importé.

## v2 (retours de Clément du 13/12)

**Le coffre résiste, puis le gain prend sa place.** La v1 envoyait deux moitiés vers les bords du cadre. Son `prepare` imposait quatre studs à tous les objets. Sur une caisse de presque douze studs, la récompense perdait les deux tiers de sa taille apparente. La première reprise du DEV avait déjà réuni le capot et corrigé la taille, mais le coffre restait sous la récompense. Cette passe conserve les poussées appréciées par Clément et donne au gain sa propre fin de mouvement.

### Ce que voit le joueur

| Battement | Geste, image et lecture | Son unique |
|---|---|---|
| 0 à 0,600 s | Le colis glisse, fait un petit saut et se cale au sol. La caméra arrive de trois quarts. | BoxSlide |
| 0,600 à 1,267 s | Le mannequin arme le geste de `Unbox_Open`. La chance de départ apparaît. | Silence avant le contact |
| 1,267 s | Premier contact. Le capot monte de 5°, laisse filtrer la lumière, se referme à 1,367 s. | Kick puis Click à la fermeture |
| Dès 1,367 s | Le multiplicateur défile. À chaque reprise, le texte repart sur un petit ressort. La caisse grandit et le joueur ajuste son appui. | OddsTick accélère à hauteur fixe |
| Trois arrivées | Le coup fait rebondir la valeur exacte. Sauts de 8°, 11° puis 14°. La caisse pâlit, tremble et s’éclaire davantage. Le capot claque, le chiffre reste lisible et immobile. | Kick croissant puis Click, silence résiduel |
| Retenue Mythique et Secret | Après la dernière pause, le verrou tient encore 0,580 s. La caisse vibre et blanchit, capot fermé. | Click puis silence |
| Dernier coup | La caméra se décale pour lire la charnière. Le personnage recule et s’efface. Le capot s’ouvre en 0,600 s et se stabilise. | Kick puis CrowbarCreak |
| Sortie | Les silhouettes passent avec leur cote quand il y en a. Le gagnant passe au blanc 0,100 s puis en couleur. Il flotte au-dessus de la caisse à pleine largeur. | Click par leurre, OddsTick sur l’ombre finale dès Épique, Land sur la couleur |
| Couleur + 0,100 s | Le coffre ouvert se contracte en un bloc vers le sol et disparaît dans une bouffée de grains et une onde en 0,280 s. Le gain garde son altitude. | Smoke |
| Objet seul | Il grandit, effectue un tour en 0,400 s et se pose au sol. La caméra suit le sommet de l’arc pour dégager le nom et la rareté. | BoxSlide discret |
| Pose | Le revenu apparaît en vert. Tenue de 0,250 s ou de 0,600 s dès Légendaire. | Cash_Collect |

Le geste reprend le blanchiment et la vibration du conteneur de Casser et Voler ainsi que les poussées des œufs étudiées dans le vault. J’ai atténué la lumière après avoir vu les bandes du coffre disparaître dans le blanc. Le filet lumineux suit les deux coins avant. Les éclairs restent sur les côtés. Le texte en Montserrat Heavy italique, dégradé et contour garde les codes des textes d’ouverture validés. Un `BillboardGui` temporaire placé devant la caméra rend enfin les textes visibles dans les prises Edit.

### Chronologie mesurée sur les sept cas témoins

Temps en secondes depuis le départ du banc, arrondis au millième. La première colonne de durées vaut pour chacune des trois marches. Les trois instants de choc correspondent à ×1,40, ×1,80 et ×2,20. La colonne « Seul » indique le premier instant sans caisse. La pose marque aussi l’affichage du revenu.

| Rareté | Montée / pause | Chocs des paliers | Dernier coup → butée stabilisée | Leurres | Couleur | Seul | Pose | Fin |
|---|---|---|---|---:|---:|---:|---:|---:|
| Commun | 0,165 / 0,135 | 1,532 · 1,832 · 2,132 | 2,267–2,867 | 0 | 2,967 | 3,347 | 3,747 | 3,997 |
| Peu commun | 0,220 / 0,180 | 1,587 · 1,987 · 2,387 | 2,567–3,167 | 0 | 3,267 | 3,647 | 4,047 | 4,297 |
| Rare | 0,293 / 0,240 | 1,660 · 2,193 · 2,727 | 2,967–3,567 | 1 | 3,917 | 4,297 | 4,697 | 4,947 |
| Épique | 0,367 / 0,300 | 1,733 · 2,400 · 3,067 | 3,367–3,967 | 1 | 4,647 | 5,027 | 5,427 | 5,677 |
| Légendaire | 0,403 / 0,330 | 1,770 · 2,503 · 3,237 | 3,567–4,167 | 2 | 5,097 | 5,477 | 5,877 | 6,477 |
| Mythique | 0,458 / 0,375 | 1,825 · 2,658 · 3,492 | 4,447–5,047 | 2 | 5,977 | 6,357 | 6,757 | 7,357 |
| Secret | 0,697 / 0,570 | 2,063 · 3,330 · 4,597 | 5,747–6,347 | 3 | 7,527 | 7,907 | 8,307 | 8,907 |

**Exemple Mythique.** À 1,825 s le nombre atteint ×1,40. Le capot retombe à 2,105 s. La valeur reste à ×1,40 jusqu’à 2,200 s, puis remonte jusqu’à ×1,80 à 2,658 s. La pause de 0,375 s inclut le rebond. Le poids poursuit sa progression indépendamment.

**Données du DEV.** La base vient de `ShelfOpen.LuckTable[1].Luck`. Le banc choisit le cas reproductible sans bonus de série via `UnboxPlan.hitsDraw`. Les six contributions de `Unbox.New.HitLuck` sont regroupées par `hitsUpTo` et `hitsFinal` aux indices 2, 4 et 6 selon `CounterSteps.Min`. `counterStops` puis `counterStepped` donnent les valeurs et réservent 45 % de chaque marche au maintien. Les valeurs sont propres à ce scénario. En jeu, conserver les coups, bonus et résultats du plan serveur. Les trois paliers ne garantissent aucune montée de rareté.

La charge est le minimum de `crateWindow` et `New.V5.Charge[rareté]`. L’impact vient de `New.Intro`, `actionTime` et `OpenSequence.Action.Impacts`. Les autres durées réutilisent `LuckPop.Time`, `ItemRoll.FeintPause`, `ShelfOpen.FlapsTime`, `ItemRoll.Slow.MinInterval` (0,250 s par leurre), `ItemRoll.Land` (0,330 s dès Épique), `Overexpose`, `React.Time` et `Crate.ItemGrow/PlainHold/TopHold`. Les objets témoins, leurres, angles, courbes et associations entre durées et gestes sont des choix de mise en scène. Divin reste sans exemple jouable.

### Charnière et proportions

Chaque pièce de `Lid` conserve sa pose locale de repos. Un même axe transversal passe par l’arête arrière haute de `Body` et suit le changement d’échelle du corps. Le dernier mouvement passe par 108° à 72 % de la course, revient à 101° à 88 % et finit à 104°. Aucun éclat. Écart maximal relevé entre le point d’axe du corps et celui reconstruit depuis le capot inférieur à 0,001 stud sur les sept lectures.

Mesures `GetExtentsSize()` en studs sur les clones du DEV. La caisse est mesurée en largeur au dernier coup. Pour le gain, on relève le plus grand côté à l’apparition en couleur, puis au sol. La Foudre est verticale, la canette est plus large que haute avec ses bras. L’objet sort à 82 % de sa taille de présentation. Cette dernière vaut 112 % de la largeur de la caisse avec une compensation visuelle pour les formes très étroites. Le poids en jeu reste inchangé.

| Rareté | Témoin | Caisse | Objet sorti | Objet posé | Revenu affiché |
|---|---|---:|---:|---:|---:|
| Commun | "67" Can · 1 kg | 3,20 | 2,94 | 3,58 | +$1/s |
| Peu commun | Pirate Parrot · 5 kg | 10,04 | 9,22 | 11,24 | +$166/s |
| Rare | Kraken · 20 kg | 10,86 | 9,97 | 12,16 | +$16.6K/s |
| Épique | Medusa · 100 kg | 10,92 | 10,03 | 12,23 | +$18.9B/s |
| Légendaire | Pegasus · 500 kg | 11,70 | 10,75 | 13,10 | +$1.9T/s |
| Mythique | Zeus' Lightning Bolt · 1000 kg | 11,94 | 11,73 | 14,30 | +$97.6T/s |
| Secret | Solid Gold Toilet · 2500 kg | 12,36 | 11,35 | 13,84 | +$6.1Qa/s |

Le poids provient de `Weight.Tiers`. Le revenu témoin passe par `Formulas.ItemIncome`, `Mutations.IncomeMultiplier(nil, kg)`, `Formulas.RoundIncome` et `Format.income`, sans mutation d’effet ni bonus joueur. En production, utiliser le revenu du gain réel.

### Conduite sonore

Huit clones de `ReplicatedStorage/Assets/Sounds`. Chaque ID a été préchargé par `ContentProvider:PreloadAsync` et contrôlé avec `IsLoaded` vrai et `TimeLength` positif. Tous les volumes dans Studio sont à zéro. Les valeurs ci-dessous sont les réglages proposés pour une écoute ultérieure. Le timbre et la qualité des coupes restent à écouter avec Clément.

| Son | SoundId | Source en s | Volume relatif | Départ et durée utile en s |
|---|---:|---:|---|---|
| Unbox_BoxSlide | 9113578540 | 0,69919 | 0,28 puis 0,22 | Glisse 0,600 puis rotation seule 0,400 |
| Unbox_Kick | 9113974103 | 0,29696 | 0,35 / 0,42 / 0,49 / 0,56 puis 0,62 | Contact 0,100 puis chaque choc jusqu’à la fermeture, au plus 0,280 et 78 % de la pause. Dernier coup 0,100 |
| Unbox_OddsTick | 15675032796 | 0,13340 | 0,19 / 0,21 / 0,23 | Montées et ombre finale, 0,070 maximum par tic, vitesse fixe 0,80 |
| UI_Click_Tick | 88442833509532 | 0,03375 | 0,21 / 0,30 / 0,20 | Claquement de pause, retenue, leurre. 0,03375 au plus |
| Unbox_CrowbarCreak | 9120839174 | 1,38544 | 0,48 | Charnière après le coup, 0,500 |
| Reveal_Land | 9113535217 | 1,17894 | 0,52 à 0,76 | Couleur, 0,100. Ajouter 0,04 par rang |
| Unbox_Smoke | 9116405618 | 1,11935 | 0,29 | Disparition du coffre, 0,280 |
| Cash_Collect | 17208319162 | 0,90027 | 0,33 | Pose et revenu, 0,250 ou 0,600 |

Chaque geste coupe le précédent. Le banc trie les repères, borne les durées à la source et au prochain départ, et vérifie l’absence de chevauchement. Les attributs `GesteNN` de `SonsMuets` contiennent les temps, noms, durées et volumes de la prise. La démo ne déclenche aucune lecture audio.

### Revoir la passe

- Dans `tools/clement/colis_ouverture_v11_demo.luau`, garder `DRY_RUN = true` pour la vérification à blanc. Pour jouer, choisir `RARETE`, mettre `DRY_RUN = false` et conserver `ARRET = nil`. Utiliser le fichier entier dans `execute_luau` en Edit sur le DEV. Pour un arrêt, choisir par exemple `"saut"`, `"ouvert"`, `"poof"` ou `"prix"`. Attendre la libération automatique du cadrage photo avant de relancer.
- Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, les onze JPEG `v2_` montrent la montée (01), le bump et le maintien à ×1,40 (02–03), le saut à 14° (04), le mouvement et la fin de course à 104° (05–06), les sorties Commune et Mythique (07–08), la contraction, le tour et la pose (09–11). Les huit images de la v1 restent en place. Prises d’itérations successives. Après la vue 05, j’ai élargi le fond pour fermer le bord droit.
- Dans `Workspace/_PROTO_VFX011_ASTRA`, le dernier essai Mythique conserve `Decor`, `Colis`, `Objets`, `Effets`, `Rig_Player` et `SonsMuets`. Seul le gain reste visible au centre après la lecture. Le clone actif du coffre est invisible et les six témoins sont hors champ. Le texte de démo disparaît au retour à la vue de travail. Les attributs du dossier donnent les mesures de la dernière prise.
- Sept lectures complètes en Edit, zéro script, Highlight ou pièce Neon dans le banc. Caméra vérifiée en Fixed à (−44,4 / 3,8 / 202), FOV 70, GUI de développement rétablie, interface temporaire retirée. Aucune sauvegarde de place ou publication. Le banc utilise `StepAnimations` et repositionne la piste autour d’Impact. Le contact précis des mains sur les grandes caisses, le cadrage mobile, le jeu en rayon et le mix restent à valider.

### Répartition et liaison pour Cantin

**Cantin** branche le plan serveur, les marqueurs de frappe, le compteur, la transformation commune de `Lid`, la mise à l’échelle de présentation, la voix audio exclusive et la fin de séquence. Vérifier la reprise des commandes et du vigile, le mouvement réduit et le nettoyage en cas d’interruption.

**Clément et nous** réglons le geste des mains, la doublure, le jour sous le capot, les tremblements, le blanchiment, la bouffée, les textes et la lisibilité de la pose. Nous validons à l’écoute le grincement et les transitoires courts avant intégration.

**Texte prêt à coller**

> Cantin, on garde le premier Impact de Unbox_Open. Regroupe les contributions réelles du plan avec UnboxPlan, fais défiler le multiplicateur puis tiens exactement chaque palier avant de relancer. Sur chaque contact, tout Lid saute sur l’arête arrière haute de Body et retombe. Seul le dernier coup ouvre le coffre, avec un petit retour de butée. Garde l’objet à l’échelle de la largeur finale du coffre. Une fois le gagnant sorti, fais disparaître la caisse d’un bloc. L’objet seul grandit, tourne et se pose avec son nom, sa rareté et son revenu réel. Une seule voix audio, coupée au geste suivant. Les repères sont dans Workspace/_PROTO_VFX011_ASTRA/SonsMuets. Merci de vérifier les fins serveur, commandes et protection vigile. On prend le contact des mains, la charnière visuelle, les FX, les textes et l’écoute. Voir tools/clement/colis_ouverture_v11_demo.luau et la section v2 de docs/claude/vfx/VFX-011_ouverture_astra.md.

## v3 — Le gagnant prend le premier plan

**Mythique en 6,20 s.** Le premier contact passe de 1,267 à 0,750 s. À 4,700 s la Foudre de Zeus devient blanche sur fond bleu sombre. À 4,800 s elle reprend ses couleurs, jaillit de 12 % et déclenche la décharge la plus forte. À 4,980 s seulement, la caisse se désagrège sous elle. Le délai laisse entendre l’attaque entière prévue pour le gain.

### Lecture des images et choix de réalisation

La planche v2 et la critique du 13 décembre montrent le problème dès la comparaison des vues 04, 08 et 11. Le saut monopolisait la lumière. À la couleur, le rouge du couvercle occupait le fond de la Foudre. À la pose, le bandeau traversait sa poignée et la texture de l’onde dessinait un disque. La v3 réserve le centre du cadre au gagnant.

| Proposition du relecteur | Décision sur le banc |
|---|---|
| Intervalles variables et résistance croissante | Retenus. Trois écarts de 0,60 / 0,70 / 0,80 s sur le Mythique. Le premier coup soulève le capot de 5°, les suivants de 8°, 11° et 14°. L’ensemble de `Lid` reste sur l’arête arrière de `Body` et finit à 108° → 101° → 104°. |
| Trace des paliers | Retenue. Une ligne conserve les valeurs atteintes sous le multiplicateur. Le texte passe du vert au jaune puis à l’orange. Le poids devient plus petit et crème. La lumière se concentre dans la fente. Les dernières 80 ms de la retenue arrêtent la vibration du coffre. |
| Impulsions directionnelles | Retenues. Aucun tremblement au premier contact. De 0,08° à 0,24° sur les paliers, 0,35° au dernier coup et 0,45° à la couleur, 0,60° en Secret. La focale se resserre de 3° avant la couleur. |
| Décharge physique autour du gain | Retenue. Le coffre recule et s’assombrit pendant la sortie. Le blanc reste seul 0,10 s. En Mythique, 14 traits effilés, 24 particules carrées, 12 étincelles et deux branches anguleuses partent derrière le gagnant. Le Secret ajoute un second jet après 0,13 s. Le Commun se contente de six particules. |
| Fragments et fumée | Retenus. La caisse devient invisible en 0,137 s environ. Les pièces rouges et dorées du corps, 28 sur le Mythique, tournent et retombent avec deux bouffées de fumée. Le capot s’efface entier. Après 0,28 s, le gain reste seul. Aucun anneau, disque, émetteur Shockwave ou éclairage factice au sol. |
| Contre-jour et pose | Quatre faisceaux latéraux effilés au maximum, sans axe central. Les rayons et les étagères du décor cloné s’écartent à gauche et à droite. Le panneau bleu reste libre. À la pose subsistent le reflet au sol et quelques étoiles au bord de l’objet. |
| Spectateurs, accélération, reprise des contrôles et confirmation d’une vraie montée de rareté | À étudier côté jeu avec Cantin. Les contrôles, spectateurs et changements de rareté dépendent du serveur. Aucun raccourci de gameplay ni faux bonus dans ce banc Edit. |

### Repères par rareté

Secondes de montage depuis le début de la démo, arrondies au millième. « Seul » indique le début du tour de l’objet, « Pose » son arrivée au sol et le revenu. Les intervalles cibles, le calage à 0,75 s et les temps de montage des leurres viennent des retours de Clément et de la proposition du relecteur. Ce sont des réglages de la démo. Le DEV conserve ses durées de jeu. Aucun changement de `Shared/Config`.

| Rareté | Trois paliers | Dernier coup | Blanc | Couleur | Fragments | Seul | Pose | Fin |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Commun | 0,964 · 1,214 · 1,500 | 1,613 | 2,213 | 2,313 | 2,413 | 2,693 | 3,093 | **3,343** |
| Peu commun | 1,007 · 1,307 · 1,650 | 1,785 | 2,385 | 2,485 | 2,585 | 2,865 | 3,265 | **3,515** |
| Rare | 1,093 · 1,493 · 1,950 | 2,120 | 2,860 | 2,960 | 3,080 | 3,360 | 3,760 | **4,010** |
| Épique | 1,161 · 1,641 · 2,190 | 2,360 | 3,240 | 3,340 | 3,480 | 3,760 | 4,160 | **4,410** |
| Légendaire | 1,247 · 1,827 · 2,490 | 2,660 | 3,700 | 3,800 | 3,960 | 4,240 | 4,640 | **5,180** |
| Mythique | 1,350 · 2,050 · 2,850 | 3,600 | 4,700 | 4,800 | 4,980 | 5,260 | 5,660 | **6,200** |
| Secret | 1,521 · 2,421 · 3,450 | 4,200 | 5,420 | 5,520 | 5,720 | 6,000 | 6,400 | **6,940** |

**Mythique, geste par geste.** Glisse de 0 à 0,380 s, armé jusqu’à 0,750 s puis contact et claquement à 0,850 s. La valeur de départ et les trois cibles proviennent de `ShelfOpen.LuckTable`, `New.HitLuck`, `CounterSteps` et `UnboxPlan`, sur le même essai sans bonus de série que la v2. Le nombre défile entre les valeurs. Il reste à ×1,40 de 1,350 à 1,665 s puis à ×1,80 de 2,050 à 2,410 s. À 2,850 s le dernier palier ×2,20 tient jusqu’à 3,600 s, dont 0,580 s de suspense capot refermé. La feinte garde le silence après le claquement.

Le dernier coup précède la levée de 0,100 s. Le mannequin finit de s’effacer avant la levée. Le capot se stabilise à 4,120 s. Après 0,080 s d’intérieur sombre, deux leurres passent pendant 0,140 et 0,180 s. La vraie silhouette reste sombre 0,180 s. La couleur frappe après le blanc. Le gagnant reprend son échelle de sortie puis grandit seul, fait un tour et se pose en 0,400 s. Le nom, la rareté et le revenu sont visibles à la pose.

**Échelle.** Les mesures de la v2 restent la référence. Dans la v3, le coffre Mythique mesure 11,94 studs au dernier coup. La Foudre mesure 11,73 studs à 82 % de sa taille de présentation, environ 13,13 au pic puis 14,30 à la pose. Le coffre Commun mesure 3,20 studs et la canette 3,58 une fois posée. Le recul du coffre intervient après ouverture. Le revenu suit toujours les modules du DEV et le poids témoin. L’attribut `ObjetSorti` relève la première image des fragments, pendant le retour du pic. Il indique 11,79 studs sur la dernière lecture Mythique, contre 11,73 pour la cible stabilisée.

### Sons proposés

Les huit sons proviennent de `Assets/Sounds`. Chaque clone reste à volume 0. Le banc appelle `PreloadAsync`, vérifie `IsLoaded` et `TimeLength`, puis consigne les repères sans jouer les sons. La colonne volume donne le niveau relatif proposé pour l’intégration. Une seule voix, sans superposition ni hausse de hauteur.

| Nom | SoundId | Source (s) | Volume | Battement et coupe |
|---|---:|---:|---|---|
| Unbox_BoxSlide | 9113578540 | 0,699 | 0,22 / 0,13 | Glisse 0,380 s puis rotation 0,200 s dès Rare |
| Unbox_Kick | 9113974103 | 0,297 | 0,30 / 0,36 / 0,43 / 0,50 / 0,62 | Contact 0,080 s, trois impacts de 0,100 s maximum, dernier coup 0,100 s |
| UI_Click_Tick | 88442833509532 | 0,034 | 0,18 / 0,12 | Fermeture puis changement de leurre, 0,034 / 0,030 s |
| Unbox_OddsTick | 15675032796 | 0,133 | 0,12 / 0,14 / 0,16 | Montée, tics accélérés de 0,035 s à vitesse fixe 0,8. Suppression à moins de 0,060 s du choc |
| Unbox_CrowbarCreak | 9120839174 | 1,385 | 0,38 | Charnière, 0,180 s en Commun et Peu commun, 0,230 s en Rare et Épique, 0,280 s au-delà |
| Reveal_LandColossal | 9113222322 | 4,992 | 0,64 à 0,79 | Attaque unique à la couleur, de 0,100 à 0,200 s selon le rang. Mythique 0,180 s à 0,765 |
| Unbox_Smoke | 9116405618 | 1,119 | 0,22 | Désagrégation, 0,200 s |
| Cash_Collect | 17208319162 | 0,900 | 0,29 | Pose et revenu, 0,200 s jusqu’à Épique, 0,330 s ensuite |

**Choix audio.** Je retiens une attaque dédiée au gagnant, le blanc silencieux et la rotation muette sur les deux premières raretés. J’écarte le second échantillon de frappe et le bruit de butée supplémentaire pour cette passe. La proposition de son spécial de montée de rareté exige une vraie promotion. Le Commun conserve 16 départs, au-dessus des 11 à 14 suggérés. À tester sur plusieurs ouvertures avec Clément, en particulier le caractère du clic, l’attaque de LandColossal et les aigus de Cash_Collect. Le chargement muet ne valide ni le timbre ni la fatigue.

### Relecture et transmission

- Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, les fichiers `v3_01` à `v3_06` montrent le palier en pause, le saut à 14°, le blanc, la couleur, les fragments et la pose Mythique. Les vues 07 et 08 comparent Commun et Secret. JPEG recadrés au centre en 16:9 pour retirer la grille latérale de Studio. Les prises v1 et v2 sont conservées.
- Dans `tools/clement/colis_ouverture_v11_demo.luau`, vérifier d’abord `DRY_RUN = true`. En Edit DEV, choisir `RARETE`, passer à `false` et garder `ARRET = nil` pour la lecture. Arrêts utiles avec `"trace"`, `"saut"`, `"blanc"`, `"reveal"`, `"fragments"` et `"prix"`. Les trajectoires des pièces sont reproductibles. Les particules peuvent varier.
- Dans `Workspace/_PROTO_VFX011_ASTRA`, le dossier `Fragments` complète `Colis`, `Objets`, `Effets`, `SonsMuets`, `Rig_Player` et `Decor`. La scène reste sur le témoin Mythique après lecture. Aucune sauvegarde de place. Les sept scénarios ont été lus en Edit. L’écart d’axe reste inférieur à 0,001 stud. Les timings sont ceux du banc, sans mesure de fréquence d’images en jeu.

**Liaison pour Cantin**

> Cantin, la v3 garde les paliers du plan et le capot sur une seule charnière. Le premier contact arrive à 0,75 s. Pour le Mythique, garder le blanc de 4,70 à 4,80 s, puis réserver 0,18 s au gain avant les fragments. Les repères audio exclusifs sont dans SonsMuets. Le gain grandit seul et se pose à 5,66 s. Merci de vérifier les délais serveur, la protection du vigile, la reprise des commandes et le mode mouvement réduit avant intégration. On garde côté visuel la trace des paliers, la fente, les éclairs, les morceaux, la fumée et le cadrage. L’écoute avec Clément et le budget mobile restent à valider.

## v5 · Silhouettes et textes du LAB

**Lecture du 13 décembre, après les retours 8 et 9.** La roulette est retirée du DEV et du fichier. Aucun historique de chance. La scène reste dans `Workspace/_PROTO_VFX011_ASTRA` à (3200, 80, 3300). Pour relire les images, ouvrir la série `v5_` dans `StealAShop-Art/Captures/2026-12-13_VFX011/`.

### Du premier coup au gain

1. **Caisse.** Premier contact à 0,750 s. Le capot saute sur sa charnière arrière à 5°, 8°, 11° puis 14° et retombe. La fente s’éclaire et le tremblement augmente. La seule information affichée est le multiplicateur courant, accompagné du trèfle unique. Pour ce tirage témoin sans bonus, `ShelfOpen.LuckTable` et `UnboxPlan` donnent ×1,00 → ×1,40 → ×1,80 → ×2,20. Sur la Mythique, les pauses commencent à 1,350, 2,050 et 2,850 s. Le chiffre défile entre les coups et reste immobile sur chaque palier.
2. **Ouverture.** Au dernier coup, le capot entier passe à 108°, revient à 101° et se pose à 104°. J’ai avancé le recul du coffre pendant la levée pour séparer son bord de la première silhouette. La chance quitte l’écran avant la cote.
3. **Index.** Une seule copie noire d’un modèle 3D de la zone est visible à la fois, centrée sur la future position du gagnant. Les formes passent vite puis se freinent. À chaque appât, la forme reste et le chiffre se bloque, puis la série repart. Pour la Mythique, Méduse tient 0,100 s, puis le cheval de Troie tient 0,250 s à 99. L’éclair noir prend le relais à 4,596 s et le compteur finit à 250.
4. **Rupture.** À 0,380 s de la couleur, le coffre part en morceaux et la fumée s’écarte des chiffres. À 0,240 s, la caisse est invisible. À 0,100 s, les fragments et la fumée sont éteints. Seule la silhouette gagnante blanchit. La couleur frappe avec des rayons asymétriques et une seconde décharge pour le Secret. Aucun anneau, disque ou Highlight.
5. **Présentation.** La cote s’efface à la couleur. Le nom, la rareté et le poids entrent 0,100 s après. Le gain grandit, tourne et se pose seul. Le revenu s’affiche en bas. Le poids poursuit son compte indépendamment de la cote. La classe apparaît quand le poids du témoin la justifie.

### Sept lectures du DEV

Temps absolus du montage en secondes, arrondis au millième. La colonne noir donne le début des silhouettes. Le décompte inclut la forme gagnante. Les cotes sont celles des objets témoins et ne décrivent pas une rareté entière.

| Rareté et zone | Noir | Formes / appâts | 1 IN final | Fragments | Blanc | Couleur | Pose | Fin | Départs son |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Commun Z1 | 1,913 | 3 / 0 | 10 | 1,933 | 2,213 | 2,313 | 3,093 | 3,343 | 13 |
| Peu commun Z2 | 2,085 | 4 / 0 | 30 | 2,105 | 2,385 | 2,485 | 3,265 | 3,515 | 21 |
| Rare Z2 | 2,420 | 4 / 1 | 560 | 2,580 | 2,860 | 2,960 | 3,760 | 4,010 | 27 |
| Épique Z6 | 2,660 | 5 / 1 | 16 | 2,960 | 3,240 | 3,340 | 4,160 | 4,410 | 31 |
| Légendaire Z6 | 2,960 | 6 / 2 | 21 | 3,420 | 3,700 | 3,800 | 4,640 | 5,180 | 33 |
| Mythique Z6 | 3,900 | 7 / 2 | 250 | 4,420 | 4,700 | 4,800 | 5,660 | 6,200 | 35 |
| Secret Z6 | 4,500 | 6 / 2 | 3600 | 5,140 | 5,420 | 5,520 | 6,400 | 6,940 | 35 |

Le banc sélectionne des entrées admissibles de `Config.Items` et `ShelfBoxes.ZoneOdds`, par rareté puis par cote croissante. Pour le Secret sans zone, il prend la première zone éligible. Le « 1 IN N » anime une progression vers `Shared.ItemOdds.OneIn` du gagnant. Les valeurs intermédiaires, notamment 99 et 999, sont des images du compteur. Elles ne représentent ni une nouvelle probabilité accordée au joueur ni la cote individuelle de l’appât. Le poids témoin provient de `Weight.Tiers`. Les arrêts de la cote et ceux du poids se déclenchent séparément si leur cible atteint 100 ou 1 000. Tenues de 0,250 s à 99 et de 0,375 s à 999 selon `Unbox.RevealVfx.Milestones`. Pour garder les durées, les montées entre les blocages de poids sont raccourcies.

### Texte repris dans l’essai 4

- **Construction.** J’ai repris la fonction `ligne` de `tools/clement/ouverture_lab_v4.luau` et sa pile. Montserrat Heavy Italic à 0°, deux TextLabel frères, ombre pleine, contour arrondi à 12 % et dégradé vertical à trois points. Nom 40 blanc crème, rareté 68 crème → or sur brun, classe 69 rose et poids 45 selon `RevealVfx.WeightColors`. Le pilote Edit porte ces lignes dans un BillboardGui temporaire du prototype, supprimé en fin de lecture.
- **Chance.** D’après `_Vault/UI/Textes_animes_ouverture.md`, même ligne en vert #CDFFB1 → #B8FB9B → #9EF888, avec entrée ×2,4 et impulsion de +14 % à chaque palier. Le trèfle unique est à gauche. Le Decal `FX_Clover_Single` 127876663591185 fournit la texture **115034674544322**, lue sur `Assets/FX/FX_Event_Cloverfall/RainCell/Clover_Main` et confirmée sur `Clover_Small`. Aucun maximum affiché.
- **Cote.** Préfixe blanc, chiffres blancs puis lavande et or, corps 45 sans ombre, quatre fonds translucides et ancrage à 76,1 % de la hauteur. Même impulsion ×1,04 sur un changement. Les chiffres restent fixes latéralement.
- **Mouvement.** La pile suit le haut projeté de l’objet et entre à ×2,4 pendant une image puis revient en 0,2 s en Cubic Out. L’échelle de base passe de 0,39 à 1 sur le temps disponible, avec une limite de cadrage. La Foudre bénéficie de 20 px de marge supplémentaires à échelle 1 pour dégager sa pointe. Seule la ligne du poids fait le ressort de `ouverture_v5_sequence.luau`. L’attaque à 1/24 s est réglée à **+13 %** selon le retour 8, contre +25 % dans le script du LAB. Retour à 0,23 s, +10 % à 0,54 s, pose à 0,83 s avec interpolation cosinus. Les pulsations de changement de couleur prennent la priorité à l’attaque. La classe entre à ×1,7 en Back Out sur 0,33 s et la rareté descend à 78 % en 0,15 s. Le Secret de 2 500 kg porte COLOSSAL! et le Pégase de 500 kg porte LEGENDARY! conformément à leurs données.
- **Comparaison.** J’ai relu `ouverture_v5_ressort.luau` pour les blocages et le compte logarithmique du poids, ainsi que `_Vault/VFX/2026-12-10_Ouverture_v5_lecons.md`. J’ai vérifié la planche et des images extraites de `v5_essai4.mp4` et `cote_a_cote_essai4.mp4`. De Throw a Seed, je retiens les formes noires successives. De Break and Steal an Egg, le rythme coup → trèfle → pause. Du jeu d’œufs à 30 k, le temps laissé à la couleur avant la pose. Aucune image de ces jeux dans la scène.

### Sons et contrôles

Sources clonées depuis `ReplicatedStorage/Assets/Sounds`. Les neuf sons sont restés à volume zéro. Le banc vérifie `PreloadAsync`, `IsLoaded` et `TimeLength` et écrit les heures, durées coupées et volumes proposés dans les attributs `GesteNN` de `SonsMuets`. Un seul son à la fois, le suivant interrompt le précédent. Le blanc reste silencieux. Le timbre et la fatigue à l’écoute restent à juger avec Clément.

| Son | SoundId | Source (s) | Volume relatif | Départ |
|---|---:|---:|---:|---|
| Unbox_BoxSlide | 9113578540 | 0,699 | 0,22 puis 0,13 | Glisse, puis rotation à partir de Rare |
| Unbox_Kick | 9113974103 | 0,297 | 0,30 à 0,62 puis 0,32 | Frappes, puis classe si présente |
| UI_Click_Tick | 88442833509532 | 0,034 | 0,18 | Retombée du capot sauf Commun et passage à 100 ou 1 000 kg |
| Unbox_OddsTick | 15675032796 | 0,133 | 0,12 à 0,16 puis 0,145 | Tics accélérés pendant la chance sauf Commun, puis 24 ms par forme, vitesse constante ×0,8 |
| Unbox_CrowbarCreak | 9120839174 | 1,385 | 0,38 | Levée du capot |
| Unbox_Suspense | 9120286081 | 4,459 | 0,22 | Début du blocage sur l’appât, 120 ms au plus |
| Unbox_Smoke | 9116405618 | 1,119 | 0,20 | Première place libre au départ des fragments |
| Reveal_LandColossal | 9113222322 | 4,992 | 0,64 à 0,79 | Couleur, 100 à 200 ms |
| Cash_Collect | 17208319162 | 0,900 | 0,29 | Pose et revenu |

**Rejouer.** Dans `tools/clement/colis_ouverture_v11_demo.luau`, garder d’abord `DRY_RUN = true`. Dans la copie envoyée à `execute_luau` en Edit, choisir `RARETE`, passer à `false` et laisser `ARRET = nil`. Les arrêts `saut`, `noir1`, `appat`, `palier`, `gagnant`, `blanc`, `reveal`, `kg99`, `kg999`, `classe` et `prix` dépendent des étapes du témoin. La photo se libère après 25 s. Les prises 01 à 07 suivent le trèfle, les appâts et la transition. Les prises 08 à 11 montrent les poses. La 12 regroupe les gros plans recadrés dans les captures Studio.

**Contrôles Edit.** Sept lectures jusqu’au bout. Zéro pièce de caisse ou fragment visible au blanc, à la couleur et à la pose pour chacune. Écart de charnière inférieur à 0,001 stud. Largeur avant recul et plus grande dimension à la pose, en studs, de 3,20 et 3,58 pour le Commun, 11,94 et 14,30 pour la Mythique. Le dossier contient les clones, les effets, les morceaux et les sons muets. Aucun script, Highlight ou matériau Neon. La caméra revient en Fixed, l’interface de développement est rétablie et le prototype reste sur la Mythique. Aucun Play ni enregistrement de place.

### Liaison pour Cantin

> Cantin, la v5 garde le plan de chance pendant les coups et fait passer une seule silhouette noire de la zone à la fois après ouverture. Garder la cote finale et le poids fournis par le jeu, avec deux compteurs séparés. Tenir 99 pendant 250 ms et 999 pendant 375 ms si la cible les dépasse. Les appâts sont visuels, sans nouveau tirage. Faire disparaître les morceaux avant le blanc et déclencher la couleur seule. Côté code, reprendre les fonctions de mise en scène, les données du serveur, la synchronisation exclusive des sons, la restitution des commandes et le mode mouvement réduit. Vérifier les délais de protection et le coût mobile. Côté Clément et Astra, nous gardons le trèfle unique, les styles et mouvements du LAB, le cadrage, les fragments, les éclairs et la validation à l’oreille. La référence est le fichier de démo v5 et ses prises 01 à 12.

## v6 · Donner du temps à chaque geste

**Décision à faire juger en mouvement.** La v5 condensait toutes les formes dans le temps restant après les appâts. Dans la v6, une pause s’ajoute à la durée du geste. On peut suivre le dernier coup, la destruction, l’Index puis le gain dans cet ordre. Sur le Secret, regarder en priorité les 99 et 999, la dernière silhouette, puis le passage à COLOSSAL! Les secondes ci-dessous constituent une proposition de réalisation pour les sept témoins. Les probabilités, les gains et les durées serveur restent intacts.

### Pourquoi la v5 paraît expédiée

**Méthode.** V1 reconstituée d’après les deux tables d’origine du § 3, arrondies à la milliseconde. V5 recalculée par le fichier v11. Colonne jeu obtenue en appelant la fonction pure `ChestPlan.Build` du DEV en Edit avec les mêmes objets, masses, dimensions, trois paliers sans bonus et cotes sans facteur de zone. Il s’agit du plan calculé, sans enregistrement de la partie de Clément. Les entrées serveur réelles peuvent différer.

| Phase en secondes | V1 | V5 | Jeu DEV |
|---|---:|---:|---:|
| **Commun · canette 1 kg** | **3,267** | **3,3425** | **3,3425** |
| Sortie → premier contact | 1,267 | 0,750 | 0,750 |
| Contact → dernier coup, pauses comprises | 0,900 | 0,8625 | 0,8625 |
| Dernier coup → début de l’Index | 0,350 | 0,300 | 0,300 |
| Formes noires avant le blanc | 0 | 0,300 | 0,300 |
| Blanc | 0,100 | 0,100 | 0,100 |
| Couleur → pose | 0,400 | 0,780 | 0,780 |
| Lecture après pose | 0,250 | 0,250 | 0,250 |
| **Légendaire · Pégase 500 kg** | **5,747** | **5,180** | **5,180** |
| Sortie → premier contact | 1,267 | 0,750 | 0,750 |
| Contact → dernier coup | 2,200 | 1,910 | 1,910 |
| Dernier coup → début de l’Index | 0,350 | 0,300 | 0,300 |
| Formes noires avant le blanc | 0,830 | 0,740 | 0,740 |
| Blanc | 0,100 | 0,100 | 0,100 |
| Couleur → pose | 0,400 | 0,840 | 0,840 |
| Lecture après pose | 0,600 | 0,540 | 0,540 |
| **Secret · toilettes en or 2 500 kg** | **8,177** | **6,940** | **6,940** |
| Sortie → premier contact | 1,267 | 0,750 | 0,750 |
| Contact → dernier coup | 4,380 | 3,450 | 3,450 |
| Dernier coup → début de l’Index | 0,350 | 0,300 | 0,300 |
| Formes noires avant le blanc | 1,080 | 0,920 | 0,920 |
| Blanc | 0,100 | 0,100 | 0,100 |
| Couleur → pose | 0,400 | 0,880 | 0,880 |
| Lecture après pose | 0,600 | 0,540 | 0,540 |

**Où le temps est passé.** Dans le fichier v11, `intro` passe à 0,38 s et `I` à 0,75 s. Les frappes partagent une durée plafonnée par `tempo.Slice`. Le premier contact gagne 517 ms sur la v1. Le Secret perd encore 930 ms du contact au dernier coup. La Commune dure même 75,5 ms de plus au total, mais elle reçoit trois silhouettes en 300 ms là où la v1 passait directement au blanc.

Le vrai étranglement se trouve dans `ChestPlan.Build`, calcul de `unit = (white - shapesAt - held) / total`, identique au `pas` de la v5. La première forme tient 71 ms en Commun, 67 ms en Légendaire et **37 ms en Secret**. Les deux blocages du Secret laissent 0,920 − 0,250 − 0,375 = **0,295 s** à répartir sur six formes. L’éclair du gain, le compte du poids et la mise en place se concurrencent. Sur la Commune, les 200 ms du fondu mangent 80 % des 250 ms disponibles après la pose. Sur le Secret, la v5 engage la classe à 1,025 s après la couleur puis finit à 1,420 s, à peine 65 ms après le Back Out de 330 ms.

**Branche vérifiée.** La copie disque de `src/client/Controllers/Reveal/` manque de `Chest.luau` et de `ChestPlan.luau`. Les fichiers disque `Unbox.luau`, `ShelfOpenController.luau`, `Config/Unbox.luau` et `Config/Features.luau` ont été recoupés avec Studio. Dans le DEV, `Features.UnboxChestV5` et `UnboxCinemaV2` valent false, leurs variantes `Dev` valent true. Sur une ouverture éligible avec plan serveur, `RevealController.beginChest` passe avant l’ancien `Reveal/Unbox`. `stepStage` appelle `Chest.Step` puis revient. Il n’ajoute pas la durée de Cinema V2. `ShelfOpenController` suit les attributs du rayon. `Config/RevealChest` reprend la démo, avec un retrait visuel du coffre en 0,12 s au départ des silhouettes. Le compteur `state.t += dt` de Chest n’applique aucun multiplicateur. `New.ActionSpeed` sert ici au ressort. Le plafond de la branche est `finishAt + New.ClientMargin`. Une erreur de pose peut aussi terminer la scène, sans élément permettant de l’attribuer à la partie observée.

### Repères des références locales

Les totaux ci-dessous précisent leur périmètre. « Non mesuré » signifie que la fiche ne permet pas de compter de façon fiable. Aucun nombre de ces jeux ne règle le tirage.

| Source | Durée observée | Pauses, coups et faux arrêts | Ce que je retiens pour la prochaine ouverture |
|---|---|---|---|
| BreakStealEgg A, deux fiches | Fenêtre 21,367–21,933, soit 0,566 s. Éclosion non mesurée | Une cascade de 12–15 mouvements, impulsion de gain chaque seconde. Aucun appât documenté | Donner un retour au premier contact |
| BreakStealEgg B, § 3 | 38,467–44,6, soit 6,13 s | Coups sur 0,43 s, charge blanche de 4,55 s, une poussée ×1,3 puis retombée en 0,6 s. Aucun faux arrêt relevé | Une information dominante par phase |
| Concurrent F, quatre fiches | 10 s de fuite avec coffre, 184,4–194,4. Ouverture non isolée | Trou sonore de 1,26 s avant le vol, origine incertaine. Cinq creux de pulsation. Appâts non mesurés | Garder le centre libre |
| Concurrent G, trois fiches et synthèse | 52,9–57,0, environ 4,1 s de casse | Huit coups à environ 0,52 s, une rupture à 56,67. Aucun faux arrêt relevé | Chaque contact laisse la caisse plus proche de l’ouverture |
| Œufs de Clément du 13/12, § 2 | Petite prise 12,2 s. Grande de 5:25,4 à 5:39,2, soit 13,8 s jusqu’aux boutons | Un ou deux sauts. Grande prise, silences de 0,85 s puis 0,35 s avant le gain. Une fausse piste à la pièce, aucun arrêt d’Index confirmé | Faire croire à la fin par une vraie immobilité |
| Œufs 30 k, § 7 | Environ 22 s avec retour du HUD | Cote sur 2,10 s, arrêt DORÉ de 0,33 s puis sept rafales à 0,85–0,90 s et COLOSSAL vers 108,9. Une deuxième surprise | Laisser la classe conclure |
| Casser et Voler, analyse C §§ 5–6 | 44,8–49,0 jusqu’à la substitution puis prise à 57,37. Grande charge environ 7 s | Quatre contacts espacés d’environ 0,55 s, blanc 2,6 s. Quatre titres sur la géante, nombre d’appâts non établi | Montrer le changement d’échelle par rapport aux mains |
| Vault, leçons du 09/12 et du 10/12, fiche UI | Montage LAB de 14,5 s de 4,10 à 18,60. Étape type 0,87 s | Deux blocages de poids à 99 et 999, sept impulsions de poids, classe en 0,33 s. Pas de roulette | Le chiffre reste lisible quand l’objet réagit |

La v6 vise une Commune proche de la durée d’action de BreakStealEgg B. Les témoins supérieurs gagnent du temps pour les arrêts, puis pour les changements de poids. Le Secret reste plus court que la grande ouverture de Clément car il n’y a ni vol préalable ni écriture du nom lettre par lettre.

### Partition v6 à intégrer

Temps **absolus depuis la première image jouable**, en secondes. Les trois pauses sont des durées. Sur tous les témoins, glisse de 0 à 0,600 en Cubic Out, bras de 0,600 à 1,000, premier contact à 1,000 et départ de la montée à 1,100. Chaque autre départ de montée suit le choc précédent et sa pause. Les témoins utilisent les mêmes contributions de chance sans bonus que la v5. Laisser le serveur donner les vraies cibles à `UnboxPlan.counterStops`.

| Rareté | Trois impacts de palier | Durées des pauses | Dernier coup B | Rupture P | Index H | Blanc | Couleur T | Tour D | Pose L | Fin |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Commun | 1,400 · 1,840 · 2,320 | 0,200 · 0,220 · 0,250 | 2,570 | 3,070 | 3,350 | 4,030 | 4,130 | 4,530 | 5,140 | **5,740** |
| Peu commun | 1,550 · 2,140 · 2,770 | 0,270 · 0,280 · 0,310 | 3,080 | 3,580 | 3,860 | 4,850 | 4,950 | 5,450 | 6,140 | **6,740** |
| Rare | 1,600 · 2,240 · 2,920 | 0,290 · 0,310 · 0,330 | 3,250 | 3,750 | 4,030 | 5,300 | 5,400 | 5,900 | 6,610 | **7,210** |
| Épique | 1,650 · 2,340 · 3,070 | 0,310 · 0,330 · 0,350 | 3,420 | 3,920 | 4,200 | 5,690 | 5,790 | 6,290 | 7,030 | **7,630** |
| Légendaire | 1,700 · 2,440 · 3,220 | 0,330 · 0,350 · 0,370 | 3,590 | 4,090 | 4,370 | 6,400 | 6,500 | 7,000 | 7,770 | **8,700** |
| Mythique | 1,730 · 2,500 · 3,310 | 0,350 · 0,360 · 0,380 | 4,270 | 4,770 | 5,050 | 7,000 | 7,100 | 7,600 | 8,380 | **9,855** |
| Secret | 1,740 · 2,520 · 3,340 | 0,350 · 0,370 · 0,380 | 4,300 | 4,800 | 5,080 | 7,155 | 7,255 | 7,755 | 8,545 | **10,740** |

**Échelle et rythme.** Poser `f = clamp((UnboxPlan.crateWindow(kg, side, boxHeight, rarity) − Crate.Min) / (Crate.Max − Crate.Min), 0, 1)`. Le plan du DEV combine le poids logarithmique à 40 %, la taille à 30 % et la rareté à 30 %. Le plus grand côté inclut `Weight.ScaleAt(kg)`. Pour les objets minuscules, conserver la cible de `crateTarget`, une tranche de 0,39 s, deux formes au plus et aucune feinte. Sinon, échelle finale du coffre = 1 + 68 % de l’excédent de `crateTarget` sur 1 + 32 % de `(Crate.MaxScale−1) × f`, plafonnée à `Crate.MaxScale`. Arrondir la tranche 0,43 + 0,37 × f au centième. Les trois intervalles sont cette tranche moins 40 ms, la tranche, puis la tranche plus 40 ms. Pour chaque pause intermédiaire, arrondir au centième 45 % de l’intervalle suivant. Dernière pause de 0,25 + 0,14 × f arrondie au centième. À partir de Mythique, ajouter 0,580 s de feinte avant B. Ces nouveaux coefficients sont des choix de présentation du banc, à centraliser dans `Config/RevealChest` par Cantin. Les données économiques restent celles du plan.

**Capot et caméra.** Chaque saut atteint 5°, 8°, 11° puis 14° à 43 % de son temps en Cubic Out et retombe en Quad In. Durées nominales de 130, 155, 180 et 205 ms, bornées 20 ms avant la fin d’une pause. Éclairs sur le coffre et fuite par la fente. Les paliers commandent 85 % de la croissance en courbe douce `q²(3−2q)`, le reste suit le temps écoulé. La teinte blanche progresse avec la chance et atteint le blanc avant B. À B + 0,100, lever le capot entier. Sur une course de 0,400 s, atteindre 108° à 72 %, 101° à 88 %, puis 104° à 100 %, mêmes courbes douces. Rendre sa couleur au coffre pendant cette levée. La caméra suit la course, se fixe puis laisse la place aux formes. Débris et fumée à P, coffre invisible à P + 0,140, nettoyage à P + 0,280 = H. Supprimer l’ancien retrait concurrent `ShapesHideCrate` de la v5 pour ce chemin.

**Index sur place.** Afficher une seule silhouette noire, la remplacer sans glissement. Durée de passage ordinaire de 0,160 + 0,030 × (indice − 1) s, ou 0,180 s juste après un appât. Un appât prend 0,250 s pour freiner puis tient le temps indiqué ci-dessous. Le nombre progresse linéairement en entiers pendant les 62 premiers pour cent d’une forme ordinaire ou pendant toute la montée de l’appât. Le gagnant reste noir 0,330 s en Commun ou sur un petit objet, 0,420 s sinon. Enlever 3° de FOV en courbe douce pendant les 150 ms avant le blanc, les restituer en 120 ms après T. Garder les 100 ms de blanc silencieux.

| Rareté | Entrées des formes, gagnant inclus | Chiffre et blocage | Cote finale |
|---|---|---|---:|
| Commun | 3,350 · 3,510 · 3,700 | Aucun | 10 |
| Peu commun | 3,860 · 4,020 · 4,210 · 4,430 | Aucun | 30 |
| Rare | 4,030 · 4,190 · 4,380 · 4,880 | 99 de 4,630 à 4,880 | 560 |
| Épique | 4,200 · 4,360 · 4,550 · 4,770 · 5,270 | 14 de 5,020 à 5,270 | 16 |
| Légendaire | 4,370 · 4,530 · 4,720 · 5,220 · 5,400 · 5,980 | 13 de 4,970 à 5,220 puis 17 de 5,650 à 5,980 | 21 |
| Mythique | 5,050 · 5,210 · 5,400 · 5,900 · 6,080 · 6,580 | 16 de 5,650 à 5,900 puis 99 de 6,330 à 6,580 | 250 |
| Secret | 5,080 · 5,240 · 5,430 · 5,930 · 6,110 · 6,735 | 99 de 5,680 à 5,930 puis 999 de 6,360 à 6,735 | 3600 |

Les chiffres des appâts appartiennent à l’animation. Chaque série monte vers la cote réelle. Par exemple, pour le Secret, Méduse bloque le compteur à 99 et la Foudre à 999. Le vrai gain n’entre qu’à 6,735 s. Les candidats sont ordonnés par rareté puis par cote. Conserver la progression de zone du serveur lors de l’intégration.

**Récompense.** À T, restituer la couleur, décharge asymétrique et gain à 82 % de sa dimension finale. Pic de +12 % en Cubic Out sur 0,120 s et retour en 0,240 s. Seconde décharge du Secret à T + 0,130. Présenter le nom, la rareté et le poids à T + 0,200. Un tour de 360° en courbe douce, croissance en Cubic Out et petit rebond sinusoïdal pendant `arrondi(0,60 + 0,20 × f)` au centième. Le revenu arrive à L. Le poids a son propre temps, en Sine InOut sur le logarithme. Prévoir 0,330 s pour atteindre chaque seuil moins un, puis 0,250 ou 0,375 s à 99 ou 999, 0,170 ou 0,250 s au chiffre rond, enfin 0,400 s pour le reliquat. La fin suit la dernière échéance parmi pose, fin de poids et fin du mot de classe, plus 0,600 s, ou 0,850 s à partir de Légendaire.

| Rareté | Entrée de la pile | Chiffres de poids en kg et temps | COLOSSAL! | Début du fondu |
|---|---:|---|---:|---:|
| Commun | 4,330 | 1 dès l’entrée | — | 5,540 |
| Peu commun | 5,150 | 5 à 5,550 | — | 6,540 |
| Rare | 5,600 | 20 à 6,000 | — | 7,010 |
| Épique | 5,990 | 99 à 6,320 → 100 à 6,570 | — | 7,430 |
| Légendaire | 6,700 | 99 à 7,030 → 100 à 7,280 · 500 à 7,850 | — | 8,500 |
| Mythique | 7,300 | 99 à 7,630 → 100 à 7,880 · 999 à 8,380 → 1000 à 8,755 | — | 9,655 |
| Secret | 7,455 | 99 à 7,785 → 100 à 8,035 · 999 à 8,535 → 1000 à 8,910 · 2500 à 9,560 | 9,560 | 10,540 |

**Textes du LAB.** Reprendre `ligne`, `coteLab` et `textesLab` du fichier v12. Montserrat Heavy Italic, rotation du texte 0°, deux TextLabel frères, ombre pleine, contour arrondi à 12 %, gradient vertical. Conserver le nom 40, la rareté 68, la classe 69, le poids et la cote 45, la luck 55 et le trèfle unique 115034674544322. Chance à 13,5 % de la hauteur, cote à 76,1 %, revenu à 91 %. Entrée ×2,4 une image puis Cubic Out 0,2 s. Seul le poids reprend le ressort court du retour 8, +13 % à 1/24 s, creux à 0,23, +10 % à 0,54, posé à 0,83 s. Attaque linéaire puis cosinus. Priorité à la pulsation de couleur en Quad Out. Classe ×1,7 → 1 en Back Out sur 0,33 s et rareté réduite à 78 % en 0,15 s. J’ai réservé plus de hauteur sous le poids, ajusté l’écart à l’entrée du mot rose et borné l’échelle de la pile au cadre pour protéger les contours.

### Marqueurs sonores exacts

Une voix. Couper l’échantillon à la première des limites entre durée prévue, début du geste suivant et fin du fichier à vitesse de lecture. Volumes relatifs proposés. Garder les IDs et les durées source du tableau v5. Les départs, coupes effectives, volumes et IDs des sept lectures figurent aussi dans `v6_sons.csv`.

| Départ | Son et ID | Volume | Durée maximale |
|---|---|---:|---:|
| 0 | Unbox_BoxSlide 9113578540 | 0,22 | 0,600 |
| 1,000 puis trois impacts, puis B | Unbox_Kick 9113974103 | 0,30 · 0,36 · 0,43 · 0,50 · 0,62 | 0,080 puis 0,100 |
| Retombées et poids ronds | UI_Click_Tick 88442833509532 | 0,18 | 0,03375 |
| Montée et chaque entrée de forme | Unbox_OddsTick 15675032796, vitesse 0,8 | 0,12 à 0,16 puis 0,145 | 0,035 puis 0,055 |
| Feinte et blocages d’Index | Unbox_Suspense 9120286081 | 0,22 | 0,280 puis 0,180 |
| B + 0,100 | Unbox_CrowbarCreak 9120839174 | 0,38 | 0,180 → 0,230 → 0,280 |
| P | Unbox_Smoke 9116405618 | 0,20 | 0,200 |
| T | Reveal_LandColossal 9113222322 | 0,64 + 0,025 × (rang − 1) | 0,330 |
| D dès Rare | Unbox_BoxSlide 9113578540 | 0,13 | 0,200 |
| L | Cash_Collect 17208319162 | 0,29 | 0,200 ou 0,330 dès Légendaire |
| Classe | Unbox_Kick 9113974103 | 0,32 | 0,100 |

| Rareté | Retombées et chiffres ronds | Tics de chance | Suspense |
|---|---|---|---|
| Commun | — | — | — |
| Peu commun | 1,1300 · 1,7050 · 2,3200 · 2,9750 | 1,1887 · 1,4001 · 1,8200 · 2,0072 · 2,4200 · 2,6247 | — |
| Rare | 1,1300 · 1,7550 · 2,4200 · 3,1250 | 1,1887 · 1,4293 · 1,8900 · 2,0948 · 2,5500 · 2,7665 | 4,6300 |
| Épique | 1,1300 · 1,8050 · 2,5200 · 3,2750 · 6,5700 | 1,1887 · 1,4586 · 1,9600 · 2,1823 · 2,6700 · 2,9040 | 5,0200 |
| Légendaire | 1,1300 · 1,8550 · 2,6200 · 3,4250 · 7,2800 | 1,1887 · 1,4878 · 2,0300 · 2,2698 · 2,7900 · 3,0415 | 4,9700 · 5,6500 |
| Mythique | 1,1300 · 1,8850 · 2,6800 · 3,5150 · 7,8800 · 8,7550 | 1,1887 · 1,5054 · 2,0800 · 2,3257 · 2,8600 · 3,1233 | 3,6900 · 5,6500 · 6,3300 |
| Secret | 1,1300 · 1,8950 · 2,7000 · 3,5450 · 8,0350 · 8,9100 | 1,1887 · 1,5112 · 2,0900 · 2,3415 · 2,8900 · 3,1532 | 3,7200 · 5,6800 · 6,3600 |

### Vérifications et limites

**Relecture.** `tools/clement/colis_ouverture_v12_demo.luau` est autonome. `DRY_RUN = true` vérifie le plan sans écrire. Pour une lecture du DEV, envoyer une copie avec `false`, `RARETE` choisie et `ARRET = nil` en Edit. `ARRET` accepte notamment `saut`, `charge`, `ouverture`, `fragments`, `appat`, `palier`, `gagnant`, `blanc`, `reveal`, `classe` et `prix` quand la phase existe. L’arrêt prépare la dernière demi-seconde, cadre la pose, puis libère la vue après 25 s. La v5 reste disponible dans le fichier v11.

**Mesures.** Au chronomètre du pilote, entre la pose initiale et la dernière image, le Commun prend 5,7425 s, le Légendaire 8,7040 s et le Secret 10,7403 s. Les 21 balayages déterministes à 60 images/s ont vérifié le capot, les neuf sons chargés et muets, une seule forme noire à la fois et zéro morceau de caisse visible à H, au blanc, à la couleur et à la pose. Chaque lecture a contrôlé l’absence de script, de Highlight et de pièce Neon. Aucun Play, aucune sauvegarde. Ces résultats ne mesurent ni la fluidité sur téléphone ni le timbre.

| Témoin | Poses par cadre | Coffre à B, largeur en studs | Gain posé, grand côté en studs | Marge PC 1625 × 823 | Marge 844 × 390 | Marge 667 × 317 |
|---|---:|---:|---:|---:|---:|---:|
| Commun | 346 | 3,01 | 3,37 | 20,58 | 9,75 | 7,92 |
| Peu commun | 406 | 7,67 | 8,59 | 20,58 | 9,75 | 7,92 |
| Rare | 434 | 9,13 | 10,23 | 20,58 | 9,75 | 7,92 |
| Épique | 459 | 10,74 | 12,02 | 20,58 | 9,75 | 7,92 |
| Légendaire | 523 | 13,81 | 15,46 | 20,58 | 9,75 | 7,92 |
| Mythique | 593 | 16,52 | 19,79 | 20,58 | 9,75 | 7,92 |
| Secret | 646 | 20,53 | 22,99 | 10,26 | 7,97 | 7,54 |

**Lecture des marges.** `BALAYAGE = true` échantillonne la pose par pas de 1/60 s, dernière pose exacte incluse. `CADRE` définit un rectangle centré en pixels et le FOV est recalé sur sa hauteur. La marge en px est la plus petite distance estimée aux bords, sur le texte mesuré par TextService avec réserve de contour et d’ombre, le trèfle et la cote. Les trois cadres sont positifs. Le contrôle porte sur les dimensions et la projection des témoins, sans simulation matérielle des téléphones. Il ne prouve pas l’absence de chevauchement de tous les glyphes sur une vraie capture.

**Pièces jointes.** Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, `v6_planche.png` trace les séquences à partir des données mesurées. Les fichiers `v6_Commun_60ips.csv`, `v6_Legendaire_60ips.csv` et `v6_Secret_60ips.csv` donnent l’état de chaque image simulée, avec l’angle, le facteur de croissance avant retrait, la part de blanc, la chance, la forme, la cote, le poids et la taille relative du gain. `v6_sons.csv` contient les marqueurs des sept témoins. Le MCP `screen_capture` a expiré après 15 s malgré plusieurs essais et un cadrage explicite. Aucune fenêtre Studio visible n’a pu être identifiée pour une prise limitée à la vue 3D. `video_capture` requiert Play. Il manque donc les images de rendu et les vidéos. La planche est un chronogramme. Aucune ancienne image n’a été présentée comme une v6.

### Transmission à Cantin

> Cantin, la v5 du DEV reproduit ses temps de démo sur nos trois témoins. Le problème se trouve dans le calcul de la fenêtre d’Index. Reprendre le v12 dans RevealChest et ChestPlan, ajouter la tenue de chaque appât au temps de passage de la forme et calculer la fin à partir du dernier geste terminé. Garder les sorties serveur pour la chance, les objets, les cotes, le poids et les revenus. Les trois tests de référence donnent 5,740 s, 8,700 s et 10,740 s. Laisser le coffre finir sa rupture avant la première forme. Faire jouer les marqueurs audio sur la même horloge que l’image.
>
> Démarrer à zéro après préparation des ressources indispensables. Dans Chest.Step, consommer une fois par image un delta positif borné à 1/24 s comme dans la démo, sans multiplicateur, sans rattrapage du temps de chargement ni division par la durée de l’ancienne scène. Déclencher un marqueur quand le temps franchit sa date. Prévoir un plafond et une protection serveur compatibles avec la nouvelle fin, le retard éventuel des appareils lents et la restitution des commandes. Vérifier les délais sur les clients et le serveur avant activation. Comparer les temps d’entrée des phases et les valeurs tenues à une image près sur les témoins, y compris les 250 et 375 ms. Clément et Astra gardent le cadrage, les textes du LAB, les effets et l’écoute finale.

## v7 · Ouvrir à deux mains

### Ce que je reprends des images du 14 décembre

- **LAB, essai 4 du 10/12.** Garder le poids vivant, les mots en relief, le blocage des neuf puis la couleur franche. Faire monter le poids dès les silhouettes.
- **Throw a Seed, série D.** Tenir un seul axe de lecture au milieu d’un décor. Changer la forme sur place et réserver le bas de l’écran au compteur.
- **Break and Steal an Egg, A.** Échelonner les lignes du résultat. Laisser le temps de reconnaître la dernière forme noire.
- **Break and Steal an Egg, B.** Réserver la chance au coffre et faire filtrer le blanc par la fente. Le joueur tire à deux mains.
- **Œufs du 13/12.** Séparer les bonds autonomes par une immobilité, puis suspendre le mouvement juste avant la couleur.
- **Films v6.** Rapprocher le gain, agrandir les textes et conserver de la profondeur derrière les silhouettes.

### À intégrer dans Chest et Unbox

La démo `tools/clement/colis_ouverture_v13_demo.luau` remplace la v12 pour la revue. **Un seul geste à deux mains.** L’animation `ReplicatedStorage/Assets/Animations/Player/Unbox_Open` porte l’ID 77342955189651. Sa piste mesure 1,333 s. La clé `Impact` lue dans le DEV tombe à 0,666667 s. C’est le déverrouillage. L’ouverture complète vient après les deux poussées de l’objet.

Dans Studio Edit, vérifier `DRY_RUN = true`, puis passer à `false`. Choisir `RARETE` et garder `ARRET = nil` pour voir tout le mouvement. Les vues fixes se demandent par exemple avec `"resistance"`, `"bosse"`, `"kg250"`, `"gagnant"`, `"prix"`. Les prises sont muettes. La démo reconstruit uniquement le dossier signé `Workspace/_PROTO_VFX011_ASTRA`. Les autres caisses de travail sont masquées.

### Feuille de temps des sept témoins

Temps absolus depuis la première image en secondes, arrondis à la milliseconde. L’index commence après le dernier fragment. Sa durée inclut les faux arrêts. Le poids évolue en parallèle. Le blanc dure les 100 ms précédant la couleur. La pose déclenche le revenu. Les durées sont des propositions de réalisation, les cotes, kg témoins et revenus viennent des modules partagés.

| Témoin | Verrou I | Autonomie F | Charnière B | Fragments P | Index H | Blanc | Couleur T | Tour D | Pose L | Fin |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Commun | 1,700 | 2,080 | 2,860 | 3,260 | 3,540 | 4,430 | 4,530 | 4,850 | 5,550 | 6,450 |
| Peu commun | 1,790 | 2,170 | 3,020 | 3,420 | 3,700 | 5,340 | 5,440 | 5,760 | 6,490 | 7,390 |
| Rare | 1,880 | 2,260 | 3,180 | 3,580 | 3,860 | 6,740 | 6,840 | 7,160 | 7,920 | 8,820 |
| Épique | 1,970 | 2,350 | 3,340 | 3,740 | 4,020 | 6,360 | 6,460 | 6,780 | 7,570 | 8,470 |
| Légendaire | 2,060 | 2,440 | 3,500 | 3,900 | 4,180 | 7,700 | 7,800 | 8,120 | 8,940 | 10,020 |
| Mythique | 2,150 | 2,530 | 3,660 | 4,060 | 4,340 | 8,390 | 8,490 | 8,810 | 9,660 | 10,740 |
| Secret | 2,240 | 2,620 | 3,820 | 4,220 | 4,500 | 8,915 | 9,015 | 9,335 | 10,215 | 11,295 |

| Témoin | Objet | Zone | Profils | Cote finale | kg | Échelle finale | Grand côté en studs | Caisse à B |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Commun | "67" Can | 1 | 3 | 10 | 1 | ×0,928 | 1,857 | +1,34 % |
| Peu commun | Pirate Parrot | 2 | 8 | 30 | 5 | ×1,587 | 5,489 | +6,60 % |
| Rare | Kraken | 2 | 12 | 560 | 20 | ×2,635 | 12,017 | +10,40 % |
| Épique | Medusa | 6 | 7 | 16 | 100 | ×5,000 | 22,500 | +13,45 % |
| Légendaire | Pegasus | 6 | 9 | 21 | 500 | ×12,000 | 66,000 | +18,67 % |
| Mythique | Zeus' Lightning Bolt | 6 | 12 | 250 | 1000 | ×20,000 | 120,000 | +21,57 % |
| Secret | Solid Gold Toilet | 6 | 13 | 3600 | 2500 | ×40,000 | 89,785 | +20,17 % |

Le Kraken rare de zone 2 traverse douze profils, la Méduse épique de zone 6 seulement sept. Le premier prend donc 0,350 s de plus. Dans une même zone, conserver le préfixe de l’index éligible. Pour le Secret sans zone, le banc choisit la première zone éligible comme ItemOdds. Dans le jeu, prendre la zone réelle du rayon et le résultat serveur. Ces témoins n’imposent aucun poids à une rareté.

### Prise, résistance et mouvement autonome

- De 0 à 0,380 s, glissement avec sortie cubique. De 0,380 à 0,680 s, mains vers le bord avant. Le clone de caisse est ajusté une seule fois à 1,41 stud de haut pour le mannequin R15. Mesure des mains en Edit à la prise, environ 1,21 stud de haut et 2,46 studs en avant. Aligner le rig du jeu sur sa prise avant de lancer le plan.
- De 0,680 à I − 0,090 s, parcourir une seule fois le segment 0,300 à 0,576667 s de la piste. Reprendre à vitesse native jusqu’à la fin. En Edit, piloter `TimePosition` et `StepAnimations` en croisant I sur l’horloge. En jeu, relier le même geste au marqueur, une seule fois. La piste avance toujours. Le personnage se redresse et quitte le cadre avant le premier bond.
- La chance utilise `UnboxPlan.counterStops`, `counterStepped` et `luckText`. Le test reproductible injecte les contributions normales du plan, soit ×1 → ×1,40 → ×1,80 → ×2,20. Remplacer ces contributions par celles de l’ouverture réelle. Trèfle seul à gauche, rebond à +14 % amorti au carré et disparition en 0,20 s avant B.
- Le battement dure `0,34 + 0,03 × (ordre − 1)` s. Sa dernière fraction de 43 %, arrondie au centième, tient la valeur. Le couvercle résiste sur le dernier cran pour les deux premières raretés, les deux derniers pour Rare et Épique, les trois pour les autres. L’impulsion vaut `1,61 × sin(πu) × (1 − u)`, u borné sur 0,17 s. Amplitude en degrés `2 + 1,6 × indice`. À I, le verrou lâche sur 13° en 0,30 s.
- F = I + 0,380 s. Sur F → B, deux bonds paraboliques centrés à 23 et 68 % de la phase, larges de 29 et 39 %. Roulis opposé, filet blanc, éclairs, bref tassement à la réception. Croissance en deux temps de 24 à 43 % puis de 62 à 92 % de la phase. Les 33 puis 67 % du gain suivent `smoothstep(u) = u²(3 − 2u)`. Cible `1 + 0,25 × clamp(log(max(1, grandCôtéFinal / 1,41)) / log(ratio(Max) / ratio(Min)), 0, 1)`. Chaque axe est plafonné à ×1,25 même pendant le tassement.
- B → P en 0,400 s. Tout le capot tourne autour de l’arête arrière avec interpolation smoothstep entre 0°, 108°, 101°, 104° à 0, 72, 88, 100 % du trajet. À P la caisse recule. Son corps se fragmente et disparaît en 0,140 s. Les derniers débris et la fumée s’effacent à H = P + 0,280 s.

| Témoin | Arrivées des trois crans de chance | Pause par cran | Deux bonds | Appâts du 1 IN N, valeur et intervalle |
|---|---|---:|---|---|
| Commun | 0,870 · 1,210 · 1,550 | 0,150 | 2,259 · 2,610 | Aucun |
| Peu commun | 0,890 · 1,260 · 1,630 | 0,160 | 2,365 · 2,748 | Aucun |
| Rare | 0,910 · 1,310 · 1,710 | 0,170 | 2,472 · 2,886 | 99 de 5,397 à 5,647 |
| Épique | 0,930 · 1,360 · 1,790 | 0,180 | 2,578 · 3,023 | 14 de 5,561 à 5,811 |
| Légendaire | 0,940 · 1,400 · 1,860 | 0,200 | 2,684 · 3,161 | 14 de 5,843 à 6,093 / 17 de 6,801 à 7,131 |
| Mythique | 0,960 · 1,450 · 1,940 | 0,210 | 2,790 · 3,298 | 21 de 6,640 à 6,890 / 99 de 7,580 à 7,830 |
| Secret | 0,980 · 1,500 · 2,020 | 0,220 | 2,896 · 3,436 | 99 de 7,328 à 7,578 / 999 de 7,974 à 8,349 |

### Index et poids simultanés

Chaque forme remplace la précédente sur le même axe. Classer le catalogue de la zone par rareté, cote croissante et rang. Garder les ex æquo et finir sur le vrai modèle. Le « 1 IN N » interpole linéairement les valeurs entières sur les premiers 62 % de chaque profil et sur la totalité du freinage d’un appât. Les crans 99 et 999 sont les attentes de `RevealVfx.Milestones` avant le franchissement de 100 et 1 000. Ce sont des valeurs transitoires du compteur. Un appât de cote inférieure reste sur sa propre cote. Le dernier nombre provient de `ItemOdds.OneIn`.

Une forme ordinaire coûte 0,150 s. Compter 0,220 s juste avant un appât, 0,310 s pour le freinage, 0,260 s pour l’avant-dernière forme ordinaire et 0,480 s pour le gagnant. Ajouter les blocages du tableau. Si S est cette somme et M le nombre de crans de poids, la durée de l’index vaut `max(S, 0,36 + 0,29 × M) + 0,16 × (M − 1)`. Répartir le supplément à parts égales entre profils, hors pauses. Le banc écrit les dates et identifiants dans l’attribut `IndexNoir`.

Les seuils proposés sont les minimums de `Config.Weight.Tiers` à partir de la quatrième entrée, soit **10, 20, 50, 100, 250, 500, 1 000, 2 500, 5 000 et 10 000 kg**, arrêtés au poids gagné. Ajouter ce poids exact une fois, même sous 10 kg ou entre deux seuils. Départ à `Weight.Min`. Pour 1 kg, une seule confirmation sans fabriquer de montée.

| Témoin | Dates des tics et rebonds, kg à la seconde indiquée |
|---|---|
| Commun | 1 à 4,004 |
| Peu commun | 5 à 4,220 |
| Rare | 10 à 4,380 · 20 à 5,755 |
| Épique | 10 à 4,357 · 20 à 4,910 · 50 à 5,462 · 100 à 6,015 |
| Légendaire | 10 à 4,525 · 20 à 5,090 · 50 à 5,655 · 100 à 6,220 · 250 à 6,785 · 500 à 7,350 |
| Mythique | 10 à 4,682 · 20 à 5,242 · 50 à 5,802 · 100 à 6,362 · 250 à 6,922 · 500 à 7,482 · 1000 à 8,042 |
| Secret | 10 à 4,827 · 20 à 5,362 · 50 à 5,898 · 100 à 6,434 · 250 à 6,969 · 500 à 7,505 · 1000 à 8,040 · 2500 à 8,576 |

Diviser la durée de l’index hors les 0,130 s de tenue finale par M. Sur chaque pas, interpoler les kg en logarithme par demi-cosinus pendant le minimum de 0,52 s et 61 % du pas. Tenir ensuite la valeur. Le compteur affiche l’entier inférieur jusqu’au seuil. La géométrie utilise la valeur continue. Au cran, l’objet reçoit une impulsion de 7,4 % en 0,17 s et la ligne de poids seule reprend le ressort du LAB, +13 % à 1/24 s, repos à 0,23 s, +10 % à 0,54 s et repos à 0,83 s. Un nouveau cran relance le ressort.

**Choix de la courbe.** Dans le DEV, `HugeWeightSize` ou sa variante Dev active la grande courbe de `Weight.ScaleAt`. Le facteur du gain hors présentoir est `Shared.ItemWeight.ScaleFor(kg)`, limité par `Weight.MaxVisualScale`. Conserver l’échelle initiale du modèle et la multiplier une seule fois. `Config.DisplaySize.GrowthFor` utilise `Weight.DisplayScaleAt` pour la croissance des présentoirs. À 2 500 kg cette dernière courbe donne ×10,914, contre ×40 pour le gain. Le banc montre le ratio de poids, sans appliquer une seconde fois le minimum de présentation de DisplayService. Les profils provisoires sont ramenés au grand côté natif du gagnant. Le dernier profil et le gagnant gardent leur propre gabarit. La caméra suit la masse continue sans compenser le rebond.

### Couleur, texte et son

Le dernier profil blanchit 0,100 s, puis laisse place à la couleur avec une poussée de 8,7 % à T + 0,120 s et retour en 0,240 s. Rareté à T + 0,045 s, nom à T + 0,090 s, classe éventuelle à T + 0,340 s. De D à L, rotation de 338° en smoothstep et descente avec un arc sinusoïdal. Tenir le revenu 0,900 s, ou 1,080 s dès Légendaire, fondu inclus sur les 0,200 dernières secondes.

Le LAB fournit Montserrat Heavy italique, les doubles contours, ombres et dégradés dans `ouverture_lab_v4.luau`, `ouverture_v5_sequence.luau` et `ouverture_v5_ressort.luau`. Unité des textes `min(h/765, l/990)`, cote `min(h/645, l/920)`. La chance est centrée à 13,5 % de hauteur, le poids à 13,3 % pendant les profils, la cote à 85,4 % et le revenu à 91 %. Le fond garde les rayons de la boutique. Des faisceaux en éventail détachent le profil du décor.

Les sons sont des clones de `Assets/Sounds`, préchargés et contrôlés par IsLoaded et TimeLength, volume réel nul en Edit. Les volumes ci-dessous sont les propositions pour Cantin. Couper la voix précédente avant tout départ. Les données exactes du montage sont aussi dans les attributs `GesteNN` de `SonsMuets`.

| Son | SoundId | Source en s | Volume | Départ et durée maximale |
|---|---:|---:|---:|---|
| Unbox_BoxSlide | 9113578540 | 0,699 | 0,22 / 0,13 | À 0 pour 0,380 s, puis à D dès Rare pour 0,200 s |
| UI_Click_Tick | 88442833509532 | 0,034 | 0,16 / 0,26 | Prise à 0,680 s puis chaque seuil de masse, son entier |
| Unbox_Rattle | 9113721238 | 1,894 | 0,20 / 0,24 / 0,28 | Crans de chance, 0,130 s. Aux deux bonds, 0,22 pour 0,140 s puis 0,31 pour 0,160 s |
| Unbox_Open | 9125724621 | 1,031 | 0,34 / 0,42 | I pour 0,250 s puis B pour 0,400 s |
| Unbox_Smoke | 9116405618 | 1,119 | 0,20 | P pour 0,200 s |
| Unbox_OddsTick | 15675032796 | 0,133 | 0,145 | Entrée de chaque profil pour 0,055 s, vitesse 0,8 |
| Unbox_Suspense | 9120286081 | 4,459 | 0,22 | Début du blocage pour 0,180 s au plus |
| Reveal_LandColossal | 9113222322 | 4,992 | 0,64 à 0,79 | T pour 0,330 s maximum, +0,025 par rang |
| Cash_Collect | 17208319162 | 0,900 | 0,29 | L pour 0,200 s ou 0,330 s dès Légendaire |

À moins de 85 ms d’un cran de masse, son tic remplace celui de l’index. Décaler le suspense de 110 ms si nécessaire et le supprimer si le conflit persiste. Arrêter chaque extrait au marqueur suivant. Il reste à juger le timbre et l’équilibre en écoute réelle.

**Liaison pour Cantin.** Piloter la séquence avec une horloge unique démarrée après chargement. Avancer de `min(dt, 1/24)` sans compression ni recalage sur l’ancien délai. Franchir les marqueurs une fois, conserver les pauses et recalculer la fin à partir du rang dans l’index et des crans de kg. Vérifier la protection serveur et la restitution des commandes jusqu’à cette fin. La sélection, le poids et le revenu restent côté jeu. Clément et Astra valident la prise, les deux poussées, les silhouettes, la lecture des textes et le mixage.

### Contrôles et preuves

Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, ouvrir `v7_planche_images.png` pour comparer les 55 prises Studio. Les 14 images du Commun, 20 du Légendaire et 21 du Secret comprennent chaque seuil de poids de ces témoins. Deux recadrages supplémentaires montrent le résultat Secret à 667 × 317 et le palier Légendaire à 844 × 390. Les trois `v7_diaporama_*.mp4` présentent des vues fixes aux instants de la démo, au trentième de seconde près. Seule la démo montre la fluidité réelle. La capture vidéo MCP nécessite Play et aucune fenêtre Studio isolable n’était disponible pour filmer la vue seule.

Les sept cas ont été parcourus à pas de 1/60 s dans trois cadres en Edit. Marge minimale calculée sur les lettres et contours de 7,75 px à 667 × 317, 8,18 px à 844 × 390 et 10,72 px à 1 625 × 823. Les cadres téléphone sont simulés dans la vue Studio. Aucun résidu visible du coffre à H, au blanc, à T ou à L. Écart maximal de l’axe inférieur à 0,001 stud. En contrôle supplémentaire, le modèle Secret à 10 000 kg atteint ×160 et 359,14 studs de grand côté.

## v8 · La chance, les arrêts et le son

**À filmer dans le DEV en Edit.** Coller `tools/clement/colis_ouverture_v14_demo.luau` dans `execute_luau`. Contrôler le retour simulé, puis régler `DRY_RUN = false`, `RARETE` sur l’ID anglais voulu et conserver `ARRET = nil` et `BALAYAGE = false`. Cette lecture déclenche le son à sa sortie réelle. Les photos et les mesures accélérées restent silencieuses. Le dossier signé `Workspace/_PROTO_VFX011_ASTRA` contient la scène, le rig, les doublures, les effets et le bus `Son`. Aucun changement du code de jeu.

### Horloge pour Cantin

Le témoin Rare traversait douze objets en v7, l’Épique sept. Chaque objet ajoutait une durée, d’où une inversion de 0,35 s. En v8 chaque rareté a un temps d’index réservé, arrêts compris. Le poids et la cote avancent pendant ce temps. On conserve les temps de prise et de boîte validés, puis on raccourcit le trajet vers le résultat. Les pauses se concentrent sur les moments où le joueur doit lire.

| Rareté | Verrou I | Bonds dès F | Ouverture B | Débris P | Index H | Durée index | Blanc | Couleur T | Tour D | Revenu L | Fin |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Commun | 1,700 | 2,080 | 2,860 | 3,260 | 3,540 | 0,820 | 4,360 | 4,460 | 4,650 | 5,250 | 5,950 |
| Peu commun | 1,790 | 2,170 | 3,020 | 3,420 | 3,700 | 1,120 | 4,820 | 4,920 | 5,110 | 5,730 | 6,460 |
| Rare | 1,880 | 2,260 | 3,180 | 3,580 | 3,860 | 1,530 | 5,390 | 5,490 | 5,680 | 6,320 | 7,080 |
| Épique | 1,970 | 2,350 | 3,340 | 3,740 | 4,020 | 1,830 | 5,850 | 5,950 | 6,140 | 6,800 | 7,590 |
| Légendaire | 2,060 | 2,440 | 3,500 | 3,900 | 4,180 | 2,240 | 6,420 | 6,520 | 6,710 | 7,390 | 8,210 |
| Mythique | 2,150 | 2,530 | 3,660 | 4,060 | 4,340 | 2,630 | 6,970 | 7,070 | 7,260 | 7,960 | 8,810 |
| Secret | 2,240 | 2,620 | 3,820 | 4,220 | 4,500 | 3,100 | 7,600 | 7,700 | 7,890 | 8,610 | 9,490 |

Secondes absolues depuis la première image après préparation. Un delta par image, plafonné à 1/24 s. Déclencher chaque événement au franchissement de sa date. Ne pas recaler sur l’ancienne cinématique. Conserver la protection serveur et les commandes jusqu’à la fin convenue.

- **Caisse.** Glissement jusqu’à 0,380 s. Prise à 0,680 s. Un seul parcours de `Unbox_Open` avec sa clé `Impact` à 20/30 s de piste, atteinte à I. De F à B, deux bonds paraboliques à 23 % et 68 %, grossissement limité à +25 %. Le capot reste solidaire de la charnière et atteint 108°, 101°, puis 104° à 72, 88 puis 100 % des 0,400 s. Le corps plein est masqué sur le clone. Quatre parois, doublures sombres, rebord et fond en retrait laissent un vrai vide. Un PointLight intérieur et cinq Beams partent sous le rebord. À P le corps part en fragments, tous effacés à H.
- **Résultat.** Dernier profil tenu 0,160 s puis 0,100 s en blanc. Couleur à T, nom à T + 0,075 s. Tour à T + 0,190 s, 338° en smoothstep et descente avec arc sinusoïdal. Revenu à la pose, fondu final de 0,20 s inclus.
- **Références.** Les films v7 montrent le même badge vert quel que soit le rayon et un poids qui avance pendant les attentes. Je reprends de Throw a Seed D la chance en haut puis le compteur en bas, de Break and Steal an Egg B la poussée qui s’intensifie pendant la charge entre 38,95 et 43,50 s, et des œufs du 13/12 le silence avant la couleur. Le plan du relecteur v6 guide la durée du défilé et la place du résultat sur téléphone. Les gestes de caisse v7 ont priorité sur les cibles de durée plus courtes du relecteur.

### Chance de la zone

Le plan de test prend l’entrée 3 de `Config.ShelfOpen.LuckTable` et les contributions normales du plan. En jeu réutiliser la base et les contributions du serveur. L’échelle visible est calculée par `UnboxPlan.scaledLuck` avec `Shared.ZoneLuckScale`. Ce sont des valeurs d’affichage, elles ne relancent aucun tirage. Le module du projet est dans `src/shared/LuckTiers.luau`.

| Témoin | Zone | Trois prises de tension | Pause par cran | Valeurs affichées |
|---|---:|---|---:|---|
| Commun | 1 | 0,870 · 1,210 · 1,550 | 0,150 | ×1.62 → ×2.16 → ×2.38 |
| Peu commun | 2 | 0,890 · 1,260 · 1,630 | 0,160 | ×20.9 → ×129 → ×238 |
| Rare | 2 | 0,910 · 1,310 · 1,710 | 0,170 | ×20.9 → ×129 → ×238 |
| Épique | 6 | 0,930 · 1,360 · 1,790 | 0,180 | ×581K → ×1.7B → ×23.8B |
| Légendaire | 6 | 0,940 · 1,400 · 1,860 | 0,200 | ×581K → ×1.7B → ×23.8B |
| Mythique | 6 | 0,960 · 1,450 · 1,940 | 0,210 | ×581K → ×1.7B → ×23.8B |
| Secret | 6 | 0,980 · 1,500 · 2,020 | 0,220 | ×581K → ×1.7B → ×23.8B |

`Features.LuckTiers` est actif. Utiliser directement `ShelfOpen.LuckTierStyle.new`, `Set`, `Step`, `Scale` et `LuckTiers.text`. Les treize `Assets/UI/LuckTiers/Tier_NN` sont lus selon leur MinLuck. L’icône reçoit les rayons et le halo du modèle `BB_ShelfOpen.Row.LuckIcon` derrière le trèfle unique de Cloverfall. Le module clone `FX_LuckTier_<BurstLevel>` dans `Effets` sur le franchissement. En intégration appeler Clear lors de la restitution du badge réutilisable.

Chaque montée normalisée u suit `0,23 S(u / 0,32) + 0,77 S((u − 0,45) / 0,55)`, avec S la fonction smoothstep bornée. Une première poussée, une courte retenue, puis la poussée principale. Le badge se tasse de 9 % pendant les 68 dernières ms, repart à +17 % et se repose en 150 ms. Les crans ne laissent aucune trace.

### Index et masses

Les deux premiers objets sont les deux premiers communs de zone 1. La sélection avance ensuite par zone et par rareté éligible sans revenir en arrière et finit sur le gain. L’ID de rareté de chaque profil commande le texte affiché. Pour un autre lot, échantillonner le préfixe du catalogue jusqu’au gagnant dans le budget indiqué. La sélection de cette démo correspond aux sept témoins. Les nombres intermédiaires sont les étapes visuelles du compteur de la v7 vers `ItemOdds.OneIn` du gain. Ils ne représentent pas les probabilités des leurres. La cote finale reste celle du lot, distincte du multiplicateur de chance de la zone.

| Témoin | Nombre de profils | Cote après chaque poussée | Faux arrêts, valeur et intervalle | Poids en kg et date d’arrivée |
|---|---:|---|---|---|
| Commun | 3 | 2 → 5 → 10 | Aucun | 1 à 4,200 |
| Peu commun | 4 | 2 → 5 → 13 → 30 | Aucun | 5 à 4,660 |
| Rare | 5 | 5 → 21 → 99 → 235 → 560 | 99 de 4,551 à 4,801 | 10 à 4,551 · 20 à 5,230 |
| Épique | 7 | 2 → 3 → 4 → 5 → 7 → 11 → 16 | 5 de 4,850 à 5,100 | 10 à 4,411 · 20 à 4,850 · 50 à 5,475 · 100 à 5,690 |
| Légendaire | 7 | 2 → 3 → 4 → 6 → 9 → 14 → 21 | 4 de 4,838 à 5,088 / 9 de 5,539 à 5,849 | 10 à 4,596 · 20 à 4,838 · 50 à 5,297 · 100 à 5,539 · 250 à 6,039 · 500 à 6,260 |
| Mythique | 7 | 2 → 5 → 11 → 33 → 99 → 157 → 250 | 11 de 5,197 à 5,447 / 99 de 6,039 à 6,289 | 10 à 4,605 · 20 à 4,870 · 50 à 5,197 · 100 à 5,712 · 250 à 6,039 · 500 à 6,522 · 1000 à 6,810 |
| Secret | 8 | 5 → 21 → 99 → 214 → 462 → 999 → 1896 → 3600 | 99 de 5,402 à 5,652 / 999 de 6,519 à 6,894 | 10 à 4,778 · 20 à 5,056 · 50 à 5,402 · 100 à 5,895 · 250 à 6,173 · 500 à 6,519 · 1000 à 7,137 · 2500 à 7,440 |

**Le profil apparaît, le compteur le rejoint, la scène tient et repart.** Réserver d’abord les pauses, puis 140 ms par profil. Répartir le solde proportionnellement aux coefficients de la v14, 1,30 au dernier, 1,65 aux appâts, 1,10 au premier ou avant un appât, 0,82 ailleurs. Démarrer les nombres après les premiers 25 % d’un appât ou 10 % d’une autre forme, avec la même double poussée que la chance. Cote entière croissante, masse interpolée en logarithme. Aux pauses de 99 et 999 reprendre les 250 et 375 ms de `RevealVfx.Milestones`. Au cours d’une pause le profil, la cote et les kg restent fixes. La compression du profil anticipe la reprise.

Les minimums de `Weight.Tiers` à partir de 10 kg donnent 10, 20, 50, 100, 250, 500, 1 000, 2 500, 5 000 et 10 000. Ajouter les seuils de queue franchis puis le vrai poids, sans doublon. Une marche au plus par profil. Si nécessaire retirer les crans intermédiaires ordinaires avant ceux de taille. Le profil de la marche i est `ceil(i × profils / marches)`. Ne jamais dépasser le poids réel, même pendant le rebond de texte. À 1 kg la cote peut monter toute seule.

| Dès le poids affiché | Mot de taille |
|---:|---|
| Moins de 250 kg | Aucun |
| 250 kg | HUGE! |
| 2 500 kg | COLOSSAL! |
| 50 000 kg | TITAN! |
| 100 000 kg | COSMIC! |

Utiliser `ItemWeight.SizeMutationFor` à chaque image. `SizeClassFor` sert au cadrage. Big ne figure que dans la migration des anciennes tailles. La queue de distribution est active. Le modèle garde le ratio `ItemWeight.ScaleFor` plafonné à ×160 à partir de 10 000 kg. Le chiffre et les titres peuvent encore augmenter. Le poids garde son ressort du LAB. Le profil prend une impulsion de 7,4 % en 170 ms.

### Caméra et bords

`Escape/SecuredCard` règle la caméra de la carte. Pour le jeu, suivre `UiFeelController` et `UiMotion.SafeFlash`. Le FOV s’ouvre brièvement puis revient à sa base sur les courbes de la zone sûre, attaque 0,080 s et retour 0,450 s. Le HUD avance de 14 % de l’impulsion. Quatre dégradés UI limitent le flash aux bords sur 0,500 s. Retenir la plus forte impulsion et éviter leur addition.

| Marqueur | Part du FovAdd de 12° |
|---|---:|
| Trois crans de chance | 19,5 %, 24 %, 28,5 % |
| Verrou, ouverture | 26 %, 31 % |
| Palier de poids, faux arrêt | 19 %, 38 % |
| Couleur, revenu | 61 %, 24 % |
### Barres et teintes

Deux barres noires grandissent depuis les bords, jusqu’à 6 % de la hauteur chacune. Entrée en 0,300 s, sortie sur les 0,320 dernières secondes avec smoothstep. Sur 844 × 390, elles occupent 23 pixels de chaque côté. Position verticale du badge à 17 %, centre des kg à 23,8 % pendant l’index puis 32,5 % au résultat, cote à 83,7 %, revenu à 85,7 %. Le contrôle des textes soustrait la hauteur effective des deux barres à chaque image, rebonds compris.

Le voile est une couche UI derrière les textes et les flashs, dans le dossier du banc. Aucun effet de Lighting. Les pourcentages ci-dessous sont les opacités au bord pendant l’index. Au début, 49 % de cette intensité. À T, pic de 128 % puis retour en 0,49 s après 0,20 s d’accent. Les objets clairs retrouvent leurs couleurs d’origine au plus tard à la pose L. Sur les objets sombres le voile s’éteint avec les barres. Le centre est 20 % moins teinté, ou 40 % pour la variante sombre.

| Commun | Peu commun | Rare | Épique | Légendaire | Mythique | Secret |
|---|---|---|---|---|---|---|
| Ivoire #FFE3AB · 4,8 % | Menthe #7BF0B6 · 6,4 % | Azur #6DB7FF · 7,8 % | Mauve #B184FD · 8,8 % | Ambre #FFB944 · 9,6 % | Framboise #FC6786 · 10,2 % | Violet #906AFF · 11,5 % |

**Mesure.** Les teintes de base des MeshParts donnent le même gris sur les modèles texturés. J’ai donc lu les pixels des neuf `ICON_<ItemId>` du DEV avec ReadPixelsBuffer, en prenant un point tous les quatre pixels sur les deux axes. Moyenne de (0,2126 R + 0,7152 G + 0,0722 B) / 255 pondérée par l’alpha, sur les canaux sRGB. Les résultats sont mémorisés dans la v14. Pour les autres icônes mesurer hors lecture, puis mettre en cache. En dessous de 0,30, mélanger 88 % d’indigo #130F38 à la teinte de rareté, à 19,5 % d’opacité de bord. C’est un seuil artistique proposé pour cet essai.

**Verdict.** Dans `v8_comparaison_teintes.png`, l’indigo du Trou noir (0,269) atténue les rayons blancs des étagères en laissant lire le disque sombre et les couleurs de l’objet. Je le garderais. L’ambre tenu sur Pégase (0,423) jaunit les ailes et apporte peu. La comparaison conserve cet essai et la version livrée retire progressivement l’ambre pendant le tour. Cerbère (0,263) utilise aussi la variante sombre. Pour revoir le test, choisir `RARETE = "Legendary"`, `OBJET_TEST = "Z5_TrouNoir"` ou `"Z6_Cerbere"`, puis comparer `TEINTE = true` et `false`. Le modèle principal reste Pégase lorsque OBJET_TEST vaut nil.

### Son pour le tournage et l’intégration

Les sons viennent de `ReplicatedStorage/Assets/Sounds`. Les neuf auteurs ont été contrôlés dans Studio. Le clic `UI_Click_Tick` de la v7 est écarté car son auteur est hors de la liste de la fiche son. La v7 ne lançait aucune voix et son extrait de suspense de 180 ms finissait avant la première attaque mesurée vers 345 ms. L’extrait v8 démarre 880 ms dans le fichier.

La v14 lit les SoundId des originaux et crée un AudioPlayer réutilisable par son, câblé par Wire vers un AudioFader commun, un AudioDeviceOutput et un AudioAnalyzer de contrôle. Attendre IsReady et TimeLength avant de démarrer. Les valeurs sont des volumes absolus sur ces lecteurs de démo. Pour le jeu, adapter le multiplicateur au Volume existant. La vitesse indique PlaybackSpeed et le départ est la position dans le fichier. Les durées de lecture sont plafonnées à l’événement suivant, avec une fin adoucie sur les 18 dernières ms.

| Marqueur | Son et auteur | SoundId | Volume | Vitesse | Départ fichier en s | Durée lue en s |
|---|---|---:|---|---|---:|---:|
| 0,000 · glissement | Unbox_BoxSlide · ProSoundEffects | 9113578540 | 0,60 | 0,90 | 0,045 | 0,320 |
| 0,680 · mains | Unbox_OddsTick · Roblox | 15675032796 | 0,40 | 0,80 | 0 | 0,070 |
| Arrivée de chaque cran de luck | Unbox_UpgradePop · Roblox | 15675055424 | 0,195 / 0,230 / 0,265 | 0,88 / 0,85 / 0,89 | 0 | 0,125 |
| I · verrou | Unbox_Rattle · ProSoundEffects | 9113721238 | 0,22 | 0,90 | 0,015 | 0,190 |
| F + 23 % de B − F | Unbox_Rattle · ProSoundEffects | 9113721238 | 0,15 | 0,96 | 0,025 | 0,130 |
| F + 68 % de B − F | Unbox_Rattle · ProSoundEffects | 9113721238 | 0,20 | 0,88 | 0,012 | 0,180 |
| B · charnière | Unbox_Open · ProSoundEffects | 9125724621 | 0,44 | 0,76 | 0,072 | 0,320 |
| P · débris | Unbox_Smoke · ProSoundEffects | 9116405618 | 0,42 | 0,90 | 0,048 | 0,205 |
| Entrée de profil | Unbox_OddsTick · Roblox | 15675032796 | 0,43 | 0,82 impair / 0,78 pair | 0 | 0,065 |
| Seuil de poids supérieur au minimum | Unbox_UpgradePop · Roblox | 15675055424 | 0,21 | 0,88 impair / 0,84 pair | 0 | 0,083 |
| Début d’un faux arrêt | Unbox_Suspense · ProSoundEffects | 9120286081 | 0,41 | 0,88 | 0,880 | 0,180 |
| T · retour couleur | Reveal_LandColossal · ProSoundEffects | 9113222322 | 0,80 | 0,91 | 0,295 | 0,500 |
| L · revenu | Cash_Collect · Roblox | 17208319162 | 0,50 | 0,82 | 0 | 0,390 |

Une seule voix à la fois. Si deux événements sont à moins de 50 ms, privilégier la ponctuation du palier. Le suspense remplace le pop du poids à un appât. Un pop remplace le tic à la reprise simultanée. Le rythme varie avec le profil, sans escalier de notes. Le seul son volontairement brillant est la confirmation d’argent, ralentie. Pour chaque lecture, relever `Son.GesteNN` dans les attributs du dossier Son pour les dates et paramètres, et `IndexNoir` sur le banc pour les profils. Les réglages restent à valider à l’oreille par Clément.

### Contrôles de livraison

Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, ouvrir `v8_planche_images.png` pour les 21 vues clés de Studio et `v8_comparaison_teintes.png` pour les quatre essais. Les captures sont les recadrages du cadre 844 × 390 simulé dans Studio.

Les sept témoins ont passé le contrôle à pas de 1/60 s dans trois cadres. Les marges minimales calculées entre textes et barres sont de 5,98 px à 844 × 390, 4,56 px à 667 × 317 et 12,15 px à 1 625 × 823. Essais complémentaires du Secret à 1 kg, 50 000 kg et 100 000 kg, sans dépassement du poids et avec TITAN puis COSMIC dans les deux derniers cas.

En lecture intégrale Edit, 15 départs sur 15 en Commun, 22 sur 22 en Légendaire et 23 sur 23 en Secret. Signal mesuré sur le bus audio des trois lectures, pic RMS de 0,0486. Ce contrôle ne mesure ni les haut-parleurs ni le son capté par l’enregistreur. Le prototype reste en place au résultat Secret, sans script, caméra Fixed et interface de développement rétablie.

## v9 (14/12) · paliers de chance, tremblement, index par étapes et son

Reprise de la v8 par l'agent VFX et son (Astra était bloqué par le quota). Démo : `tools/clement/colis_ouverture_v15_demo.luau`, copie de la v14 (intacte). **Gardé tel quel** : `Unbox_Open` à deux mains sans frapper, couvercle sur sa charnière (108° → 101° → 104°), caisse creuse avec lumière dedans, barres de cinéma, textes du LAB, silhouettes noires, tour et pose du gain.

**État de la vérification.** La syntaxe passe à la compilation de `luau.exe` 0.743. La logique du minutage, de l'index et du compteur « 1 IN » a tourné sur un banc simulé pour les sept raretés (aucun budget de silhouette sous 0,136 s, compteur croissant, valeurs strictement croissantes). **Rien n'a été joué dans Studio** : ni le rendu, ni le son, ni la teinte. L'exécutant filme, Clément juge.

### Ce qui change par rapport à la v8

| Retour de Clément | Ce que fait la v9 |
|---|---|
| 1. La chance monte par paliers qui claquent | Plus de compteur continu. 2 paliers en Commun, 3 en Peu commun, Rare et Épique, 4 de Légendaire à Secret. Chaque palier arrive d'un coup (poussée de 0,09 s, style `LuckTiers` relu à chaque valeur), tient au moins 0,30 s (l'arrêt), saute sur le couvercle (de plus en plus fort), fait un pop de texte (+24 %) et joue un son. Le dernier palier est le déverrouillage. Les valeurs vont du départ au gain affiché de la zone, en progression géométrique, arrondies à 3 chiffres : dans les grandes zones, chaque palier franchit un ou plusieurs `Tier_NN`. À relire dans l'attribut `PaliersChance` du banc. |
| 2. Un ordre clair | Prise et couvercle qui résiste (paliers) → verrou lâché (0,22 s) → **tremblement 1,40 s en Commun, jusqu'à 1,64 s en Secret** : fréquence de 6,5 à 24 Hz, amplitude de 0,6° à 4,6°, petits sauts, lumière intérieure de 0,10 à 1 teintée vers la rareté, croissance d'au plus 25 % (selon l'objet) d'un seul mouvement → **ouverture** sur la charnière (0,40 s, le tremblement s'arrête net) → **éclatement du corps une seule fois**, après l'ouverture. Supprimés : les éclairs avant B, les gerbes de grains à chaque palier, le blanchiment fort (plafonné à 42 %, la lumière intérieure fait le travail). |
| 3. L'index défile par étapes | Voir « Les étapes du défilé ». |
| 4. Rebond et zoom | Rebond de l'objet à chaque palier de poids : 11 % en 0,20 s (7,4 % en v8). Coup de zoom d'écran (FOV, `UiMotion.SafeFlash` : +12° au plus, attaque 0,08 s, retour 0,45 s, comme `SecuredCard`) à chaque palier, avec **flashs sur les quatre bords** (largeur 23 % et 25 %) seulement aux paliers forts : palier de chance à partir de ×1K, ouverture, reprise après un faux arrêt, palier de poids qui change de classe de taille, couleur. |
| 5. Teinte par objet | Couleur de rareté mêlée à 50 % à la couleur moyenne de l'icône quand Studio la lit (attribut `CouleurIcone`), puis tirée vers l'indigo `#130F38` de façon continue selon la noirceur de l'icône (jusqu'à 88 %). Force au bord de 16 % (Commun) à 28 % (Secret), +45 % pour un objet sombre, centre moins teinté. Si Studio ne lit pas les pixels (attribut = `illisible`), seule la rareté et la noirceur jouent. |
| 6. Le son | Voir « Le son ». |
| 7. Les durées | Voir le tableau. |

### Minutage par rareté

Secondes absolues depuis la première image. I = verrou (clé `Impact` d'`Unbox_Open`), F = début du tremblement, B = ouverture, P = éclatement, H = début de l'index, T = retour de la couleur, L = pose et revenu.

| Rareté | Paliers de chance | Verrou I | Tremblement F → B | Éclat P | Index H | Fin du défilé | Couleur T | Pose L | Fin |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Commun | 0,94 · 1,26 | 1,26 | 1,48 → 2,88 | 3,28 | 3,56 | 4,81 | 4,91 | 5,70 | **6,40** |
| Peu commun | 0,94 · 1,26 · 1,58 | 1,58 | 1,80 → 3,20 | 3,60 | 3,88 | 5,48 | 5,58 | 6,39 | **7,12** |
| Rare | 0,94 · 1,26 · 1,58 | 1,58 | 1,80 → 3,22 | 3,62 | 3,90 | 6,20 | 6,30 | 7,13 | **7,89** |
| Épique | 0,94 · 1,26 · 1,58 | 1,58 | 1,80 → 3,26 | 3,66 | 3,94 | 6,74 | 6,84 | 7,69 | **8,48** |
| Légendaire | 0,94 · 1,24 · 1,54 · 1,84 | 1,84 | 2,06 → 3,56 | 3,96 | 4,24 | 7,64 | 7,74 | 8,61 | **9,43** |
| Mythique | 0,94 · 1,24 · 1,54 · 1,84 | 1,84 | 2,06 → 3,62 | 4,02 | 4,30 | 8,20 | 8,30 | 9,19 | **10,04** |
| Secret | 0,94 · 1,24 · 1,54 · 1,84 | 1,84 | 2,06 → 3,70 | 4,10 | 4,38 | 8,98 | 9,08 | 9,99 | **10,87** |

Cibles tenues : Commun 6,40 (5,5 à 6,5), Légendaire 9,43 (8,5 à 10), Secret 10,87 (10,5 à 12), chaque rareté au moins égale à celle du dessous. Durée du défilé : 1,25 · 1,60 · 2,30 · 2,80 · 3,40 · 3,90 · 4,60 s. **Écart à la consigne** : le défilé ne fait pas la moitié de la durée totale (20 % en Commun, 36 % en Légendaire, 42 % en Secret), car le tremblement de 1,4 s et les paliers de chance précèdent l'index. Il porte en revanche 75 % du temps gagné entre le Commun et le Secret (3,35 s sur 4,47 s). À trancher par Clément s'il veut plus.

### Les étapes du défilé

Chaque silhouette est un tick. La cadence accélère puis ralentit dans chaque course (course de 3 et plus : lente, rapide, lente ; course de 2 : départ vif, ralentit dans l'arrêt). Le « 1 IN » reste fixe entre deux arrêts et ne monte que pendant la montée d'un arrêt. Le gagnant est toujours le dernier arrêt, tenu 0,16 s avant le blanc de 0,10 s.

| Rareté | Silhouettes | Étapes (n = arrêt normal : le 1 IN monte, pop, pause · f = faux arrêt silencieux · F = gagnant) | Silence des faux arrêts |
|---|---:|---|---|
| Commun | 4 | n sur la 2e, F sur la 4e | aucun |
| Peu commun | 5 | n sur la 3e, F sur la 5e | aucun |
| Rare | 6 | n 2e, f 4e, F 6e | 0,65 s |
| Épique | 7 | n 2e, f 4e, F 7e | 0,70 s |
| Légendaire | 8 | f 4e, f 6e, F 8e | 0,65 s puis 0,80 s |
| Mythique | 9 | n 3e, f 5e, f 7e, F 9e | 0,70 s puis 0,82 s |
| Secret | 10 | n 2e, f 4e, n 6e, f 8e, F 10e | 0,75 s puis 0,85 s |

Exemple Légendaire (départ des ticks en s) : 4,24 · 4,53 · 4,74 · 4,95 (f, silence jusqu'à 5,60) · 5,60 · 5,85 (f, silence jusqu'à 6,65) · 6,65 · 6,91 (F, tenu jusqu'à 7,64). Intervalles : 0,29 · 0,21 · 0,21 · **0,65** · 0,25 · **0,80** · 0,25. Dans un faux arrêt, le 1 IN monte pendant les 0,06 à 0,28 s qui suivent l'arrivée (jusqu'au cran 99 ou 999 quand la cote le permet), puis tout est fixe jusqu'à la reprise. Silhouettes : le tirage de la zone et des zones d'avant, de rareté au plus égale au gagnant, réparties de la plus commune au gagnant ; le « 1 IN » interpole les valeurs de façon croissante jusqu'à `ItemOdds.OneIn`. Les kg montent à des paliers qui tombent sur les silhouettes, avec rebond de l'objet et ressort du texte.

### Le son

Huit sons de `ReplicatedStorage/Assets/Sounds`, tous contrôlés en v8 (Roblox ou ProSoundEffects). `Unbox_Suspense` est retiré : un faux arrêt est un silence, pas un coup. **Un seul son par geste, une voix à la fois**, vitesse fixe (jamais une note qui monte), rien d'aigu. Aucun son d'argent avant L. Les valeurs sont celles du banc (volume absolu sur les lecteurs de démo) ; pour le jeu, multiplier le `Volume` existant. Durée = durée lue, coupée net (fin adoucie sur 18 ms) au cue suivant.

| Moment | Son | Volume | Vitesse | Départ fichier · durée lue | Marqueur |
|---|---|---:|---:|---|---|
| 0,00 glissement de la caisse | Unbox_BoxSlide | 0,60 | 0,90 | 0,045 · 0,32 | début de scène |
| 0,68 mains sur le couvercle | Unbox_OddsTick | 0,40 | 0,80 | 0 · 0,07 | prise |
| Chaque palier de chance (2 à 4) | Unbox_UpgradePop | 0,20 puis +0,04 par palier, 0,34 au plus | 0,88 · 0,85 · 0,89 · 0,86 | 0 · 0,125 | arrivée du palier ; le dernier est `Impact` |
| Silence voulu | — | — | — | du dernier palier au premier craquement (≥ 0,6 s) | — |
| Tremblement, 5 craquements de plus en plus rapprochés (à 28, 52, 70, 83 et 93 % de F → B) | Unbox_Rattle | 0,11 · 0,14 · 0,17 · 0,20 · 0,23 | 0,92 | 0,02 · 0,10 | cadence du tremblement |
| B, charnière | Unbox_Open | 0,44 | 0,76 | 0,072 · 0,32 | ouverture |
| P, éclatement unique | Unbox_Smoke | 0,42 | 0,90 | 0,048 · 0,205 | éclat des débris |
| Chaque silhouette (sauf faux arrêt) | Unbox_OddsTick | 0,43 (0,36 si l'intervalle < 0,18 s) | 0,82 impair · 0,78 pair | 0 · 0,065 | changement de silhouette |
| Arrêt normal (n), fin de la montée du 1 IN | Unbox_UpgradePop | 0,23 | 0,86 | 0 · 0,09 | fin de montée |
| Palier de poids sur une silhouette hors faux arrêt et hors gagnant | Unbox_UpgradePop | 0,21 (0,30 si la classe de taille change) | 0,84 · 0,88 | 0 · 0,083 | palier de poids |
| Faux arrêt | **silence total** de 0,65 à 0,85 s, de l'arrivée de la silhouette à la reprise | — | — | aucun cue | faux arrêt |
| Gagnant tenu, blanc | **silence** (≈ 0,5 s avant la couleur, aucun pop sur l'arrêt final) | — | — | aucun cue | — |
| T, couleur | Reveal_LandColossal | 0,80 | 0,91 | 0,295 · 0,50 | couleur |
| L, pose et revenu | Cash_Collect | 0,50 | 0,82 | 0 · 0,39 | pose (seul son d'argent) |

Deux cues à moins de 50 ms : on garde le premier. Les réglages restent à valider à l'oreille par Clément ; rien n'a été écouté.

### Mode d'emploi pour l'exécutant Studio

Dans le DEV en Edit, fenêtre Studio au premier plan et son allumé. Coller `tools/clement/colis_ouverture_v15_demo.luau` en entier dans `execute_luau`. Le premier appel (`DRY_RUN = true`) renvoie le résumé sans rien écrire : vérifier qu'il annonce bien `fin 6.400` pour Commun, `9.430` pour Légendaire, `10.870` pour Secret. Puis `DRY_RUN = false`, `ARRET = nil`, `BALAYAGE = false`, `TEINTE = true`, `CADRE = nil` (ou `Vector2.new(844,390)` pour le cadre téléphone). Prototype dans `Workspace/_PROTO_VFX011_ASTRA`, aucun script, aucun Highlight, caméra remise en Fixed à la fin. Relancer pour chaque rareté, une prise à la fois, jamais deux lectures en parallèle.

| Prise | Réglages | Durée à filmer | À montrer |
|---|---|---:|---|
| Commun | `RARETE = "Common"` | 6,4 s + 1 s | 2 paliers de chance, tremblement de 1,4 s, ouverture puis éclat, 4 silhouettes avec un arrêt n, gagnant, pose |
| Légendaire | `RARETE = "Legendary"` | 9,4 s + 1 s | 4 paliers, lumière intérieure qui monte, deux faux arrêts muets (silence franc à 5,0 puis 5,85 s), flashs de bord et zoom aux paliers forts, teinte de l'objet |
| Secret | `RARETE = "Secret"` | 10,9 s + 1 s | 4 paliers, 10 silhouettes, 2 faux arrêts (0,75 puis 0,85 s), classes de taille HUGE, COLOSSAL, flashs de bord |

Vues fixes au besoin, avec `ARRET` : `"luck1"` à `"luck4"` (un par palier de chance), `"resistance"`, `"verrou"`, `"tremble"` (mi-tremblement), `"charge"` (juste avant l'ouverture), `"ouverture"`, `"ouvert"`, `"creux"` (caisse vide, lumière dedans), `"fragments"`, `"noir1"` et suivants, `"arret1"` (premier arrêt), `"faux1"` (milieu du premier faux arrêt, Rare et au-dessus), `"gagnant"`, `"kg10"` et suivants, `"blanc"`, `"reveal"`, `"classe"` (si le gain a un mot de taille), `"rotation"`, `"prix"`. Les arrêts et le balayage sont muets. Le son ne passe que dans la lecture entière (`ARRET = nil`) : pour l'entendre, Clément écoute pendant une lecture directe en Edit, un film d'écran ne le garde que si l'enregistreur capte le son du système. Relever dans les attributs du banc : `Fins` (tous les temps), `PaliersChance`, `IndexNoir` (silhouettes, arrêts, valeurs), `Teinte` et `CouleurIcone`, `Croissance` (au plus 1,25), `Appats`, `Silhouettes`. Dans `Son`, les attributs `GesteNN` donnent chaque cue (date, nom, durée, volume, vitesse, départ) et `PicRMS` le pic du bus.

**À vérifier à l'image** : aucun éclair ni flash blanc avant B ; la caisse est entière jusqu'à B et ne s'efface qu'en P ; le 1 IN ne bouge qu'aux arrêts ; pendant un faux arrêt rien ne bouge sauf la montée du 1 IN et le léger tremblement de la silhouette ; les flashs de bord se voient sur téléphone ; la teinte se lit sans voiler l'objet ; l'index d'un Légendaire dure bien plus de 3 s.

### Texte de liaison prêt à coller (Cantin)

> Cantin, Clément a classé la v8 « À revoir ». La v9 est dans tools/clement/colis_ouverture_v15_demo.luau et docs/claude/vfx/VFX-011_ouverture_astra.md (section v9). Rien n'est branché au jeu. Ce qu'elle demande au code : la chance affichée monte par paliers qui arrivent d'un coup, chacun avec un arrêt, un pop de texte, un saut du couvercle et un son, et le dernier palier est le déverrouillage sur le marqueur Impact. Ensuite la caisse tremble de plus en plus vite avec une lumière intérieure qui monte, environ 1,4 s même en Commun, grossit d'au plus 25 %, puis s'ouvre, puis éclate une seule fois. L'index défile par étapes : il s'arrête sur un objet, le 1 IN monte, pause, repart ; à partir de Rare, un ou deux faux arrêts coupent tous les sons pendant 0,65 à 0,85 s. Zoom d'écran sur chaque palier, flashs sur les bords aux paliers forts, comme la mise à l'abri. Un seul son par geste, une voix à la fois, les sons existants de Assets/Sounds, aucun son d'argent avant la pose. Durées visées : Commun 6,4 s, Légendaire 9,4 s, Secret 10,9 s, chaque rareté au moins égale à celle du dessous. Garde l'autorité du serveur sur le plan, la chance et le gain, et vérifie la protection du vigile et le retour des commandes jusqu'à la fin.

## Analyse de la référence œuf (Astra, 14/12)

J’ai parcouru la vidéo source de 6 min 28, puis extrait et examiné les cinq séquences à 10 i/s **avant** de consulter les quatre notes. Dans `Captures/2026-12-13_VFX011/ref_oeuf/`, 837 vues entre 2–13, 46–61, 130–145, 264–290 et 371–387,7 s, complétées ensuite par 90 vues des départs dès 1 / 43 / 128 / 263 / 369 s (927 en tout), leurs planches, `comparatif.jpg`, `eclats.jpg`, cinq spectres FFmpeg, `oeuf_audio.csv` (RMS par 20 ms) et les séries de luminosité. Temps absolus en secondes, précision visuelle usuelle ±0,1 s. Pour les deux séquences également mesurées à 30 i/s, j’ai recalé les limites sur `analyse.md`. « Silence » désigne un creux perceptible. Un fond résiduel subsiste.

| Ouverture | Lecture image et caméra | Respiration et son |
|---|---|---|
| 1 · Poussin | 1,5–2,6 jauge, attente jusqu’à 3,5, vol suivi jusqu’à 6,2. La caméra descend, se rapproche au sol, se stabilise. Balancement 6,9–8,1. Rupture 8,2, profils noirs sur le même axe jusqu’à 10,5, dernier quasi fixe dès 10,1. Couleur, nom dévoilé par lettres, retour 11,8–11,9. | Après l’impact, vide vers 6,7–6,9. Accents à 7,08 / 7,60 / 7,90, rupture 8,34. Sous −50 dBFS entre 7,10–7,52 et 7,62–7,90. Le son s’efface encore à 10,5–10,8 avant le nom. |
| 2 · Mantis doré | Préparation vers 44, envol 47,7, contact 51,1. Plan resserré fixe, oscillations cyan 51,8 / 52,2 / 52,7, or 53,1–53,6. Silhouettes 53,7–55,8. Compteur 55,9–57,0 de 15 à 736, tenue jusqu’à 57,3, blanc puis or 57,6, présentation 58,3–59,5. | Creux à 51,38–51,92 / 52,04–52,36 / 52,42–52,76 / 52,84–53,38. Après la rupture, fond très bas jusque vers 56,56, relances 56,64 / 57,20 / 57,50 / 58,38. Le bonus or explique pourquoi ce cas se distingue des petites prises. |
| 3 · Lynx d’aurore | Préparation vers 129, décollage 131,4, descente jusqu’à 137,7. Le cadre se fixe sur la coquille qui tangue, séparation 139,7, défilé jusqu’à 141,6, tenue puis couleur 142,0, nom 142,38, retour 143,8. | Impact 137,82, creux 138,08–138,56, accents 138,56 / 139,06 / 139,36 / 139,82. Les deux derniers intervalles vides durent environ 0,26 et 0,42 s. Aucun grand compteur. |
| 4 · Kirin arc-en-ciel | 263,9 clic, 264–265 jauge, vol 265,7–272,0. Coupe vers le ciel 272,8–274,1, onde 274,3. Gros plan 274,8–276,4, six couleurs 276,5–277,0. À 277,2 rupture, 11 silhouettes, intervalles de 67 à 400 ms, dernière fixe 279–279,4. Compteur 279,4–281,867. **291 reste immobile jusqu’à 282,900**. Reprise, accents 283,267 / 283,633 / 284,033 / 284,400. 834 983 tenu 284,8–285,3. Blanc 285,33–285,40. Couleur 285,5, taille 286,5, nom 287,4, retour 288,9. | Le cadre ne poursuit plus les chiffres. Le sol tombe à environ 12 % pendant le blocage. Les tics cessent, le grave revient à 282,07, environ 0,83 s **avant** l’image. À la fin la valeur tient une demi-seconde, puis la couleur dispose de plus de deux secondes. |
| 5 · Papillon lunaire | Élan puis décollage 372,8, impact 379,5, rapprochement et vibrations 380,3–381,5. Défilé 381,5–383,5, dernière silhouette calée au centre, couleur 383,8, nom 384,14, sortie vers 385,3. | Accents 379,60 / 380,34 / 380,76 / 381,16 / 381,60. Creux 379,88–380,34 / 380,42–380,76 / 380,78–381,14 / 381,20–381,56. Comme pour le Lynx, la dernière pause suffit. |

**Densité observée sur arrêt.** Je compte des formes distinctes et des amas visibles simultanément, hors HUD, sans déduire un nombre d’émetteurs. Hauteurs estimées en pourcentage de l’image entière, marge de quelques points selon la pose. Les petits sous-titres occupent environ 2–3 %.

| Prise | Avant / séparation / après | Œuf → noir → couleur · texte principal |
|---|---|---|
| 1 | 2–5 points or vers 7,5, puis 6–10 reflets ou bouffées et une onde à 8,5. 0–1 point pendant les profils. | 50 → 37–45 → 39 % · 5–6 % |
| 2 | 2–5 traits cyan, 3–6 éclats dorés, 0–2 points et un éventail vert au compteur. 3–6 grandes pièces et une traînée vers 58. | 50 → 34 → environ 35 % · 8 % |
| 3 | Quelques lueurs dans la coque, 5–8 morceaux bleus et jaunes et une onde, 0–2 traces sur les noirs. | 45–55 → 45 → 37 % · 6 % |
| 4 | 4–7 amas violets, une onde, 1–3 flocons. Profils dégagés, éventails ponctuels à la reprise. Exception à 284,9, environ 10–12 rayons et 45–65 confettis sur le bonus ultime. | Environ la moitié → 48 → 52 % · compteur 8–10 % |
| 5 | 2–6 flocons, 5–9 morceaux, 1–3 résidus blancs. Aucun rideau continu de particules. | 50 → 35–40 → 30 % · 5 % |

**Son de la quatrième prise.** Médianes personnelles en dBFS sur le mix. De 280,2 à 281,8, −68,7 au total. De 282 à 282,7, −45,4 dont −47,5 / −67,8 / −89,2 dans les bandes 20–180 / 180–1 800 / 1 800–10 000 Hz. De 282,9 à 284,3, −44,8 dont −46,6 / −62,4 / −76,9. De 284,4 à 285,2, −43 dont −45,4 / −53,6 / −57,3. Le grave précède les sons plus clairs. Le spectre du mix ne permet pas de compter les pistes ni d’identifier des SoundId. Les trois lectures Gemini confortent l’effet de suspension. Je retiens les temps image par image de Claude, aucune probabilité estimée, aucun actif des jeux de référence.

### Comparaison avec les films v9

`ref_oeuf/v9.jpg` regroupe les trois prises (6,38 / 9,53 / 11,02 s). Aucune piste son dans ces MP4. Pour le son v9 je compare donc le conducteur Luau, sans conclure à un défaut de lecture.

| Ce qui donne envie d’attendre | Différence observée en v9 | Choix pour notre coffre |
|---|---|---|
| Les craquements sont séparés par des vides et la coque bascule nettement. | Caisse peu mobile, badge à cadence régulière. | Trois efforts distincts, amplitudes croissantes, relâchement entre eux. |
| L’impact du vol et la rupture de la coque sont deux actions distinctes. Les particules se dégagent aussitôt. | Dans le rectangle central, pixels dont les trois canaux dépassent 230, jusqu’à 42,1 % à 2,05 s en Légendaire et 44,1 % à 2,07 s en Secret, avant la charnière. Autre émission au gain. | Aucune explosion sur la luck. Un seul départ physique une fois le couvercle levé. Le blanc final éventuel est une transition. |
| La silhouette ralentit et finit seule. Trois prises sur cinq vont directement à la couleur. | La v9 superpose cote animée, poids, silhouette et rayons sur les petites prises. | D’abord lire les formes et les kg. Réserver le compteur animé aux gros gains. |
| Un arrêt de 1,03 s donne le temps de croire au résultat. Le décor baisse encore. | Deux leurres possibles, cote encore en mouvement et peu de changement de lumière. | Un seul nombre tenu et une reprise sonore anticipée. |
| Les registres sonores arrivent dans l’ordre et la pose dure. | Une seule voix v9, même au compteur, deuxième décharge à la couleur. | Deux voix pendant le compteur. Une pose longue et dégagée, gain puis revenu. |

## v10

Le fichier à utiliser est `tools/clement/colis_ouverture_v16_demo.luau`. Il conserve l’animation à deux mains et la caisse creuse de la v9. Les changements portent surtout sur **l’espace entre les gestes**. Le dernier craquement finit au moins 340 ms avant la charnière. La dernière silhouette est lisible avant que le compteur prenne le relais. On a encore 2,10 à 2,37 s pour regarder le gain après la couleur.

### Conducteur pour Cantin

Secondes depuis le départ du film, **après** préparation. Un temps d’animation commun au visuel et au son. Dans le banc chaque pas est limité à 1/24 s. Si Studio ralentit, la projection s’allonge. En jeu, conserver les tenues, éviter tout recalage sur le temps du chargement. Vérifier la durée de protection, la caméra et le retour des commandes avec le serveur avant intégration.

| Rareté | Charnière B | Rupture P | Index H | Fin des profils / compteur | Couleur T | Pose et $/s L | Fin |
|---|---:|---:|---:|---:|---:|---:|---:|
| Commun | 3,700 | 4,100 | 4,380 | 6,740 | 6,740 | 7,900 | 8,840 |
| Peu commun | 3,760 | 4,160 | 4,440 | 7,000 | 7,000 | 8,180 | 9,145 |
| Rare | 3,820 | 4,220 | 4,500 | 7,260 | 7,260 | 8,460 | 9,450 |
| Épique | 3,880 | 4,280 | 4,560 | 7,520 | 7,520 | 8,740 | 9,755 |
| Légendaire | 3,960 | 4,360 | 4,640 | 7,720 | 11,470 | 12,710 | 13,750 |
| Mythique | 4,040 | 4,440 | 4,720 | 8,040 | 12,470 | 13,730 | 14,795 |
| Secret | 4,120 | 4,520 | 4,800 | 8,400 | 13,730 | 15,010 | 16,100 |

- **Prise** à 0,680. `Unbox_Open` une seule fois, traction étirée jusqu’au marqueur Impact (image 20/30 calée à 1,880). Les mains soulèvent le couvercle qui résiste. Le badge reste seul. Pour ce témoin, `ShelfOpen.LuckTable[1]`, six gains ordinaires et `UnboxPlan.counterStops` donnent ×1 → ×1,40 → ×1,80 → ×2,20, arrivées à 1,040 / 1,4978 / 1,880. Montées géométriques de 145 ms en Cubic Out, rebond de texte de 17 % sur 200 ms. L’affichage local du geste évite la conversion de zone de `scaledLuck` à l’origine du ×23,8B. Garder les données réelles du plan serveur et distinguer multiplicateur du geste et multiplicateur de zone. Aucun changement de chance de tirage.
- **Éclat prématuré.** La v9 donnait à `LuckTierStyle.new` une fonction renvoyant le centre du coffre. Même avec les arcs désactivés, `Set` pouvait y lancer `FX_LuckTier_<BurstLevel>`. En v10, `burstAt=nil`. Les dégradés, contours, rebond et trèfle unique des Tier_NN restent. La texture vient de `FX_Event_Cloverfall.RainCell.Clover_Main`. Préchargement séparé, état dans `EtatIcone` et `TrefleCharge`, aucun avertissement répété. Une texture refusée par Roblox peut toujours manquer.
- **Vie dans la caisse.** F = 2,200. Sur A = B − F, craquements à 2,270 puis 2,270 + 0,37 A et 2,270 + 0,64 A. Trois bascules alternées de 325 / 350 / 375 ms. Sinus amorti, coefficients 7 / 9 / 11°, petits bonds, tremblement résiduel à 8 Hz. Croissance en trois poussées de 18 / 32 / 50 % de l’écart vers la cible calculée avec `ItemWeight.ScaleFor`, au plus +25 % au total. Lumière dans la fente. Aucun jet avant B.
- **Charnière.** B → P en `Crate.ItemGrow` (0,400). Capot entier sur l’arête arrière, 108° à 72 % du trajet, 101° à 88 %, repos à 104°. Trois faisceaux intérieurs après 22 % de l’ouverture. À P seulement, 4 / 4 / 5 / 5 / 6 / 6 / 7 fragments du corps selon le rang et une poussière par flanc. La v9 préparait 13 à 31 morceaux. Corps invisible à P + 0,140. Fin des fragments à H = P + `New.React.Time` (0,280). Ni rayons en rotation, ni confettis, ni nouvelle émission au gain. Le blanc des gros résultats vient d’un fondu de l’interface.
- **Index.** Un seul profil noir centré. Échantillon du catalogue disponible jusqu’à la zone atteinte, trié par rareté, zone puis rang, avec un représentant de chaque rareté antérieure disponible. Texte et poids suivent la forme. Rebond au changement de poids, poses espacées d’au moins 380 ms. Le poids ne dépasse jamais le tirage. `ItemWeight.SizeMutationFor` commande Huge à 250, Colossal à 2 500, Titan à 50 000 et Cosmic à 100 000 kg. Aucun mot supplémentaire inventé. Style du LAB, revenu à la pose, nom à T + 0,250, rotation à T + 0,320. Les kg seuls reprennent le ressort du LAB.
- **Cadre.** Barres de 6 % en 300 ms, retrait sur les 320 dernières ms. Teinte transitoire de rareté, plus indigo pour une icône sombre. Coup de FOV et rebond du HUD sans flash de luck. Voile sous les textes. Transmission théorique des bords de 100 à 90 %, puis 75 et 64 %, 42 % au compteur et **12 %** après 530 ms de faux arrêt. Le centre conserve une fenêtre plus claire sur la silhouette. Remontée à 28 puis 42 %, retour à 100 % à la couleur pour les gros tirages. Ce sont des valeurs d’opacité calculées, à contrôler sur le rendu. Aucun changement de Lighting.

| Tirage témoin | Durée de chaque profil en ms, dans l’ordre | Poids marqués après le départ à 1 kg |
|---|---|---|
| Commun | 410 · 500 · 610 · 840 | reste à 1 |
| Peu commun | 320 · 240 · 530 · 620 · 850 | 5 |
| Rare | 320 · 190 · 220 · 520 · 620 · 890 | 10 · 20 |
| Épique | 320 · 180 · 180 · 480 · 280 · 590 · 930 | 10 · 20 · 50 · 100 |
| Légendaire | 310 · 160 · 170 · 430 · 210 · 270 · 540 · 990 | 10 · 50 · 250 · 500 |
| Mythique | 310 · 160 · 160 · 180 · 430 · 220 · 280 · 560 · 1 020 | 10 · 50 · 250 · 1 000 |
| Secret | 310 · 160 · 160 · 170 · 180 · 420 · 240 · 310 · 590 · 1 060 | 10 · 50 · 250 · 2 500 |

### Un seul faux arrêt

Du Commun à l’Épique, la couleur suit directement la dernière silhouette, sans compteur ni blanc. Pour les trois grands tirages, la cote monte sur la silhouette gagnante déjà immobile. Première montée géométrique en Quad Out. Arrêt franc de 1,030 s sur la cote d’un autre objet de la sélection, calculée avec `ItemOdds.OneIn`. Reprise exponentielle, frein local autour de 99 et 999 si franchis. La vraie cote reste 500 ms. Blanc pendant les 100 ms avant T, sortie sur 195 ms. Les valeurs suivantes viennent du catalogue local pour les exemples sans effet, comme en v9. En production, utiliser la cote du résultat serveur, mutations comprises.

| Exemple | Départ | Arrêt | Reprise | Cible atteinte | Début blanc |
|---|---:|---:|---:|---:|---:|
| Pégase | 7,720 | 8,920 sur 8 | 9,950 | 10,870 sur 21 | 11,370 |
| Foudre de Zeus | 8,040 | 9,620 sur 16 | 10,650 | 11,870 sur 250 | 12,370 |
| Toilettes en or | 8,400 | 10,460 sur 62 | 11,490 | 13,130 sur 3 600 | 13,630 |

### Son

`Assets/Sounds` → AudioPlayer → AudioFader → AudioDeviceOutput et AudioAnalyzer. Lecture sonore complète quand `DRY_RUN=false` et `ARRET=nil`. Les arrêts photo et `BALAYAGE` sont muets. IDs relevés sur les actifs du banc antérieur. La v16 lit les SoundId dans le DEV et vérifie IsReady et TimeLength au lancement. Les durées sont celles des extraits demandés en secondes, bornées par la source. Une voix par geste, et seulement pendant le compteur une seconde voix pour le grave.

| Repère | Son | SoundId | Volume | Vitesse | Départ / durée |
|---|---|---:|---:|---:|---:|
| 0 | Unbox_BoxSlide | 9113578540 | 0,54 | 0,90 | 0,045 / 0,320 |
| 0,680 | Unbox_OddsTick | 15675032796 | 0,35 | 0,80 | 0 / 0,070 |
| 3 crans de luck | Unbox_UpgradePop | 15675055424 | 0,20 · 0,25 · 0,30 | 0,86 | 0 / 0,125 |
| 3 craquements | Unbox_Rattle | 9113721238 | 0,13 · 0,185 · 0,24 | 0,90 | 0,020 / 0,130 |
| B | Unbox_Open | 9125724621 | 0,44 | 0,76 | 0,072 / 0,320 |
| P | Unbox_Smoke | 9116405618 | 0,36 | 0,90 | 0,048 / 0,205 |
| Changement de profil | Unbox_OddsTick | 15675032796 | 0,26 ou 0,35 dès 400 ms de pose | 0,79 | 0 / 0,064 |
| Kg, puis classe | Unbox_UpgradePop | 15675055424 | 0,18 ou 0,28 si changement de classe | 0,85 | 0 / 0,080 |
| Compteur puis reprise, pas de 150 ms | Unbox_OddsTick | 15675032796 | 0,15 puis 0,21 | 0,82 | 0 / 0,055 |
| Pulsation, pas de 370 ms | Reveal_LandColossal | 9113222322 | 0,12 puis 0,19 | 0,74 | 0,295 / 0,180 |
| Faux arrêt + 0,200, tics coupés | Reveal_LandColossal | 9113222322 | 0,24 | 0,70 | 0,295 / 0,790 |
| T | Reveal_LandColossal | 9113222322 | 0,74 | 0,91 | 0,295 / 0,500 |
| L | Cash_Collect | 17208319162 | 0,46 | 0,82 | 0 / 0,390 |

Le grave passe dans un AudioEqualizer avec médiums à −16 dB et aigus à −28 dB, remis à plat pour T. Le banc n’a pas de musique et laisse les sons externes intacts. Cantin, au départ du compteur, suspendre uniquement la musique locale du jeu et restaurer son état antérieur à T ou dès une interruption. Conserver les deux horloges de 150 et 370 ms indépendantes du nombre affiché.

### Preuves et reprise en Edit

Dans `StealAShop-Art/Captures/2026-12-13_VFX011/`, `v10_planche_chronologie.png` présente les sept durées et la reprise du Secret. Les CSV `v10_arrets`, `v10_silhouettes`, `v10_courbes` et `v10_son` donnent les repères exacts, les objets, les courbes à 60 i/s et les 235 déclenchements prévus sur les sept cas. Le champ cote_interne est masqué jusqu’au compteur et sur toutes les petites ouvertures.

Contrôle local Luau 0.743 à 120 i/s sur le conducteur extrait de la v16 avec les modules du dépôt et le drapeau DEV. Modèles supposés disponibles, géométrie et durées audio simulées. Les sept scénarios sont ordonnés, sans recul de poids ou de cote, sans dépassement et sans superposition sur une même voie. Essais complémentaires à 100 000 kg et avec Trou noir et Cerbère. La planche est un relevé de calcul. Le rendu mobile, l’audibilité, les particules et la capture d’écran nécessitent Studio en Edit.

Pour filmer, sélectionner le DEV 131580149465482 en Edit, envoyer le fichier entier à `execute_luau` en Edit, d’abord avec la garde par défaut puis avec `DRY_RUN=false`. Pour les photos, `ARRET` accepte notamment `luck2`, `charge`, `creux`, `fragments`, `gagnant`, `reveal`, `prix` et, à partir de Legendary, `faux1`, `reprise`, `blanc`. Le cadre se libère après 25 s. Vérifier `Ruptures=1`, `VisiblesIndex=0`, `MargePx>0`, `TrefleCharge` et `Son.PicRMS` en lecture complète. Le dossier signé `Workspace/_PROTO_VFX011_ASTRA` seul est remplacé au lancement.

**État de cette livraison.** Le DEV 131580149465482 est resté en Play, avec uniquement Client et Server disponibles. Aucun appel de démo dans Studio, aucune intervention sur le prototype en place, la caméra, l’interface ou le son du jeu. Les sept simulations DRY_RUN ont également abouti en Luau local avec services Roblox simulés. Les captures v10 et la planche d’images du DEV restent à produire dès que la place sera en Edit.
