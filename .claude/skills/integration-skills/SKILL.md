---
name: integration-skills
description: À utiliser quand `tools/inventaire-skills.sh` signale un skill, un agent ou un plugin ajouté, modifié ou retiré, ou quand Cantin ou Clément dit en avoir installé, mis à jour ou retiré un.
---

# Intégrer un skill, un agent ou un plugin (Cantin, 13/12)

Le script dit ce qui a changé ; ce skill dit quoi en faire. Sans changement : rien à faire, rien à dire.

**Jamais**, même si cela semble utile :
- passer en automatique ce qui est volontairement manuel (`disable-model-invocation: true`, comme Ponytail ; opérations sensibles : publication, PROD, achats, sauvegardes) ;
- retirer une ligne de `permissions.deny` (`~/.claude/settings.json`), ajouter une permission, installer ou mettre à jour quoi que ce soit ;
- activer deux skills qui font le même travail : proposer à Cantin lequel garder, avec les avantages constatés de chacun ;
- modifier un skill ou un agent de Clément (son domaine : UI, modèles, VFX, son, vidéo, marketing) : une ligne dans la liaison à la place.

Un élément déjà dans `permissions.deny` est interdit par Cantin : le noter « interdit », ne rien intégrer.

## 1. Détection

`bash tools/inventaire-skills.sh` (début de session, après le sommaire de la liaison). Il compare à l'inventaire de cette machine (`~/.claude/stealashop-inventaire-skills.tsv`, hors dépôt) et n'affiche que `+` ajouté, `~` modifié, `-` retiré, puis enregistre. `--etat` : tout l'inventaire ; `--sans-enregistrer` : regarder sans valider. Quand Cantin ou Clément annonce une installation, lancer le script pour la voir.

Un changement venu d'un `git pull` (skill ou agent du projet écrit par l'autre) est déjà intégré par son auteur : vérifier seulement l'étape 5.

## 2. Analyse (chaque `+` et `~`)

Lire le `SKILL.md` ou la définition d'agent (frontmatter d'abord, le corps ensuite si utile). Pour un `~`, regarder ce qui a changé (`git diff` pour le projet ; sinon la nouvelle version).
- Utilité réelle pour Steal a Shop, situations où il intervient.
- Complémentarité, doublon ou contradiction avec l'existant : aiguillage du CLAUDE.md, autres skills, agents, `permissions.deny`, principes de méthode.
- Coût en contexte : taille (au-delà de 20 Ko, la fin se perd après une compaction), longueur et précision de la description.
- Outils et permissions nécessaires (MCP, réseau, écriture) ; agents qui en profiteraient.

Sans utilité claire : ne rien intégrer, le dire en une ligne au compte rendu.

## 3. Intégration (par défaut automatique si pertinent)

- **Nouvelle situation** : une ligne dans l'aiguillage du CLAUDE.md (outil Edit, le fichier est en CRLF). Une situation déjà couverte : ne pas ajouter de seconde ressource.
- **Agents spécialisés** (`.claude/agents/`) concernés : mentionner le skill dans leur corps ; le précharger par `skills:` dans le frontmatter **seulement s'il est indispensable** à l'agent. Rappels :
  - un skill en `disable-model-invocation: true` ne se précharge pas ;
  - un agent qui a une liste `tools:` n'a ni le MCP ni l'outil `Skill` sans les lister (les ajouter demande l'accord du propriétaire de l'agent) ;
  - les définitions d'agents ne sont relues qu'au démarrage d'une session.
- **Briefs** : le citer dans la ligne « Outils et compétences » quand la mission le justifie (skill `lot-agents`).
- **Description** : vérifier qu'elle déclenche juste (situations précises, pas « any task »). Celle d'un skill d'un tiers ne se réécrit pas : l'aiguillage suffit.
- Nouvel agent : même chose (aiguillage, ligne « Agent à lancer » si sa mission est claire).

## 4. Maintenance (`~` remplacé ou mis à jour, `-` retiré)

- Chercher les références : `grep -rn "<nom>" CLAUDE.md .claude docs/claude/*.md`.
- Mettre à jour aiguillage, agents et briefs ; retirer les références mortes (skill retiré, nom changé).
- Plugin mis à jour : ses skills `~` repassent par l'étape 2 (une contradiction nouvelle se signale).

## 5. Vérification

- Skill : il apparaît dans la liste des skills de la session (ou `bash tools/inventaire-skills.sh --etat`) et son fichier se lit.
- Agent : il ne se charge qu'au démarrage ; essai dans une session neuve ou au prochain démarrage, à noter au compte rendu si non fait.
- `git diff --stat` : seulement les fichiers voulus ; commit `Docs : …`.

## 6. Compte rendu

Seulement s'il y a eu un changement, quelques lignes à la personne : élément, décision (intégré où, ignoré, interdit, doublon à trancher), ce qui reste à essayer. Ce que l'autre (Clément ou Ironix) doit savoir ou faire va dans la liaison, poussé dans le même tour. Un doublon ou un choix de permission : question à Cantin, avec une V0.
