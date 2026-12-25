---
name: lot-agents
description: À utiliser quand le chef code découpe un travail en plusieurs agents, écrit le brief d'un agent ou d'un lot, ou fusionne des branches d'agents.
---

# Lots d'agents (chef code)

## Quand ne pas s'en servir

- Une tâche de quelques appels : le chef la fait seul.
- Un agent de lecture ou de recherche seul (Explore, avis) : un brief libre de 5 lignes suffit.
- Les sessions de Clément : leur organisation est dans CLAUDE.md (« Organisation des sessions de Clément »).

## Pièges

- Rebase raté, sortie masquée par un pipe, puis push : fusion partielle sur main (11/12). `git merge origin/main`, `&&`, `git status` avant de pousser.
- Un agent qui lance le typecheck sans la recette (skill `bancs`) peut lire un faux « 0 erreur » : la nommer dans le brief.
- Depuis le téléphone (Remote Control), `start_session` est refusé : passer par l'outil Agent.
- Depuis le 15/12 (`worktree.baseRef: "head"`, Cantin) : un worktree d'agent part du HEAD du chef au lancement. Ce qui n'est pas commité ne suit pas : commiter avant de lancer tout ce que l'agent doit voir. Le champ Base reste vérifié par l'agent (`git rev-parse HEAD`) ; une base différente l'arrête.
- Un agent en worktree reste dans son worktree (449 commandes refusées du 01 au 15/12) : chemins relatifs, jamais `cd C:/StealAShop`, `git -C C:/StealAShop` ni `--repo C:/StealAShop` ; bancs : `bancs.sh lancer --repo "$(git rev-parse --show-toplevel)"`. Mesure : `py -I tools/ironix/mesure-refus-worktree.py <depuis>`.

## L'essentiel

1. **Pas de plafond.** Toute tâche prête et indépendante part tout de suite, dans le même message que les autres.
2. **Un seul écrivain par fichier**, même en worktrees séparés. Exception, les registres `Config/Features` et `Config/LiveFeatures` : chaque agent n'y ajoute que son bloc en fin de table, et le chef les règle à la fusion.
3. Un fichier nécessaire qui n'est dans aucun « Possède » : la demande ne part pas tant que le chef ne l'a pas attribué.
4. Deux tâches qui changent la même règle de jeu vont au même agent, ou leur comportement commun est écrit dans les deux briefs avant de coder. Seul un lot « Bloqué par » attend.
5. Le brief ne recopie pas CLAUDE.md : il y renvoie et donne seulement la tâche. Un lot qui touche ce que l'autre métier consomme (écran, modèle, animation, contrat) transmet le lien `docs/claude/protocole-livraison/PROTOCOLE.md` et sa révision (`git log -1 --format=%h -- docs/claude/protocole-livraison/PROTOCOLE.md`), sans le recopier.
6. **Modèle explicite** à chaque lancement : Fable ou Opus pour le complexe (poursuite, argent, sauvegardes), Sonnet ou Haiku pour le simple et le mécanique.
7. **Agent du projet** (`.claude/agents/`) quand sa description correspond à la mission ; sinon `general-purpose`. Un agent qui écrit du code travaille en worktree.

## Le brief d'un agent

Gabarit complet d'un lot (règles communes, vérifier, rendre) : [references/gabarit-brief.md](references/gabarit-brief.md). Par agent, ces champs ; ceux marqués * seulement s'ils existent pour la mission (une mission courte garde Objectif, Possède, Fini quand) :

```
Objectif : L-NNN, le résultat attendu tel que le joueur (ou Cantin, Clément) le verra (une phrase).
Références * : motif existant à suivre (fichier, système, banc modèle) ; ne pas réinventer.
Éléments originaux * : chemins des vidéos, captures, journaux, mots exacts de Cantin ou Clément.
  Joindre le chemin, ne pas paraphraser.
À préserver * : comportements et contraintes qui ne doivent pas bouger (coupé = comme avant,
  contrat de noms, économie, interdits du lot).
Mesure * : chiffres cibles s'il y en a (durée, prix, studs, coût par image).
Possède : fichiers que tu écris (personne d'autre ne les écrit).
Lit : fichiers et ressources lus seulement (Config, Contract, liaison par grep -m1 "^| L-NNN |").
Outils et compétences : skills, agents, MCP utiles. Signale s'il en manque un ;
  ne prétends jamais avoir utilisé un outil absent.
Bloqué par : lot ou « aucun » (et l'accord sur le comportement commun s'il y en a un).
Fini quand : 1 à 3 critères vérifiables (banc, grep, sortie), écrits avant de coder.
Vérifie toi-même : la commande qui le prouve (banc, typecheck, grep) ; rends la commande
  et sa sortie, pas un « tout passe ».
Base : <commit>. Vérifie `git rev-parse HEAD` avant tout ; s'il diffère, arrête-toi et dis-le. Dossier : reste dans ton worktree (chemins relatifs ; bancs : `--repo "$(git rev-parse --show-toplevel)"` ; jamais `C:/StealAShop`).
Modèle : <modèle>.
```

