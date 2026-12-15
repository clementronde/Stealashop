# Essais du 15/12 au soir : baseRef, workflow, Ruflo (accord de Cantin, sans activation permanente)

Rapports détaillés : `2026-12-15_fonctions-natives-claude.md`, `2026-12-15_worktrees-inventaire.md`, `2026-12-15_perf-agents.md`. Rapport de l'essai baseRef : scratchpad de la session (`baseref-essai.md`).

## 1. `worktree.baseRef: "head"` (clone jetable, 10 lancements `claude -p`, 0,08 $)

| Cas | Sans le réglage (`"fresh"`) | Avec `"head"` |
|---|---|---|
| Commits locaux non poussés | sous-agent parti d'origin/main, 7 commits absents | parti du HEAD local, tous présents |
| Branche de fusion locale | origin/main | la fusion locale |
| Session dans un worktree | origin/main | HEAD de ce worktree (le réglage doit être lu dans ce worktree) |
| Modifications non commitées | ne suivent pas | ne suivent pas (attendu) |
| Champ « Base » de `lot-agents` | l'agent s'arrête en BLOQUÉ (piège connu) | correspond |
| `fusion-lot.sh` | conflit sur `Features`, résolu par le script | aucun conflit |

Concluant. Pour l'adopter : `"worktree": {"baseRef": "head"}` dans `C:\StealAShop\.claude\settings.local.json` (local, ne touche pas les sessions de Clément), et la ligne 19 de `.claude/skills/lot-agents/SKILL.md` réécrite (l'agent part du HEAD du chef au lancement : commiter avant de lancer). Hors sujet trouvé : `guard-src-push.sh` contrôle le checkout de `CLAUDE_PROJECT_DIR`, pas le dossier d'où part le push (sans effet pour Ironix).

## 2. Dynamic Workflow contre méthode classique (même audit transversal, lecture seule)

| | Workflow (4 chercheurs + 3 vérificateurs) | Classique (1 agent, qui a lancé 3 sous-agents) |
|---|---|---|
| Durée | 11,5 min | 18,4 min |
| Trouvailles rendues | 7, dont 3 confirmées et 4 réfutées par la vérification adverse | 7, relues par l'agent lui-même (5 sur 7) |
| Bugs importants en PROD | cadeaux qui font monter la zone des cadeaux suivants ; RTBF (Feedback_v1, AdminLog_v1) | `LockShop` sans contrôle de distance côté serveur ; RTBF |
| Autres | temps de jeu perdu sur plantage serveur (mineur) | crochetage : heure d'appui du client exploitable (important, DEV) ; quête « Earn $X » remplie par les récompenses (à trancher) ; OfflineTime niveaux 3-4 si `SkillTreeV2` coupé (latent) ; remise à zéro admin (DEV) |
| Achats Robux | 3 pistes, toutes réfutées | aucun bug, contrôles listés |

Lecture : les deux méthodes sont **complémentaires** (une seule trouvaille importante en commun, RTBF). Le workflow filtre mieux les faux positifs (vérification indépendante) et va plus vite ; l'agent unique a trouvé deux bugs importants que le workflow a manqués. Tokens : non comparables proprement (le compteur des notifications ne mesure que la dernière requête, voir `2026-12-15_perf-agents.md`). Recommandation : workflow pour les audits transversaux, avec plus de chercheurs par domaine (ses domaines « interrupteurs » et « économie » n'ont presque rien rendu).

## 3. Ruflo (mémoire sémantique, installé dans `C:\ruflo-essai`, 1,2 Go, 6 745 entrées de nos copies)

6 questions à réponse connue, posées avec d'autres mots que le texte :
- Ruflo : 1 sur 6 dans ses 3 premiers résultats (Q6, rebase), environ 1,7 s par recherche ;
- `grep` avec des mots des mêmes questions : 3 sur 6 nets (voile noir, Server Luck, rebase), 1 à moitié (poursuite : note et liaison, pas le commit), 2 ratés.
Avec les bons mots, `grep` et `git log` trouvent 6 sur 6 en une commande. Cause probable : le modèle de Ruflo (MiniLM, surtout anglais) comprend mal un historique en français. Conclusion : pas d'intérêt aujourd'hui ; la recherche dans les anciennes conversations (`search_session_transcripts`) et `git log -i --grep` suffisent. Dossier `C:\ruflo-essai` à supprimer avec l'accord de Cantin.
