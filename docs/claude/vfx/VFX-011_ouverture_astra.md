# VFX-011 · L’ouverture du colis
> **Version à relire — [v5, silhouettes et textes du LAB](#v5--silhouettes-et-textes-du-lab).** La section v5 remplace les propositions et les liaisons précédentes. Les versions antérieures sont conservées pour comparaison.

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
