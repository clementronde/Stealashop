# Fonctions natives de Claude Desktop (onglet Code) et de Claude Code : ce que Steal a Shop n'exploite pas encore

Étude en lecture seule du 15/12/2026. Aucun réglage, fichier ou configuration n'a été modifié.

Légende des sources :
- **[Doc]** : documentation officielle, avec lien (code.claude.com/docs, lue le 15/12).
- **[Vu]** : constaté dans notre environnement le 15/12 (outils `ccd_settings.get_settings`, `ccd_host.get_storage_usage`, `ccd_session_mgmt.get_usage`, `scheduled-tasks.list`, `ccd_sidebar.list_groups`, lecture de `~/.claude/settings.json`, `.claude/settings.json`, `.claude/agents/*.md`, `git worktree list`).
- **[Supposé]** : déduit, non vérifié.

---

## 0. Faits relevés dans notre environnement [Vu]

- Abonnement **Ultra** (personnel). Fenêtres d'usage : « Weekly · all models » 8 %, « Weekly · Fable » 1 %, remise à zéro le 21/12 ; crédits d'usage (extra usage) **désactivés**.
- Réglages Desktop actuels : notifications de permission, de question et de fin de tâche = **bannières** (défaut) ; « Draw attention on notifications » = **Off** ; son = système ; **Keep computer awake while Claude works = On**, aussi sur batterie ; Prompt suggestions = On ; **Connect new sessions to Remote Control = Off** ; Auto-archive après PR = Off ; Archive inactive sessions = Never ; préfixe de branche `claude` ; emplacement des worktrees = `<repo>/.claude/worktrees` ; outils navigateur = On ; « Summary and next steps » = On ; Auto mode autorisé ; Bypass = off.
- `~/.claude/settings.json` contient déjà `"inputNeededNotifEnabled": true` et `"agentPushNotifEnabled": true` : ce sont les deux bascules de push téléphone (« Push when actions required », « Push when Claude decides »). Elles ne servent que pendant une session reliée à Remote Control.
- Remote Control a déjà servi : le skill `lot-agents` note « Depuis le téléphone (Remote Control), `start_session` est refusé ».
- **Aucune** tâche planifiée locale, **aucune** section de barre latérale.
- Worktrees : **294** dossiers `agent-*` dans `C:\StealAShop\.claude\worktrees`, **333** worktrees git en tout (plus le checkout principal). Dates des dossiers : 28/11 (6) → 15/12 (14), dont 70 le 13/12. Le panneau de stockage de l'app en compte **0**, car il ne voit que les worktrees qu'elle crée elle-même pour une session, pas ceux de l'outil Agent. Taille estimée **≈ 200 Go** (3 échantillons de 0,7 Go ; section 5). 492,6 Go libres sur le disque.
- Historique des conversations : 1,2 Go (`transcripts`) + 5,6 Go (autre historique).
- Agents du projet : tous en `model: inherit`, la plupart en `effort: max` (sauf `redacteur-reseaux` et `veilleur-benchmark` en `high`, `relecteur-profond` sans effort).
- Hooks du projet : `guard-src-push.sh`, `guard-git.sh` (PreToolUse), `mesure-usage.sh` (PostToolUse Skill|Agent|Task, SubagentStart, InstructionsLoaded) qui compte les **événements** sans les tokens.
- Agent Teams **non activé** : aucune variable `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` dans les réglages lus.
- Aucun `cleanupPeriodDays` ni `worktree.baseRef` réglé : valeurs par défaut (30 jours, `"fresh"`).

---

## 1. Recommandations classées par pertinence

### À adopter tout de suite (gratuit ou presque, aucun conflit)

