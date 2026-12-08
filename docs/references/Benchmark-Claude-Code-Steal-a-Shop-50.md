# Quels agents et guides GitHub choisir pour Claude Code sur Steal a Shop ?

**7 décembre 2026 · 50 ressources · 34 dépôts GitHub distincts.** Sélection pour Cantin, Clément et le chef code. Les noms anglais servent à retrouver les outils.

## Décision proposée

Garder Ponytail et le chef actuel. Les trois premiers essais que je choisirais sont un guide Roblox sur une vraie anomalie de poursuite, un reviewer de banc sur un changement de sauvegarde ou de récompense, puis un explorateur de code sur une dépendance de sortie V1. Tous trois peuvent d’abord se faire en donnant à Claude la mission et le lien du fichier, sans installer de pack. Le quatrième outil, ccusage, aide à décider si le mode turbo vous fait réellement gagner du temps au prix que vous acceptez.

| Si votre problème est… | Premier choix | Ce que Cantin doit récupérer |
| --- | --- | --- |
| Le vigile bute sur un rayon ou suit le crochet du joueur | Guide NPC Roblox, puis réseau si le problème concerne la capture visible | Une hypothèse précise, un changement vérifiable et un Play où Cantin juge le demi-tour |
| Un banc reste vert malgré un comportement indésirable | PR Test Analyzer | Le défaut concret qui passerait encore au vert, le banc concerné et le plus petit contrôle utile |
| On ignore quelles fonctions doivent sortir ensemble | Code Explorer | La chaîne du comportement, les conditions DEV/PROD, les références de code et le test humain associé |
| Le budget Claude s’épuise et le turbo lance plusieurs agents | ccusage avec vos reçus de bancs | Temps jusqu’au résultat accepté, usage de Claude et temps d’attente des bancs pour un même type de tâche |
| Claude reprend une passation périmée | Guide Anthropic sur les agents de longue durée | Dans la section 0 existante, le dernier changement, sa preuve et la décision suivante |

## Comment lire ce benchmark

Recherche sur GitHub par cas d’usage en français et en anglais, lecture des pages des projets et de fichiers précis, dont des définitions d’agents, des guides, des exemples et un rapport d’expérience. Critères dans l’ordre : adéquation à un problème déjà rencontré, preuve accessible, complément aux outils de l’équipe, coût d’adoption sous Windows et coût probable en contexte. Un exemple précis au sein d’un dépôt compte comme ressource distincte lorsqu’il répond à une question différente. Les numéros servent au repérage.

C’est une sélection éditoriale parmi les ressources qui concernent Claude. GitHub ne donne pas de classement universel du meilleur agent par qualité de résultat. Les étoiles favorisent les gros catalogues. Les résultats affichés par les auteurs s’appliquent à leurs expériences. Les constats sur votre jeu viennent de vos comptes rendus. Ce travail porte sur les sources publiques et ne comporte ni installation ni mesure sur votre PC.

## Les applications qui ont le plus de valeur pour votre jeu

### 1. Donner au vigile une trajectoire lisible

Le guide NPC couvre le calcul des chemins, les obstacles, les cibles mobiles et la ligne de vue. Pour votre jeu, décomposer le problème en trois questions évite de corriger le mauvais système. **Où le vigile veut-il aller ?** Sur un demi-tour ou un crochet, il cherche le point où il peut couper la route. **Comment peut-il y aller ?** Le chemin doit contourner l’étagère et rester praticable pour le volume du personnage. **Quand y a-t-il capture ?** Au contact que le joueur peut comprendre à l’écran. Un bon chemin vers l’ancienne position du porteur ne résout pas la première question.

Détail concret du guide : dans l’exemple, le callback de `Path.Blocked` reçoit un index mais passe directement à « chemin bloqué ». Si ce code inspirait une modification du jeu, il faudrait examiner si le point bloqué est encore devant le vigile. Pour un demi-tour sur terrain dégagé, sa cible d’interception compte davantage qu’un nouveau calcul du chemin. **Critère à l’écran** : sur un crochet court ou large, le vigile cherche l’intérieur ; si le joueur revient sur lui à portée, le contact se lit immédiatement. Une capture à travers le rayon échoue aussi au test. Cantin joue. Si la trajectoire lui semble juste, cette question de ressenti est tranchée. Sources : [Guide roblox-npc-ai](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-npc-ai/SKILL.md) · [réseau](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-networking/SKILL.md).

