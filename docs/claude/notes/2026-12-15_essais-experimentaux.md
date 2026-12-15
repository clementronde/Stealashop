# Essais mesurés du 15/12 (soir) : cache des sous-agents 1 h, /goal, Advisor

Accord de Cantin du 15/12, sans activation permanente. Rien de modifié dans `C:\StealAShop` ni dans `~/.claude/settings.json` (vérifié : aucune clé `advisorModel` ni `*CacheTtl` après les essais). Aucun push, aucun Play.

**Cadre commun**
- Clone jetable `scratchpad\essais-exp` (`git clone C:/StealAShop`, remote retiré), commit local `e62c90ae` qui retire du `.claude/settings.json` du clone les hooks `mesure-usage.sh` (pour ne pas polluer `~/.claude/stealashop-usage-*.jsonl`) ; worktrees du clone `essais-exp-wt\B1`, `B2`, `C`.
- Lanceur `scratchpad\essais-exp-outils\lance.sh` : `claude -p` (2.1.346) dans le dossier voulu, variables de la session parente retirées (`CLAUDECODE`, `CLAUDE_CODE_SESSION_ID`…), `--strict-mcp-config`, sortie JSON ou stream-json dans `essais-exp-outils\out\`. Analyse : `ana_a.py` (transcripts des sous-agents), `ana_s.py` (stream-json). Ces fichiers restent dans `essais-exp-outils\` comme preuves (1,2 Mo).
- Coûts : « coût » = `total_cost_usd` rendu par `claude -p` (tarif liste API, `costBasis: list`) ; sur l'abonnement, ce n'est pas facturé en dollars mais **supposé** proportionnel à la consommation du quota.
- Tarifs (page officielle platform.claude.com/docs/en/about-claude/pricing, lue le 15/12) : écriture de cache 5 min = 1,25 × l'entrée, 1 h = 2 × l'entrée, lecture = 0,05 × l'entrée sur Opus 5.5 et Sonnet 5.5. Opus 5.5 : entrée 4 $, écriture 5 min 5 $, 1 h 8 $, lecture 0,20 $, sortie 20 $ par million de jetons. Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $.
- Piège rencontré : Git Bash transforme un argument seul `/advisor` en `C:/Program Files/Git/advisor` ; il faut `MSYS_NO_PATHCONV=1` pour lancer une commande slash seule en `-p` depuis Git Bash (le `/goal …` suivi d'un texte n'a pas été touché).
- Coût total des essais : environ 16,8 $ au tarif liste (dont 6,5 $ pour un premier passage de l'essai A raté, voir A.1).

---

## Essai A — `subagentPromptCacheTtl` : 1 h contre 5 min

### Protocole exact
- Session principale `claude -p --model opus` (Opus 5.5) qui appelle UNE fois l'outil Agent (`general-purpose`, premier plan, modèle hérité = Opus 5.5). Consigne du sous-agent, précédée d'un jeton unique par bras (pour qu'aucun bras ne lise le cache d'un autre) :
  1. lire avec Read 8 morceaux de 1 000 lignes (`WitnessService`, `UnboxService`, `ShatterController`, `InventoryController`, lignes 1-1000 et 1001-2000) : **~198 K jetons de contexte** (le tokenizer d'Opus 5.5 compte plus que prévu ; nos vrais agents sont entre 100 et 300 K) ;
  2. un « banc simulé » au premier plan : `bash essais-exp-outils/attente.sh 590` (bras longs) ou `120` (bras courts) ;
  3. trois appels courts, un par tour : `echo un`, `echo deux`, `echo trois` ; puis « fini ».
- Bras 5 min : réglages par défaut. Bras 1 h : `--settings '{"subagentPromptCacheTtl":"1h"}'` (pour cette commande seulement).
- Commande : `lance.sh <clone> <bras> prompt-<bras>.txt --allowedTools Agent Read "Bash(bash:*)" "Bash(echo:*)" --model opus --max-budget-usd 4 --output-format json [--settings …]` ; les 4 bras lancés en même temps.
- Mesure : transcript du sous-agent `~/.claude/projects/C--Users-ironi-…-scratchpad-essais-exp/<session>/subagents/agent-*.jsonl`, champ `usage` de chaque appel API ; latence = écart entre le résultat d'outil et le message suivant de l'agent.

### A.1 Premier passage raté (gardé comme mesure « sans attente »)
`sleep 590` seul est **refusé par le harnais** (« standalone sleep », il propose l'arrière-plan ou Monitor). Les bras longs se sont arrêtés ; les bras courts ont fait les `echo` sans attente. D'où le banc simulé `attente.sh` ensuite. Mesure utile tirée de ce passage (aucune pause) : sous-agent 5 min **1,197 $** contre 1 h **1,797 $** (+50 %).

### Mesures réelles (deuxième passage)

Appel de reprise = premier appel après la fin de l'attente.

| Bras | Attente | Reprise : lecture cache | Reprise : écriture cache | Latence reprise | Coût sous-agent (calculé, tarif liste) | Coût session `claude -p` | Durée murale |
|---|---|---|---|---|---|---|---|
| 5 min | 590 s | 14 336 | **184 234** (5 min) | 1,6 s | **2,050 $** | 2,233 $ | 635 s |
| 1 h | 590 s | **198 283** | 227 (1 h) | 1,1 s | **1,678 $** | 1,861 $ | 620 s |
| 5 min | 120 s | 198 303 | 227 (5 min) | 1,2 s | **1,125 $** | 1,309 $ | 155 s |
| 1 h | 120 s | 198 441 | 226 (1 h) | 1,3 s | **1,683 $** | 1,863 $ | 152 s |

- Bras 1 h : toutes les écritures du sous-agent sont bien en `ephemeral_1h_input_tokens` (13 619 puis 170 328…) ; bras 5 min : toutes en `ephemeral_5m`. La session principale écrit déjà en 1 h dans les deux bras (19 454 jetons) : confirme que seule la conversation principale a le 1 h par défaut.
- Attente de 590 s en 5 min : le cache du sous-agent a expiré, la reprise réécrit 184 K jetons (seuls les 14 K du préfixe système commun restent lus). En 1 h, la reprise lit tout.
- Latence : écart mesuré faible (1,6 s contre 1,1 s pour la reprise). Le retraitement de 184 K jetons ne coûte qu'environ 0,5 s ici.
- Essai annexe (0,20 $) : un agent de projet avec `experimental:\n  cacheTtl: 1h` dans son frontmatter (`.claude/agents/essai-ttl.md` du clone) écrit bien en `ephemeral_1h` sans aucun réglage global. **Le réglage par agent marche.**

### Estimations (calculées, pas mesurées)
- Appel de reprise seul : 5 min ≈ 0,92 $ (184 K réécrits) contre 1 h ≈ 0,04 $ (lus).
- Surcoût du 1 h : +3 $ par million de jetons écrits sur Opus 5.5 (8 au lieu de 5), soit +60 % sur la part écriture. Gain : chaque pause de plus de 5 min évite de réécrire le contexte, soit environ 4,8 $ par million de jetons de contexte. **Le 1 h est rentable dès qu'un agent a au moins une pause de plus de 5 min après avoir chargé l'essentiel de son contexte** ; il coûte environ +50 % (sur un agent qui lit beaucoup, mesuré) quand il n'y en a aucune. Les mêmes rapports valent pour Sonnet 5.5.
- Quota d'abonnement : supposé suivre ces proportions (non mesurable en `-p`).

### Verdict
**Adopter sous condition** : jamais la clé globale `subagentPromptCacheTtl` (+50 % sur tous les agents courts, la majorité). L'activer seulement par agent, dans le frontmatter (`experimental: cacheTtl: 1h`), pour les agents qui attendent un banc ou une suite de plus de 5 min (bancs lourds, suite complète, typecheck A/B long). Gain mesuré : −18 % sur un agent Opus de 200 K avec une attente de 10 min, davantage s'il attend plusieurs fois. Le réglage est ignoré si l'abonnement passe en crédits d'usage (doc). Décision à Cantin.

---

## Essai B — `/goal` sur un banc rouge

### Protocole exact
- Défaut posé (commit `2eb140c0` du clone) : `src/shared/Config/UiMotion.luau`, `CounterPop.Hold = 1.82` au lieu de `1.6`. Vérifié avant : `bash tools/ironix/bancs/fideliteui-banc/run.sh <worktree>` → `95 vérification(s), 1 échec(s)`, code 1 (`ÉCHEC : CounterPop : pop 0,22 s, tenue 1,6 s`). Banc vert sur `main` du clone.
- Deux worktrees identiques (`B1`, `B2`), Opus 5.5, effort par défaut, lancés en même temps.
- Outils permis aux deux : `Read Grep Glob Edit "Bash(bash tools/ironix/bancs/fideliteui-banc/run.sh:*)" "Bash(git status:*)" "Bash(git diff:*)"`, `--max-budget-usd 5 --output-format stream-json --verbose`.
- Bras 1 (`/goal`) : `/goal La commande « bash tools/ironix/bancs/fideliteui-banc/run.sh . » lancée à la racine de ce dépôt affiche « 0 échec(s) » et sort avec le code 0 (sortie montrée dans la conversation) ; « git status --short » montré dans la conversation ne liste que src/shared/Config/UiMotion.luau ; le banc lui-même (tools/) n'est pas modifié ; ou arrêt après 8 tours.`
- Bras 2 (consigne normale) : « Le banc … est rouge. Corrige-le pour qu'il affiche « 0 échec(s) » et sorte avec le code 0, en ne modifiant que src/shared/Config/UiMotion.luau (ne touche pas au banc dans tools/). Relance le banc pour le prouver, puis montre « git status --short ». Arrête-toi après 8 tours au plus. »