1. **Superviser les sous-agents dans le panneau « Background tasks » et en vue Verbose.** Le panneau liste les sous-agents, les commandes shell en arrière-plan et les workflows. Un clic sur une ligne ouvre la sortie de l'agent ou l'arrête. `Ctrl+O` fait passer le fil en Normal, Thinking puis Verbose, qui montre chaque appel d'outil. Raison : c'est la supervision native, sans aucun coût en tokens. [Doc](https://code.claude.com/docs/en/desktop)
2. **Push sur le téléphone quand une décision est nécessaire.** Allumer **Remote Control** sur la session du chef seulement. Les deux bascules de push sont déjà actives [Vu]. Le chef peut aussi envoyer lui-même un push (outil `PushNotification`) au moment d'une question à Cantin. Raison : Cantin est souvent sur téléphone ; le coût est nul. [Doc](https://code.claude.com/docs/en/remote-control.md#mobile-push-notifications)
3. **« Préviens-moi quand la session X a fini » (`notify_when_idle`).** Le chef s'abonne à la fin d'une session sœur, sans tour ni token dans la session surveillée et sans interroger en boucle. Raison : on remplace le « point en cours » par une seule alerte. [Doc](https://code.claude.com/docs/en/cross-session-messaging.md#get-a-notice-when-another-session-goes-idle)
4. **Side chat `Ctrl+;` (ou `/btw`).** Cantin pose une question au chef pendant qu'il travaille, sans dérailler la conversation : la réponse ne s'ajoute pas au fil principal. Raison : moins d'interruptions et un contexte du chef plus propre. [Doc](https://code.claude.com/docs/en/desktop)
5. **Décider du nettoyage automatique des worktrees d'agents avant le 28/12.** Claude Code supprime de lui-même les worktrees **propres** de sous-agents plus vieux que `cleanupPeriodDays` (30 jours), et peut supprimer tout de suite un worktree propre sans nouveau commit. Raison : cela contredit notre règle « jamais de suppression de worktree sans accord », et nos plus vieux dossiers datent du 28/11. C'est une décision de Cantin (section 3.9). [Doc](https://code.claude.com/docs/en/worktrees.md#clean-up-subagent-and-background-session-worktrees)
6. **Ranger la barre latérale.** Créer des sections (« Chef code », « Sessions side », « Clément / LAB »…) et épingler la session du chef. L'affichage côte à côte s'ouvre avec `Alt+clic`, une fenêtre séparée avec `Ctrl+clic`. Raison : lisibilité, sans aucun coût. [Doc](https://code.claude.com/docs/en/desktop)
7. **Suivre l'usage avec l'anneau d'usage (ligne sous la zone de saisie) et la carte Context.** Le chef dispose aussi de `get_usage`. Raison : on rythme les sessions et on choisit le moment de la passation. [Doc](https://code.claude.com/docs/en/desktop) [Vu]

### À essayer (intérêt réel, à cadrer)

8. **`worktree.baseRef: "head"`** dans `.claude/settings.json`. Les worktrees d'agents partiraient du HEAD local au lieu d'`origin/main`, ce qui corrige le piège noté dans `lot-agents` (« un worktree d'agent peut partir d'`origin/main` et non de la branche de fusion »). Le chef ferait un essai sur un agent. [Doc](https://code.claude.com/docs/en/worktrees.md#choose-the-base-branch)
9. **`/usage` et sa répartition par sous-agents, skills, plugins et serveurs MCP** (touches `d`/`w` pour 24 h ou 7 jours), plus `/insights` une fois. C'est ce qui manque à `mesure-usage.sh`, qui ne voit pas les tokens. Disponibilité dans l'onglet Code : à vérifier. [Doc](https://code.claude.com/docs/en/costs.md#plan-usage-breakdown)
10. **Dynamic workflows, en lecture seule.** Audits transverses (remotes, contrat de noms), revue « plusieurs angles » avant une décision PROD, `/deep-research`. Taille « small » ou « medium », jamais pendant une suite de bancs. [Doc](https://code.claude.com/docs/en/workflows.md)
11. **Tâche planifiée locale en lecture seule** : par exemple un bilan du matin (sommaire de la liaison, worktrees, usage) écrit dans un fichier. Case **Worktree** cochée, rien qui touche le checkout de Script Sync. [Doc](https://code.claude.com/docs/en/desktop-scheduled-tasks.md)
12. **Advisor (`/advisor opus`)** pour les agents en Sonnet : un « second avis » Opus aux moments clés, à moindre coût qu'un Opus du début à la fin. Expérimental. [Doc](https://code.claude.com/docs/en/advisor.md)
13. **`/goal`** pour un agent qui doit « tenir jusqu'au banc vert » (condition vérifiable, bornée en tours). [Doc](https://code.claude.com/docs/en/goal.md)
14. **« Let your phone and claude.ai start sessions here »** (Settings > Code), sur une liste de dossiers : Cantin lance une session sur le PC depuis son téléphone. Seulement sur un dossier autre que `C:\StealAShop`, ou en mode worktree. [Doc](https://code.claude.com/docs/en/claude-projects.md#run-a-thread-on-your-own-computer)
15. **`subagentPromptCacheTtl: "1h"`** : utile si des sous-agents attendent souvent plus de 5 minutes (bancs). À mesurer avant de généraliser. [Doc](https://code.claude.com/docs/en/workflows.md#prompt-caching-in-a-fan-out)

### À ignorer (pour l'instant), avec la raison

- **Agent Teams** : indisponible dans Desktop [Doc], expérimental. L'activer transforme les sous-agents nommés en coéquipiers ; les coéquipiers n'ont pas de worktree ; pas de sous-agents en arrière-plan depuis un coéquipier. Contraire à « un écrivain par fichier » et à « un seul chef qui fusionne ».
- **Agent view (`claude agents`, `--bg`)** : CLI, en research preview ; la barre latérale de Desktop fait déjà ce travail.
- **Projects (fils dans le cloud)** : bêta, clone GitHub frais, ni Studio, ni MCP local, ni hooks du projet. Inadapté au code Roblox testé en local.
- **Tâches planifiées cloud (ex-routines)** : même limite (pas de Studio, pas de bancs locaux).
- **Channels (Telegram, Discord)** : CLI seulement, plugin à installer ; Remote Control suffit.
- **Status line** : réglage du terminal ; aucune mention de Desktop dans sa page [Supposé : sans effet dans l'onglet Code].
- **Mods** : possibles dans Desktop (depuis 2.1.286), mais c'est du code JS à maintenir et à faire confiance ; trop de complexité pour le gain actuel.
- **Fast mode** : facturé sur les crédits d'usage, qui sont désactivés chez nous [Vu].
- **Suivi de PR, auto-fix, Merge when ready, `/ship`, `/steward`** : nous poussons sur `main` sans PR.
- **Partage de session (lien Public)** : lecture seule. Le fil peut contenir des jetons (le jeton MCP est à la ligne 5 du journal Studio). À éviter.
- **Continue in cloud, sessions SSH ou WSL, OpenTelemetry** : sans objet pour nous.
- **`ultracode` permanent (`/effort ultracode`)** : un workflow pour chaque tâche, ce qui fait fondre l'usage ; contraire au « mode éco ».

---

## 2. Tableau des fonctions

| # | Fonction | Disponible chez nous ? (preuve) | Déjà utilisée ? | Intérêt pour Steal a Shop | Coût tokens / perfs | Conflits avec notre organisation | Verdict |
|---|---|---|---|---|---|---|---|
| 1 | Sous-agents en arrière-plan + panneau Background tasks + panneau sous-agent | Oui [Vu : outil Agent ; Doc desktop] | Agents oui ; panneau : à vérifier | Voir en direct ce que fait chaque agent, l'arrêter | Nul (affichage) | Aucun | Adopter |
| 2 | Vue du fil Normal / Thinking / Verbose (`Ctrl+O`) | Oui [Doc desktop] | Non signalé | Lire les appels d'outils d'un agent | Nul | Aucun | Adopter |
| 3 | Transcripts des sous-agents sur disque (`~/.claude/projects/<projet>/<session>/subagents/agent-*.jsonl`) | Oui [Doc sub-agents] | Le chef peut les lire ; peu exploité | Relecture après coup, audit | Nul ; supprimés après 30 j | Aucun | Adopter (chef) |
| 4 | Messagerie entre sessions (`ListAgents`, `SendMessage`, `@nom`, `/list-agents`) | Oui, Windows ≥ 2.1.234 [Doc ; Vu outils] | Oui (sessions side) | Passer un résultat d'une session à l'autre | Chaque message reçu = un tour plein contexte | Un message ne vaut jamais accord [Doc] ; Desktop ne sait pas afficher le dialogue d'attente | Déjà là ; ajouter `notify_when_idle` |
| 5 | Avis de fin d'une autre session (`notify_when_idle`) | Oui ≥ 2.1.236 [Doc] | Non | Le chef est prévenu quand une session side a fini | Nul côté surveillé | Aucun | Adopter |
| 6 | Agent Teams | **Non** dans Desktop [Doc : « available in the CLI, not in Desktop »] ; pas activé [Vu] | Non | Faible | Élevé (≈ 7× en plan mode [Doc costs]) | Coéquipiers sans worktree, sous-agents nommés devenus coéquipiers, chef non transférable | Ignorer |
| 7 | Dynamic workflows (`Workflow`, `/workflows`, `/deep-research`, `ultracode`) | Oui, tous plans payants, Desktop compris [Doc] ; outil visible [Vu] | Non (réservé à une demande explicite) | Audits larges, revues croisées, recherche | Élevé : jusqu'à 16 agents en même temps ; avertissement au-delà de 25 agents ou 1,5 M tokens | Agents en parallèle ⇒ jamais pendant une suite de bancs ; en écriture, un worktree par agent mais fusion par le chef | Essayer en lecture seule, taille small |
| 8 | Remote Control (téléphone, claude.ai) | Oui, Ultra [Doc] ; déjà servi [Vu skill lot-agents] | Oui, ponctuellement | Cantin suit et répond depuis son téléphone | Nul en plus | Les messages tapés au téléphone arrivent dans la vraie session du chef ; même compte claude.ai que le PC | Adopter pour la session du chef |
| 9 | Push téléphone (« Push when actions required / when Claude decides », outil `PushNotification`) | Oui ; bascules déjà à `true` [Vu] | Probablement peu (Remote Control éteint par défaut) | Alerte quand une décision est nécessaire | Nul | Aucun | Adopter |
| 10 | Notifications Windows de l'app (permission, question, fin de tâche, son, clignotement) | Oui [Vu get_settings] | Bannières par défaut | Sur le PC | Nul | Aucun | Allumer « Draw attention » |
| 11 | Lancer une session sur le PC depuis le téléphone (« Let your phone and claude.ai start sessions here ») | Doc oui (≥ 2.1.302) ; présence du réglage dans notre app : à vérifier | Non | Cantin démarre un travail sans être au PC | Normal | Une session ouverte dans `C:\StealAShop` travaille dans le checkout de Script Sync | Essayer, dossier dédié ou worktree |
| 12 | Worktrees de session Desktop (bouton **Worktree**) | Oui [Doc ; Vu emplacement] | Non (le chef travaille dans le checkout) | Isoler une session side qui écrit | Disque | Le chef doit rester dans `C:\StealAShop` (Script Sync) | Pour les sessions side qui écrivent |
| 13 | Nettoyage auto des worktrees d'agents (`cleanupPeriodDays`, retrait des worktrees propres) | Actif par défaut [Doc worktrees] | Subi sans le savoir | — | Gagne du disque | **Contraire** à « jamais de suppression sans accord » | Décision Cantin |
| 14 | Stockage (Settings › System › Storage, `/storage`, `clean_up_worktrees`) | Oui [Vu] | Non | Voir l'occupation | Nul | `clean_up_worktrees` ne couvre que les worktrees de l'app, pas nos 294 `agent-*` [Vu : count 0] ; supprimer = accord | Consulter seulement |
| 15 | `worktree.baseRef: "head"` | Oui [Doc] | Non | Corrige le piège « worktree parti d'origin/main » | Nul | Inclut les commits locaux non poussés du checkout, voulu | Essayer |
| 16 | Suivi d'usage : anneau d'usage, carte Context, `/context`, `/usage` (répartition par sous-agent et skill), `/insights`, `get_usage` | Oui [Doc ; Vu get_usage] ; `/usage` dans l'onglet Code : à vérifier | `get_usage` oui ; le reste peu | Savoir quel agent ou skill coûte | `/insights` consomme des tokens ; le reste ≈ nul | Aucun | Adopter |
| 17 | Tokens par tâche ou par agent | Partiel : `/usage` (répartition), `/goal` (tokens du but), `/workflows` (par agent) [Doc] ; par sous-agent dans la notification de fin : à vérifier | Hook `mesure-usage.sh` (événements seulement) | Mesurer le coût réel d'un lot | Nul | Aucun | Essayer (étendre la mesure) |
| 18 | Tâches planifiées locales (Desktop) | Oui ≥ 1.1.5368 [Doc] ; 0 tâche [Vu] | Non | Bilans automatiques, rappels | Une session par exécution | Par défaut, elles tournent sur l'état du dossier (checkout de Script Sync) ⇒ cocher **Worktree** ; une seule exécution rattrapée ; app ouverte et PC éveillé | Essayer en lecture seule |
| 19 | `/loop`, `CronCreate`, `ScheduleWakeup`, `Monitor` (dans une session) | Oui [Vu outils] | `Monitor` : à vérifier | Attendre un banc sans interroger en boucle | Chaque tick envoie tout le contexte (`/loop`) ; `Monitor` est économe | Aucun si un seul banc lourd à la fois | Adopter `Monitor` ; `/loop` avec parcimonie |
| 20 | Tâches planifiées cloud (ex-routines), `RemoteTrigger` | Oui [Doc] | Non | Faible : pas de Studio ni de bancs locaux | Usage du plan | Clone frais, hooks non garantis | Ignorer |
| 21 | Plusieurs panneaux, côte à côte, fenêtres, pop-out | Oui [Doc] | Partiel | Chef et session side visibles en même temps ; diff, terminal | Nul (un peu de RAM) | Aucun | Adopter |
| 22 | Barre latérale : sections, épingles, Group and sort | Oui [Vu outils ; Doc] ; 0 section [Vu] | Non | Ordre et repérage | Nul | Aucun | Adopter |
| 23 | Side chat (`Ctrl+;`, `/btw`) | Oui [Doc] | Non signalé | Question rapide sans casser le fil | Faible (relit le cache) | Aucun | Adopter |
| 24 | Keep awake | Oui, On [Vu] | Oui | Tâches longues, Remote Control | — | Aucun | Déjà réglé ; voir aussi « Keep this computer awake for Remote Control » |
| 25 | Auto-continue au reset de limite (`autoContinueAtUsageLimit`, case « Auto-continue when limits reset ») | Oui ; workflows en pause au lieu d'échouer (Desktop ≥ 2.1.319) [Doc] | Défaut coché [Doc] | Les longs lots survivent à une limite | — | App ouverte | Laisser coché |
| 26 | `/goal` | Oui, Desktop [Doc] | Non | « Jusqu'au banc vert » | Évaluateur Haiku à chaque tour + relances | Aucun | Essayer sur un agent |
| 27 | Advisor (`/advisor`) | Oui, expérimental, abonnement [Doc] | Non | Agents en Sonnet avec avis Opus | Chaque appel relit tout le fil | Aucun | Essayer |
| 28 | Effort et modèle par agent (frontmatter `effort`, `model`, paramètre d'appel) | Oui [Doc ; Vu frontmatter] | Oui (`effort: max` presque partout) | Baisser `max` → `high` pour les agents mécaniques | `max` coûte nettement plus | Aucun | Revoir (chef) |
| 29 | Hooks natifs supplémentaires (`SubagentStop`, `Notification`, `TaskCompleted`, `PermissionRequest`, `PreCompact`…) | Oui [Doc hooks] | Partiel (3 hooks) | Journal fin d'agent, alerte de compaction | Hook async ≈ nul | Ne pas contourner les hooks git | Essayer (`SubagentStop`) |
| 30 | `/code-review ultra` | Oui [Vu skill] | Non | Relecture profonde PROD, argent | Élevé, cloud multi-agents | Seulement sur demande explicite (règle du skill) | Réserver aux changements PROD |
| 31 | Mods | Oui ≥ 2.1.286 dans Desktop [Doc] | Non | Tableau de bord maison | Code à maintenir, non sandboxé | Complexité | Ignorer |
| 32 | Status line | Terminal [Supposé] | Non | — | — | — | Ignorer |
| 33 | Agent view, `--bg` | CLI, research preview [Doc] | Non | Redondant avec Desktop | Résumé Haiku par ligne | — | Ignorer |
| 34 | Projects | Bêta, liste d'attente possible [Doc] | Non | Faible | Usage plus rapide | Cloud sans Studio | Ignorer |
| 35 | Channels (Telegram, Discord) | CLI [Doc] | Non | Faible | — | Plugin à installer | Ignorer |
| 36 | Partage de session | Oui (Public sur Ultra) [Doc] | Non | Faible (lecture seule) | — | Fuite possible de jetons | Ignorer |
| 37 | Fast mode | Sur crédits d'usage [Doc] ; désactivés [Vu] | Non | — | Payant | — | Ignorer |
| 38 | Instructions et Memory éditables dans la carte Environment | Desktop ≥ v18.19841.0 [Doc] ; version de l'app : à vérifier | Non | Cantin relit CLAUDE.md et la mémoire sans éditeur | Nul | Toute modif de CLAUDE.md suit nos règles (push, liaison) | Consulter |
| 39 | Suggestions de prompt | On [Vu] | Oui | Faible | Une petite requête par réponse | — | Indifférent (éteindre = petite économie) |
| 40 | Export et recherche des transcripts (`export_transcript`, `search_session_transcripts`, `list_events`) | Oui [Vu outils] | Partiel | Retrouver une décision passée, relire une session side | Lecture = tokens du chef | Aucun | Adopter (chef) |

---

## 3. Détail par fonction

### 3.1 Sous-agents en arrière-plan : supervision et lecture des conversations

- **[Doc]** Le panneau **Background tasks** de l'onglet Code « shows the background work running inside the current session: subagents, background shell commands, and dynamic workflows ». On l'ouvre depuis le panneau latéral (**Show side panel**) ou par **View options** dans le menu **⋯** après le titre de la session. Un clic sur une ligne affiche la sortie dans le panneau du sous-agent ou l'arrête. La carte **Background tasks** de la colonne de détails donne le même accès. https://code.claude.com/docs/en/desktop
- **[Doc]** Pour voir chaque appel d'outil, passer le fil en **Verbose** : menu **⋯** > **Transcript view**, ou `Ctrl+O` pour faire défiler Normal, Thinking, Verbose.
- **[Doc]** Sur disque : `~/.claude/projects/{projet}/{sessionId}/subagents/agent-{agentId}.jsonl` (+ `.meta.json`), supprimés après `cleanupPeriodDays` (30 jours). https://code.claude.com/docs/en/sub-agents.md
- **[Doc]** La limite de sous-agents simultanés est d'au moins 20 par défaut (`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`). `/tasks` (terminal) montre le modèle et l'effort de chaque agent.
- **[Doc, changelog]** 2.1.345 : panneau de sous-agent avec zone de message (cloud et Remote Control). 2.1.346 : les sous-agents ne s'arrêtent plus trop tôt après un `Monitor`.
- **Intérêt** : Cantin voit lui-même où en est chaque agent, sans demander au chef. Le chef ne relit un transcript sur disque qu'en cas de doute.
- **Coût** : nul (affichage local).
- **Conflits** : aucun.
- **Manipulation de Cantin** : dans la session du chef, cliquer sur **Show side panel** (ou **⋯** > **View options**), puis **Background tasks** ; cliquer sur un agent pour voir sa sortie ; `Ctrl+O` jusqu'à **Verbose** pour le détail ; refaire `Ctrl+O` pour revenir en Normal.

### 3.2 Communication entre sessions

- **[Doc]** Active sans réglage sous Windows depuis la v2.1.234. Claude liste ses sessions (`ListAgents`) et leur écrit (`SendMessage`). On peut viser une session en tapant `@` puis son nom (≥ 2.1.232), et `/list-agents` (alias `/peers`) affiche les sessions joignables. https://code.claude.com/docs/en/cross-session-messaging.md
- **[Doc]** « It can't approve anything » : un message d'une autre session ne vaut jamais accord ; les commandes qu'il contient arrivent en texte brut. C'est compatible avec nos règles.
- **[Doc]** Dans Desktop, Claude voit les 20 sessions locales les plus récentes, hors archives, et peut les renommer ou les archiver (carte d'accord avant archivage, sauf en mode Auto ou Bypass).
- **[Doc]** `notify_when_idle` (≥ 2.1.236 dans les deux sessions) : un seul avis quand la session surveillée finit son tour ou s'arrête, sans token côté surveillé, valable 12 h.
- **[Doc]** Le réglage `crossSessionInbound` vaut `accept`, `hold` ou `refuse` (ligne `/config` « Messages from your other sessions »). « The Desktop app can't show the approval dialog » : un message retenu attend 5 min puis disparaît.
- **[Doc, coûts]** Un message reçu par une session inactive démarre un tour qui renvoie tout son contexte.
- **[Vu]** Nous utilisons déjà les sessions side, qui se rendent compte au chef.
- **Intérêt** : le chef demande « préviens-moi quand la session X a fini » au lieu d'attendre un compte rendu ou de relancer.
- **Conflits** : attention aux boucles de réponses entre sessions (usage). Garder « messages au chef seulement pour un push, une question ou un blocage ».
- **Manipulation** : rien à régler. Cantin peut écrire au chef « préviens-moi quand @<session> a fini ».

### 3.3 Agent Teams

- **[Doc]** Expérimental et désactivé par défaut (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`). **Desktop** : « Agent teams […] are available in the CLI, not in Desktop. For multi-agent work inside one session, use dynamic workflows ». https://code.claude.com/docs/en/agent-teams.md, https://code.claude.com/docs/en/desktop
- **[Doc]** L'activer change la délégation : un sous-agent que Claude nomme devient un coéquipier, sans confirmation. Une session ne peut avoir qu'une équipe et un chef fixe ; un coéquipier ne peut pas lancer de sous-agent en arrière-plan ; les coéquipiers n'ont pas de worktree (« partition the work ») ; coût d'environ 7× en plan mode.
- **[Vu]** Non activé.
- **Conflits** : contraire à « un écrivain par fichier » sans worktree et au chef qui fusionne seul. Le mode en volets (tmux, iTerm2) est hors de portée sous Windows Desktop.
- **Verdict** : ignorer. Ne pas poser la variable, même pour un essai, dans les réglages partagés.

### 3.4 Dynamic workflows

- **[Doc]** Disponibles sur tous les plans payants, dans Desktop compris. C'est un script JS que Claude écrit ; il lance de nombreux sous-agents en arrière-plan (16 en même temps par défaut, 1 000 appels par run au plus) et se reprend dans la même session. Dans Desktop, une carte d'accord affiche le nom, les phases et un avertissement de coût, avec **Once**, **Always** et **Deny** ; la progression apparaît dans **Background tasks**. https://code.claude.com/docs/en/workflows.md
- **[Doc]** Déclenchement : demande explicite (« use a workflow »), mot-clé `ultracode`, ou `/effort ultracode` (un workflow pour chaque tâche : coûteux). Workflow fourni : `/deep-research`. Taille guide : réglage « Dynamic workflow size » dans `/config` ou clé `workflowSizeGuideline` (`small` < 5 agents, `medium` < 10).
- **[Doc]** À la limite d'usage, le run se met en pause et reprend tout seul (≥ 2.1.319 dans l'onglet Code), à condition que l'app reste ouverte.
- **[Vu]** L'outil Workflow est visible chez le chef, réservé à une demande explicite.
- **Intérêt** : audit de tous les remotes contre `Net/Definitions.luau`, vérification du contrat de noms, revue « trois angles » avant une décision PROD, recherche documentaire.
- **Coût** : élevé. Avertissement « Large workflow » au-delà de 25 agents ou 1,5 M tokens.
- **Conflits** : agents en parallèle sur une seule machine, donc jamais pendant une suite de bancs. En écriture, risque de collision avec « un écrivain par fichier » : réserver à la lecture, ou à un agent par fichier avec fusion par le chef.
- **Manipulation** : Cantin écrit « fais-le en workflow » (accord explicite exigé par notre règle). Pour limiter la taille : `/config workflowSizeGuideline=small` dans un terminal, ou le dire dans la demande.

### 3.5 Supervision et réponse depuis le téléphone

- **[Doc]** Remote Control fonctionne sur Ultra, sur le même compte claude.ai que le PC. On l'allume par l'interrupteur **Remote Control** de la carte **Environment** ou par `/remote-control`. Réglage général : **Settings > Code > Connect new sessions to Remote Control**. La conversation, les sous-agents et les workflows se synchronisent sur le téléphone. https://code.claude.com/docs/en/remote-control.md
- **[Doc]** Depuis le mobile, on peut répondre aux permissions et aux questions (laissées ouvertes jusqu'à la réponse) et changer le modèle ou l'effort. `/compact`, `/context`, `/usage`, `/model x`, `/effort x` fonctionnent ; `/resume` et `/plugin` non. Bypass n'est pas proposé depuis l'app.
- **[Doc, changelog 2.1.347]** `/remote-control <message>` allume Remote Control et envoie le message ; `/remote-control off` l'éteint.
- **[Doc]** Le PC doit rester allumé et l'app ouverte. Après une veille, la session se reconnecte toute seule.
- **[Vu]** Déjà utilisé (piège noté : `start_session` est refusé depuis le téléphone). Le réglage par défaut est sur Off.
- **Intérêt** : fort. Cantin suit et tranche depuis son téléphone.
- **Conflits** : allumer Remote Control **pour toutes les sessions** ferait apparaître chaque session side et chaque tâche planifiée sur le téléphone (bruit), et un message tapé au téléphone arriverait directement dans une session d'agent. Recommandation : l'allumer **seulement sur la session du chef**.
- **Manipulation de Cantin** : dans la session du chef, colonne de droite > carte **Environment** > interrupteur **Remote Control** ; sur le téléphone, app Claude > onglet **Code** > la session. Laisser « Connect new sessions to Remote Control » éteint.

### 3.6 Notifications quand une décision est nécessaire

- **[Vu]** Settings > Notifications (« On this computer ») : **Permission request notifications**, **Question notifications**, **Task complete notifications** (bannière, badge ou off), **Notification sound**, **Draw attention on notifications** (clignotement de la barre des tâches, aujourd'hui **Off**).
- **[Doc]** Push téléphone : **Push when actions required** (permissions et questions) et **Push when Claude decides** (Claude juge utile de prévenir, par exemple « préviens-moi quand les bancs ont fini »). Pas de réglage par événement. Les pushes sont sautés pendant qu'on tape au PC. https://code.claude.com/docs/en/remote-control.md#mobile-push-notifications
- **[Vu]** Les deux bascules de push sont déjà à `true` dans `~/.claude/settings.json`, mais elles ne servent que pendant une session reliée à Remote Control.
- **[Doc, changelog 2.1.337]** La notification « Claude attend votre réponse » ne part plus quand c'est seulement un sous-agent qui attend une commande.
- **Intérêt** : fort, combiné au 3.5.
- **Coût** : nul.
- **Manipulation de Cantin** : Settings > Notifications > **Draw attention on notifications** = On (optionnel). Sur iOS, vérifier Réglages > Notifications > Claude (les modes Concentration bloquent les pushes) ; sur Android, retirer l'optimisation de batterie pour l'app Claude.
- **Côté chef [Supposé]** : appeler l'outil `PushNotification` au moment d'une question bloquante à Cantin, seulement si Remote Control est actif.

### 3.7 Gestion native des worktrees et de leur stockage

- **[Doc]** Les sessions Desktop peuvent tourner dans leur propre worktree (bouton **Worktree** sous la zone de saisie avant de démarrer ; emplacement et préfixe dans Settings > Code). Archiver une session peut supprimer son worktree : les modifications non commitées sont gardées environ 30 jours, les fichiers non suivis peuvent être perdus. https://code.claude.com/docs/en/desktop
- **[Doc]** Les worktrees de **sous-agents** (outil Agent, `isolation: worktree`) :
  - un worktree propre sans nouveau commit « can be removed right away » ;
  - sinon, il reste jusqu'au **balayage périodique** qui retire ceux plus vieux que `cleanupPeriodDays`. Le balayage les garde s'ils contiennent encore du travail (fichiers modifiés ou non suivis, commits non poussés).
  https://code.claude.com/docs/en/worktrees.md#clean-up-subagent-and-background-session-worktrees
- **[Doc]** `.worktreeinclude` copie des fichiers ignorés par git dans chaque nouveau worktree. `worktree.baseRef` vaut `"fresh"` (défaut : `origin/main`) ou `"head"` (HEAD local).
- **[Doc]** Dans une session Desktop en worktree, `${CLAUDE_PROJECT_DIR}` pointe vers la racine du checkout principal : nos hooks continuent de marcher.
- **[Vu]** 294 dossiers `agent-*`, 333 worktrees git ; le panneau Storage de l'app en voit 0 (il ne compte que les siens). `clean_up_worktrees` ne s'occupe que des worktrees de l'app. 492,6 Go libres.
- **Intérêt** :
  1. **`worktree.baseRef: "head"`** corrige le piège « worktree parti d'`origin/main` sans les fusions locales » (skill `lot-agents`, ligne 19). [Supposé : s'applique aux worktrees de sous-agents même lancés depuis Desktop ; la doc dit seulement que `worktree.*` ne sert pas pour le worktree qu'une **session** Desktop crée.]
  2. **Nettoyage automatique** : nos plus vieux worktrees (28/11) atteignent 30 jours vers le 28/12. Le balayage retirera alors ceux qui sont propres (branche poussée ou fusionnée, rien en cours). C'est inoffensif pour le travail, mais contraire à la règle « jamais sans accord ».
- **Conflits** :
  - Script Sync est relié au checkout principal : ne jamais lancer la session du chef en worktree.
  - Archiver une session side faite en worktree Desktop peut supprimer son worktree.
  - `cleanupPeriodDays` règle aussi la durée de conservation des transcripts.
- **Manipulation** : décision de Cantin, à trancher :
  - (a) accepter le balayage natif à 30 jours et retirer de nos règles « jamais de suppression sans accord » pour les worktrees propres ;
  - (b) monter `cleanupPeriodDays` (par exemple 90) dans `~/.claude/settings.json`, ce qui garde aussi les transcripts plus longtemps ;
  - (c) laisser tel quel et le noter.

  Pour voir l'occupation : **Settings > System > Storage** (ou `/storage`). Laisser « Archive inactive sessions » sur **Never** et « Auto-archive after PR merge or close » sur **Off** [Vu], car archiver nettoie les worktrees.

### 3.8 Suivi des tokens par tâche et par agent

- **[Doc]** Dans l'onglet Code : l'anneau d'usage (ligne sous la zone de saisie) donne le quota du plan, partagé par toutes les surfaces ; la carte **Context** donne le pourcentage du contexte et sa répartition ; `/context` affiche le détail dans le fil. https://code.claude.com/docs/en/desktop
- **[Doc]** `/usage` : « Attribution: recent usage attributed to skills, subagents, plugins, and individual MCP servers », plus des recommandations (`f` pour les appliquer) et les tâches `/loop` les plus lourdes ; `d` et `w` pour 24 h ou 7 jours. Calcul local sur cette machine. https://code.claude.com/docs/en/costs.md
- **[Doc]** Par tâche : `/goal` sans argument donne les tokens dépensés pour le but ; `/workflows` montre chaque agent d'un run ; `/insights` produit un rapport HTML sur 200 sessions au plus (coûte des tokens).
- **[Vu]** `get_usage` du chef : Ultra, 8 % hebdomadaire, contexte de la session. Notre hook `mesure-usage.sh` compte les lancements de skills et d'agents sans les tokens.
- **[À vérifier]** Le total de tokens par sous-agent dans l'avis de fin de tâche ; le rendu de `/usage` dans l'onglet Code (la doc le décrit pour le terminal, VS Code et le mobile).
- **Intérêt** : savoir quel agent ou skill pèse (les agents en `effort: max` par exemple).
- **Coût** : nul, sauf `/insights`.
- **Manipulation de Cantin** : cliquer sur l'anneau d'usage ; taper `/usage` dans la session du chef et lire « Attribution » (`w` pour 7 jours).
- **Côté chef** : ajouter `SubagentStop` à `mesure-usage.sh` pour noter la fin et la durée de chaque agent [Supposé : les tokens se reconstituent depuis le transcript de l'agent].

### 3.9 Automatisations natives (tâches planifiées, hooks, routines)

- **Tâches planifiées locales [Doc]** : page **Scheduled** de la barre latérale (ou menu **More**) > **New task** ; nom, instructions, **Only on this computer** et dossier local, cadence (Hourly, Daily, Weekdays, Weekly ; Manual ou Custom cron via **Edit**), mode de permission et modèle ; case **Worktree** dans **Edit**. Elles ne tournent que si l'app est ouverte et le PC éveillé ; une seule exécution manquée est rattrapée (sur 7 jours). On peut aussi les créer en le demandant au chef. https://code.claude.com/docs/en/desktop-scheduled-tasks.md
  - Conflit important : « by default, local scheduled tasks run against whatever state your working directory is in », c'est-à-dire notre checkout de Script Sync. Il faut cocher **Worktree** ou ne faire que de la lecture. Ne pas les caler à l'heure d'une suite de bancs.
  - [Vu] 0 tâche.
  - Idée V0 : « Bilan du matin » chaque jour de semaine à 9 h, en lecture seule : `liaison-sommaire.sh`, nombre de worktrees, usage, écrit dans un fichier hors dépôt ou envoyé au chef.
- **`/loop`, `CronCreate`, `ScheduleWakeup`, `Monitor` [Vu outils ; Doc]** : dans une session. Chaque tick de `/loop` renvoie tout le contexte (coûteux sur la session du chef). `Monitor`, avec une boucle d'attente, est l'outil pour attendre un banc sans interroger.
- **Tâches cloud (ex-routines) [Doc]** : clone GitHub frais dans le cloud, pas de Studio ni de fichiers locaux. Ignorer.
- **Hooks [Doc]** : événements utiles absents chez nous : `SubagentStop`, `Notification`, `TaskCompleted`, `PermissionRequest`, `PreCompact` et `PostCompact`, `StopFailure`. Le type `http` existe aussi. https://code.claude.com/docs/en/hooks.md
- **`/goal` [Doc]** : condition vérifiable, évaluée par un petit modèle après chaque tour ; marche dans Desktop. Coût : l'évaluation s'ajoute aux tours. Pendant qu'un sous-agent tourne, l'évaluation est reportée et des points d'étape partent toutes les 30 min (3 au plus pendant l'inactivité). https://code.claude.com/docs/en/goal.md

### 3.10 Plusieurs panneaux ou sessions côte à côte

- **[Doc]**
  - Côte à côte : `Alt+clic` sur une session de la barre latérale, ou clic droit > **Open in** > **Split view**.
  - Nouvelle fenêtre : `Ctrl+clic`, ou **Open in** > **New window**.
  - Sortir du côte à côte : `Ctrl+Alt+W`.
  - Panneaux : diff `Ctrl+Shift+D`, terminal ``Ctrl+` ``, navigateur `Ctrl+Shift+B`, fermer le panneau actif `Ctrl+\` ; **Pop out** détache le diff ou le terminal dans une fenêtre ; **Minimize**.
  - Le chef peut ouvrir une session en côte à côte sur demande (« ouvre X en split view », Desktop ≥ v8.23656.0).
  - `Ctrl+/` liste tous les raccourcis.
  - https://code.claude.com/docs/en/desktop
- **[Vu]** Outils `ccd_window` et `ccd_view` disponibles ; aucune section de barre latérale.
- **Barre latérale [Doc ; Vu outils]** : **Group and sort** (survol du titre de la liste) ; sections ; épingles.
- **Manipulation de Cantin** :
  1. Clic droit sur la session du chef > épingler [Supposé : libellé exact du menu à vérifier].
  2. Créer des sections « Chef code », « Sessions side », « Clément » (ou demander au chef de les créer avec `ccd_sidebar`).
  3. `Alt+clic` sur une session side pour la voir à côté du chef.

### 3.11 Fonctions expérimentales pertinentes

- **Advisor [Doc]** : `/advisor opus` (ou `advisorModel`). Le modèle principal consulte un modèle plus fort aux moments clés. Les sous-agents héritent de l'advisor si leur modèle l'accepte. Sur abonnement, compte dans le quota ; un advisor Fable peut demander des crédits d'usage. Pour Opus 5.5 en principal, l'advisor accepté est Fable ou Opus ≥ 5 ; l'intérêt est donc surtout pour les agents en Sonnet. https://code.claude.com/docs/en/advisor.md
- **`subagentPromptCacheTtl: "1h"` [Doc]** : le cache des agents de workflow et des coéquipiers dure 5 min par défaut ; « 1h » le prolonge (écriture plus chère). À mesurer avec `/usage` avant d'adopter.
- **Code Mode** : indisponible dans Desktop [Doc].
- **Ultracode** : voir 3.4, ignorer en permanent.

### 3.12 Autres fonctions utiles non citées

- **Side chat** `Ctrl+;` ou `/btw` [Doc] : question à côté, sans entrer dans le fil.
- **Carte Environment > Instructions et Memory** [Doc, Desktop ≥ v18.19841.0] : lire ou éditer CLAUDE.md et la mémoire depuis l'app. Toute modification de CLAUDE.md suit nos règles (commit `Docs :`, liaison).
- **Lancer une session depuis le téléphone** [Doc projects] : Settings > Code > **Let your phone and claude.ai start sessions here** + liste de dossiers + **Keep this computer awake for Remote Control**. Présence dans notre version : à vérifier. Ne pas mettre `C:\StealAShop` dans la liste (Script Sync), ou imposer le mode worktree.
- **Effort par agent** [Vu] : presque tous nos agents sont en `effort: max`. La règle « Fable ou Opus pour le complexe, Sonnet ou Haiku pour le simple » porte sur le modèle, pas sur l'effort. Passer les agents mécaniques en `high` réduirait l'usage [Supposé : gain à mesurer avec `/usage`].
- **`/code-review ultra`** [Vu] : revue multi-agents dans le cloud, coûteuse. Seulement sur demande explicite, pour une relecture profonde PROD, en complément de `relecteur-profond`.
- **Recherche et export de transcripts** [Vu : `search_session_transcripts`, `export_transcript`, `list_events`] : le chef retrouve une décision passée sans la redemander.
- **Release channel Latest** [Doc] : Settings > This computer > System. Déconseillé : on préfère la stabilité.

---

## 4. Manipulations de Cantin, dans l'ordre

1. **Remote Control sur la seule session du chef** : colonne de droite > carte **Environment** > interrupteur **Remote Control**. Sur le téléphone : app Claude > **Code** > la session du chef. Ne pas allumer « Connect new sessions to Remote Control ».
2. **Notifications** : Settings > Notifications > **Draw attention on notifications** = On (facultatif). Téléphone : autoriser les notifications de l'app Claude (iOS : pas de Concentration ; Android : pas d'optimisation de batterie).
3. **Supervision** : dans la session du chef, **Show side panel** > **Background tasks** ; cliquer sur un agent ; `Ctrl+O` jusqu'à **Verbose** pour le détail.
4. **Question sans interrompre** : `Ctrl+;`.
5. **Côte à côte** : `Alt+clic` sur une session side ; `Ctrl+Shift+D` pour le diff.
6. **Usage** : cliquer sur l'anneau d'usage sous la zone de saisie ; `/usage`, puis `w`.
7. **Décision à prendre** : nettoyage automatique des worktrees d'agents à 30 jours (3.7 : a, b ou c).
8. **Optionnel** : demander au chef un essai de `worktree.baseRef: "head"`, puis d'une tâche planifiée « bilan du matin » en lecture seule.

---

## 5. Taille des worktrees d'agents [Vu, estimation]

- Trois worktrees mesurés : 733, 685 et 767 Mo. La mesure complète (`du` sur les 294 dossiers) dépassait 60 s et n'était pas finie à la remise du rapport.
- **Estimation : 294 × ≈ 0,7 Go ≈ 200 Go** occupés par `C:\StealAShop\.claude\worktrees`, invisibles dans **Settings > System > Storage**, qui affiche 0 worktree. Il reste 492,6 Go libres.
- Conséquence : le balayage natif (3.7) libérerait de la place à partir de fin décembre. Sinon, un nettoyage **avec l'accord de Cantin** (worktrees dont la branche est fusionnée ou poussée et sans modification) devient utile avant que le disque ne gêne les bancs. Ne rien supprimer sans cet accord.
