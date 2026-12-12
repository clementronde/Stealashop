---
name: passation
description: Met à jour la section 0 « Où reprendre » de la passation du chef code, la commit et la pousse, puis donne la ligne de contexte. Seulement par /passation.
disable-model-invocation: true
---

# Passation du chef code

Se fait dans la conversation du chef : elle a besoin de son historique.

## 1. Écrire

`docs/claude/passation-chef-code-2026-11-28.md`, section 0 « Où reprendre » seulement ; les sections 1 à 3 ne bougent pas.

- Un bloc neuf en tête, sous « Contrôle à chaque remplacement » : `**POINT DE REPRISE ACTUEL : <date et moment> (<état en quelques mots>)**`. Tout autre bloc marqué « ACTUEL » devient « Point de reprise précédent ».
- Le bloc neuf garde seulement (mémoire `feedback-passation-minimale`) :
  - ce qui est **en cours** : commit non poussé, agent lancé (branche, worktree), test à moitié fait, et la preuve qui le terminera ;
  - ce qui est **à faire ou à voir**, dans l'ordre ;
  - l'**important écrit nulle part** : décision de Cantin dite dans le chat, piège découvert, V0 prise sans lui.
- Rien de ce que la session suivante lit seule : commits (`git log`), liaison et tests (`bash tools/liaison-sommaire.sh`), docs, mémoire.
- Blocs précédents : retirer ce qui est vérifié fait ou écrit ailleurs (git garde l'historique), dans le doute le garder ; ce qui reste ouvert remonte dans le bloc neuf. Rien en cours : le bloc tient en une ligne.
- La mémoire (`grand-chef-etat` et les autres) ne change pas sans l'accord de Cantin.

## 2. Pousser

Dans le dépôt principal, sur `main`, sans pipe ni rebase :

```
git pull --no-rebase && git add docs/claude/passation-chef-code-2026-11-28.md && git diff --cached --stat
git commit -m "Docs : passation du chef code (<date>)" -m "<ligne Co-Authored-By de la session>"
git status && git push
```

`git diff --cached --stat` ne montre que ce fichier ; `git status` : aucun merge ni rebase en cours avant `git push`.

## 3. Dire

Une ligne pour Cantin : le commit poussé et ce que le chef suivant fait en premier. Puis la ligne de contexte, mesurée avec `get_usage` (session `self`) : « Contexte : N K / 400 K — on continue » ou « Contexte : N K / 400 K — passation proposée » ; sans mesure : « Contexte : mesure indisponible ».
