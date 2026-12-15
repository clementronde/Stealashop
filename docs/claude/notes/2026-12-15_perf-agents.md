# Performance des agents de Steal a Shop, du 01/12 au 15/12 (lecture seule)

Machine analysée : celle d'Ironix (`C:\Users\ironi`). Les sessions de Clément, sur son poste, ne sont pas comprises. Aucun réglage n'a été changé et aucun hook n'a été ajouté. Les scripts d'analyse sont dans le scratchpad (`agg.py`, `ana.py`, `ana2.py`, `ana3.py`, `para.py`, `tooltime.py`, `bancs.py`, à lancer avec `python -I`).

**MESURÉ** = compté dans les fichiers, avec la source citée. **ESTIMÉ** = calcul ou jugement fait à partir des mesures.

---

## Recommandations, par ordre d'intérêt

1. **La garde des worktrees est la première cause d'erreurs (MESURÉ).** On compte 449 appels d'outil refusés, dans 210 agents sur 485 (43 %). Le message est « This agent is isolated in the worktree … but this command changes directory to the shared checkout » ou « … too complex to verify ». Les agents font `cd /c/StealAShop`, `git -C C:/StealAShop` ou `bancs.sh lancer --repo C:/StealAShop` depuis leur worktree. ESTIMÉ : chaque refus coûte un tour de modèle, soit environ 449 × 150 à 300 k jetons de cache relus (70 à 130 M) et 2,5 à 5 h d'agent. Correctif simple, dans les gabarits du skill `lot-agents` et dans le skill `bancs` : « dans un worktree, chemins relatifs, `--repo .` ou `$(git rev-parse --show-toplevel)`, jamais `C:/StealAShop` ». Il faut aussi relire les briefs qui citent `C:\StealAShop` en dur.
2. **Ne pas reprendre un agent dont le worktree n'a rien changé (MESURÉ).** Quatre agents ont fini BLOQUÉ, les 13/12 et 14/12 (L-823, L-843.2/L-860, Supprimer la V1 candidate, Fortune Vault 2 Secrets). Leur worktree avait disparu, nettoyé après un premier compte rendu sans changement. Ils ont donné quatre relances « (relance) », de 15 M de jetons chacune environ. Règle à ajouter au skill `lot-agents` : pour un agent rendu sans commit, relancer un agent neuf plutôt que de le reprendre par SendMessage. Autre solution : lui demander de committer d'abord un brouillon.
3. **Regarder les plafonds de quota avant une rafale (MESURÉ).** Le 07/12 à 19:43, « You've hit your Fable limit » a coupé deux agents Fable (« Poursuite : interception à courte distance », 152 M, et « L-644 »). Ils ont été relancés en Opus (140 M + 85 M). Le 14/12 à 19:37, « You've hit your weekly limit » a coupé « Admin v6 suite » et « UI : L-853 ». Cantin peut taper `/usage` avant chaque grosse rafale et garder Fable pour des tâches courtes quand la limite approche.
4. **Les bancs sont le premier temps d'attente (MESURÉ).** Sur les 94 h passées dans les outils des sous-agents, il y a 33 h de bancs, 16 h de boucles `until grep -q …`/`sleep` qui attendent un verdict de banc et 13 h de typecheck, soit 66 %. De son côté, le chef est resté 14,4 h inactif à attendre une commande de fond (bancs, suites), contre 5,5 h pour attendre un agent. Pistes : (a) dans le skill `bancs`, remplacer les boucles `until`/`sleep` par `run_in_background` et sa notification, ou par Monitor (gain de jetons surtout, ESTIMÉ) ; (b) le 13/12, journée la plus chargée (264 lancements de bancs, 82 agents), on relève 30 DELAI sur 33 et 78 ERREUR_INFRA sur 79 : c'est la saturation de la machine (ESTIMÉ). Plafonner le nombre de lancements de bancs simultanés les jours de rafale.
5. **Une ligne `SubagentStop` vaut la peine (ESTIMÉ, détail en section 9).** Elle coûte peu (asynchrone), et elle seule donne les tokens et la durée de chaque agent sans avoir à relire 3,9 Go de transcripts. Ces fichiers peuvent aussi être purgés avec le temps.
6. **Petites frictions faciles à retirer (MESURÉ).** 20 appels à `python`/`python3` ont touché l'alias du Microsoft Store (« Python was not found »), dans 19 agents. 136 refus « Edit/Write sans Read » ou « fichier modifié depuis la lecture », dans 42 agents. Il suffit d'une ligne dans le gabarit de brief : chemin de Python ou `py`, et Read avant Edit.
7. **Effort et modèle : ne rien changer sans comparaison (règle de Cantin).** Les agents Fable en effort max coûtent en moyenne 194 M de jetons et 139 min. Les Opus sans effort indiqué coûtent 23 M et 62 min. Mais les tâches ne sont pas les mêmes : en effort max ou xhigh, il y avait les poursuites et la V1 candidate. Si Cantin veut trancher, il faut un essai A/B sur une même tâche. Les 10 agents du projet sur 12 déclarés `effort: max` (`.claude/agents/*.md`) sont du côté de Clément et presque jamais lancés ici (`ui-studio` 2 fois, `analyste-video` 3 fois) : rien à mesurer sur cette machine.
8. **Parallélisme : déjà élevé, peu à gagner (MESURÉ puis ESTIMÉ).** 70 % du temps actif des agents s'est passé avec au moins 2 agents en même temps, et il y a eu des rafales de 2 à 15 lancements. On ne trouve que 4 ou 5 vraies paires d'agents indépendants lancés l'un après l'autre, pour un gain d'environ 1 h en 15 jours.
9. **Hooks actuels : ils ne ralentissent pas de façon notable (mesuré au banc, total ESTIMÉ).** Les deux gardes PreToolUse prennent 0,2 à 0,3 s par appel Bash ou PowerShell, ce qui fait 2,5 à 5 h cumulées sur environ 32 000 appels, réparties entre des agents en parallèle. `mesure-usage.sh` est asynchrone et ne bloque rien.

