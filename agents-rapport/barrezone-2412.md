# Barre vers la zone suivante, version 2 (24/12, L-1005)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. `ZoneGoalV9` : éteint en PROD, allumé au DEV. Le modèle neuf (`Design = "v9"`) n'est pas encore posé : d'ici là, tout est comme avant.

## Ce que voit le joueur
- **Sur le tapis** : « ZONE 2 · 1.8K / 3K » en haut ; toute la carte se remplit, aux couleurs de la zone.
- **Les « + »** partent autour de lui, une fois à gauche, une fois à droite, et volent jusqu'au bout du remplissage. À l'arrivée, la barre, son nombre et le compteur Speed montent ensemble, et la carte pousse un petit coup.
- **Zone atteinte** : le « + » qui remplit la barre est le dernier à partir. 0,10 s après son arrivée : flash, étoiles, « ZONE 2 UNLOCKED! », 4 s ; puis la zone suivante grossit depuis son centre.
- **Tout ouvert** : « NEW ZONE: 2d 04h 12m » ou « NEW ZONE SOON » ; les gains se montrent comme aujourd'hui.

## Comment ça marche
- La Speed vient du serveur, rien n'est calculé chez le joueur. Ce qui n'est pas encore arrivé est retranché de l'affichage : la barre et le compteur finissent exactement sur la valeur du serveur.
- L'horloge du tapis (`TreadmillRhythm`), les foulées, les bulles et le tic ne changent pas : ses gains sont seulement regroupés, 5 vols par seconde au plus.
- Fichier neuf : `Controllers/UI/ZoneGoalFx.luau` (tout ce qui bouge ; une seule boucle, branchée seulement quand quelque chose bouge). Valeurs de la note : `Config/TreadmillFX.ZoneGoal`.
- Pris en plus de la liste : `UI/TopSpace.Taken` a un troisième argument facultatif, l'échelle du moment. Sans lui, les 120 % de la fête faisaient partir la barre quand une grande annonce est juste à côté.

## Cas limites (tous au banc)
- **Descente**, en sautant ou avec `TreadmillMoveExit` : les « + » en vol arrivent. Ensuite la barre reste, comme aujourd'hui, ou s'en va si `TutoAfterGuide` est allumé.
- **RUN!, annonce, entrée de zone, fourgon** : la barre laisse la place ; ce qui volait rétrécit en 0,12 s. Une fête coupée n'est pas rejouée ; une zone atteinte pendant ce temps est fêtée au retour.
- **Deux zones d'un coup** : une fête, la plus haute. **Vitesse déjà acquise** : aucune fête à l'arrivée.
- **Pendant la fête** : les gains se montrent autour du joueur, comme aujourd'hui.
- **Effets réduits ou VISUAL EFFECTS OFF** : ni vol, ni poussée, ni flash, ni étoile ; « ZONE n UNLOCKED! » s'affiche quand même.
- Renaissance, trail mis pendant les vols, HUD recopié, interrupteur ou rythme coupé en route, modèle incomplet.

## Écarts avec la note de Clément, et V0
1. **« Petit éclat blanc »** : la note ne donne ni taille ni durée. Pris : une étoile blanche de 14 px, 0,18 s, le temps de la poussée.
2. **Bandeau caché** : la note dit que les « + » vont au compteur Speed « comme aujourd'hui ». Aujourd'hui ils sortent autour du joueur, sans voler. Laissé tel quel.
3. **Ordinateur** : toutes ses distances en px (départ, courbe, étoiles) sont multipliées par 1,75, comme la carte. Tablette et console : échelles d'avant (1,2 et 1,27), la note n'en parle pas.
4. **Montants** : à ×1, un « + » par seconde porte le double (« +50 +50 +50 +50 +100 »), car le tapis fait 6 gains par seconde et la note 5 vols.
5. **Étoiles** : 46 partout, 20 sur un appareil modeste (`ShatterController.IsLowEnd`). La taille de 14 px est celle de l'image, marge comprise : c'est ce qu'on voit dans sa vidéo.
6. **Sortie du bandeau** : la note n'en parle pas ; il remonte en 0,25 s, comme avant.
7. **Aucun son** : à choisir par Clément, comme il l'écrit.

