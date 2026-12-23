# C43 : gamepass acheté pendant une panne de Roblox (23/12)

Branche `worktree-agent-a4da4f74b2e8e6c47`, base `6fc735ac`, code `ea2901bd`. **Rien fusionné, rien poussé, rien dans Studio.** Attend l'oui de Cantin.

## Ce qui change pour le joueur

| Il a pris le gamepass pendant une panne, il revient… | Avant | Maintenant |
| --- | --- | --- |
| Roblox lent | 4 présentoirs, ses 4 objets bonus dans l'inventaire, pas de ×2 Cash | 8 présentoirs, 4 objets bonus exposés, ×2 Cash dès l'arrivée |
| Roblox encore en panne (5 min, puis un 2e retour) | pareil, toute la panne | rien perdu |
| Roblox répond « acheté » | gamepass gardé, objets à reposer | gamepass gardé, rien à refaire |
| Roblox répond « pas possédé » ou « essai » | | la note part ; « pas possédé » : effet retiré, objets dans l'inventaire |

## Correctif

`MonetizationService.luau`, bloc `Trials`. Dans le doute, le profil garde `Monetization.Passes[clé] = "Unsure"`, pas `true` :
- l'effet est donné tant que Roblox n'a rien dit (`hasPass`) ;
- un achat sûr (`true`) ne redevient jamais un doute ; un doute ne devient `true` que sur la réponse « acheté » ;
- un essai certain n'est jamais noté, sauf nouveau signal de fin d'achat (section « Après la relecture ») ; un gamepass offert (`GiftedPasses`) passe avant et ne change pas.

**Pourquoi pas `true`, comme le conseillait le rapport du 23/12** : au retour, un vrai achat fait après l'essai n'aurait pas compté à TOP ROBUX WEEK (« déjà possédé »), et la réponse « essai » à la fin d'un achat n'aurait pas effacé la note tout de suite. Une version du code sans C43 ignore cette valeur : pas de risque à revenir en arrière.

**Interrupteur : `PassTrials`, l'existant.** Un interrupteur neuf, coupé en PROD, y ferait partir le défaut avec la prochaine publication ; et la note ne peut que garder un effet jusqu'à la réponse de Roblox, jamais donner un objet, de l'argent ou un reçu.

## Un essai commencé pendant une panne : quand il s'arrête

| Cas joué | Fin de l'effet |
| --- | --- |
| Quatre départs et retours, Roblox toujours muet | effet gardé, profil toujours « Unsure », jamais `true` |
| Roblox répond « pas possédé » à l'arrivée, même si « acheté ou essai ? » est encore en panne | dans les 3 s |
| Roblox revient pendant la séance | 62 s au plus |
| Encore une panne après | rien ne revient |
| Reconnu « essai » pendant la séance, puis retour en panne | pas d'effet |

**Limite assumée** : il dure aussi longtemps que Roblox reste muet, sans durée maximale. Un essai Roblox dure une séance (doc lue le 22/12) : dès que `UserOwnsGamePassAsync` répond, c'est fini. D'après le rapport du 22/12, les essais ne s'allument chez Roblox qu'après la publication de ce code (pas revérifié).

## Inchangé

- Classement de la semaine : un achat fait en panne puis confirmé à un retour n'y compte toujours pas (limite du 22/12) ; un vrai achat après l'essai compte une fois.
- Gains hors ligne : même règle, un doute compte en entier. Conséquence : le revenu relevé au départ comprend le ×2 si le gamepass est resté actif.
- Reçus : aucun code touché.
- Pas couvert, comme avant : si Roblox ne confirme même pas la possession à la fin de l'achat, rien n'est donné avant sa réponse (le signal d'achat peut venir d'un tricheur).

## Preuves

