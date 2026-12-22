# Prime sur le voleur en série (idée 3 du 22/12)

**Statut : codé, vérifié auto, éteint partout (`ThiefBounty = false`, `ThiefBountyDev = false`).** Cantin n'a pas encore choisi cette idée. Base 20759540. Aucun Play, rien écrit dans Studio, rien poussé.

## Ce que le joueur verrait, une fois allumé

1. Un joueur réussit 5 vols d'affilée : tout le serveur lit « BOUNTY on Bob: 5 steals in a row! » dans l'annonce existante. La petite ligne dépend du lecteur :
   - un chasseur : « Hit them outside the safe zone while they carry an item: $12K! », avec **sa** prime à lui ;
   - qui n'y a plus droit aujourd'hui : « No bounty left for you on this thief today. » ;
   - le voleur : « That's you! Every steal raises it. Don't get hit! »
2. Chaque vol de plus fait monter la prime ; le voleur est prévenu. Nouvelle annonce tous les 5 vols.
3. Le frapper dans la rue pendant qu'il porte un objet paie le chasseur. Le voleur ne perd que son objet et sa série, comme aujourd'hui.

## Valeurs V0, à choisir par Cantin (`Config/Bounty`)

| Règle | V0 |
| --- | --- |
| Ouverture | 5 vols réels |
| Montant | 120 s du revenu du chasseur, + 30 s par vol, 300 s au plus (11e vol) |
| Plancher (chasseur sans revenu) | 50 $ par minute, celui des récompenses : 100 $ |
| Limite par couple de joueurs | 1 par jour UTC, dans les deux sens |
| Limite par joueur | 10 par jour, touchées ou subies |

- **Vol réel** : la série de `StealStreakService`, moins les vols répétés chez une même victime. Deux complices qui se volent à tour de rôle ne la font pas monter.
- Les bonus temporaires du chasseur (boost ×2 argent, événement) ne gonflent pas la prime ; les bonus permanents comptent.
- Un voleur encore protégé comme débutant (bouclier de 10 min ou protection contre le vol de 15 min) n'a pas de prime.

## Gain maximal des complices (vrai Config, mesuré par le banc)

Hypothèse la plus favorable pour eux : une série de 11 vols finie chaque minute pendant une heure.

| Cas | Primes | Gain du chasseur le mieux servi, comparé à une heure de son revenu normal |
| --- | --- | --- |
| Deux complices, une heure | 1 | 300 s, soit **8,3 %** ; rien de plus le reste du jour |
| Six joueurs qui se relaient | 15 en tout | 5 × 300 s, soit 41,7 %, une fois par jour |
| Plafond d'un jour, sur plusieurs serveurs (calculé) | 10 | 10 × 300 s, soit 50 min de revenu |

À minuit UTC le compteur repart : deux complices peuvent toucher 2 primes dans la même heure (16,7 %, calculé).

## Code

- `src/server/Services/BountyService.luau` (neuf), `src/shared/Config/Bounty.luau` (neuf), bloc en fin de `Config/Features`.
- Champ facultatif `BountyDay` du profil : `{ Day, Pairs }`, 10 entrées au plus, écrit au versement seulement, dans les deux profils. Absent d'un ancien profil, sans changement de version ; un champ abîmé est réparé.
- **Aucune ligne changée** dans `StealStreakService`, `BatService`, `PvPService` : écouteurs et attribut existants. La zone safe est lue par `BatService._Gear.InSafeZone`, déjà utilisé par `GearService`.
- Versement par `Prize/Grant`, comme les quêtes et la roue. Télémétrie : genre existant `HeistBonus`, SKU `Bounty`.

## Preuves

- **Banc neuf `prime`** : 132 vérifications, 0 échec (validé sur l'arbre `src` du commit, 66e94790).
  - Partie « vol » : vrais coups de batte et vrais vols entre joueurs, avec les vrais `BatService`, `PvPService`, `CarryService`, `StealStreakService`.
  - Partie « profil » : vrais `DataService`, `UnboxService`, `MonetizationService`, `Prize/Grant` et vrai Config. Montants, jour suivant, changement de serveur, départ, complices.
  - Passes : allumé, coupé, valeurs du fichier (éteint).
- **21 mutants**, au moins un par règle, tous rouges : 20 dans le lancement complet ; le 21e (interrupteur ignoré), ajouté ensuite, joué seul.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence, « require inconnus : 0 ».
- **Bancs voisins (13)** : 11 verts (`streakdef`, `streakdefmut`, `pvp2112`, `a503`, `a159`, `wanted2212`, `coups2212`, `batrewind`, `equipements`, `publicationpaires`, `a442`). `a29` (2 échecs) et `prodmode` (8 échecs) sont rouges **avec les mêmes échecs sur la base 20759540**, rejouée exprès ; seul le nombre de services change (99 → 100). `prodmode` : `TopItemsService` ne se charge pas dans son faux Roblox (`UserService` absent), et la Speed de la zone 4 n'est pas celle qu'il attend.
- **Non vérifié** : le rendu de l'annonce à l'écran et le ressenti (aucun Play).

## À savoir

1. **Les vols entre joueurs se passent dans le hub, qui est en zone safe.** Avec la règle « pas en zone safe », la prime se touche donc presque toujours sur un voleur qui revient d'un magasin PNJ. C'est la règle demandée, mais elle décide du ressenti.
2. Le montant annoncé est calculé au moment de l'annonce ; celui versé, au moment du coup (prime montée ou revenu changé entre-temps).
3. Sans `StealStreak`, aucune prime ne s'ouvre.
4. Non mesuré : les primes lancées, et le départ du voleur dans les 2 minutes. Il faudrait un événement de plus dans `Config/Telemetry`, hors de mon périmètre.
5. **Argent : un test joué est nécessaire avant la PROD** si l'idée est retenue.
6. **À faire à la fusion** : une ligne dans la Réserve pour `ThiefBounty`, et ces deux lignes dans le tableau `BANCS=(` du lanceur commun, que je n'ai pas modifié (il est hors de mon worktree ; j'ai lancé les bancs avec une copie) :

```
	"prime:$REPO/tools/ironix/bancs/prime-banc/run.sh:$REPO" # 23/12 (idée 3 du 22/12, Features.ThiefBounty, éteinte) : prime sur le voleur en série
	"primemut:$REPO/tools/ironix/bancs/prime-banc/mutants.sh:$REPO" # 23/12 : 21 mutants du banc prime
```
