# Passation du Chef de projet (à relire après chaque /compact)

Mise à jour : 05/12/2026 au soir. Règles : mémoires `chefs-de-domaine` et `economie-jetons` (une seule conversation, `/compact` vers 300 000 jetons après avoir mis cette note à jour ; domaines en agents à contexte neuf ; 3 travaux au plus ; un sujet à la fois avec Clément).

## Objectif et priorités
- Objectif : la bêta publique sur la PROD (L-613), avec un jeu qui tient sur téléphone ; ensuite une mise à jour par samedi.
- P0 (débloque Cantin ou le jeu) : réponses de Clément à L-615/L-618 et L-597 ; OBJ-001 ; MAP-001 ; retours téléphone L-614.
- P1 (zone 2, colis) : MAP-002, ANIM-002, BOX-001, BOX-002, SON-001. P2 : ANIM-001, VFX-001.

## Tâches actives (`docs/claude/taches/`, toutes TODO au 05/12)
- OBJ-001 (modeles-objets + executant-studio, P0) : publier Z3 à Z6, ranger les `ITM_`.
- MAP-001 (map-zones + executant-studio, P0) : zone 1 dans la vraie map ; plan de pose d'abord.
- MAP-002 (map-zones, P1) : zone 2 pirate, après MAP-001 et l'accord sur les packs.
- BOX-001 (modeles-objets, P1) : 6 ou 12 colis par zone. BOX-002 (modeles-objets + vfx-son, P1) : colis cassés, effets par rareté.
- SON-001 (vfx-son, P1) : séance d'écoute prête. ANIM-002 (animateur, P1) : passant pirate.
- ANIM-001 (animateur, P2) : idle des 14 armes. VFX-001 (vfx-son, P2) : essai des calques.
- À créer quand on y arrive : ANIM-003 (`AnimationId` des `Unbox_*` du DEV contre le registre, L-599) ; UI-001 (L-614 points 1 à 5) ; UI-002 (UI v7 vers Cantin et le DEV, A7) ; MAP-003 (`_PROTO_STUDS` hors du Workspace, L-614 point 7).
- Agents : les 7 fichiers de `docs/claude/agents_a_copier/` sont à copier par Clément (voir `LISEZMOI.md`) avant le premier lancement.

## Décisions de Clément pas encore dans le doc partagé (section 15 ; vérifier avant d'écrire)
Doc QKsqfJ3YEjFn41GERuTGUx (rev 506 au dernier relevé). À écrire en une seule fois :
- 02/12 : zone 1 (vitrines centrées, maisons reculées de 18, immeubles à droite, plus d'arbres, flancs en mur nu) ; ChatGPT 6.2 « moyen » partout, « élevé » pour les miniatures ; règles d'économie.
- 02/12 au soir (`side-session-notes\local_565b1d08-…\decisions-clement-a-reporter.md`) : recette « mélange » ; règle de taille ×3,06 × 2,5 entre 2 et 7 studs (L-591, en pause chez Cantin, L-594) ; argent d'origine, pas de gris ; plus de contenu peint sur du verre ; révélation par défilé et « 1 in X » lié à la mutation (codé, puis éteint par Cantin le 05/12, L-600).
- 05/12 : nouvelle organisation des sessions (« Applique l'organisation »). Sur origin/main, la section « Organisation des sessions de Clément » de CLAUDE.md date encore du 25/11 : la corriger dans le même envoi.
- Section 0 à relire : taille des objets par rareté, ouverture d'un colis.

## Studio (ids MCP à revérifier par `list_roblox_studios` : ils changent à chaque réouverture)
- DEV « Voler un magasin [DEV] » : ea20e6e3… (02/12, v1837). Cantin y a travaillé le 05/12 (L-611, L-612, streaming à 512 studs, T-579).
- LAB « Voler une boutique [LAB] » : 6ea869fa… (v149) ; le chef UI citait 5d2e4898… (v103) : à recouper. TEST (a7d90cb0…) et PROD : jamais.
- Jetons : ligne 5 de `docs/claude/journal-studio.md` ; au dernier relevé (02/12), LAB libre (chef 3D, v149) et DEV libre (chef Map, v1837). Pas de Play sans l'accord de Clément.
- ContractChecker en Edit, sortie lue par `LogService.MessageOut` ; dernier relevé (02/12) : 80 problèmes · 58 avertissements · 7 pas encore livrés.

## Git
- Le dossier partagé est sur `main` avec 498 commits de retard sur origin/main (05/12). Lire par `git show origin/main:<fichier>` ; lancer le sommaire de la liaison sur une copie d'origin/main ; pousser depuis un worktree à jour (mémoire `shared-checkout-push`).
- Reste à pousser : les fichiers neufs du 05/12 (`ETAT_ACTUEL.md`, `taches/`, `passation-PM.md`, `agents_a_copier/`) ; `docs/claude/journal-studio.md` (lignes des 01 et 02/12, ligne 5) ; dans `tools/clement/`, non suivis des 01-02/12 : `trainee_coup_proto.luau`, `vitre_coups_proto.luau`, `publier_objets_v52.ps1`, `objets_v52_lab_banc.luau` et les 9 `ui_v7_*.luau` (77 fichiers non suivis en tout dans `tools/clement/`, à trier).
- Pas encore dans la liaison : l'UI v7 pour Cantin (paquet UI, sections 27 à 36, à corriger d'après `passation-chef-ui-2026-12-02.md` §1) ; l'admin panel v2 (après l'avis de Clément) ; les sons des 21 armes (après SON-001).
- `.claude/` modifié en local (skills aura-vfx et trailer-tiktok ; marketing-roblox, sound-design et 2 agents non suivis) : une session ne peut pas y écrire (hook) ; à voir avec Clément.

## Prochaine action
Présenter à Clément les sujets qui l'attendent, un par un, dans cet ordre :
1. L-618 et L-615 : un seul vigile par magasin (choix à faire avec Cantin).
2. L-613 : démarches de la bêta sur la PROD (lui seul : compte vérifié, double authentification).
3. L-597 : regarder l'ouverture et le compteur dans le DEV (T-559, T-560).
4. L-614 : ses écrans sur téléphone ; à son oui, lancer UI-001 et MAP-003.
5. OBJ-001 : la commande de publication des zones 3 à 6, puis le château de la zone 2.
Ensuite : MAP-001 (plan de pose), BOX-001 (6 ou 12), SON-001, L-604 (bonus du crochetage), L-554 (URGENT depuis le 29/11 : vérifier s'il est encore ouvert), questions A6, A9 et B10 du 03/12 si elles le sont encore.

## Sources de vérité
`CLAUDE.md` ; `docs/claude/ETAT_ACTUEL.md` ; `docs/claude/taches/` ; la liaison (`bash tools/liaison-sommaire.sh Clément`, jamais en entier) ; `docs/claude/journal-studio.md` ; le doc partagé (section 0, puis journal, section 15).