- `retour2212`, deux scénarios neufs sur les vrais `MonetizationService` et `DisplayService` (+4 Displays et ×2 Cash ensemble) : `revenu` 82, `revenucoupe` 72 (PassTrials coupé), 0 échec.
- Sur le code d'avant, première version des scénarios : `revenu` 36 rouges sur 79 (le défaut), `revenucoupe` 69 sur 69 vertes : coupé, rien ne change. Les 3 contrôles ajoutés ensuite n'ont pas été rejoués sur le code d'avant.
- Mutants : 28 joués, 28 rouges, dont 8 neufs pour C43 (`sansnote`, `notesure`, `noteignoree`, `essainote`, `notereste`, `noteachat`, `notecadeau`, `coupeachat`). `notecadeau` était vert au premier passage : un contrôle a été ajouté, il rougit.
- Attentes changées dans `panne` (4 contrôles) : ils exigeaient un profil vide pendant le doute, ils exigent maintenant « Unsure » (jamais `true`). Raison écrite dans le banc. `essaigarde` et `cacheperdu` visent les lignes neuves.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Lanceur, un à la fois, « Validation : OUI » pour `ea2901bd` : retour2212 400, robuxweek 100, achats1312 117, achatsdecisions 129, cadeau 988, cadeaumut 16, boutique1412 264, boutique1612 125, l804 41, l467offres 113, l911 192, pc1712donneesachats 66, offlinex2 150, a38 118, a171 613.
- **Rouge, déjà là avant** : `robuxweekmut`, 2 mutants sur 5 (`passdouble`, `menteur`) ne se posent plus, car ils cherchent un texte du code changé le 22/12 ; même message sur `6fc735ac`. Pas corrigé (hors de mon lot). Les deux mêmes défauts posés à la main dans une copie de mon code font bien rougir `robuxweek` (4 et 9 échecs).

## À savoir

- `Types/Profile.luau` : `Passes` accepte maintenant `"Unsure"`.
- À jouer par Cantin : rien, une panne de Roblox ne se provoque pas en jeu.

## Après la relecture profonde (0 critique)

1. **Essai certain, puis vrai achat pendant une panne** : confirmé, corrigé. Le signal de fin d'achat fait de l'essai un doute, noté tout de suite (`Trials.start`), au lieu d'après les 3 lectures comme conseillé : le joueur parti dans les 4 s est couvert aussi.
2. **Gamepass offert pendant un doute, puis réponse « rien »** : confirmé, corrigé. La note part à la 2e réponse « rien » (75 s au plus), le cadeau reste.
3. **Type** `Passes` : corrigé.

| Essai certain, puis panne | Au retour en panne | Quand la note part |
| --- | --- | --- |
| vrai achat | ×2, 8 présentoirs, cadeau refusé | Roblox répond « acheté » : gardé pour de bon |
| rien de plus (essai prolongé) | ×1, 4 présentoirs | jamais notée |
| signal de fin d'achat relancé, sans achat | ×2, 8 présentoirs, toujours « Unsure » après 3 retours | « essai » : 62 s au plus ; « pas possédé » à l'arrivée : 3 s ; rien ne revient ensuite |

Classement inchangé : confirmé dans la même séance, compté une fois ; confirmé dans une séance suivante, pas compté (limite du 22/12).

**Gains hors ligne et packs de Speed, pas touchés (demandé), à savoir** : `SpeedPacks.gain` et `Trials.cash` ne retirent que la part d'un essai certain. Un doute compte en entier. Un essai devenu doute par un signal relancé en panne compte donc dans les gains hors ligne et double un pack de Speed jusqu'à la réponse de Roblox ; la Speed d'un pack reste acquise. Un client tricheur en essai peut provoquer ce signal, mais il lui faut une panne au même moment.

Preuves : les 31 mutants du banc rejoués, 31 rouges. `revenu` 124 vérifications (42 neuves), 0 échec ; `revenucoupe` 72, 0 échec. 3 mutants neufs, rouges : `essaiachat` (11 échecs), `essaicolle` (13), `cadeaunote` (1). Le type n'a pas de mutant : il ne change rien à l'exécution, le typecheck le contrôle (28 / 1, aucune différence avec la base).
Les chiffres de la section « Preuves » datent du premier commit.
