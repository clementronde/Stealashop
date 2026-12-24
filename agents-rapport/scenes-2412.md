# Scènes « home run » et « police » (L-982, 24/12)

Base `c2f56fe5`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place DEV seulement lue (Edit).
Interrupteurs : `HomeRunScene` et `PoliceScene` à `false`, `…Dev` à `true`. Rien ne part tant que les modèles et les animations de Clément ne sont pas posés.

## Ce que le joueur voit au DEV
- **Home run** : il a verrouillé, il frappe à la batte le dernier intrus de sa boutique. Le coup normal a lieu tout de suite (objet rendu, vitre, interdiction), puis 0,35 s plus tard chacun voit sa vue. L'intrus finit dans sa boutique.
- **Police** : la cage à la place de l'écran « CAUGHT! », dans la zone de la capture, puis sa boutique.
- Les autres joueurs voient le coup ou la capture d'aujourd'hui.

## Où c'est
| Quoi | Fichier |
| --- | --- |
| Serveur : qui, quand, protection, retour, arrêts | `Services/CutsceneService` |
| « Dernier intrus, verrouillé » | `LockTrapService.LastIntruder` |
| Accroches | `BatService.SceneAfterHit` (coup de batte d'un joueur seulement, pas les équipements) ; `GuardService.PoliceScene` |
| Client | `CutsceneController`, `Controllers/Cutscene/` : `Scene` (déroulé, une seule sortie), `Cast` (copies), `Hide` (ce qui est caché), `Overlay` (traits, voile, espace) |
| Repères des six boutiques, sol, ce qui doit être posé | `Shared/Cutscene/Stage` |
| Données de Clément | `Shared/Cutscene/Data` : copie conforme, sauf la 1re ligne (`--!strict` devient `--!nocheck` : 13 erreurs de typecheck sinon) |
| Valeurs | `Config/Cutscene` |
| Remotes | `Cutscene`, `CutsceneStop` (serveur vers client), `CutsceneDone` (client : il ne fait que lever sa protection) |

`CatchSceneController` n'a pas eu besoin de changer. Une ligne de `GuardService` hors du point prévu : `RevealState.IsProtected` lit aussi `CutsceneSafe`, sinon un autre vigile attraperait un joueur en pleine scène.

## Règles, et leur preuve (banc `scenes2412`, `scenes2412mut`)
| Règle | Scénario |
| --- | --- |
| L'objet : un seul exemplaire, déjà sur son présentoir à l'instant du coup, avant le départ de la scène ; pareil après chaque arrêt | `homerun-*`, tous les arrêts |
| Même heure de départ, immobiles, ni frappés, ni frappeurs, ni volés, ni attrapés | `homerun-*`, `policedouble` |
| Retour entre 5,62 et 7,93 s ; police à 4,55 s ; main rendue à 8,07, 10,20 et 6,73 s ; fin à la durée prévue, clients muets compris | `homerun-*`, `homerun-O-4`, `muet` |
| Les six boutiques (places de la place DEV), les zones 1 à 12, Mini Mart, camion garé en zone 1 | `homerun-H-1` à `V-6`, `police-a`, `-b`, `policerue` |
| Nuit, mort, départ, autre scène, caisse, erreur, animation pas chargée, effets réduits | un scénario chacun, vu des deux côtés |
| Client modifié : rien n'arrive dans ses mains pendant la scène, retour à la boutique compris ; aucun colis ouvert | `ramasse`, `ramassetard`, `colis` |
| Anti-triche : fenêtre ouverte seulement pour qui a été ramené et va au bout ; ni le frappeur, ni après `CutsceneDone` | `fenetre`, `fenetreerreur`, `fenetrecoupee` |
| Une erreur chez un joueur n'empêche pas l'arrêt des autres | `arretabime` |
| Tout rendu : chaque propriété d'affichage du monde et du HUD comparée avant et après | `allBack` |
| Coupé = comme avant : trace du serveur identique, ligne à ligne, à celle du même code sans `CutsceneService` | `coupe` |

Lu dans la place DEV (rayons, en Edit) : aucun mur ni meuble entre la caméra et les personnages, dans les six boutiques, sur le vol vers la rue depuis chacune, et aux 12 places de la police. Les objets exposés des joueurs n'y sont pas : à voir en jeu.

Pas démontré : le rendu, les vraies animations, un vrai téléphone, les visages sur les têtes animées de Roblox.

## Après la relecture indépendante (24/12)
Quatre défauts reproduits au banc sur `88c6d8d8`, puis fermés :
1. **Objet au sol ramassé pendant l'attente de `SendHome`** : il arrivait chez lui avec. Fermé dans `CarryService.StartCarry`, la porte commune de tout ce qui se porte (objet au sol, rayon, camion, Fortune Tower, objet d'événement, présentoir, objet sous antivol, objet repris à un dénoncé).
2. **Même trou quand le client refuse la scène au dernier moment** (jusqu'à 1,3 s plus tard) : la protection tient maintenant jusqu'à la boutique. `GuardService` ne donne plus que l'écran de capture ; `CutsceneService` fait le renvoi, 0,6 s après comme aujourd'hui.
3. **Colis de rayon ouvert en scène** : refusé dans `StoreHeistService.reachRefusal`.
4. **Fenêtre de l'anti-triche** pour le frappeur et après `CutsceneDone` ; **`stopAll`** arrêté par une erreur.

Pas de quatrième voie trouvée : il n'y a pas d'échange entre joueurs ; receleur et pose ne touchent que ses propres objets ; les récompenses (bulles, quêtes, codes) ne dépendent pas de l'endroit.
Déjà là avant, pas touché : sans scène, le renvoi de la police peut finir jusqu'à 3 s après la capture (coup, 0,6 s, puis 2 s de chargement), alors que l'objet se reprend dès 2,4 s : même trou, plus étroit, déduit du code, pas reproduit.

## Écarts avec la note de Clément
1. **Fumée** : ni modèle, ni place, ni moment dans ses données. Pas jouée.
2. **Étincelle à 5,51 s** : jouée si `FX_HomeRunSpark` est dans `Assets/Cutscenes` (attribut `EmitCount` sur les émetteurs) ; absente, la personne disparaît sans elle.
3. **Boutiques 1, 2, 5 et 6** : tournées de 45 à 90° par rapport à la rue ; pendant les 0,46 s où le repère glisse vers la rue, l'image tourne d'autant. Rien ne gêne la caméra ; à juger à l'œil.
4. Les boutons tactiles et l'interface de Roblox (chat, liste) restent visibles.

## V0
- Départ 0,35 s après le coup ; au-delà d'une seconde de retard, pas de scène.
- Intrus les mains vides : la scène se joue, sans objet ; le frappeur attrape le vide.
- Intrus qui porte l'objet d'un autre magasin : pas de scène, sinon il rentrerait chez lui avec.
- Effets réduits : chacun pour soi ; l'intrus est ramené chez lui dès qu'il est relevé.
- Main rendue : le vrai personnage prend la place de la copie, la caméra finit son mouvement autour de lui.
- Erreur chez l'intrus en plein film : libre là où le coup l'a laissé (pour la police : sa boutique).
- Un vol déjà en main chez un joueur en scène continue ; aucune nouvelle prise chez lui (« This player can't be robbed for a few seconds! »).
- Cachés pendant la scène : tous les joueurs, vigiles, passants, camion, fourgon, messages. Traits : places et vitesse. Vitre : le trou d'aujourd'hui.

## Lignes de contrat (`Contract/Attributes`)
```lua
{ Name = "CutsceneSafe", On = "Player dans une scène « home run » ou « police » (booléen, L-982) : ni coup, ni capture, ni vol", By = "CutsceneService, GuardService" },
```
Rien à ajouter à `Contract/Models` ni `UI` : noms lus dans `Config/Cutscene.Needs`.

## À poser par Clément (dossier `ReplicatedStorage/Assets/Cutscenes`)
`FX_HomeRunPlanet`, `FX_HomeRunClouds`, `FX_HomeRunMiniMap`, `FX_HomeRunSign` (`Post`, `Board`), `FX_CatchCage` (`Door`, pivot sur le gond), `Stars`, `FaceScared`, `FaceSad` (dans `Images` ou non ; Decal, ImageLabel ou StringValue), les sept animations du joueur, `PoliceCatchScene` dans `NPC_Police`. Un seul absent : la scène concernée ne part pas.

## Risque
P1 au plus : un joueur immobile 10 s de trop si le serveur ne le libérait pas ; prouvé sans réponse du client. Aucun argent, aucune sauvegarde.

## Vérifications
- Après la relecture : commit `8fc47132`, typecheck 28 / 1, `.lancements-bancs/20261224-211053-8fc47132`, 12 SUCCES sur 12 : `scenes2412`, `scenes2412mut`, `a100`, `a503`, `a252`, `carrynotlost`, `fullguard`, `volsimple`, `prendre`, `correctifsvol`, `grosobjets`, `cachettejour`.
- Commit de code `e992e1b0` ; typecheck 28 / 1, aucune erreur nouvelle.
- Bancs : `.lancements-bancs/20261224-204422-e992e1b0`, 12 SUCCES sur 12, validés pour l'arbre du commit : `scenes2412`, `scenes2412mut` (77 mutants), `duel2412`, `verroupiege`, `a503`, `a100`, `a252`, `sleepguards`, `ragdollstate`, `batrewind`, `equipements`, `camion2312`.
- Les deux ids neufs sont dans le lanceur commun.
- Pas joués ici, à passer après la fusion :
  - verrou et boutique : `duel2412mut`, `trouexpulsion`, `lockchase`, `bouclierbase`, `defenses`, `l800`, `l801`, `pvp2112`, `vitredefense` ;
  - vigiles : `a192`, `a250`, `a420`, `a421`, `a518`, `fullguard`, `invisible`, `vigiles2212`, `vigilesmagasin`, `gracefilm`, `articulations` ;
  - remotes et interrupteurs : `a154`, `a276`, `a428`, `a442`, `a596`, `remotes2`, `menage2212`, `perfserveur`.
- À la fusion : `BatService` et `Shared/Ragdoll` ont bougé dans `integration-2212` (L-1044, L-1049). Les copies de la scène rallument aussi les `AnimationConstraint`, elles suivent sans changement.