### 2. Revoir ce que prouve un banc vert

Sur une mécanique qui touche l’argent, les achats, les sauvegardes ou les récompenses, confier au reviewer **le diff, le banc réellement exécuté et son reçu**. Exemple : « Si demain un cadeau J7 de zone 6 fait passer un joueur de zone 5 à la référence de zone 6, quel contrôle deviendra rouge ? » Un bon résultat cite l’assertion exacte. Si elle manque, un seul ancien profil ou un seul scénario bien choisi peut faire davantage qu’une suite complète supplémentaire.

Le code du reviewer cible les branches critiques, les cas négatifs et la qualité des assertions. Chez vous, cela complète `suite.sh`, la réservation d’a171 et les empreintes de réutilisation. Le verdict se formule avec précision : « la régression est couverte », « la preuve manque » ou « cela se juge en Play ». Source : [PR Test Analyzer](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/agents/pr-test-analyzer.md).

### 3. Faire explorer un seul parcours avant de toucher aux interrupteurs

Le bon premier dossier est la renaissance avec `EconomyBT` et la référence de zone. Demander à Claude de partir du clic, de suivre la décision du serveur jusqu’à la modification du profil, puis d’identifier l’effet de chaque interrupteur. Livrable court : condition lue, valeur attendue pour la sortie, conséquence d’une valeur incohérente, fichier et ligne, preuve disponible. Ce même travail s’applique à la luck entre rayon partagé, tirage individuel et fiche payante. Aucun besoin de cartographier les 145 fonctions pour répondre à une question de trois dépendances. Source : [Code Explorer](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/feature-dev/agents/code-explorer.md).

### 4. Distinguer le coût de Claude du coût des bancs

`ccusage claude daily` et les rapports par session exploitent l’historique local. Sur le nouveau PC, vérifier sur une journée connue que les sessions qui vous intéressent sont présentes. Une estimation monétaire calculée à partir des tokens et tarifs du modèle a un sens différent d’une facture API, du prix de l’abonnement ou du pourcentage de quota hebdomadaire. L’historique copié depuis l’ancien PC mérite aussi un contrôle de doublon si deux dossiers de conversations sont lus.

