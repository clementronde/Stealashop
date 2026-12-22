# Onze armes jouent leurs propres animations (Clément, accord de Cantin 22/12, L-998)

Base `a1ec9d4d`, rien poussé. Statut : Codé, Vérifié auto. Pas joué.
Interrupteur : `WeaponOwnAnims` (`X` et `XDev` à `true`). Coupé, ou animations absentes de la place : comme avant.
Armes : ventouse (attente seulement), poêle, clé, machette, massue tiki, hache de pierre, pied-de-biche, pioche, rame, masse,
tronçonneuse. La pioche et la rame viennent du complément de Clément (`e620b28b`, lu, pas fusionné).

## Fait

- **Contrat** : **64 noms neufs**, pas 55 : 49 du premier lot et 15 pour la pioche et la rame. 55 sont déjà posés dans le DEV v2839 ;
  les 9 autres sont les `_Full` de `Hit_Light`, `Hit_Crowbar` et `Hit_Sledge`, en attente (orange au ContractChecker, sans effet).
- **Coups** : `BodyHits` étendu (`FullHits` dans `Config/Tools`). À l'arrêt, `<Nom>_Full` ; en marche, `<Nom>`. Un `_Full` absent : ce
  coup-là seul se joue sans `_Full`. Un coup propre absent : toute la série d'avant (`Before`).
- **Attentes** : la version haut du corps passe par `Animate.toolnone`, comme aujourd'hui. À l'arrêt et au sol, `AnimationController`
  joue `ToolIdle_<Arme>_Full` par-dessus, et l'efface dès que le perso bouge, saute, monte sur le tapis ou s'endort (AFK).
- Sons et arrêts sur image : chaque arme garde les siens. Joie : poings et ventouse seulement. Poings : rien ne change.
- Fichiers touchés hors de la liste du brief, ajouts de lignes seulement : `Anim/MarkerSounds` (sans elles, coups neufs muets) et
  `Config/AnimFeel` (arrêt de 0,1 s des armes lourdes). Appelants : `HitController` (4 lignes) et `AnimationController` (l'attente).

## Qui lit encore les coups partagés

| Famille | Son arme | Empruntée encore par |
| --- | --- | --- |
| `Hit_Light_*` | clé | personne |
| `Hit_Crowbar_*` | pied-de-biche | pelle, massue cactus, piolet |
| `Hit_Sledge_*` | masse | marteau de lave |

Pour les 18 animations de Clément en attente, une fois ce code publié :

| À poser | Ce qui change |
| --- | --- |
| `Hit_Light_*` et leurs `_Full` (6) | la clé seulement : **peuvent être posées** |
| `Hit_Crowbar_*_Full` (3) | le pied-de-biche seulement, à l'arrêt |
| `Hit_Crowbar_*` (3) | le pied-de-biche en marche, **et** pelle, massue cactus, piolet : à l'arrêt comme en marche, ils prendraient le haut du corps du nouveau pied-de-biche |
| `Hit_Sledge_*_Full` (3) | la masse seulement, à l'arrêt |
| `Hit_Sledge_*` (3) | la masse en marche, **et** le marteau de lave, à l'arrêt comme en marche |

- Poser les `_Full` du pied-de-biche ou de la masse sans leur version haut du corps est possible, mais un joueur qui part pendant son
  coup passerait du nouveau geste à l'ancien.
- La machette, la massue tiki, la hache de pierre, la pioche et la rame ne lisent les coups partagés qu'en repli (leurs animations
  absentes, ou interrupteur coupé).
- Poser les `Hit_Light_*` avant la publication de ce code changerait aussi la machette dans la version en ligne.

## Preuves

- Banc neuf `tools/ironix/bancs/armes2212-banc` : 828 vérifications, 0 échec. Les 21 armes × arrêt et marche × coup et attente, noms écrits à la
  main ; un son et un coup envoyé par clic ; instant de l'impact et arrêt sur image ; contrat comparé aux lignes de Clément ; 15
  mutants rouges.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- `coups2212`, `a698`, `a519`, `a503`, `refusedhit`, `vitrecoups`, `batrewind`, `pvp2112` : verts sur l'arbre du commit.
- Deux rouges **à cause de ce lot**, attentes à changer exprès dans les notes (hors dépôt, je ne les ai pas modifiées) :
  - `a594` (15 échecs) : il attend les anciennes attentes. Dans `a594-banc/tests.luau`, table `expected` : `Plunger`, `FryingPan`,
    `Wrench`, `StoneAxe`, `Crowbar`, `Pickaxe`, `Sledgehammer`, `Chainsaw` prennent leur propre nom. Essayé sur une copie : 139
    vérifications, 0 échec.
  - `a538` (1 échec) : nombre de `Hit_*` au contrat, 43 devient 88 dans `a584-bancs/a538.pl`. Compté dans le contrat ; pas relancé avec
    ce nombre.
- Deux rouges **déjà sur la base**, mêmes contrôles : `a09` (une entrée de son par marqueur : 57 marqueurs avant, 102 maintenant ; mes 45
  coups ont chacun la leur) et `fideliteb1` (13 échecs des deux côtés, `SizeOffset` inconnu de son faux Roblox).
- Le banc simule les pistes et `Animate` : il prouve les noms, les moments et les priorités, pas le rendu.

## Pour le chef, à la fusion

- Lanceur : `"armes2212:$REPO/tools/ironix/bancs/armes2212-banc/run.sh:$REPO"`. Environ 5 min seul : prévoir `F104_DELAI=1200` si la
  machine est chargée.
- Le brief parlait de 55 noms au total : voir « Contrat » plus haut.

## V0 (à dire à Cantin)

| Valeur | Raison |
| --- | --- |
| Fondu de 0,15 s entre l'attente corps entier et la marche | court, sans saut visible ; à juger en jeu |
| Attente corps entier jouée en priorité Movement | au-dessus de la pose de Roblox, sous les coups (l'attente d'aujourd'hui passe déjà en priorité Idle) |
| Pas d'attente corps entier en l'air, sur le tapis ni endormi | sinon elle cacherait le saut, la course et le sommeil |
| Coup propre absent : toute la série d'avant | plutôt qu'un mélange de deux armes |

## À savoir

- Une danse de Roblox (`/e dance`) lancée à l'arrêt avec une de ces armes en main sera cachée par l'attente corps entier (supposé, pas
  joué) ; avant, seul le bras droit était pris.
- En sautant sur place, le coup joué est le corps entier, comme les poings depuis L-988.
- 151 animations du joueur au contrat, chargées à l'apparition (limite de Roblox : 256 par Animator) : place pour les lots suivants, à surveiller.
