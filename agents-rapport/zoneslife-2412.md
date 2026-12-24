# Zones vivantes : le petit objet qui passe, la petite pluie du Château (L-1038, 24/12)

Base `db8a21da`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place seulement lue (Édition).
Interrupteurs : `ZoneCalmMoments` (objets) et `ZoneAmbience` (pluie), `false` avec `…Dev = true`, lus au démarrage. Coupés : ni boucle, ni écoute, ni pièce.

## Ce que le joueur voit au DEV
Quand il ne se passe rien dans sa rue : parapluie (zone 1), crabe (2), traîneau (3), boule d'herbes (10). Au Château (11), une petite pluie de 28 s, puis le sol sèche. Les autres zones : rien. Visuel seulement, chez lui.

## Fichiers
- `src/shared/ZoneLife.luau` : le module de Clément **tel quel** (`tools/clement/ZoneLife.luau`, commit `f0b39a11`). Empreinte SHA-256, fins de ligne LF : `70d7b395b467a7d9b4160b894c14f11d4bb5e0b3c534a3bc0c400aff6376cf69`. Le banc échoue si la copie diffère de son fichier.
- `src/client/Controllers/ZoneLifeController.luau` (neuf) : quand un moment part, s'arrête, se range.
- `src/shared/Config/ZoneMoments.luau` (neuf) : durées, distances, pièces attendues par modèle.
- `src/server/Services/ZoneMomentTriggerService.luau` (neuf) : la commande `/moment`.
- `EventThemeController.SetVeil` (Atmosphere, ColorCorrection) et `SkyController.SetVeil` (Brightness, OutdoorAmbient) : le voile de pluie, recette `ZoneLife.RainLight`.
- `ZoneGateController.ZoneAt(position)` : pas dans la liste du brief, trois lignes, pour savoir si le fourgon qui roule est dans la rue du joueur.
- Aucune pièce des modèles n'est au contrat (`Contract/Models`) : le ContractChecker ne dira rien si l'une manque ; `/moment` le dit.
- `Config/Features` (bloc de fin), Réserve (section B). `AdminService`, `Config/Admin` et `Contract/Models` : pas touchés, pas nécessaires.

## La lumière
Le voile est sous les événements et sous la nuit : il s'efface à mesure qu'un thème, la soirée DISCO ou la nuit entre. Un thème qui entre pendant la pluie garde comme valeurs « d'avant » celles du jeu, jamais celles du voile. À la fin : retour exact.
**Trouvé par le banc et corrigé** : pendant un thème, la part tenue par `SkyController` restait voilée.
**Ouverture de colis pendant que le sol sèche** : le film des objets de 10 000 kg relit l'Atmosphere à son départ et la remet à sa fin. Le voile ne bouge donc plus pendant une ouverture, et se retire juste après.

## La commande
Dans le chat, `/moment`, en étant dans la zone. Motif de `/bubble`. Le moment part tout de suite (ni 8 s, ni 60 s, ni 3 minutes) ; les autres conditions restent, et la réponse dit laquelle manque (« a guard is chasing », « FX_Crab is not in the place »). Jeu DEV en ligne (UserId de `Config/Admin.UserIds`, donc Cantin et Clément) et Studio sur la place du DEV. TEST, LAB, PROD : la commande n'existe pas.

## Écarts avec les deux notes, et V0
1. **Pendant le tuto, aucun moment** (ajout du code) : rien ne distrait un nouveau joueur, la première minute ne change pas.
2. **« Mouvements réduits » de Roblox** : rien, comme VISUAL EFFECTS OFF.
3. **Fenêtre ou scène** : reconnues au masque du HUD (`HudMask`, posé par les fenêtres et les scènes) ou à la caméra prise. Une fenêtre qui ne poserait pas de masque ne serait pas vue.
4. **3 minutes avant la première pluie** : comptées depuis l'arrivée dans le jeu, pas dans la zone. 8 à 12 minutes : d'un début au suivant. 60 à 100 s : depuis la fin du dernier moment, dans toutes les zones.
5. **Zone quittée en plein moment** : fin propre (0,5 s ; pluie 1,5 s puis séchage), puis destruction, au lieu d'une destruction immédiate.
6. **Réglage allégé** : téléphone, PERFORMANCE MODE, ou appareil faible (`ShatterController.IsLowEnd`).
7. **Un regard aux conditions toutes les 0,25 s** pendant un moment : il commence à rapetisser au plus 0,25 s après la cause.
8. `PreRender` au lieu de `RenderStepped` (même instant, le nom actuel chez Roblox).
9. **La neige de Noël (zone 3)** de la note n'est pas dans le module livré : rien de codé.

