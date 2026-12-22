# Défenses de la boutique (22/12, lot `defenses`)

Base `fa2a3c9f`, branche `worktree-agent-ad3aebd15582b0ff7`, rien poussé. Statut : codé, vérifié auto, éteint partout.

**Recommandation : garder les pièges (colle, banane, portique), retirer le reste.** Caméras, radar et marquage de 30 s font
doublon avec la marque rouge et l'alerte gratuites ; l'agent, le garde et la trappe annulent le vol au lieu de le ralentir.

## Ce que le joueur verra (une fois allumé)

- **Propriétaire** : une ligne « Traps » dans l'onglet Defense d'Upgrades ; un piège de plus par niveau, derrière sa porte, trois au
  plus. Quand un voleur est pris : « <nom> walked into your Glue Trap! » et 1 à 1,5 s d'avance pour le rattraper.
- **Voleur** : rien à l'entrée. À la sortie, l'objet en main, un piège l'arrête 1 s (colle) ou 1,5 s (banane, portique), une seule fois par
  vol. Il garde l'objet. Il peut passer entre les pièges ou sauter par-dessus.
- **Visiteur, ami, propriétaire, casseur aux mains vides** : rien.

Aucune valeur existante n'est changée.

## Tableau pour Cantin

| Défense | Avis | Raison | Ordre et prix V0 |
| --- | --- | --- | --- |
| Colle (`TRAP_GlueMat`) | **Garder** | Arrêt de 1 s, le vol continue | Traps 1 : 1,8M |
| Banane (`TRAP_BananaPeel`) | **Garder** | Arrêt de 1,5 s, le vol continue | Traps 2 : 56M |
| Portique (`TRAP_AlarmGate`) | **Garder**, sans surlignage | Arrêt de 1,5 s ; son surlignage doublait la marque rouge | Traps 3 : 31B |
| Filet (`TRAP_NetBox`) | Retirer | 3 s d'arrêt : 150 studs pour le propriétaire, le vol est perdu | — |
| Trappe (`TRAP_TrapDoor`) | Retirer | Elle rend l'objet : le vol est annulé | — |
| Caméras 1 et 2 (`Cameras`) | Retirer | Doublon de la marque rouge et de l'alerte gratuites ; déjà sorties d'Upgrades et remboursées (`SkillTree.luau`, `Refunded`) | — |
| Radar (`CameraRadar`) | Retirer | Même doublon, plus un bip | — |
| Marquage de 30 s (`ShopDefenseMark`) | Retirer | `ShopAttackerMark` (10 s, allumé) l'a remplacé ; ce reste ramènerait l'interdiction de 60 à 30 s | — |
| Agent (`Bodyguards`) | Retirer | Plus rapide que le voleur (40 à 104 studs/s contre 34), il rend l'objet et interdit la boutique 60 s, sans que le propriétaire joue | — |
| Garde (`DoorGuard`) | Retirer | Il repousse sans fin des joueurs qui ne portent rien | — |
| Barre `BB_GlassHealth` (`GlassHealthBar`) | Plus tard | Apparence seulement, `BB_WindowHP` marche ; choix de Clément | — |

Prix : les trois premiers de la table active (`Economy.luau:406`), à confirmer. Traps s'ouvre après Reinforced Door 2.

## Interrupteurs à allumer au DEV (je n'ai rien allumé)

- `TrapsDev = true` **et** `TrapsThiefOnlyDev = true`, **toujours ensemble** : `Traps` seul arrête aussi les visiteurs.
- Rien d'autre. `NewTraps`, `Cameras`, `CameraRadar`, `Bodyguards`, `DoorGuard`, `ShopDefenseMark`, `GlassHealthBar` restent à `false`.

J'ai ajouté `TrapsThiefOnly = false` et `TrapsThiefOnlyDev = false` en fin de `Config/Features`.

## Lignes à poser par le chef

**1. `src/shared/Config/SkillTree.luau`** (lot ameliorations), bloc `if UPGRADES_LIST then`, juste après la table `categories`. Sans
elles, les pièges allumés sont **impossibles à acheter** : Traps n'a pas de `Category` et demande 4 renaissances.

```lua
	local traps = ById.Traps
	if traps and defenseOn("Traps") then
		categories.Traps = "Defense"
		traps.MaxLevel = 3 -- trois pièges (Config/Traps.SlotLayoutThief) ; un ancien niveau 4 est lu 3
		traps.Coded = 3
		traps.RequiresRebirth = nil
		traps.Description = "Traps behind your door stop thieves for a moment. One more trap each level."
	end
```

**2. Lanceur** (`run-all-bancs.finale.sh`, table BANCS) :

```
	"defenses:$REPO/tools/ironix/bancs/defenses-banc/run.sh:$REPO" # 22/12 : pièges de boutique, voleur seulement (TrapsThiefOnly), passes on, ancien, off
	"defensesmut:$REPO/tools/ironix/bancs/defenses-banc/mutants.sh:$REPO" # 22/12 : 9 mutants du banc defenses
```

## État réel trouvé

1. **La colle et la banane ne prennent presque personne aujourd'hui.** Leur `TriggerZone` fait 3 studs de haut, posée au sol ; le
   centre du corps d'un R15 debout est à 3,19 studs (HipHeight 2,19 + 1), et c'est lui qui est testé. Mesuré dans la place DEV en
   lecture seule, reproduit par le banc (passe `ancien`). Corrigé : le point testé est aux pieds (`TrapService.luau:574`).
