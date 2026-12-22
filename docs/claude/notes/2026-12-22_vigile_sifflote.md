Texte de liaison (sans numéro), proposition à valider par Cantin.

**Demande de Clément (22/12) : le vigile sifflote pendant sa ronde, donne un coup de sifflet quand il part en poursuite, et dort sur une chaise pendant « Sleeping Guards ».** Validé par Clément le 22/12 (« Vigile qui siffle, top », « les animations sont vraiment top »). `GuardHush` est ajoutée après, sur sa règle des silences : vue dans Studio le 22/12 sur le vigile de la zone 1 : la bouche se ferme et la marche reste belle. Tous les noms et marqueurs sont NOUVEAUX et proposés : ils ne sont pas dans `Contract/Animations.luau`. **Publié le 22/12, ID en bas.**

Vérifié dans Studio (LAB, Edit) : six animations filmées sur des copies des six vigiles, chacun dans un magasin de sa zone. `WhistleRun` et `WhistleGiant` n'ont pas été filmées dans Studio. Rien n'a été essayé en Play, aucun son n'est choisi.

**Ordre de livraison** : 1. Clément publie (validation déjà donnée). 2. Tu ajoutes les noms à `Contract/Animations.luau` (liste `Guard`) : sans cela, le ContractChecker fait une ligne rouge par vigile et par nom. 3. L'exécutant pose les objets avec `tools/clement/vigile_pose_2026-12-22.luau`, qui saute tout nom absent du contrat.

**Quand il fait quoi**
- **Il sifflote par phrases** : en `Patrol`, tant qu'il n'a repéré personne. Il s'arrête dès que `Notice` commence. Voir « Phrases et silences ».
- **Il s'assoit et dort** : seulement pendant le boost « Sleeping Guards 60s » (`Workspace.GuardsSleepEndsAt`), pas de sieste au hasard. Il n'y a pas d'animation « s'asseoir » : la chaise apparaît sous lui, avec un fondu de 0,3 s vers `GuardDoze`.
- **Il se réveille** : `GuardWake` pendant les 0,87 dernières secondes du boost, puis il reprend sa ronde. Il reste aveugle jusqu'à la fin, donc l'équilibre ne bouge pas. Boost racheté : retour à `GuardDoze` et à la chaise.
- **Réveil, par défaut (A)** : il dort jusqu'à la fin des 60 s, comme aujourd'hui ; aucun voleur ne le réveille. Le film montre un réveil suivi d'une poursuite : ne pas le coder. Clément n'a pas tranché, tout changement passera par lui.

**Phrases et silences (règle de Clément)** : il ne sifflote pas tout le temps.
- Une phrase dure 2 à 4 s : 4 ou 6 battements (2,4 ou 3,6 s), au hasard. Elle commence sur un `Beat`.
- Puis un silence de 6 à 15 s : 10 à 25 battements, au hasard. La ronde continue, sans son ni nouvelle note ; les notes en l'air finissent leur vie de 1,6 s.
- `GuardStroll` et `GuardStrollIdle` ne changent pas : leurs lèvres sifflent sur toute la boucle. Pendant un silence, jouer par-dessus **`GuardHush`** (visage seul : lèvres fermées, léger sourire), fondu 0,25 s, et l'arrêter en 0,25 s au début de la phrase suivante. Le corps, les yeux et les sourcils restent ceux de la boucle.
- Arrêter `GuardHush` avant `GuardHuh`, `Whistle*` et `GuardDoze`. `GuardHuh` finit les lèvres en rond : reprendre par une phrase, pas par un silence.
- Ronde avec `Walk` : `GuardHush` est inutile, `Walk` ne siffle pas des lèvres.

**Son étouffé derrière la vitre (règle de Clément)**
- Tant que la vitre n'est pas cassée (`Window`, attribut `Broken` à `false`), le sifflotement est étouffé, comme venant de l'intérieur. Il devient clair quand `Broken` passe à `true`, et de nouveau étouffé quand la vitre est refaite.
- Réglages et sons : partie « Sifflotement : réglages du son », plus bas. **Clément n'a pas encore écouté ces sons** : attendre son oui avant de les brancher.

Dans `<Modèle du vigile>/Animations` :

| Nom proposé | Durée | Boucle | Priorité | Marqueurs (s) | Quand la jouer (états de `GuardService`) |
|---|---|---|---|---|---|
| `GuardStroll` | 9,6 | oui | Movement | `Beat` toutes les 0,6 | `Patrol`, en marche, personne repéré (à la place de `Walk`) |
| `GuardStrollIdle` | 9,6 | oui | Idle | `Beat` toutes les 0,6 | `Patrol`, pendant une pause de ronde |
| `GuardHuh` | 1,8 | non | Action | `Freeze` 0,067 ; `Question` 0,533 ; `Resume` 1,8 | `Patrol`, début de `Notice` (la jauge « ? » démarre) |
| `Whistle` (sur place, puis course) | 1,133 | non | Action | `Whistle` 0,4 ; `Go` 0,9 | passage à `Chase` depuis l'arrêt |
| `WhistleRun` (haut du corps) | 1,0 | non | Action | `Whistle` 0,267 | passage à `Chase` en courant, par-dessus `Run` |
| `WhistleGiant` (haut du corps) | 1,0 | non | Action | `Whistle` 0,267 | comme `WhistleRun`, vigile agrandi |
| `GuardDoze` (sur une chaise) | 12,0 | oui | Idle | `Snore` 0,7 ; 2,7 ; 10,7 ; `Startle` 5,0 ; `Asleep` 10,167 | sommeil (`Guard/Sleep`), vigile de jour en ronde dans son magasin |
| `GuardHush` (visage seul) | 1,0 | oui | Action | aucun | par-dessus la ronde, pendant les silences |
| `GuardWake` | 0,867 | non | Action | `Wake` 0,1 ; `Stand` 0,4 | fin du sommeil |