## Lu dans la place DEV (Édition, 24/12)
- `Assets/FX/ZoneLife` : `FX_DryGrass`, `FX_Umbrella`, `FX_Rain` complets. **`FX_Crab` et `FX_Sleigh` absents** : zones 2 et 3 sans rien, sans message, jusqu'à leur pose.
- `Z10Origine` et `Z11Origine` : présents, sur `ServerStorage/_ZonesAVenir/Zone_10` et `Zone_11` (`ZoneMapService` les pose dans la map au démarrage). Zones 1, 2 et 3 : deux `Bounds` chacune, comme le module l'attend.

## Preuves
- Banc `zoneslife` : 296 vérifications, 0 échec. Vrai module et vrai contrôleur du démarrage à la fin ; vrais `EventThemeController`, `SkyController`, `ZoneGateController`, `HudMask`, Config. Couvre : chaque condition de départ, l'arrêt pour 16 causes (objet et pluie), intervalles, lumière au nombre près, nuit, thèmes (un et plusieurs), soirée, téléphone, qualité, réapparition, changement de zone, modèle ou repère absent, erreur simulée, coupé, commande sur chaque jeu.
- `zoneslifemut` : 65 mutants, un par règle, tous attrapés.
- Bancs voisins : 41 bancs verts, sur l'arbre `src` 940bc8df, celui du commit : `discovolcan`, `eventtop`, `petitsmonde`, `admin1612` et sa passe coupée, `l791`, `l880`, `l898`, `a318`, `a21-night`, `a21-hud`, `bulle1`, `a436`, `a442`, 12 bancs du panneau admin, et 15 plus anciens autour des arches, de la nuit et des admins. Quatre avaient dépassé leur délai (machine pleine), relancés ensuite avec un délai long, verts. Dossiers dans `C:\StealAShop\.lancements-bancs\` : `20261224-170249-fb024f4d`, `…-170253-fb024f4d`, `…-170258-fb024f4d`, `…-171801-88a55a19` (banc neuf et mutants), `…-180248-88a55a19`, `…-181648-88a55a19`, `…-182318-88a55a19`.
- Typecheck A/B (`scratchpad/zoneslife/`, refait après l'effacement de 16 h 21) : 28 / 1 avant, 28 / 1 après, aucune erreur nouvelle.

## Pas vérifié
Le rendu et la fluidité dans le vrai jeu, un vrai téléphone, la vraie commande de chat, les pièces chargées depuis Roblox au premier passage. Risque pour le joueur : P2 (visuel seul). Aucune fiche T- (rien des catégories obligatoires) ; le rendu se demande à Clément.

## Vu en passant, pas corrigé
`EventThemeController.revealing()` cherche `Opener` dans `RevealController.GetState()`, qui range ses scènes dans `Scenes` : il répond toujours non. La pluie d'un thème (CLOVERFALL…) ne s'éteint donc pas pendant l'ouverture d'un colis, contrairement à ce que dit son en-tête.

## Fiche d'essai (DEV ou Studio, 3 minutes)
- **Préparer** : aller dans la rue de la zone 1, aucune fenêtre ouverte, de jour.
- **Faire** : taper `/moment` dans le chat ; recommencer en zones 10 et 11 (onglet Teleport du panneau admin) ; pendant la pluie, entrer dans un magasin.
- **Observer** : le parapluie, la boule d'herbes, puis la pluie ; en entrant, elle s'arrête en 1,5 s, le sol sèche et le ciel redevient comme avant en 12 s.
- **Problème si** : un objet reste à l'écran, disparaît d'un coup, ou la lumière reste grise.

## Suite du 24/12 au soir : zones 5 à 12
- Module de Clément repris de `origin/main` (`5cb6857f`), tel quel. Empreinte SHA-256, fins de ligne LF : `d59a5e72b251d1a9c70b5761de695448dc438a15bbce05ce2420981d5cbf68a0`.
- `Config/ZoneMoments` : rover (5), amphore (6), grue en papier (7), hamster (8), bouclier (9), bébé dragon (11), raie manta (12), au repère `ZoneLife.Middle` ; boule d'herbes et pluie gardent `ZoneLife.Origin`. Modèle absent : rien.
- **Ptérodactyle (4)** : sa ligne porte `Off = true`. Le rallumer = retirer ce mot. `/moment` y répond « it is not approved yet ».
- **Zone 11, deux ambiances** : une seule à la fois. Quand les deux peuvent partir, la pluie passe devant (elle est rare). `/moment` joue l'une, puis l'autre.
- La pluie peut donc partir un peu après ses 3 minutes : elle attend, comme un objet, 60 à 100 s après le dernier bébé dragon.
- Banc `zoneslife` : 381 vérifications ; en plus, la place de chaque objet dans sa rue, et les pièces attendues par la Config comparées à celles que le module demande vraiment. 75 mutants.
- Tuto : aucun moment, gardé (accord du chef).