## Lignes de contrat (`Contract/UI.luau`, éléments de `BB_TreadmillGoal`)
```lua
		-- L-1005 (barre version 2, Features.ZoneGoalV9) : attribut Design = "v9" sur BB_TreadmillGoal ; attribut Theme (ColorSequence) sur
		-- Monuments.Zone2 à Zone12. PlayerHead n'y est plus.
		{ Path = "Panel.Progress.Fill.Art", Class = "GuiObject", Optional = true, Note = "barre version 2 : couleurs du modèle dans toutes les zones" },
		{ Path = "BandOpen.OpenBar.OpenArt", Class = "GuiObject", Optional = true, Note = "barre version 2 : fête aux couleurs du modèle" },
		{ Path = "BandOpen.OpenFull", Class = "TextLabel", Optional = true, Note = "barre version 2 : « ZONE 2 » et « UNLOCKED! » côte à côte" },
		{ Path = "Flash", Class = "GuiObject", Optional = true, Note = "barre version 2 : pas de flash" },
		{ Path = "Star", Class = "ImageLabel", Optional = true, Note = "barre version 2 : ni étoiles ni éclat" },
		{ Path = "GainFly", Class = "GuiObject", Optional = true, Note = "barre version 2 : les « + » restent autour du joueur" },
		{ Path = "GainFly.Amount", Class = "TextLabel", Optional = true, Note = "barre version 2 : « + » sans nombre" },
```
`Art` et `OpenArt` doivent avoir un `UIGradient` enfant.

## Vérifié
- **Banc neuf `barrezone9`** (2 371 contrôles, PC et téléphone) : vrais contrôleurs, 60 images par seconde, modèle refait d'après la note.
  - Vols : temps et courbes image par image, départs, sommes exactes de ×1 à ×20 et à 23, 30 et 60 images par seconde.
  - Douze zones : couleurs, textes, fête, étoiles, zone d'après, tout ouvert.
  - Descentes à onze moments d'une seconde, dans quatre réglages ; RUN! à douze moments.
  - Les 220 suites de deux cartes du banc `hautecran`, avec cette barre, ses « + » et ses fêtes : jamais l'une sur l'autre.
- **Coupé, ou modèle d'avant** : 1 110 images du même parcours comparées au commit de base (`2471646c`), PC et téléphone, toutes les propriétés du HUD identiques. Cadence du tapis : 1 260 images identiques, barre allumée ou coupée.
- **`barrezone9mut`** : 58 mutants, un par règle.
- Typecheck : 28 et 1, comme avant.
- Lancements, sur l'arbre `src` du commit `cdfaeeff` (`src` n'a pas changé ensuite) :
  - `.lancements-bancs/20261224-203348-cdfaeeff`, 12 SUCCES : `barrezone9 barrezone9mut barrezone8 hautecran hautlibre treadmillgoal hud2212 tapisrythme bullerythme hud1612 hudappareil tapisscatter` ;
  - `.lancements-bancs/20261224-203747-cdfaeeff`, 12 SUCCES : `tapissoncalme sonsbulles a480 a507 bandeaux fideliteui fidelitemonde eventtop centreui ecransvol dixminutes bullegardee` ;
  - `.lancements-bancs/20261224-204040-cdfaeeff`, 11 SUCCES : `a232 a217 a50 a65-sign l794 l816 l842 coteobjet sortietapis petitssons adminv6`. `hautecranmut` y a rougi : son mutant `barre` visait une ligne que j'ai changée ; je l'ai remis sur la nouvelle ligne, même mutation ;
  - `.lancements-bancs/20261224-204414-bf75728e`, 12 SUCCES : `hautecranmut bandeau2212 panneaux1612 sons1412 f069 a472 a521 tutosaut bulleseule bullegratuite tapisneufs a414`.

## Bancs à jouer sur l'ensemble fusionné
Ils chargent au moins un de mes fichiers, pas joués ici :
`a538 a17-shelf a33 a47 a52 a77 a83 a97 a196 a225 a233 a250 a252 a263 a269 a276 a277 a278 a280 a281 a289 a295 a299 a301 a304 a306 a307 a308 a400 a406 a410 a421 a433 f73c1 f70c3 f70c4 adminv6coupe tutov5 p1tuto p1eco ecransvolmut centreuimut eventtopmut offresmoment offresmomentmut quetesnuit quetesnuitmut sortietapismut finitions2412`

## Question
Hors du tapis, la barre reste à l'écran, à sa taille entière (560 × 101 px sur PC) : `NextZoneOffMatHidden` ne la cache que si `TutoAfterGuide` est allumé, et il vient d'être éteint. C'est le comportement d'aujourd'hui, laissé tel quel. Clément la voulait seulement sur le tapis (note v8 du 23/12) : la cacher ailleurs, sauf pour fêter une zone ?

## Risque
P2 : affichage seul, rien n'est envoyé au serveur. Le modèle réel n'a pas pu être essayé : ses `ZIndex` et la largeur de son `Art` se jugent en jeu.

## À jouer (DEV, 3 min, au téléphone puis sur PC, une fois le modèle posé)
- **Préparer** : `ZoneGoalV9` est allumé au DEV ; un compte sous 3K de Speed, tuto fini.
- **Faire** : monter sur le tapis jusqu'à la zone 2 ; prendre une bulle ; descendre en plein vol ; remonter.
- **Observer** : les « + » vont au bout du bleu, le nombre et le compteur montent ensemble, « ZONE 2 UNLOCKED! » une fois, puis la zone 3 en rouge.
- **Problème si** : un « + » reste à l'écran, le compteur reste en retard après la descente, ou les étoiles passent devant la carte.