**À trancher par toi**
1. **Vitesse de ronde.** Les pieds ne glissent pas à 3 studs/s × l'échelle du vigile ; `Guards.DayPatrol.Speed` vaut 10. À 3, il couvre moins de magasin : c'est plus facile pour le voleur. Variante neutre : siffloter seulement pendant les pauses de ronde (`GuardStrollIdle`), et garder `Walk` à 10 en marche. Ne pas accélérer la lecture : la mélodie se décalerait.
2. **`Whistle` ou `WhistleRun`.** `Whistle` retient le vigile 0,9 s : c'est de l'avance pour le voleur. `WhistleRun` ne change rien à l'équilibre.
3. **La chaise.** Aujourd'hui `Guard/Sleep` fige le vigile debout. Clément veut une chaise. Le modèle du film est prêt en Parts (`Assets/Guards/Vigile_Accessoires/Chaise`, posé par le script). Proposition : elle apparaît sous lui à l'endormissement (assise à 1,02 stud × l'échelle, dossier derrière lui) et disparaît 2 s après le réveil. Sans collision. Les policiers et les vigiles de nuit restent comme aujourd'hui.

**Visages : ils sont dans les animations, sans code.** Les têtes des vigiles ont un `FaceControls`. Les fichiers contiennent des pistes de visage (`NumberPose`) : bouche ronde sur chaque `Beat`, sourcil levé sur `GuardHuh`, joues gonflées puis dents serrées sur `Whistle`, yeux fermés et bouche ouverte sur `GuardDoze`. La grimace s'arrête à la fin de `Whistle` : pour la garder en poursuite, il faudrait republier `Run`. Barbes (Z2, Z3, Z4) et casques (Z5, Z6) cachent une partie de la bouche : là, les notes et le corps suffisent.

**Objets en main**
- Main gauche : cacher le hachoir (Z1), le sabre (Z2), la massue (Z4) et le bouclier (Z6) pendant `GuardStroll`, `GuardStrollIdle`, `GuardHuh`, `GuardDoze`, `GuardWake` et `Whistle*` : ils traverseraient les jambes ou la tête. Les remettre en poursuite, après le sifflet.
- Main droite : cacher la lampe pendant le sifflet seulement. Sifflet jaune soudé à cette main, visible de 0,13 à 0,93 s (`Whistle`) et de 0,1 à 0,83 s (`WhistleRun`). Modèle : `Assets/Guards/Vigile_Accessoires/Sifflet` ; son `Handle` se soude à `RightHand` sans décalage, après `ScaleTo` à la taille du vigile.
- Le faisceau vient du bassin (`Guard/Flashlight`) : la lampe qui balance ne change pas la détection.

**Ronde**
- 100 battements par minute, un pas par battement : la phrase part sur un `Beat`, elle reste en mesure avec les pas.
- Marche et pause : fondu 0,3 s, sur un `Beat` si possible.
- Notes, pendant une phrase seulement : 3 au plus, une par `Beat`, vie 1,6 s, montée de 2,5 studs. Gabarit proposé `BB_GuardNote` (images `Icon` et `IconDouble`). Côté client seulement.

**Rupture**
- L'arrêter, jouer `GuardHuh`, couper la mélodie à `Freeze`. Les notes en l'air se figent 0,2 s puis tombent au sol devant ses jambes, côté caméra, et s'effacent vers 1,5 s. Le « ? » reste celui de `BB_Witness` : ne pas en ajouter un second.
- Rien vu : `GuardStroll` reprend à l'image 0 sur `Resume`, avec une phrase. Joueur repéré : couper vers 0,9 s et passer à `Whistle` (fondu 0,12 s).
- `Notice` le fait tourner puis trotter après `ReactTime` : `GuardHuh` se coupe dès que le trot commence.

**Alerte** : le « ! » reste celui de `BB_Witness`. Le son du sifflet part du marqueur `Whistle`, à la place de `ChaseFeel.WhistleDelay`.

**Sommeil**
- Gabarit proposé `BB_GuardSnore`. Cacher la loupe de `BB_Witness` pendant le sommeil.
- « ZZZ » : trois lettres par `Snore`, de plus en plus grandes, sur le côté de la tête. Elles éclatent sur `Startle` et sur `Wake`. Jamais de « ! » pendant qu'il dort, même au sursaut : il ne repère personne.
- Ronflement coupé net à `Startle` et au lancement de `GuardWake`.
- Réveil : la chaise part de 2,9 studs en arrière et tombe entre 0,1 et 0,43 s, pour libérer ses jambes. Puis reprise de la ronde (choix A).
- Ne pas confondre avec `Player/Sleep`, qui est l'animation du joueur.

**Signes et plafond** : dans les zones 4, 5 et 6, un signe au-dessus de la tête entre dans le plafond.
- `AlwaysOnTop = true` seulement si le joueur est dans le même magasin (attribut `StealthStore`), sinon `false` : le mur cache le signe, la vitre le laisse voir.
- `MaxDistance` 80 en plus. Seul, il ne suffit pas : le vigile peut être à quelques studs derrière la façade.
- Règle déduite du code, pas encore essayée en jeu.

**Sons à prévoir** (aucun n'est validé)
- Sifflotement humain, en phrases de 2,4 et 3,6 s à 100 battements par minute, 3D sur le vigile. Pas de boucle continue.
- Coup de sifflet, sur `Whistle` : l'actuel `Chase_Whistle` convient peut-être.
- Ronflement, sur chaque `Snore`.
- Petit grincement de chaise sur `Startle` ; chaise qui racle puis tombe, à 0,1 et 0,43 s de `GuardWake`.

Instants pour les sons : `Vigile_sifflote_instants.json`.

**Ajouts de la v2 (propositions, valeurs dans `signes_v2` de `Vigile_sifflote_instants.json`)**
- « Z » : un trio par `Snore`, un petit, un moyen, un grand, en diagonale, sans chevauchement.
- Vigiles des zones 1, 2, 3, 4 et 6 : retouches d'accessoires prêtes (`tools/clement/vigiles_retouches_2026-12-22.luau`), à poser après l'accord de Clément. Aucun nom de modèle, d'os ou d'accessoire ne change.


---
**Sifflotement du vigile : réglages du son** (sans numéro, proposition). Complète `Captures/2026-12-22_Animation_vigiles/TEXTE_POUR_CANTIN_vigile_sifflote.md`, qui dit quand il siffle. Rien n'a été entendu ni essayé en Play : valeurs de départ, à régler à l'oreille.

**Sons** (bibliothèque Roblox, compte ProSoundEffects, à jouer par ID, rien à publier)

| Phrase | ID | Durée |
|---|---|---|
| 1 | 9120687323 | 2,7 s |
| 2 | 9120687868 | 2,5 s |
| 3 | 9120686929 | 4,0 s |

Même siffleur pour les trois. Jamais deux fois la même phrase de suite. L'animation suit la durée du son : `GuardHush` reprend quand le son finit. Clément doit d'abord confirmer à l'écoute que ce ne sont pas des airs connus. Secours sans air : 9126217791 (3,7 s).

**Montage, côté client, un par vigile qui siffle**
`AudioPlayer` → `AudioFilter` → `AudioFader` → `AudioEmitter` (parent : `Head` du vigile), reliés par des `Wire`. Il faut un `AudioListener` et un `AudioDeviceOutput` chez le joueur, sinon un `AudioEmitter` reste muet.

| Réglage | Étouffé (`Broken` = false) | Clair (`Broken` = true) |
|---|---|---|
| `AudioFilter.FilterType` | `Lowpass12dB`, `Q` 0,707 | le même |
| `AudioFilter.Frequency` | 1100 | 20000 |
| `AudioFader.Volume` | 0,6 | 1 |

- **Vitre cassée** : passage en 0,2 s, même en pleine phrase, sans relancer le son. Fréquence en progression géométrique, volume en ligne droite.
- **Vitre refaite** : retour à l'étouffé en 0,5 s.
- **Distance** : `AudioEmitter:SetDistanceAttenuation({ [0] = 1, [15] = 1, [30] = 0.6, [50] = 0.25, [75] = 0 })`. Au-delà de 75 studs, ne pas lancer la phrase.
- **Silence entre deux phrases** : 6 à 15 s, au hasard. Premier silence au hasard aussi, pour que deux vigiles ne partent pas ensemble.
- **Repéré (`Freeze`)** : volume à 0 en 0,08 s, puis `Stop`.


## ID publiés au nom du groupe (Clément, 22/12)
| Nom | ID |
|---|---|
| `Guard_GuardDoze` | 116442368337674 |
| `Guard_GuardHuh` | 123022897378646 |
| `Guard_GuardHush` | 94860911152232 |
| `Guard_GuardStroll` | 97810482416066 |
| `Guard_GuardStrollIdle` | 130477071941105 |
| `Guard_GuardWake` | 136413835982412 |
| `Guard_Whistle` | 112868117849523 |
| `Guard_WhistleGiant` | 135239792882440 |
| `Guard_WhistleRun` | 87980227839022 |
| `FX_Vigile_Note` | 125320538811192 |
| `FX_Vigile_Notes` | 75722005058307 |
| `FX_Vigile_Z` | 78250423833369 |