---

## 1. Volumes globaux (MESURÉ)

Source : `~/.claude/projects/C--StealAShop/*.jsonl` (sessions principales) et `<session>/subagents/agent-*.jsonl` + `.meta.json`, fichiers modifiés depuis le 01/12. Les jetons sont sommés sur les `message.usage` des lignes assistant, une seule fois par `message.id`. Commande : `python -I agg.py data.json && python -I ana.py data.json`.

| | Sous-agents | Fils principaux (chef) |
|---|---|---|
| Nombre | 485 agents | 9 465 appels de modèle (Opus 5.5) |
| Jetons traités (entrée + cache + sortie) | 9 624 M (dont 9 419 M de cache relu, 172 M de cache écrit, 31,7 M de sortie) | 3 989 M (dont 6,5 M de sortie) |
| Part pondérée ESTIMÉE (cache relu × 0,1, cache écrit × 1,25, sortie × 5 ; sans écart de prix entre modèles) | 74 % (Opus 58 %, Fable 10 %, Sonnet 7 %, Haiku ~0 %) | 26 % |
| Temps actif (écarts de 30 min ou plus retirés) | 213 h, médiane de 16 min par agent | — |

Le `subagent_tokens` des notifications (`<usage>`) n'est pas la consommation. La doc des hooks dit que `totalTokens` ne couvre que la dernière requête. Exemple : « Mode V1 candidate » affiche 667 k dans sa notification, pour 260 M traités.