2. **Le ralenti de la colle n'agit pas sur un voleur** : sa vitesse est fixe (`StatsService`, `Refresh`). Il ne reste que l'arrêt.
3. **`TrapSlot_04` est hors de la porte** : X 6,75, alors que l'ouverture va de -13,5 à 4,5. Trois emplacements servent.
4. **Les pièges visaient tout le monde sauf le propriétaire**, à l'entrée comme à la sortie.
5. Modèles : les 5 `TRAP_`, `NPC_Bodyguard`, `NPC_DoorGuard`, `BB_GlassHealth` et `BB_WindowHP` sont dans le DEV.

## Avec les systèmes neufs

| Système | Comportement |
| --- | --- |
| Verrou (`LockTrapGame`) | Aucun piège tant que le voleur est enfermé ou sort par une vitre |
| Batte, ragdoll, vigile, vol par la vitre | Aucun piège pendant, ni dans les 3 s qui suivent |
| Coup de batte pendant l'arrêt | L'arrêt du piège s'efface, seul celui du coup reste |
| Débutant protégé, bouclier de base | Pas de vol, donc pas de piège |

**Limite** : si le propriétaire frappe juste après la fin de l'arrêt, le voleur subit deux arrêts proches. C'est le but du piège (donner
une chance de le rattraper), et ce coup finit le vol. L'empêcher demanderait `BatService`, hors de mes fichiers.

## Temps d'un vol (calcul)

Porte de 30 PV à 5 coups/s (6 s) + entrée 40 studs à 40 studs/s (1 s) + prise (1 s) + retour à 34 studs/s. Distances entre portes
d'après les positions des 6 boutiques ; 40 studs entre présentoir et porte est une moyenne supposée.

| Boutique du voleur | 0 piège | pris par la colle | pris par banane ou portique |
| --- | --- | --- | --- |
| Voisine la plus proche (65 studs) | 11,2 s | 12,2 s | 12,7 s |
| Moyenne (192 studs) | 14,9 s | 15,9 s | 16,4 s |
| La plus loin (356 studs) | 19,7 s | 20,7 s | 21,2 s |

- 1, 3 pièges ou toutes les défenses gardées : au plus 1,5 s, puisqu'un vol ne déclenche qu'un piège. Reinforced Door au maximum : + 2 s.
- Les pièges couvrent 18 %, 36 % puis 50 % de la porte (niveaux 1 à 3) ; un voleur qui sort au hasard perd 0,2, 0,4 puis 0,7 s en
  moyenne.
- 1,5 s donne 75 studs de plus au propriétaire (50 studs/s en alerte). Sur le trajet moyen, il rattrape s'il part à moins de
  185 studs derrière, contre 110 sans piège : un propriétaire loin de chez lui se fait toujours voler.
- Avec l'agent en plus, le voleur est rattrapé presque à coup sûr : raison de le retirer.

## V0

`Traps.StunGrace` 3 s, `Traps.FootLift` 1 stud, disposition `SlotLayoutThief` (colle, banane, portique), prix ci-dessus.

## Preuves

- Banc `tools/ironix/bancs/defenses-banc` : vrais TrapService, PvPService, BatService, StatsService, verrou. 76 vérifications, 0 échec, dont trois vols complets
  (porte, entrée, prise, sortie, dépôt), un par piège.
- Mutants : 9 sur 9 attrapés (visiteur pris, centre du corps testé, deux arrêts par vol, batte, répit, verrou, ralenti, deux
  interrupteurs ignorés).
- Passes `ancien` et `off` vertes aussi sur la base intacte (21 vérifications) : même comportement coupé.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Lignes `SkillTree` proposées, essayées sur une copie : Traps apparaît dans Defense (3 niveaux, sans renaissance), absent si coupé ;
  typecheck identique.
- Voisins (12 bancs, avant et après) : 8 verts et 4 rouges (`a293`, `a296`, `l605`, `l800`) dans les deux cas, avec exactement les mêmes
  échecs : rouges avant moi. Lancements `20261222-200228-fa2a3c9f` et `20261222-203249-6096a74d`.

Non prouvé : dans le banc, l'étourdissement « après un autre arrêt » est forcé à l'entrée, et GuardService est absent (sa réponse
`IsStunned` n'est donc pas jouée). Aucun Play.

## Manque chez Clément (rien de bloquant)

- Animations `TrapStuck` et `TrapSlip` : absentes, le code joue `Stunned`.
- Facultatif : couvrir la partie gauche de la porte (X -13,5 à -8,4 libre) en déplaçant un `TrapSlot`.

## Risque et ce que seul un humain juge

Risque faible : pas de Robux, pas de donnée neuve, éteint. À juger en jouant : le saut par-dessus un piège est-il trop facile,
l'arrêt de 1,5 s frustre-t-il, le message suffit-il ?

## Incident pendant le travail

Le dossier temporaire est commun aux agents. J'y ai d'abord utilisé des noms génériques, contre la règle 7. À 20 h 20, mon typecheck
a effacé `scratchpad/tc`, le dossier de travail du lot `vitre-presentoir`, et faussé son typecheck en cours (sorties vides). Il a
refait ses copies dans son propre dossier dès 20 h 22 ; rien de suivi par git ni des notes n'est touché. J'ai aussi écrit puis
effacé `scratchpad/new`, et écrit `patch.py` et `temps.py`, sans vérifier avant s'ils existaient : si un agent cherche un
de ces noms, c'est moi. Tout est maintenant dans `scratchpad/defenses-2212`.
