# Passation du Chef de projet

Mise à jour : 09/12/2026 vers 16 h 30, par l'ancienne session du Chef de projet. Elle a été arrêtée parce qu'elle était trop longue (1,1 Go d'historique, voir `StealAShop-Art/_Vault/Savoir/Organisation_Claude.md`). Clément a répondu « Fait au mieux » : on prend une session neuve par grand objectif, avec cette note pour seul point de départ.

## Démarrer (nouvelle session)
1. `git pull`, puis `bash tools/liaison-sommaire.sh` : lire seulement les lignes utiles.
2. Lire dans le vault `_Vault/Routeur.md`, puis `_Vault/Savoir/Gouts_de_Clement.md` (à jour au 09/12), puis `_Vault/Savoir/Organisation_Claude.md`.
3. Prévenir le Chef VFX (`local_61600795-164a-4728-9ea2-858f1deb71e2`) que le Chef de projet est maintenant cette session, en donnant son id, pour qu'il y envoie ses rapports.
4. Règles de travail :
   - un sujet par message ;
   - faire seul, ne demander à Clément que pour valider ;
   - **chaque validation ou refus de Clément va dans `Gouts_de_Clement.md` dans le même tour** ;
   - 2 agents à la fois au plus, jamais de sous-agent dans un brief ;
   - le brief d'un agent cite 1 ou 2 notes du vault, pas une liste de mémoires.

## En cours
| Tâche | Qui | Où en est-on | Prochaine étape |
| --- | --- | --- | --- |
| MAP-011 zone 4 Préhistoire | agent map-zones (lancé par l'ancienne session) | Clément a choisi REX & CO. (sud) face à MAMMOTH MART (nord). Planches dans `References/Map/Benchmarks/2026-12-09_zone4_prehistoire/` | L'agent écrit les scripts `zone4_*.luau` en coordonnées de la map (x 998 à 1448) et les maillages Blender (volcan, T-Rex, fougères, falaises). Son résultat sera dans `MAP-011.md`. Ensuite l'exécutant Studio les lance, puis captures et repasse, avant de montrer à Clément |
| MAP-012 zones au bon endroit | même agent map-zones | Demande de Clément : « Place les zones au bon endroit dans la map aussi ». Les 3 pilotes sont bâtis à +2400 en x (repère OX 2400) | Script `zones_placer_dans_la_map.luau` : -2400 en x ; Skyline gênante rangée dans le stock ; ZoneGate et NightPatrol aux nouvelles limites ; texte de liaison pour Ironix dans `MAP-012.md`. Ensuite l'exécutant lance le placement **avant** la zone 4 |
| VFX-005 ouverture du colis | Chef VFX (session), jeton du LAB | Essai 3b refusé (« horreur, AI slop »). Référence : `References/VFX/Benchmarks/2026-12-09_ouverture_ref_mutation/` (vidéo à partir de 1:33, capture du texte) | Il boucle sans s'arrêter : vidéo, critique de ChatGPT côte à côte, il refait. Il a ChatGPT pour lui. Il envoie son paquet quand ChatGPT ne voit plus de différence |
| VFX-004 gyrophares | en attente | Choix de Clément : marqueur au-dessus du toit (conseillé), barre flottante, ou garder | À reposer à Clément plus tard, un sujet à la fois |
| Miniatures | à lancer | Nouvelle chaîne : scène Blender avec nos modèles, puis retouche ArtCraft (installé) ou Photoshop. Plus de miniatures tout IA | Concept : en premier plan, les mains Roblox qui volent un objet sur un rayon, le garde qui dort derrière. **Clément doit envoyer ses miniatures de référence** |

## Organisation (critique ChatGPT du 09/12, sources vérifiées)
Fiche : `StealAShop-Art/References/Organisation/2026-12-09_critique_chatgpt/fiche.md`.

Fait :
- le vault est remis à jour ;
- la règle « validation = vault » est posée ;
- cette passation est écrite.

À faire :
- **Agents** : passer `effort: max` à `high` (analyste-video, createur-gamepasses, createur-stud-voxel, miniaturiste, planches-chatgpt, prompteur-3d, revue-modeles, ui-studio) et l'exécutant Studio à `medium`, puis ajouter `maxTurns`. Le 09/12, l'outil a refusé cette modification de `.claude/agents/` : **Clément doit la faire lui-même ou l'autoriser**.
- **`MEMORY.md`** : il est à 84 % du plafond de 25 Ko. Le raccourcir en pointeurs courts, puisque les décisions sont dans le vault.
- **Journal de Studio** (406 Ko) : archiver par mois. **Liaison** (648 Ko) : le détail va dans les fiches de tâche.
- **Sessions au repos** (28 sessions liées) : les archiver si Clément est d'accord ; la question lui a été posée, sans réponse pour l'instant.

## Repères
- DEV : id MCP `e4685c1e-a712-43db-99f7-87a549357a8b`, v1985. LAB : id `703909c3-c9ce-409b-8f4f-2625a7796a05`. Les jetons sont à la ligne 5 du journal de Studio : LAB chez le Chef VFX, DEV libre.
- Dernier push : e574d360, avec L-663 et T-642 comme derniers numéros. Le main local a des changements non poussés : journal de Studio, `MAP-011.md`, `MAP-010.md`, ce fichier. Pousser depuis le worktree (procédure dans le vault, `Savoir/Pieges_Equipe_Git.md`).
- Le doc partagé (journal des décisions et section 0) est à jour jusqu'au choix de la zone 4 Préhistoire.
- Anciennes zones : dans `ServerStorage/_ANCIENNES_ZONES` (MAP-010). Il n'y a aucun magasin PNJ dans le DEV avant le portage (L-663).
- Ouvert : place de la banque et de la Fortune Tower dans les nouvelles zones ; portage des magasins des pilotes (tags et enfants du contrat) ; thèmes des zones 5 et 6.