Jetons des sous-agents par jour : 07/12 = 1 412 M (fenêtre « effort max + Fable » accordée par Cantin jusqu'au reset du lundi 23 h), 12/12 = 1 851 M (110 agents, audits et correctifs), 13/12 = 1 408 M (82 agents). Les autres jours vont de 300 à 700 M.

## 2. Top 15 des sous-agents par jetons (MESURÉ)

Effort : valeur passée à l'outil Agent (« - » = celle de la session). Durée : temps actif.

| Début | Description | Modèle | Effort | Jetons | Sortie | Durée | Outils | Erreurs |
|---|---|---|---|---|---|---|---|---|
| 07/12 16:32 | Mode V1 candidate sur le DEV | Fable 5.2 | max | 259,8 M | 772 k | 183 min | 615 | 7 |
| 07/12 15:14 | Crochetage pendant l'ouverture des colis | Fable 5.2 | max | 194,3 M | 480 k | 138 min | 462 | 8 |
| 07/12 15:03 | Poursuite : demi-tour et capture à l'arrêt | Fable 5.2 | max | 170,7 M | 585 k | 148 min | 448 | 7 |
| 08/12 16:24 | Vigile : regard, suivi, capture en magasin | Opus 5.5 | - | 166,8 M | 336 k | 107 min | 348 | 9 |
| 07/12 19:59 | L-645 : retrait des auras | Opus 5.5 | max | 162,7 M | 276 k | 76 min | 372 | 6 |
| 07/12 18:15 | Poursuite : interception à courte distance (coupé par la limite Fable) | Fable 5.2 | max | 152,4 M | 404 k | 88 min | 279 | 3 |
| 07/12 19:51 | Poursuite courte distance : reprise (Opus) | Opus 5.5 | max | 140,2 M | 279 k | 57 min | 311 | 8 |
| 09/12 21:16 | « 1 IN N » sur les objets du défilement | Opus 5.5 | - | 125,6 M | 131 k | 52 min | 432 | 5 |
| 06/12 18:15 | Poids pour tous les colis du jeu | Fable 5.2 | xhigh | 112,5 M | 202 k | 184 min | 280 | 7 |
| 13/12 17:54 | Admin : portée ABUSE/THEMES et v6 | Opus 5.5 | - | 106,6 M | 227 k | 59 min | 287 | 3 |
| 06/12 18:32 | Détection du vigile de ronde et trot | Fable 5.2 | xhigh | 102,2 M | 339 k | 132 min | 247 | 5 |
| 12/12 21:03 | Coder Sleeping Guards (achat Robux) | Opus 5.5 | - | 91,6 M | 177 k | 107 min | 270 | 3 |
| 13/12 11:18 | Lot tuto A : parcours guidé complet | Opus 5.5 | - | 87,9 M | 247 k | 46 min | 203 | 4 |
| 07/12 19:51 | L-644 : une seule échelle Speed (Opus) | Opus 5.5 | - | 84,6 M | 148 k | 39 min | 254 | 6 |
| 13/12 18:44 | L-894 ouverture du colis v5 | Opus 5.5 | - | 83,1 M | 233 k | 73 min | 194 | 2 |

Ces 15 agents font 19 % du coût pondéré des sous-agents, et les 50 premiers 38 %. La dépense est donc répartie : le médian d'un general-purpose est de 13 M de jetons et 18 min.

## 3. Top 15 par durée active (MESURÉ)

| Début | Description | Modèle | Effort | Jetons | Actif | Durée totale (reprises comprises) | Outils |
|---|---|---|---|---|---|---|---|
| 06/12 17:57 | Montants de la renaissance, nouvelle économie | Opus | - | 60,3 M | 199 min | 199 min | 237 |
| 06/12 18:15 | Poids pour tous les colis du jeu | Fable | xhigh | 112,5 M | 184 min | 184 min | 280 |
| 07/12 16:32 | Mode V1 candidate sur le DEV | Fable | max | 259,8 M | 183 min | 183 min | 615 |
| 10/12 20:04 | Branche de sortie = V1 candidate | Opus | - | 74,4 M | 160 min | 160 min | 238 |
| 07/12 15:03 | Poursuite : demi-tour et capture | Fable | max | 170,7 M | 148 min | 148 min | 448 |
| 07/12 15:14 | Crochetage pendant l'ouverture | Fable | max | 194,3 M | 138 min | 138 min | 462 |
| 06/12 18:32 | Détection du vigile de ronde | Fable | xhigh | 102,2 M | 132 min | 132 min | 247 |
| 09/12 21:26 | L-440 : achat Robux des armes et trails | Opus | - | 63,1 M | 118 min | 213 min | 199 |
| 06/12 18:29 | Défilement : animation de base | Fable | xhigh | 33,6 M | 112 min | 148 min | 131 |
| 08/12 18:13 | Risque : argent au-delà de 2^53 | Opus | - | 34,0 M | 112 min | 112 min | 161 |
| 08/12 18:13 | Risque : gel du serveur à la nuit | Opus | - | 29,9 M | 110 min | 110 min | 145 |
| 12/12 21:03 | Coder Sleeping Guards | Opus | - | 91,6 M | 107 min | 107 min | 270 |
| 08/12 16:24 | Vigile : regard, suivi, capture | Opus | - | 166,8 M | 107 min | 107 min | 348 |
| 06/12 18:29 | Une seule vitrine cassée à la fois | Fable | xhigh | 35,2 M | 97 min | 97 min | 147 |
| 02/12 16:00 | Fps : réseau plaques et état | Opus | - | 44,8 M | 97 min | 97 min | 196 |

En durée « murale » (premier à dernier horodatage), les records sont faussés par les reprises : par exemple « Admin v6 suite », 1 165 min, coupé par la limite hebdomadaire puis repris.

Où va le temps actif (MESURÉ, `tooltime.py`, écart entre tool_use et tool_result) : 94 h dans les outils sur 213 h actives. Le reste, environ 119 h, est du temps de modèle (ESTIMÉ, par différence).

| Outil (sous-agents) | Appels | Temps | Part | Moyenne |
|---|---|---|---|---|
| Bash : bancs | 8 914 | 32,9 h | 35 % | 13 s |
| Bash : autre | 18 049 | 21,1 h | 22 % | 4 s |
| Bash : boucles d'attente (`until grep -q …`, `sleep N; cat`) | 708 | 16,3 h | 17 % | 83 s |
| Bash : typecheck | 1 118 | 13,0 h | 14 % | 42 s |
| Bash : git | 3 207 | 4,0 h | 4 % | 4 s |
| Edit | 5 131 | 3,8 h | 4 % | 2,6 s |

## 4. Répartition par type d'agent et par modèle (MESURÉ)

| Type | Agents | Jetons | Moyenne | Actif moyen | Outils moyens |
|---|---|---|---|---|---|
| general-purpose | 433 | 9 337 M | 21,6 M | 55 min (durée murale) | 95 |
| relecteur-profond | 17 | 67 M | 4,0 M | 7 min | 42 |
| analyste-video | 3 | 61 M | 20,2 M | 29 min | 124 |
| agent-skills:security-auditor | 7 | 60 M | 8,6 M | 6 min | 35 |
| (sans meta : workflow) | 5 | 57 M | 11,5 M | 11 min | 72 |
| Explore | 6 | 23 M | 3,8 M | 2 min | 40 |
| Plan, veilleur-benchmark, code-reviewer, claude-code-guide, web-fetch, ui-studio, redacteur-reseaux | 14 | 18 M | — | — | — |

| Modèle | Agents | Jetons | Sortie | Durée murale moyenne |
|---|---|---|---|---|
| Opus 5.5 | 315 | 7 479 M | 23,8 M | 62 min |
| Fable 5.2 | 22 | 1 350 M | 4,3 M | 69 min |
| Sonnet 5.5 | 139 | 792 M | 3,6 M | 21 min |
| Haiku 5.5 | 9 | 2,5 M | 0,04 M | 1 min |

Effort demandé à l'outil Agent (MESURÉ) : aucun sur 460 lancements sur 480 ; `xhigh` 7 fois, `high` 7, `max` 6. Moyennes : Fable max 194 M et 139 min, Fable xhigh 65 M et 104 min, Fable high 10 M et 15 min, Opus max 152 M et 67 min, Opus sans effort 23 M et 62 min, Sonnet 5,7 M et 21 min. Ces écarts suivent surtout la taille des tâches (voir la recommandation 7).

Modèle demandé à l'outil Agent : Opus 266, Sonnet 139, non précisé 50, Fable 22, Haiku 3. Lancés en fond : 470 sur 480. En worktree : 337.

## 5. Skills réellement utilisés (MESURÉ)

Trois sources, qui ne comptent pas la même chose :

- **Outil Skill dans les transcripts** (01/12 au 15/12). Sous-agents : `bancs` 79, `interrupteurs-publication` 32, `debugging` 20, `lot-agents` 16, puis une fois chacun `security-and-hardening`, `performance-optimization`, `sas-ouverture`, `built-in-browser` et `aura-vfx`. Chef : `lot-agents` 8, `bancs` 3, `anthropic-skills:docs` 3, `interrupteurs-publication` 2, puis une fois chacun `ponytail`, `built-in-browser`, `marketing-roblox`, `integration-skills` et `workflow-authoring`.
- **Lecture directe du fichier SKILL.md** par les briefs (« lis le skill `bancs` »), par Read ou `cat`, dans les sous-agents : `bancs` 88, `lot-agents` 64, `interrupteurs-publication` 37, `debugging` 13, `retours-testeurs` 8, `sound-design` 6, `check-prod` 4, `sas-ui` 2, `sas-ouverture` 2. Commande : `grep -ho 'cat [^ "]*skills/[a-z-]*'` et `'"name":"Read"…skills'` sur les `agent-*.jsonl`. **Ces lectures ne passent pas par l'outil Skill, donc ni le hook ni `tools/usage-skills.sh` ne les voient.**
- **Journal du hook** (`~/.claude/stealashop-usage-2026-12.jsonl`, 793 événements, seulement depuis le 13/12 ; `bash tools/usage-skills.sh 2026-12`) : `bancs` 51, `interrupteurs-publication` 22, `lot-agents` 11, `debugging` 4. Règles chargées : `interfaces.md` 76, `bancs.md` 69, `publication.md` 63, `colis.md` 19, `achats-robux.md` 19, `vigiles.md` 9, `sauvegardes.md` 8, `economie.md` 6.

**Jamais invoqués sur cette machine, par aucune des trois voies :** `sas-animation`, `sas-miniatures`, `sas-modeles-map`, `trailer-tiktok` et `passation`. Les skills `sas-*`, `sound-design`, `aura-vfx` et `trailer-tiktok` servent du côté de Clément, sur son poste, où ils ne sont pas mesurés ici. Les 26 skills du plugin `agent-skills` sont presque tous restés inutilisés (2 appels), et les 85 skills du plugin `claude-bughunter` ne l'ont jamais été : c'est un plugin de bug bounty sans rapport avec le jeu (source : `usage-skills.sh`, section « jamais utilisés »). Le retirer allégerait la liste des skills chargée à chaque session (ESTIMÉ ; à décider par Cantin, via le skill `integration-skills`).

## 6. Agents en échec ou repris (MESURÉ)

Source : dernier message des agents (texte ou `SubagentHandback`) et notifications `<status>`.

- **5 BLOQUÉ.** Quatre viennent d'un worktree disparu (cause écrite par l'agent : « mon worktree … a disparu … sans doute nettoyé après mon premier compte rendu puisqu'il n'avait aucun changement ») : L-823 et L-843.2/L-860 le 13/12 à 09:00, « Supprimer la V1 candidate » et « Fortune Vault : 2 Secrets » le 14/12 à 14:22. Les quatre ont été relancés « (relance) ». Le cinquième, « Code sans aucun NPCStore » (09/12), a rendu un verdict de lecture et n'était pas vraiment bloqué.
- **41 FAIT AVEC RÉSERVES.** Ce sont presque toujours des V0 à confirmer, un `LaunchProfile` à régénérer ou un rendu à jouer par Cantin. Ce n'est pas un échec.
- **Notifications `failed` (2 agents)** : « Admin v6 suite » et « UI : L-853 », le 14/12 à 19:37, avec « You've hit your weekly limit · resets 11pm ». **`stopped` (1 agent)** : « Bancs Admin après passage à true », non fini à la fin de la session (14/12).
- **Limite Fable (07/12 à 19:43)** : « Poursuite : interception à courte distance » et « L-644 » ont été coupés, puis relancés en « (Opus) » 8 min plus tard.
- **Relances par description** : la poursuite revient en 11 agents du 02/12 au 13/12, pour environ 590 M au total (« Vigiles et poursuite PvP », demi-tour, interception, reprise Opus, abandon, bugs 2 à 4, « 3 bugs du T-677 encore là », téléport du vigile, décor sans collision…). C'est le système le plus repris (ESTIMÉ : candidat à la revue de complexité du skill `debugging`). Sont aussi repris : la V1 candidate (260 M pour le mode le 07/12, la branche de sortie le 10/12, puis la suppression le 14/12 ; le banc `v1cand` est le plus coûteux de la période, avec 13 h de banc et 110 ECHEC_JEU), ainsi que « Réparer les bancs de la deuxième fusion », « Tri des bancs rouges » (×3) et « Remettre à jour les bancs en retard ».
- **Erreurs d'outil** : 1 116 refus dans 334 agents sur 485.