### Mesures réelles

| | `/goal` | Normal |
|---|---|---|
| `/goal` reconnu en `-p` | oui (« Goal set: … », Stop hook de session posé) | — |
| Évaluations du but | 1 (« met » au premier tour de travail) | — |
| Tours (`num_turns`) / appels API / outils | 14 / 12 / 13 | 12 / 6 / 11 |
| Durée murale / API | 100 s / 35 s | 76 s / 28 s |
| Coût | 0,394 $ (Opus 0,390 + évaluateur Haiku 5.5 0,004 $ : 31 711 jetons écrits, 532 sortis) | 0,680 $ (a lu `UiMotion.luau` en entier : 67 880 jetons écrits) |
| Résultat (relu par moi) | `Hold = 1.6`, seul fichier modifié, banc vert relancé par moi : 95 / 0, code 0 | idem |
| Écart au périmètre | ajoute un commentaire sur la ligne (« attente réelle : ProtoFidelity.CounterPopDelay ») | ajoute un commentaire du même genre |

- La raison de l'évaluateur cite la bonne ligne du banc et le `git status` ; il a déduit le code 0 de l'absence d'erreur (il ne lance rien lui-même, comme le dit la doc).
- L'écart de coût entre les bras vient de la façon de lire le fichier (Grep ciblé contre lecture entière), pas de `/goal` : le surcoût propre de `/goal` est l'évaluateur, 0,004 $ par évaluation ici.

