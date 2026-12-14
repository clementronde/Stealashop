#!/usr/bin/env bash
# fusion d'un lot (après `git merge --no-ff --no-commit <branche>`) : garde les deux côtés de Features (blocs ajoutés),
# vérifie, commit. 13/12 : erreurs visibles, pipefail, marqueurs diff3 contrôlés. 14/12 : plus de LaunchProfile à
# régénérer (profil « V1 candidate » supprimé).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)" # dépôt ou worktree de fusion où le merge est en cours (avant : cd /c/StealAShop)
F=src/shared/Config/Features.luau
if grep -q "^<<<<<<<" $F; then perl -ni -e 'print unless /^(<<<<<<< HEAD|=======|>>>>>>> [^\r\n]+)\r?$/' $F; fi
if grep -nE '^(<<<<<<<|\|\|\|\|\|\|\||=======|>>>>>>>)' $F; then echo "FUSION ARRÊTÉE : marqueurs restants dans Features"; exit 1; fi
# 14/12 : contrôle des doublons que faisait profil-lancement.pl (un interrupteur ajouté des deux côtés).
doubles="$(grep -oE $'^\t[A-Za-z0-9_]+ = ' $F | sort | uniq -d)"
if [ -n "$doubles" ]; then echo "FUSION ARRÊTÉE : interrupteur en double dans Features :"; echo "$doubles"; exit 1; fi
git add $F
restants="$(git diff --name-only --diff-filter=U)"
if [ -n "$restants" ]; then echo "FUSION ARRÊTÉE : conflits restants :"; echo "$restants"; exit 1; fi
git commit -q --no-edit
git log --oneline -1