Pour un lot turbo, noter une ligne : type de tâche, modèle, nombre d’agents, temps jusqu’au résultat accepté, tokens ou coût estimé, relances de banc dues à la charge. Votre mesure 62 s → 41 s concernait six bancs à un puis deux processus. Elle ne mesure ni le bénéfice de cinq agents Claude ni celui de quatorze processus de banc. Un agent qui lit l’autre chemin de code pendant que le premier travaille peut accélérer le lot. Cinq agents qui attendent le même banc coûteux peuvent le ralentir. Source : [ccusage](https://github.com/ccusage/ccusage/blob/main/apps/ccusage/README.md).

### 5. Mettre les bons guides Roblox devant Claude au bon moment

| Ticket réel | Guide à ouvrir | Question qui donne une réponse utile |
| --- | --- | --- |
| Le colis recrée des animations | [Animations des personnages](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-characters-animation/SKILL.md) | À qui appartient l’AnimationTrack et que devient le cache à la réapparition ? |
| Un ragdoll part en arrière ou trop verticalement | [Physique Roblox](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-physics/SKILL.md) | Quelle vitesse et quelle direction sont lues avant de figer le joueur ? Quelle composante de l’impulsion produit réellement le déplacement à l’écran ? |
| Le fourgon ou les VFX font saccader sur téléphone | [Performance Roblox](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-performance/SKILL.md) | Le pic vient-il du rendu client, de la physique, des scripts ou de la réplication ? Quel avant/après sur le même appareil ? |
| Un aperçu local paraît correct, la capture est illisible | [Réseau Roblox](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-networking/SKILL.md) | Qui décide le contact et quelle position le poursuivi voit-il à cet instant ? |

Clément conserve la main sur les animations et les VFX. Les guides aident le chef à diagnostiquer le code qui les déclenche, les synchronise et les nettoie. Dans les tâches complexes de ressenti, Cantin fait le Play ; on ouvre une trace si elle permet de départager deux explications encore plausibles.

### 6. Mieux reprendre les longues sessions

Le guide Anthropic présente un évaluateur en contexte neuf, un critère à vérifier sur pièce et une passation écrite par l’agent. C’est une démonstration technique. La partie la plus rentable chez vous est une phrase de reprise qui survive au changement de chef : « Sur cette révision, voici le dernier résultat confirmé, la question encore ouverte et le prochain geste utile. » Exemple : après un délai dépassé sur a171, transmettre l’entrée du vrai lanceur et son dernier reçu aurait évité d’investiguer une deuxième fois l’ancienne entrée. Réserver la mémoire de projet aux décisions que le prochain chef devra encore appliquer. Source : [Harness Primitives for Long-Running Claude Agents](https://github.com/anthropics/cwc-long-running-agents/blob/main/README.md).

## Ponytail et les guides qui valent une lecture

**Ponytail mérite sa place.** Le benchmark publié dans son dépôt prend 39 tâches, cinq répétitions pour chacune des trois variantes, soit 585 sessions. Pour Ponytail 5 face à l’absence de skill, l’auteur rapporte en moyenne géométrique environ 45 % de tokens de sortie en moins, 26 % de coût en moins et 41 % de temps en moins. Sur le sous-ensemble avec contrôles cachés : 87/90 pour Ponytail 5 et 86/90 sans skill. Bash était désactivé, les sessions isolées et la mémoire automatique coupée. Le résultat répond beaucoup mieux à « est-ce que Claude livre du code plus sobre ? » qu’à « est-ce que mon chef corrigera un vigile plus vite dans mon dépôt ? ». Je n’ai pas trouvé de preuve d’un rang mondial numéro un. Sources : [Ponytail](https://github.com/DietrichGebert/ponytail) · [Benchmark agentique Ponytail](https://github.com/DietrichGebert/ponytail/blob/main/benchmarks/results/2026-10-07-agentic.md).

**Trois lectures, trois idées à prendre.** Le recueil des conseils de l’équipe de Boris Cherny montre comment isoler des tâches en worktrees et faire relire un plan. Votre équipe utilise déjà les worktrees. Le guide Anthropic sur les agents longs apporte l’idée d’évaluer le résultat à partir de preuves avec un contexte neuf. Le guide de débogage de Superpowers est plus utile lorsqu’un symptôme se reproduit et que plusieurs causes restent plausibles. Les deux pages de conseils de Boris du catalogue sont des reprises sur GitHub de publications de l’auteur, ce qui les distingue des dépôts publiés par Anthropic. Sources : [Les 10 conseils de l’équipe de Boris Cherny](https://github.com/shanraisshan/claude-code-best-practice/blob/main/tips/claude-boris-10-tips-01-feb-26.md) · [Harness Primitives for Long-Running Claude Agents](https://github.com/anthropics/cwc-long-running-agents/blob/main/README.md) · [Systematic Debugging](https://github.com/obra/superpowers/blob/main/skills/systematic-debugging/SKILL.md).

## Les 50 ressources examinées

### Roblox et Luau dans Claude Code

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 1 | [Plugin Studio officiel](https://github.com/Roblox/roblox-studio-agent-plugin) | Conserver | Point d’entrée officiel pour faire travailler Claude avec Studio. Votre connexion a déjà servi. Vérifier qu’elle pointe sur le DEV à la reprise d’un poste, puis utiliser le branchement existant. |
| 2 | [Luau LSP pour Claude](https://github.com/dig1t/claude-luau-lsp) | Essai conditionnel | Expose les outils de navigation Luau à Claude. Utile si le chef perd du temps à retrouver les usages d’une fonction. Le lanceur du plugin est en Bash. Vérifier séparément son fonctionnement depuis la session Claude utilisée sur Windows. |
| 3 | [Roblox Skills](https://github.com/EL4CTEO/roblox-skills) | Essai prioritaire | Collection communautaire de 23 skills utilisables par Claude. Sélectionner NPC, réseau, animations/physique ou performance selon le ticket. Une revue du vigile ne nécessite pas de charger les guides boutique et économie. |
| 4 | [Roblox Claude Skills](https://github.com/benhelland/roblox-claude-skills) | À consulter | Des workflows Studio et Roblox déjà rédigés pour Claude. Le volet diagnostic peut compléter un incident précis. Le démarrage de projet et le scaffold Rojo ont peu d’intérêt pour vos quatre dossiers Script Sync déjà reliés. |
| 5 | [Roblox Dev](https://github.com/ivar-anon/roblox-dev) | À consulter | Plugin Roblox/Luau avec notamment un reviewer et des méthodes DataStore. À confronter à votre cas de conversion d’un ancien profil, de sauvegarde puis de deuxième chargement. Recoupe plusieurs domaines de la ressource 3. |
| 6 | [Guide roblox-npc-ai](https://github.com/EL4CTEO/roblox-skills/blob/main/skills/roblox-npc-ai/SKILL.md) | Essai prioritaire | La fiche NPC explique les chemins bloqués et les cibles mobiles. Son exemple réagit à tout événement de blocage sans comparer l’index bloqué au prochain point utile. Lire la logique avant de reprendre un exemple sur un vigile qui peut déjà avoir passé l’obstacle. |
| 7 | [Guide Studio MCP](https://github.com/Roblox/creator-docs/blob/main/content/en-us/studio/mcp.md) | Référence | Documentation de Roblox sur l’accès à Studio par MCP. Utile quand le chef se reconnecte au mauvais Studio ou après un changement de PC. C’est la référence pour confronter une procédure trouvée dans un vieux tutoriel. |
| 8 | [Ancien serveur Studio](https://github.com/Roblox/studio-rust-mcp-server) | Écarter | Cette ancienne implémentation Roblox a été archivée au profit du serveur intégré. Une deuxième connexion multiplierait les endroits où chercher lors d’une panne du MCP. |

### Outils Anthropic pour écrire et relire

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 9 | [PR Review Toolkit](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/README.md) | Usage ciblé | Boîte à outils Anthropic de revue de PR. Choisir une question pour un reviewer précis. Une modification de texte dans une carte de cadeau justifie rarement de déclencher tout le groupe. |
| 10 | [Feature Dev](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/feature-dev/README.md) | Usage ciblé | Méthode Anthropic de développement de fonctionnalité. En retenir l’exploration d’une fonctionnalité existante avant modification. Le cycle complet serait lourd pour déplacer un badge ou changer un libellé. |
| 11 | [Code Review](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/code-review/README.md) | À réserver | Revue automatisée de changements avec plusieurs agents. Intéressante pour un lot important sur GitHub. Votre flux passe aussi par le chef et des bancs locaux hors dépôt, dont une revue GitHub seule ne voit pas les résultats sans les lui fournir. |
| 12 | [Code Simplifier](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/agents/code-simplifier.md) | Optionnel | Agent de simplification du code modifié. Le limiter au diff d’une tâche qui a vraiment introduit de la complexité. Ponytail remplit déjà une partie de ce rôle pendant l’écriture. |
| 13 | [Hookify](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/hookify/README.md) | À réserver | Aide à créer des hooks Claude. Pertinent seulement si une même erreur de procédure se répète malgré la passation. Comparer d’abord au hook de push et à la réservation de jeton qui existent déjà. |
| 14 | [Claude MD Management](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-md-management/README.md) | Usage ponctuel | Audit de CLAUDE.md et révision des apprentissages. S’en servir pour repérer les contradictions entre consignes générales et section de reprise. La mémoire durable reste un choix de Cantin. |
| 15 | [Claude Code Setup](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-code-setup/README.md) | Usage ponctuel | Suggère des automations en fonction du dépôt. Après migration, pourrait faire émerger un outil manquant. Faire valider la recommandation contre la liste réelle des plugins du nouveau PC. |
| 16 | [Skill Creator](https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md) | Méthode à reprendre | La méthode Anthropic évalue un skill sur des cas écrits et compare avec/sans le skill. C’est pertinent pour un éventuel skill maison « revue de lot V1 ». L’intégration complète de l’outillage peut attendre un besoin mesuré. |
| 17 | [Claude Code Action](https://github.com/anthropics/claude-code-action) | À réserver | Intègre Claude aux workflows GitHub. À envisager si Clément veut une revue attachée aux PR. Les bancs Windows hors dépôt, l’accès Studio et le jugement en Play demandent leur propre environnement. |

### Ponytail, méthodes et retours d’expérience

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 18 | [Ponytail](https://github.com/DietrichGebert/ponytail) | Conserver | Ponytail encourage des changements proportionnés au problème. Bon comportement par défaut pour les petites tâches. Pour le ragdoll ou la migration de profils, donner explicitement le comportement à préserver. |
| 19 | [Benchmark agentique Ponytail](https://github.com/DietrichGebert/ponytail/blob/main/benchmarks/results/2026-10-07-agentic.md) | Lecture prioritaire | Rapport de l’auteur avec conditions, comparateurs et résultats. L’absence de shell et les dossiers temporaires expliquent pourquoi on ne peut pas transposer directement les gains à votre lanceur Windows. |
| 20 | [Agent Skills d’Addy Osmani](https://github.com/addyosmani/agent-skills) | Réutiliser si présent | Addy Osmani propose des compétences de revue, de développement et de diagnostic. Commencer par la méthode de débogage quand un bug est reproductible. L’ancien inventaire mentionnait ce plugin, sa présence actuelle est à vérifier. |
| 21 | [Systematic Debugging](https://github.com/obra/superpowers/blob/main/skills/systematic-debugging/SKILL.md) | Guide à lire | Méthode pour remonter du symptôme à la cause avant de modifier du code. Sur le vigile, distinguer chemin bloqué, cible de déplacement et collision. Le premier choix de sensation de jeu appartient à Cantin. |
| 22 | [Verification Before Completion](https://github.com/obra/superpowers/blob/main/skills/verification-before-completion/SKILL.md) | Guide à lire | Avant de conclure, rapprocher une affirmation de la preuve correspondante. Un reçu vert pour le ragdoll prouve un comportement vérifié par ce banc. Pour la force ressentie ou l’élan horizontal, la preuve pertinente est le Play. |
| 23 | [Les 10 conseils de l’équipe de Boris Cherny](https://github.com/shanraisshan/claude-code-best-practice/blob/main/tips/claude-boris-10-tips-01-feb-26.md) | Guide à lire | Reprise sur GitHub des dix conseils partagés par Boris Cherny et son équipe. Les worktrees isolés sont déjà en place. Le conseil intéressant pour vous est d’obtenir une vérification indépendante sur un changement difficile. |
| 24 | [Les 13 conseils de Boris Cherny](https://github.com/shanraisshan/claude-code-best-practice/blob/main/tips/claude-boris-13-tips-03-jan-26.md) | À consulter | Reprise sur GitHub des treize conseils de Boris Cherny sur son organisation. Lire les passages sur la vérification et le partage d’instructions. Son degré de parallélisme correspond à son environnement. |
| 25 | [Claude Code Tips](https://github.com/ykdojo/claude-code-tips) | À consulter | Recueil de conseils de terrain sur Claude Code, les commandes et la gestion du contexte. Choisir une astuce qui résout une friction observée, par exemple une reprise de session coûteuse. |
| 26 | [Infrastructure Showcase](https://github.com/diet103/claude-code-infrastructure-showcase) | À réserver | Exemple d’infrastructure de skills, hooks et notes de développement persistantes. Bon point de comparaison si votre passation échoue souvent. Porter toute l’infrastructure doublerait des outils existants. |

### Consommation, contexte et passation

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 27 | [ccusage](https://github.com/ccusage/ccusage/blob/main/apps/ccusage/README.md) | Essai prioritaire | Rapports locaux par jour, semaine et session. Utile pour comparer un lot turbo à un lot ordinaire sur le même type de travail. Vérifier quelles sessions Desktop et CLI l’outil voit effectivement sur ce PC. |
| 28 | [ccstatusline](https://github.com/sirmalloc/ccstatusline) | Optionnel | Barre d’état configurable dans Claude Code. Intéressante si le chef oublie encore de regarder le contexte. Vérifier la visibilité dans l’interface réellement utilisée avant de la personnaliser. |
| 29 | [Context Mode](https://github.com/mksglu/context-mode) | À réserver | MCP qui traite et indexe des sorties d’outils pour limiter le volume renvoyé au modèle. À essayer seulement si Claude ingère à répétition de gros journaux malgré les reçus disponibles. |
| 30 | [Claude-Mem](https://github.com/thedotmack/claude-mem) | Écarter pour l’instant | Mémoire persistante alimentée à partir des sessions. Votre problème est surtout de transmettre les quelques décisions qui doivent durer. Une deuxième mémoire aurait un coût d’arbitrage avec la passation. |
| 31 | [Statusbar Windows](https://github.com/KhanLabs/claude-code-statusbar) | Optionnel | Autre barre d’état, orientée notamment vers un environnement Windows. Choisir au plus une barre si vous manquez réellement le seuil de reprise. Elle doit être visible dans l’usage quotidien du chef. |
| 32 | [Harness Primitives for Long-Running Claude Agents](https://github.com/anthropics/cwc-long-running-agents/blob/main/README.md) | Lecture prioritaire | Démonstration Anthropic de revue en contexte neuf, preuve attachée au critère et passation écrite. Très adaptée à la sortie V1. Le dépôt se présente comme une démo non maintenue, dont les idées peuvent s’appliquer à vos reçus existants. |
| 33 | [Handoff Create](https://github.com/florianbuetow/claude-code/blob/main/plugins/handoff/skills/create/SKILL.md) | À consulter | Exemple de skill qui prépare la transmission à la session suivante. Regarder la structure lorsque la section « Où reprendre » devient périmée, puis améliorer cette section existante si besoin. |
| 34 | [Hooks Mastery](https://github.com/disler/claude-code-hooks-mastery) | À consulter | Exemples de hooks et de suivi d’agents. Utile pour comprendre quel événement observer. Ne justifie pas à lui seul d’ajouter des hooks à chaque action de Claude. |

### Agents spécialisés

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 35 | [Performance Engineer](https://github.com/VoltAgent/awesome-claude-code-subagents/blob/main/categories/04-quality-security/performance-engineer.md) | À réserver | Profil d’agent de performance généraliste. Bon pour structurer une hypothèse et une mesure avant/après. Pour la mémoire Luau, les FPS sur téléphone ou la réplication, privilégier les guides Roblox. |
| 36 | [Game Developer](https://github.com/VoltAgent/awesome-claude-code-subagents/blob/main/categories/07-specialized-domains/game-developer.md) | Faible priorité | Agent généraliste de développement de jeux. Il fournit un angle de revue large. Les problèmes précis de Humanoid, de rayon de vue ou de réplication bénéficieront davantage d’une expertise Roblox ciblée. |
| 37 | [PR Test Analyzer](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/agents/pr-test-analyzer.md) | Essai prioritaire | Agent Anthropic de revue de la couverture des comportements. Lui donner le diff, le banc et le reçu. Lui faire décrire une régression concrète qui pourrait passer au vert, avec le cas qui la révélerait. |
| 38 | [Silent Failure Hunter](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/agents/silent-failure-hunter.md) | Usage ciblé | Agent Anthropic de revue des erreurs masquées. Premier cas intéressant, une panne temporaire lors de la lecture d’une règle d’achat. Deuxième cas, une sauvegarde en échec dont l’interface annoncerait malgré tout le succès. |
| 39 | [Code Explorer](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/feature-dev/agents/code-explorer.md) | Essai prioritaire | Agent Anthropic qui remonte les points d’entrée, les lectures/écritures et les effets visibles. Très adapté aux dépendances DEV/PROD de la renaissance, du catalogue, de la luck et des cadeaux. |
| 40 | [Code Architect](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/feature-dev/agents/code-architect.md) | À réserver | Agent Anthropic qui propose une architecture de changement. Utile si une même mécanique traverse ouverture, réseau et inventaire. Sur une correction locale, commencer par comprendre le chemin existant. |
| 41 | [Type Design Analyzer](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/pr-review-toolkit/agents/type-design-analyzer.md) | Usage ciblé | Agent qui examine les invariants exprimés par les types. Bon candidat pour distinguer dans les données anciennes « inconnu » de « zéro observé ». Vérifier ensuite le comportement du vrai chargeur Luau. |

### Catalogues, guides et frameworks

| Nº | Ressource GitHub | Mon choix | Application ou limite pour Steal a Shop |
| --- | --- | --- | --- |
| 42 | [Awesome Claude Code](https://github.com/hesreallyhim/awesome-claude-code) | Annuaire | Point de départ pour découvrir d’autres outils Claude Code. La présence dans cette liste ne démontre ni la qualité d’un agent ni sa compatibilité avec Studio. |
| 43 | [Claude Code Templates](https://github.com/davila7/claude-code-templates) | Annuaire | Catalogue de modèles et d’outils configurables pour Claude. Intéressant pour comparer des exemples. Importer une configuration préfabriquée apporterait beaucoup de décisions étrangères au projet. |
| 44 | [Agents de wshobson](https://github.com/wshobson/agents) | Annuaire | Grande collection d’agents et d’orchestration. Rechercher une spécialité absente de votre équipe. Votre chef existant prend déjà les décisions de fusion et de répartition. |
| 45 | [The Longform Guide to Everything Claude Code](https://github.com/affaan-m/ECC/blob/main/the-longform-guide.md) | Guide à lire | Guide long sur le contexte, les sessions, les évaluations et les agents. Application immédiate dans une passation difficile, garder l’hypothèse déjà écartée et la preuve pour éviter que le chef suivant reparte de zéro. |
| 46 | [Oh My ClaudeCode](https://github.com/Yeachan-Heo/oh-my-claudecode) | Faible priorité | Orchestrateur multi-agents pour Claude Code. Envisageable pour une équipe qui construit son flux à partir de rien. Le coût dominant observé chez vous en turbo était aussi la concurrence des processus de banc. |
| 47 | [SuperClaude](https://github.com/SuperClaude-Org/SuperClaude_Framework) | Faible priorité | Framework qui étend Claude Code avec des modes et des commandes. Son adoption globale changerait les habitudes de l’équipe à l’approche des tests V1. Peu de bénéfice spécifique démontré pour Roblox ici. |
| 48 | [Claude Code Showcase](https://github.com/ChrisWiles/claude-code-showcase) | À consulter | Exemple complet d’organisation de Claude Code, agents, hooks et workflows. Comparer un fichier précis à votre configuration lors d’un problème récurrent de reprise ou de discipline Git. |
| 49 | [Context Engineering Intro](https://github.com/coleam00/context-engineering-intro) | À consulter | Guide pratique et exemples de briefs pour Claude Code. Bonne idée à reprendre pour un nouveau système, donner un exemple concret de réussite et les conventions déjà établies dans le jeu. |
| 50 | [Spec-Driven Development](https://github.com/gotalab/cc-sdd) | À réserver | Développement guidé par spécification, compatible avec Claude Code. Utile pour un système futur étendu comme plusieurs zones coopératives. Vos petits réglages d’animation peuvent rester une conversation suivie d’un aperçu. |

## Un essai léger avant de changer vos habitudes

1. **Réutiliser un ancien ticket connu.** Prendre une révision fixe, par exemple avant le correctif d’un ancien bug de récompenses, puis préparer le diff et son banc. Dans deux sessions séparées avec le même modèle et la même question, comparer le chef habituel et le chef guidé par PR Test Analyzer. Garder le défaut connu et son correctif hors des informations données au départ. Une réussite est un défaut localisé et vérifiable. Une remarque générique sur la couverture ne compte pas.
2. **Essayer sur une tâche réelle de poursuite.** Donner au chef la fiche NPC et le critère de Cantin pour le crochet. Demander une prédiction visible avant le changement. Cantin tranche sur le Play DEV. Les bancs ciblés vérifient uniquement les invariants techniques concernés.
3. **Décider sur les résultats.** Relever temps total, reprises et, quand ils sont disponibles, tokens ou coût estimé. Tenir compte de l’exactitude, des fausses alertes et du ressenti. Un bon premier essai justifie de réutiliser l’outil sur le prochain lot comparable. Une mesure isolée ne donne pas un pourcentage général de gain.
4. **Si un usage revient souvent**, faire de la mission retenue un petit skill dans l’emplacement projet déjà utilisé, après accord de Cantin. Le guide Anthropic Skill Creator explique comment comparer les sorties obtenues avec et sans le skill. Source : [Skill Creator](https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md).

## Message prêt à transmettre au chef code

> Sur le prochain lot de poursuite, utilise la fiche roblox-npc-ai comme documentation. Identifie séparément le point que le vigile vise et le chemin qui lui permet de l’atteindre. Pour le crochet, il cherche toujours l’intérieur, quelle que soit sa largeur. Je fais le Play en DEV et je juge si l’interception est naturelle.
>
> Pour le prochain changement de récompenses, de sauvegarde ou de configuration V1, choisis selon le besoin soit Code Explorer pour retracer le parcours, soit PR Test Analyzer pour relire la preuve. Sur un banc vert, dis-moi quelle régression précise le ferait échouer. Si une décision doit encore passer par mon Play, indique-le.
>
> Garde Ponytail et vérifie si les skills d’Addy sont encore présents sur ce PC avant de proposer une installation. Fais ces essais dans notre flux actuel. On décidera ensuite ce qui mérite d’être conservé pour tout le projet.