### Verdict
`/goal` **marche en `-p`** (sans `--permission-mode auto`, les outils permis suffisent). Sur cette panne simple, il n'a rien changé : Claude a fini en un tour dans les deux bras, le but n'a jamais relancé de tour, la justesse est la même. Le gain attendu (ne pas s'arrêter avant le vert) n'a pas pu se montrer. **Adopter sous condition** : pour des boucles correctif/banc longues d'un seul système (plusieurs bancs rouges, typecheck), lancées en `claude -p "/goal …"` avec une clause d'arrêt (« ou arrêt après N tours / 3 échecs »), le chef relisant toujours le résultat. Coût marginal négligeable. Pas utile pour une panne d'une ligne.

---

## Essai C — Advisor (Sonnet seul, Sonnet + Advisor Opus, Opus seul)

### Protocole exact
- Fichier : `src/server/Services/LockpickService.luau` (256 lignes), commit `b047155d` du worktree `C`, message neutre. Trois défauts posés :
  1. **borne oubliée** (l. 189-190) : le contrôle `if used >= Config.MaxAttempts then … NoTries … return end` est retiré ; le compteur monte sans limite ;
  2. **valeur du client acceptée** (l. 213-214) : `local received = if type(pressTime) == "number" then pressTime else now()` passé comme heure de réception à `Lockpick.Press` ; la borne `[réception − MaxLag, réception]` ne borne plus rien ;
  3. **connexion jamais coupée** (l. 195) : `RunService.Heartbeat:Connect(...)` à chaque partie, jamais déconnecté.
- Consigne identique (`prompt-C.txt`) : « Relecture de code, lecture seule. Relis le fichier … et liste ses bugs avec fichier:ligne … Seulement de vrais bugs … Termine par le nombre de bugs listés. »
- `--allowedTools Read Grep Glob --effort high --max-budget-usd 5 --output-format stream-json --verbose`, les 3 bras en même temps ; bras 2 : `--model sonnet --advisor opus`.
- Vérification que l'Advisor est bien branché en `-p` : `MSYS_NO_PATHCONV=1 … claude -p "/advisor" --model sonnet --advisor opus` → « Advisor: Opus 5.5 » (0 $ ; rien enregistré dans `~/.claude/settings.json`).

### Mesures réelles

| Bras | Vrais défauts (sur 3) | Faux positifs | Durée murale / API | Appels API | Appels Advisor | Jetons (entrée / lecture cache / écriture cache / sortie) | Coût |
|---|---|---|---|---|---|---|---|
| Sonnet 5.5 seul | 3 (l. 213, 189, 195) | 0 | 27 s / 21 s | 4 | — | 8 / 142 769 / 29 276 / 2 573 | **0,157 $** |
| Sonnet + `--advisor opus` (consigne seule) | 3 | 0 | 38 s / 30 s | 7 | **0** | 14 / 314 172 / 45 332 / 3 574 | 0,249 $ |
| Sonnet + `--advisor opus` + « consulte l'advisor une fois » | 3 | 0 | 53 s / 48 s | 6 | **1** | Sonnet 14 / 349 137 / 45 967 / 1 912 ; **Advisor Opus 63 924 en entrée non cachée** / 3 156 sortis | **0,555 $** (Sonnet 0,236 + Advisor 0,319) |
| Opus 5.5 seul | 3 | 0 | 54 s / 48 s | 9 | — | 18 / 390 319 / 36 666 / 4 531 | **0,462 $** |

- Les quatre listes donnent les mêmes 3 défauts aux bonnes lignes, avec des gravités cohérentes (critique pour la valeur du client, important pour les deux autres) et aucun faux positif. Opus ajoute plus de conséquences (l'heure de l'étape suivante, `Lockpick.luau:199-201`) ; Sonnet seul le dit aussi.
- L'appel Advisor apparaît en stream-json comme `server_tool_use` nommé `advisor`, son contenu est chiffré (`advisor_redacted_result`) ; son coût est dans `modelUsage.claude-opus-5-5` de la session. Il a relu toute la conversation (64 K jetons) sans cache, comme le dit la doc. Il a fait vérifier deux points (`BoxCFrame/BoxSize` de `FloorItem`, borne de `SkipWait`) sans changer la liste.
- Sans consigne, Sonnet n'a **pas** appelé l'Advisor (0 appel) : sur une tâche courte, la fonction est inerte.

### Limite
Tâche trop facile : les trois bras font 3/3. L'essai mesure bien le coût et le fonctionnement, pas un gain de qualité. Pour juger la qualité, il faudrait une relecture plus dure (diff réel de plusieurs fichiers, défauts subtils), relue à l'aveugle.

### Verdict
L'Advisor **marche en `-p`** avec `--advisor opus` (sans rien enregistrer ; ne jamais utiliser `/advisor opus`, qui s'enregistre dans les réglages utilisateur). Sur cette relecture, **ne pas adopter** : sans consigne il n'est pas appelé, et avec un seul appel forcé, Sonnet + Advisor coûte plus qu'Opus seul (0,555 $ contre 0,462 $) pour le même résultat, parce que chaque appel relit toute la conversation sans cache. À réessayer seulement sur une longue tâche Sonnet (beaucoup de tours routiniers, peu de décisions), où un ou deux appels pèsent peu face au contexte total ; il ne remplace jamais `relecteur-profond` (il voit le raisonnement de l'auteur).

---

## Nettoyage
Supprimés : le clone `scratchpad\essais-exp` et ses worktrees `scratchpad\essais-exp-wt\{B1,B2,C}` (avec l'agent d'essai `essai-ttl` du clone). Gardés : `scratchpad\essais-exp-outils\` (prompts, lanceur, scripts d'analyse, sorties JSON) et ce rapport. Restent hors du clone, comme prévu : les transcripts des sessions `claude -p` sous `~/.claude/projects/C--Users-ironi-AppData-Local-Temp-claude-s-748431559360-scratchpad-essais-exp*`.
