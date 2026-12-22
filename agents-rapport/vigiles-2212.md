# Lot J : vigiles qui sifflotent, donnent l'alerte et dorment sur une chaise (L-987, 22/12)

Base a51521b2. Statut : Codé, Vérifié auto (faux Roblox). Rien poussé, aucune écriture dans Studio, aucun Play.
**Aujourd'hui rien ne change en jeu** : les neuf animations ne sont pas encore dans les modèles du DEV. Tout s'allume seul quand Clément les pose.

## Ce qui est codé

| Fichier | Rôle |
| --- | --- |
| `src/server/Services/Guard/Life.luau` (neuf) | Dit ce que fait le vigile de jour (attributs `GuardLife`, `GuardLifeAt`, `GuardLifeUntil`, `GuardLifeStore`), en lecture seule |
| `src/server/Services/GuardService.luau` | Charge ce module et l'appelle après chaque pas d'un vigile de jour |
| `src/client/Controllers/GuardLifeController.luau` (neuf) | Animations, notes, « ZZZ », sifflet, chaise, objets en main, son du sifflotement |
| `src/client/Controllers/ChaseFeelController.luau` | `Chase_Whistle` au marqueur `Whistle`, une fois ; secours à 2,5 s |
| `src/client/Controllers/WitnessController.luau` | Endormi : ni loupe ni « ! » |
| `Config/Guards.Life`, `Contract/Animations`, `Config/Features` | Valeurs, neuf noms (vigiles de magasin seulement), interrupteurs |

- `GuardLife` / `GuardLifeDev` = true. `GuardWhistleSound` / `…Dev` = false : le son attend l'écoute de Clément. En l'attendant, il sifflote sans bruit (visage et notes).
- `Guard/Life.luau` est un fichier en plus de la liste « Possède » : GuardService n'a plus de place pour une variable locale.
- `Sleep`, `DayPatrol`, `Notice`, `GuardViewController` et `Contract/Models` n'ont pas eu besoin de changer.

## Variantes neutres prises (« À trancher »)

