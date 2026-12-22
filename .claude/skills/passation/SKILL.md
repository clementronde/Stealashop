---
name: passation
description: Réécrit la passation du chef code (un seul bloc, 12 Ko au plus), la commit et la pousse, puis donne la ligne de contexte. Seulement par /passation.
disable-model-invocation: true
---

# Passation du chef code

Se fait dans la conversation du chef : elle a besoin de son historique.

## 1. Écrire

`docs/claude/passation-chef-code-2026-11-28.md` : **tout le fichier est réécrit**, 12 Ko au plus. Jamais un bloc de plus en tête, jamais de « point de reprise précédent » : git garde les anciens.

- Garder les titres du fichier : point de reprise, décisions récentes, ce qui attend Cantin, attendu de Clément, à la publication, règles absentes de CLAUDE.md, recettes, bancs rouges anciens.
- Y mettre :
  - ce qui est **en cours** : commit non poussé, agent lancé (branche, worktree), test à moitié fait, et la preuve qui le terminera ;
  - ce qui est **à faire ou à voir**, dans l'ordre ;
  - l'**important écrit nulle part** : décision de Cantin dite dans le chat, piège découvert, V0 prise sans lui.
- Rien de ce que la session suivante lit seule : commits (`git log`), liaison et tests (`bash tools/liaison-sommaire.sh Ironix`), docs, mémoire.
- Retirer ce qui est vérifié fait ou écrit ailleurs. Dans le doute, le garder. Avant d'écrire, relire l'ancien texte : chaque point encore ouvert est repris, ou son nouvel endroit est sûr.
- La mémoire ne change pas sans l'accord de Cantin.

## 2. Pousser

Dans le dépôt principal, sur `main`, sans pipe ni rebase, `git pull` et `git push` en deux appels :

```
git pull --no-rebase && git add docs/claude/passation-chef-code-2026-11-28.md && git diff --cached --stat
git commit -m "Docs : passation du chef code (<date>)" -m "<ligne Co-Authored-By de la session>"
git status
git push
```

`git diff --cached --stat` ne montre que ce fichier ; `git status` : aucun merge ni rebase en cours avant `git push`.

## 3. Dire

Une ligne pour Cantin : le commit poussé et ce que le chef suivant fait en premier. Puis la ligne de contexte, mesurée avec `get_usage` (session `self`) : « Contexte : N K / 400 K — on continue » ou « Contexte : N K / 400 K — passation proposée » ; sans mesure : « Contexte : mesure indisponible ».
