# Lot K : prendre et poser, l'objet reste dans les mains (L-989)

Base a51521b2, puis 77ccfd29 pour le trajet de Clément. Interrupteur `CarryInHands` / `CarryInHandsDev` = true ; coupé = exactement comme avant.
Statut : Codé · Vérifié auto. Jamais vu en Play.

## 22/12, 2e passage : le trajet de Clément remplace le nôtre
Sources : sa réponse chiffrée (liaison, L-989), puis `tools/clement/gestes_scene_lab_2026-12-22.luau` (`TRAJET.Haut`, `objet`, `X.ecarts`).

**Prise** : à `Lift` les mains tiennent l'objet à la hauteur où il est posé, à `Grab` par le dessous (`TRAJET.Haut`) ; avance = profondeur / 2 + 0,18, sans plafond ; recul quand le bas dépasse 5,45 studs au-dessus des pieds, en avance / 60 s (0,03 à 0,25). **Pose** : l'inverse, l'avance part dès le début de `Place`. **Plus de 20 studs** : tout droit en 0,25 s. `PushMax`, `SettleTime` et l'avancée calculée sur la tête ont disparu.

### Là où sa réponse et son fichier se contredisent (la réponse gagne)
| Sujet | Fichier | Réponse, codée |
| --- | --- | --- |
| Avance | varie (`TRAJET.Fond`), l'objet part de sa place exacte | la même du début à la fin |
| Recul | commence vers 0,20 s, fini à `Grab` | commence quand le bas passe 5,45 (vers 0,22 à 0,23 s), finit après `Grab` |
| Pose | l'objet quitte la tête à 0,067 s | il avance dès 0 s |

Hauteurs identiques. Écart horizontal pour 1,4 stud : 0,4 au plus jusqu'à 0,217 s, puis 0,98 à `Grab` (0,70 devant au lieu de 0,28 derrière) : c'est l'effet direct de la règle des 5,45.

### V0 du code, à signaler à Clément (rien dans ses textes)
1. **Pose d'un objet de plus de 7,7 studs** : à 60 studs/s l'avancée dure plus longtemps que les mains ne restent en haut (0,067 s). L'objet attend à 5,45 studs la fin de l'avancée, puis rattrape les mains en 0,05 s. À 20 studs, il ne lui reste que 0,03 s pour descendre : ce sera brusque.
2. **Prise d'un gros objet** : l'avance le fait partir vers l'avant en 0,05 s avant `Lift` (environ 6,5 studs pour 14 de profondeur). C'est sa règle appliquée ; à juger en jeu.
3. **Pose de plus de 20 studs** : 0,25 s à partir de l'arrivée de l'objet, donc il se montre un peu après `Release` (0,20 s). C'est la seule exception à « montré à `Release` ».
4. **Objet en retard (réseau) ou venant de la main** : il rejoint le trajet en 0,08 s ; s'il passe sous la tête du joueur, il s'avance d'abord et monte ensuite. Même détour à la fin de la pose.
5. Si le bas n'atteint jamais 5,45 (autre taille d'avatar), le recul part à `Grab`. Le seuil suit la taille du joueur ; 5,45 exactement pour l'avatar standard.
6. Hauteur des mains à `Lift` (2,64) et à `Release` (2,52) : mesurée dans les animations publiées, écrite en chiffres. À relire si Clément republie `Grab` ou `Place`.

### Preuves
- `prendre` : 201 vérifications, 0 échec (allumé, coupé, 13 mutants rouges, dont avance plafonnée, recul trop tôt, pose sans avance, 25 studs dans les mains). 687 s quand la machine est chargée.
- Référence : `tools/ironix/bancs/prendre-banc/reference.py`, écrite à partir de ses chiffres, de son fichier et du présentoir de son film (relu dans le DEV, lecture seule) ; elle ne lit jamais `src`. Profondeurs 0,2 ; 1,4 ; 3 ; 5 ; 7 ; 10 ; 14 ; 20 ; 25 : 13 instants à la prise, 11 à la pose, à 0,03 stud près. Les V0 1, 3 et 4 y sont recopiées : pour elles, le banc prouve seulement que le code fait ce qui est écrit ici.
- Attentes changées exprès (copie `tests.mains.luau.avant-L989`) : avance exacte au lieu d'un maximum, 3 studs = 1,68 au lieu de 2,2 au plus, objet de 60 studs jamais dans les mains, objet du rayon placé à la hauteur des mains (- 0,36 au lieu de - 0,40).
- Voisins : carrynotlost, carryzoom, perf3, a220, l755 verts du premier coup ; portes arrêté par le délai de 600 s sous charge, vert relancé seul. Tous sur le commit c1f3215d (arbre src e40a3cf5).
- Typecheck A/B : 28 / 1 avant et après, aucune erreur nouvelle.

### Limite connue
Réponse du serveur en moins de 0,03 s (Studio seulement) : à la pose depuis la main, l'objet touche encore la tête pendant une image. Non exigé par le banc.

# Premier passage (trajet remplacé ci-dessus ; le reste est valable)