1. Ronde à 10 avec `Walk` ; sifflotement et `GuardStrollIdle` pendant les pauses seulement. `GuardStroll` n'est pas jouée.
2. `WhistleRun` (`WhistleGiant` pour un vigile agrandi, donc tous aujourd'hui, échelle 1,5). `Whistle` n'est pas jouée.
3. Chaise sans collision, sans rayon, sans contact.

## Preuves

- Banc neuf `vigiles2212` : 279 vérifications, 0 échec. Six mutants, tous rouges.
- **Difficulté inchangée** : le vrai GuardService joue ronde, vol, poursuite, capture, sommeil, rachat et réveil (10 442 images). Places, directions, vitesses, attributs et captures sont identiques allumé, coupé et sans animations.
- Limite : ce déroulé tourne avec les interrupteurs d'avant la sortie (harnais de `sleepguards`). Le trot et la recherche d'aujourd'hui n'y sont pas ; pour eux, seul le choix de l'état est testé à part.
- Interrupteur coupé : aucun attribut, aucune animation, `Chase_Whistle` à 0,5 s comme avant.
- Joueur arrivé en cours : endormi au bon moment de la boucle, pas de sifflet en retard.
- Vigiles de nuit et police : `Guard/Life` n'est appelé que pour `kind == "Day"` ; leur liste d'animations est inchangée. Contrôlé par lecture, pas joué au banc.
- Typecheck dans mon dossier `tc-J` : 28 / 1 des deux côtés, aucune différence. `scratchpad/tc` jamais utilisé.
- Voisins, 8 lancés : `sleepguards`, `vigileretour`, `a68`, `a277`, `publicationpaires` verts. `l602`, `l616`, `vigile0812` rouges, à l’identique sur la base (17, 30 et 39 lignes ÉCHEC des deux côtés, mêmes textes) : ces trois ne sont pas dans la liste des anciens rouges. Lancés sur 6b225d9c ; ensuite, seul le contrôleur neuf a changé (pose du sifflet), qu’aucun d’eux ne charge.

**Coût** : pas mesuré sur un vrai téléphone (impossible sans Play). Sur PC, hors Studio : 2 à 12 µs par image et par vigile proche, 13 µs pour six endormis. Aucun rayon, aucun remote. Au plus par vigile proche : 3 notes, une chaise, un sifflet 0,7 s, 7 instances audio si le son est allumé. Au-delà de 80 studs : rien. À confirmer sur téléphone quand les modèles seront posés.

## Constats à trancher par Cantin

1. **Il sifflotera rarement** : environ une phrase toutes les 30 s (50 s avec le son), au lieu d'un silence de 6 à 15 s voulu par Clément. Les pauses durent 1,5 à 3 s : seules les phrases de 4 battements y tiennent, jamais celle de 4 s. Pour plus : des pauses plus longues, ou siffloter en marchant, mais cela touche à la ronde.
2. **`GuardHuh` se verra à peine** : il repart au trot après 0,25 s de réaction et le geste dure 1,8 s. Le garder entier retarderait le vigile.
3. **Le sifflet part à la vraie poursuite** (état `Chase`), pas quand il court déjà vers un joueur vu dans le magasin (il est encore en ronde pour le serveur).
4. L'objet de la main gauche est caché pendant toute la ronde, marche comprise, sinon il clignoterait à chaque pause.

## Valeurs V0 (non données)

- Démontage à 90 studs (montage à 80) : évite un clignotement à la limite.
- Secours du sifflet à 2,5 s : 1 s de départ + 0,27 s de marqueur + réseau.
- « ZZZ » : tailles 0,6 / 0,8 / 1, un toutes les 0,25 s, vie 1,6 s, éclatement 0,15 s. Les valeurs `signes_v2` de Clément ne sont pas dans le dépôt.
- Notes : écart de 0,8 stud à gauche et à droite, effacement sur 0,5 s, chute à 2 studs devant lui.
- Chute de la chaise : recul de 2,9 studs (la note), bascule en arrière sur son bord arrière.
- `GuardStrollIdle` et `GuardDoze` sont montées de la priorité Idle à Movement chez le client : sinon Roblox les mélange avec l'`Idle` que le serveur joue sans arrêt. L'animation n'est pas modifiée.

## À livrer par Clément

1. **Neuf objets `Animation`** dans `ReplicatedStorage/Assets/Guards/Guard_Z1` à `Guard_Z6`, dossier `Animations` :

| Nom | ID |
| --- | --- |
| `GuardStroll` (pas jouée) | 97810482416066 |
| `GuardStrollIdle` | 130477071941105 |
| `GuardHuh` | 123022897378646 |
| `GuardHush` | 94860911152232 |
| `Whistle` (pas jouée) | 112868117849523 |
| `WhistleRun` | 87980227839022 |
| `WhistleGiant` | 135239792882440 |
| `GuardDoze` | 116442368337674 |
| `GuardWake` | 136413835982412 |

2. **`Assets/Guards/Vigile_Accessoires`** : `Chaise` (Model, pivot en bas au centre, face avant vers −Z, taille d'un vigile à l'échelle 1) et `Sifflet` (Model avec une Part `Handle`).
3. **`Assets/UI/BB_GuardNote`** (BillboardGui, ImageLabel `Icon` = 125320538811192 et `IconDouble` = 75722005058307) et **`BB_GuardSnore`** (ImageLabel `Icon` = 78250423833369). Le code règle taille, `MaxDistance` 80 et `AlwaysOnTop`.
4. **Son, après son oui** : `Guard_Hum_1` (9120687323), `Guard_Hum_2` (9120687868), `Guard_Hum_3` (9120686929) dans `Assets/Sounds`, volume réglé sur l'objet ; puis on allume `GuardWhistleSound`.
5. Ronflement, grincement et chute de la chaise : aucun son choisi, rien n'est branché.
6. Absents du dépôt : `Vigile_sifflote_instants.json`, `tools/clement/vigile_pose_2026-12-22.luau`, `tools/clement/vigiles_retouches_2026-12-22.luau`.

Tant qu'une pièce manque, seul son morceau est absent. Le ContractChecker met les noms manquants en orange, pas en rouge.

## Pour la fusion

Ligne à ajouter au lanceur (fichier hors dépôt, pas touché) :
`"vigiles2212:$REPO/tools/ironix/bancs/vigiles2212-banc/run.sh:$REPO"`

## Ce que Cantin regarde en jeu (une fois les objets posés)

- Zone 1, devant la vitrine : pendant une pause, des notes montent ; il se tait le reste du temps.
- Se faire poursuivre : coup de sifflet au moment du geste, objet et lampe rendus ensuite.
- Acheter Sleeping Guards : chaise sous lui, « ZZZ » ; à la fin la chaise tombe et il repart.