| Cause | Erreurs | Agents |
|---|---|---|
| Garde worktree (commande vers le dépôt partagé ou trop complexe) | 449 | 210 |
| Commande en échec (exit ≠ 0) | 271 | 169 |
| Autre | 164 | 115 |
| Edit/Write sans Read ou fichier modifié | 136 | 42 |
| Délai dépassé | 24 | 23 |
| Edit : texte introuvable ou ambigu | 22 | 17 |
| Python introuvable (alias du Store) | 20 | 19 |
| Permission refusée | 14 | 9 |
| Hook du projet (refus) | 13 | 12 |

## 7. Temps d'attente

**Bancs (MESURÉ, `bancs.py` sur `C:\StealAShop\.lancements-bancs\2026120*` et `202612[01]*`).**

- 1 488 lancements et 31 550 reçus, pour 997 h de bancs cumulées (en parallèle). Durée médiane d'un banc : 39 s ; p90 : 282 s ; maximum : 51 min. Un lancement typique dure 1,3 min pour 4 bancs.
- Verdicts : SUCCES 29 112, ECHEC_JEU 2 085, DESACTIVE 174, ERREUR_INFRA 79, **DELAI 33**, ERREUR_LANCEUR 30, INCOMPLET 28, ERREUR_BANC 9. DELAI vient du 13/12 pour 30 cas sur 33, ERREUR_INFRA pour 78 sur 79.
- 50 suites complètes (plus de 100 bancs) en 15 jours, d'une durée médiane d'environ 30 min. Les plus longues : 217 min (09/12 à 21:59), 125 min (10/12), 124 min (09/12), 120 min (08/12), 90 min (13/12).
- 215 lancements répètent la même sélection sur le même dépôt en moins de 3 h : ce sont des relances (ESTIMÉ : surtout « corrigé, je relance »).
- L'attente d'un jeton de lancement est faible : 1,7 h au total, 4 s au plus. Le système de jetons ne freine donc presque pas, ce qui va avec la saturation du 13/12.
- Bancs qui coûtent le plus de temps : `v1cand` 13,0 h, `a39` 11,9 h, `a486` 11,9 h, `a171` 11,2 h, `a208` 9,7 h, `close` 9,6 h, `l616` 9,6 h. Bancs les plus souvent rouges : `v1cand` 110, `a486` 105, `a312` 67.