Le brief dit **quoi** et **pourquoi**, jamais **comment** : l'agent choisit l'implémentation. Il ne recopie ni le CLAUDE.md (l'agent le reçoit ; pas `Explore` ni `Plan`) ni ce que le code montre déjà. Pas de MAJUSCULES ni d'« IMPORTANT » : une règle absolue passe par un hook ou une interdiction, pas par le ton. Un agent spécialisé du projet (`.claude/agents/`) reçoit le même brief, sans répéter sa propre fiche.

## Ce que l'agent rend

- Mission importante (code, plusieurs fichiers, bancs) : rapport complet dans un fichier dont le brief donne le chemin, `C:\StealAShop\agents\<lot>\<id>-rapport.md`.
- Réponse au chef, 4 lignes : statut, commits, dossier du lancement de bancs, une question au plus.
- Statuts :
  - **FAIT** : critères « Fini quand » tenus, preuves dans le rapport ;
  - **FAIT AVEC RÉSERVES** : livré, mais un doute ou une V0 à trancher (écrit) ;
  - **BESOIN DE CONTEXTE** : une info manque, l'agent dit laquelle ;
  - **BLOQUÉ** : 3 essais ratés ou base différente ; le rapport dit ce qui a été tenté.
- Le banc de l'agent passe **après** son commit, une fois. Les bancs voisins : il donne leurs ids, le chef les lance (skill `bancs`).

## Escalade

1. L'agent s'arrête au 3e essai raté sur le même point (skill `debugging`, règle des trois tentatives) et rend BLOQUÉ.
2. Le chef relance un **agent neuf sur un modèle supérieur**, avec le rapport, pour revoir hypothèses et architecture.
3. Toujours sans cause : on va voir Cantin, message court avec la question précise.

Petites corrections de même forme : un seul agent pour toutes.

## Fusion

1. D'abord les lots qui en bloquent d'autres.
2. Pour chaque branche, dans le dépôt de fusion à jour : `git merge --no-ff --no-commit <branche>`. **Jamais de rebase.** Pas de pipe derrière une commande dont le code de retour compte : enchaîner par `&&`.
3. Conflit hors registres : le résoudre à la main, puis `git add` des fichiers nommés.
4. Puis `bash .claude/skills/lot-agents/fusion-lot.sh` : garde les deux côtés de `Features`, refuse un interrupteur en double, vérifie et commit. Il s'arrête avec un message à la moindre anomalie : la lire, ne pas forcer.
5. Jamais `git add -A`, `git add .`, `git add docs` ni `git commit -a` (vidéos de Clément). Relire `git diff --cached --stat`.
6. Bancs : les agents n'ont lancé que le leur. Le chef fusionne un groupe de branches, puis fait **une seule passe** sur l'union des ids qu'ils donnent (`tools/ironix/bancs/lanceur/bancs.sh lancer --repo …`). Argent, achats, sauvegardes : vérifier avant de fusionner autre chose par-dessus. Suite complète (`suite.sh`, au calme, aucun agent ne lance de bancs, rien ne change dans `src` pendant qu'elle tourne) seulement pour une version candidate importante ou un changement transversal (Cantin 17/12, CLAUDE.md « Tests et sortie »).
7. Avant le push : `git merge origin/main` (jamais `rebase`), puis `git status` sans merge ni rebase en cours.
8. Un lot coupé en deux : la partie restante va tout de suite dans la passation (section 0) avec son numéro.

## Relecture du chef, selon le risque

Le rapport d'un agent est une liste d'affirmations : chacune se prouve (`fichier:ligne`, reçu de banc, sortie).

- **Léger** (texte, doc, log, nom du contrat) : `git diff --stat` limité aux fichiers du lot ; rien dans `src/` hors périmètre.
- **Moyen** (gameplay sans argent) : léger, plus le reçu des bancs pertinents (bon arbre `src`, plus de 0 vérification, passe « coupé » présente), les appelants de chaque fonction modifiée (`Grep`), les deux nombres du typecheck.
- **Profond** (argent, sauvegardes, achats Robux, récompenses, formule de progression partagée par plusieurs équipements, sécurité, PROD ; Cantin, 08/12) : moyen, plus l'agent `relecteur-profond` (`.claude/agents/relecteur-profond.md`), à qui le chef donne le diff `BASE..HEAD`, le brief et les règles métier, jamais le raisonnement de l'agent ; le chef tranche chacun de ses points.

Un retour de relecteur se vérifie avant d'être appliqué et ne passe jamais au-dessus d'une décision de Cantin ou de Clément.

## Quatre statuts dans les comptes rendus

`Codé` (commit) · `Vérifié auto` (dossier du reçu, arbre `src`) · `Validé T-0NN` (qui, date) · `En PROD` (publication).

« Sans objet » quand une étape ne s'applique pas (doc : pas de banc). Code en PROD ne veut pas dire actif en PROD : l'interrupteur `X` peut être à `false` (skill `interrupteurs-publication`).

## Outils natifs et audits (Cantin, 15 et 17/12)

- Attendre une session par `notify_when_idle` et les événements de fin, jamais par des relances ; passer par les messages entre sessions quand ça accélère. Avant de refaire un choix déjà tranché, chercher dans les anciennes conversations (`search_session_transcripts`). Efforts des agents inchangés tant qu'une comparaison n'a pas montré mieux.
- Risques d'une sortie : agents de lecture indépendants, consolidés par le chef ; pas de nouvelle chaîne d'audit.
- Dynamic Workflow, seulement sur demande explicite de Cantin : chercheurs indépendants, vérificateurs qui cherchent à réfuter, consolidation par le chef, lecture seule.
