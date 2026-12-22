# Lot K : prendre et poser, l'objet reste dans les mains (L-989)

Base a51521b2. Interrupteur `CarryInHands` / `CarryInHandsDev` = true ; coupé = exactement comme avant.
Statut : Codé · Vérifié auto. Jamais vu en Play.

## À savoir d'abord
- **La référence du trajet manque.** `tools/clement/gestes_scene_lab_2026-12-22.luau` (table `TRAJET`, fonction `objet`) n'est dans aucun commit ni dossier du PC. Le trajet vient du texte de la note et des mains lues à chaque image. Il n'a donc pas été comparé à celui que Clément a validé.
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
| `SettleTime` 0,10 s | « glissé court » de la note, sans durée donnée |
| `LateWait` 0,05 s | au-delà, un marqueur est tenu pour absent |
| `MaxReach` 40 studs | gros objets pris de loin compris |
| `FirstPerson` 1,5 stud | sinon l'objet remplit l'écran |
| `PushMax` 4 studs | l'objet énorme ne part pas loin devant |
| `MaxTime` 2 s | sécurité |

`LiftAt` 0,10, `ReleaseAt` 0,20 et `Approach` 0,05 viennent de la note ; les deux premiers servent à anticiper, le marqueur fait foi.

## Demande à Clément
1. Pousser `tools/clement/gestes_scene_lab_2026-12-22.luau`, pour comparer le trajet.
2. Dire si l'avancée devant le visage lui convient.
3. Rien à poser : `Grab` et `Place` sont déjà dans `ReplicatedStorage/Assets/Animations/Player` (v2818), marqueurs relus.

## Ce que Cantin regarde en jeu
Prendre un objet dans un magasin : il ne disparaît jamais, passe devant le visage, se pose sur la tête, face vers la caméra. Puis le poser au sol et sur un présentoir : il descend des mains à sa place. Refaire avec un très gros objet.