**Le chef qui attend (MESURÉ, écart entre sa dernière action et la notification suivante).** Commandes de fond (bancs, suites) : 156 attentes, médiane 1,7 min, 14,4 h au total, 21 de plus de 10 min. Agents : 174 attentes, médiane 5 s, 5,5 h au total, 11 de plus de 10 min.

**L'humain (Cantin ou Ironix) qui répond (MESURÉ).** Il y a 572 messages humains après une réponse du chef. Délais : moins d'1 min 240 fois, 1 à 5 min 226 fois, 5 à 30 min 82 fois, 30 min à 2 h 15 fois, plus de 2 h 9 fois (nuits). Médiane : 1,2 min. Total des délais de 5 min à 2 h : 35 h. Le chef attend donc rarement longtemps une réponse. Cette mesure ne distingue pas Cantin d'Ironix.

## 8. Tâches qui auraient pu être lancées en parallèle

Mesure (`para.py`) : 30 % du temps actif des agents avec 1 seul agent, 22 % avec 2, 16 % avec 3, 11 % avec 4, 6 % avec 5 et 15 % avec 6 ou plus. Les rafales de lancements (90 s au plus entre deux) : 156 seuls, 40 par 2, 20 par 3, 11 par 4, et jusqu'à 15 d'un coup.