## À savoir d'abord
- **Dépassé (fichier reçu).** **La référence du trajet manque.** `tools/clement/gestes_scene_lab_2026-12-22.luau` (table `TRAJET`, fonction `objet`) n'est dans aucun commit ni dossier du PC. Le trajet vient du texte de la note et des mains lues à chaque image. Il n'a donc pas été comparé à celui que Clément a validé.
- Ce qui l'appuie : dans l'animation publiée (lue dans la place DEV, lecture seule), le milieu des mains est à 0,84 stud au-dessus du centre de la tête au marqueur `Grab`, exactement la pose du serveur (0,59 + `HeadGap` 0,25). Le dessous de l'objet suit donc le milieu des mains.
- **Un écart au « milieu des mains », à faire juger par Clément.** Centré entre les mains, un objet, même mince, toucherait la tête entre 0,17 et 0,23 s. La note demande aussi qu'il ne la traverse pas : il est avancé du strict nécessaire (0,28 stud pour un objet de 0,2 stud de profondeur, 0,88 pour 1,4 stud, 4 au plus). Au-delà d'environ 7 studs de profondeur, l'objet traverse encore la tête.

## Fait
- Prise (`Controllers/Carry/HandPath.luau`, neuf ; `CarryController`) : l'objet reste à sa place, glisse vers les mains 0,05 s avant `Lift`, les suit jusqu'à `Grab`, se pose sur la tête. C'est le vrai `CarryVisual`, par le `C0` local de sa soudure, rendu au serveur à la fin.
- Pose : une copie locale va de la main à la place finale ; l'objet posé ne se montre qu'à `Release`. La copie est toujours détruite.
- Demi-tour fixe dans `CarryService.weldToHead` (accroche dans le lot E : 3 lignes ajoutées, 2 changées), vu par tous. Un objet tenu en main (Tool, `HeldItemService`) n'est pas concerné.
- `Contract/Animations` : champ facultatif `Start` (`Lift`, `Lower`). Le ContractChecker ne le lit pas : aucune ligne rouge possible.
- **Ajout** : l'invite « Display » d'un présentoir ne jouait aucun geste ; elle joue maintenant `Place`, et donc aussi son son `Place_Release`.

## Cas couverts
- Même trajet : rayon (objet sorti d'un colis), présentoir et sol d'une boutique, objet tombé.
- Réseau lent (jusqu'à 0,3 s), refus, objet énorme, objet pris de biais, éjection, mort, autre objet posé au même moment.
- Comme avant (caché jusqu'à `Grab`) : première personne, personnage sans mains R15, marqueur `Lift` absent, place de départ inconnue ou à plus de 40 studs.
- Pris de biais, l'objet se tourne pendant le glissé de 0,05 s d'avant `Lift`, jamais dans les mains.
- Objet à deux mains : pas de cas à part ; le trajet ne dépend pas de la tenue.

## Non couvert
- Pose par un clic (`PlaceItemAuto`) ou l'inventaire sur un présentoir : toujours sans geste (`InventoryController`, hors lot).
- Le marqueur `Lower` n'est pas lu : avant lui, les mains sont déjà sur la tête, le trajet les suit.
- La caméra du porteur n'a pas été vérifiée.

## Preuves
- Banc neuf `prendre` : 96 vérifications, 0 échec ; allumé, coupé, 7 mutants rouges. Vrais `CarryController`, `HandPath` et `CarryService` ; `AnimationController` et le moteur Roblox sont des faux.
- Voisins verts : carrynotlost, perf3, portes, carryzoom, a220, l755. Désactivés de longue date : a17-carry, a41-carry.
- **a158 rouge, à l'identique sur la base** a51521b2 (journaux comparés) : 1 échec sur 36, « bloc V0 d'un objet (1,2 stud), à la couleur de la rareté ». Vert le 18/12, absent de la liste des rouges anciens : cassé entre-temps par autre chose, cause non cherchée.
- Typecheck A/B dans `scratchpad/tc-K` : 28 / 1 avant et après. `scratchpad/tc` jamais utilisé.
- `prendre` est inscrit au lanceur commun ; il y sera « introuvable » depuis C:\StealAShop tant que la branche n'est pas fusionnée.

## V0 (`HandPath.Values`)
| Valeur | Raison |
| --- | --- |
| `JoinTime` 0,08 s | objet arrivé après `Lift` : il rejoint les mains avant `Grab` |
| `LateWait` 0,05 s | au-delà, un marqueur est tenu pour absent |
| `MaxReach` 40 studs | gros objets pris de loin compris |
| `FirstPerson` 1,5 stud | sinon l'objet remplit l'écran |
| `MaxTime` 2 s | sécurité |

`LiftAt` 0,10, `ReleaseAt` 0,20 et `Approach` 0,05 viennent de la note ; les deux premiers servent à anticiper, le marqueur fait foi.

## Ce que Cantin regarde en jeu
Prendre un objet dans un magasin : il ne disparaît jamais, monte devant le visage, recule sur la tête sans la traverser. Le poser au sol et sur un présentoir : il part devant, puis descend à sa place. Refaire avec un très gros objet : dire si le départ vers l'avant (prise) et la descente (pose) sont trop brusques.