Paires « B lancé moins de 15 min après la fin de A, rien d'autre en cours, aucun message humain entre les deux » : 14. Celles qui semblent vraiment indépendantes (ESTIMÉ, d'après la description) :

- « Prix Robux face au benchmark » (11/12, lecture seule) : il aurait pu partir avec les correctifs de 14:09 à 14:27.
- « Étude d'Orca » (15/12, lecture seule) : après « Index/Admin lit l'écran F2R ».
- « Décor sans collision (poursuite) », puis « Lot tuto A » (13/12) : les fichiers semblent différents.
- « Rédiger T- neufs », puis « L-842 INVENTORY FULL » (13/12).

Les autres paires sont liées : une relecture profonde après le code, « Tri des 26 bancs rouges » après la fusion, pr-test-analyzer après L-645. Gain ESTIMÉ : environ 1 h en 15 jours. Les vraies chaînes d'attente sont les bancs (section 7) et l'enchaînement fusion → suite complète → tri des rouges, qui est séquentiel par nature.

## 9. Réglages qui ralentissent

- **Hooks (mesuré au banc, total ESTIMÉ).** Un appel prend environ 230 ms pour `guard-git.sh` et 230 à 290 ms pour `guard-src-push.sh`. Un `bash` vide prend déjà 130 ms. Mesure : 5 appels par entrée JSON d'essai sur stdin, `date +%s%N`. D'après la doc, les hooks d'un même événement tournent en parallèle, soit environ 0,3 s par appel Bash ou PowerShell. Pour environ 32 000 appels (31 840 Bash et 68 PowerShell dans les sous-agents, plus ceux du chef), cela fait 2,5 à 5 h cumulées, à peu près 3 à 5 % du temps d'outil. C'est acceptable. Si un jour il faut gagner, le plus simple serait de fusionner les deux gardes en un seul script (un seul démarrage de bash). Les durées de hook ne figurent pas dans les transcripts.
- **`mesure-usage.sh`** : environ 0,6 s, mais `async: true`, donc il ne bloque rien. Il était lancé avec un faux HOME dans le scratchpad, sans écrire dans le vrai journal.
- **Efforts au maximum** : seuls 20 lancements sur 480 ont précisé un effort, presque tous pendant la fenêtre « effort max » du 06 au 07/12. Pas de recommandation sans comparaison A/B (règle de Cantin).
- **Garde des worktrees de Claude Code** : ce n'est pas un réglage du projet, mais c'est le premier frein mesuré (recommandation 1).
- **Disque** : 294 dossiers dans `.claude/worktrees`. Chaque reçu de banc recopie `lanceur.sh` (233 Ko), `preparation.sh` (231 Ko) et `entrees-completes.txt` (125 Ko), soit environ 0,6 Mo × 1 488. Parcourir `.lancements-bancs` a pris plus de 3 min (MESURÉ). Ce n'est pas bloquant, mais un nettoyage des anciens reçus et worktrees accélérerait les recherches (ESTIMÉ).

## 10. Hook `SubagentStop`

**Ce que dit la doc** (https://code.claude.com/docs/en/hooks, section SubagentStop) :

- Il se déclenche quand un sous-agent a fini de répondre.
- Le matcher porte sur `agent_type`, avec les mêmes valeurs que `SubagentStart`.
- Il reçoit, en plus des champs communs : `stop_hook_active`, `agent_id`, `agent_type`, `agent_transcript_path` (le transcript du sous-agent, dans `subagents/`), `last_assistant_message`, `background_tasks` et `session_crons`.
- **Il ne reçoit ni jetons ni durée.** Il faut les tirer de `agent_transcript_path`.
- Avec `SubagentHandback` (v2.1.271 et plus), `last_assistant_message` ne contient pas le rapport. Le rapport est le `tool_input.message` d'un `PostToolUse` dont le matcher est `SubagentHandback`.
- Il se déclenche aussi pour des agents internes (suggestions de prompt, `/btw`), avec un `agent_type` vide. Un matcher nommé (`general-purpose|relecteur-profond|…`) les écarte.
- Un exit 2 ou `decision: "block"` empêche l'agent de s'arrêter : le hook ne doit jamais faire ça, il doit toujours sortir en 0.
- La doc précise aussi que pour un agent en fond, le `PostToolUse` de l'outil Agent n'a aucun champ d'usage (`async_launched`). Le hook actuel ne peut donc pas compter les jetons.

**Ce qu'on y écrirait** : une ligne JSON par agent dans `~/.claude/stealashop-usage-AAAA-MM.jsonl`, avec date, `SubagentStop`, `agent_type`, `agent_id`, durée (premier à dernier horodatage du transcript), nombre d'appels de modèle, jetons entrée/cache écrit/cache relu/sortie sommés par `message.id`, modèle, nombre d'outils et d'erreurs d'outil, et statut (FAIT / FAIT AVEC RÉSERVES / BLOQUÉ). Le statut se lit dans le rapport `SubagentHandback` : il faut une seconde petite ligne sur `PostToolUse` avec le matcher `SubagentHandback`, jointe par `agent_id`, ou une lecture de ce `tool_use` dans le transcript. Comme aujourd'hui, ni prompt ni contenu.

**Coût (ESTIMÉ)** : une lecture du transcript par agent, de 0,5 à 60 Mo, avec awk ou Python, entre 0,2 et 2 s, en `async: true`. C'est sans effet sur l'agent ni sur le chef. Environ 30 agents par jour → quelques dizaines de secondes de processeur par jour.

**Conflit avec le hook actuel** : aucun sur le fond, c'est un autre événement. Il faut seulement savoir que `mesure-usage.sh` ne garde que les clés de profondeur 2 et sort en 0 pour tout événement inconnu. On peut donc soit lui ajouter une branche `SubagentStop`, soit écrire un script à part qui écrit dans le même fichier. Le script à part est plus simple, car le parseur awk actuel n'est pas fait pour sommer un JSONL. `tools/usage-skills.sh` devra ignorer ces lignes ou les résumer. Point de vigilance : écritures concurrentes dans le même fichier quand plusieurs agents finissent ensemble. `>>` d'une seule ligne courte suffit en pratique.

**Ce que ça apporte** : les sections 2 à 4 de ce rapport, en continu, en un `awk` sur un petit fichier au lieu de 26 s sur 3,9 Go de transcripts. Les chiffres restent aussi disponibles après la purge éventuelle des vieux transcripts.

## 11. Ce que Cantin peut taper lui-même (ce rapport ne peut pas les lancer)

- **`/usage`** (alias `/cost` et `/stats`) : coût de la session, **plafonds du forfait (session, semaine, Fable)** et activité, avec le détail de ce qui compte contre les plafonds. C'est ce qui manque ici pour prévenir les coupures du 07/12 et du 14/12. À taper avant une rafale d'agents.
- **`/insights`** : rapport HTML sur les sessions récentes de la machine (façons d'utiliser Claude Code, ce qui coince, fonctions à essayer). Il donnerait une lecture qualitative des frictions, en complément des chiffres d'ici. Il a lui-même un coût : voir la page « Analyze your usage patterns » de la doc des coûts.
- **`/context`** dans la session du chef : ce qui remplit la fenêtre (règles, skills, outils MCP), utile pour juger le poids des 85 skills `claude-bughunter`.
