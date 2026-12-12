#!/usr/bin/env bash
# fusion d'un lot (après `git merge --no-ff --no-commit <branche>`) : garde les deux côtés de Features (blocs ajoutés),
# régénère LaunchProfile, vérifie, commit. 13/12 : erreurs visibles, pipefail, marqueurs diff3 contrôlés.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)" # dépôt ou worktree de fusion où le merge est en cours (avant : cd /c/StealAShop)
F=src/shared/Config/Features.luau
if grep -q "^<<<<<<<" $F; then perl -ni -e 'print unless /^(<<<<<<< HEAD|=======|>>>>>>> [^\r\n]+)\r?$/' $F; fi
if grep -nE '^(<<<<<<<|\|\|\|\|\|\|\||=======|>>>>>>>)' $F; then echo "FUSION ARRÊTÉE : marqueurs restants dans Features"; exit 1; fi
git checkout --theirs src/shared/Config/LaunchProfile.luau 2>/dev/null || true # absent du conflit : rien à prendre
perl tools/ironix/profil-lancement.pl >/dev/null || { echo "FUSION ARRÊTÉE : profil-lancement.pl a échoué (interrupteur en double ?)"; exit 1; }
perl tools/ironix/profil-lancement.pl --verifier || { echo "FUSION ARRÊTÉE : profil pas à jour"; exit 1; }
git add $F src/shared/Config/LaunchProfile.luau
restants="$(git diff --name-only --diff-filter=U)"
if [ -n "$restants" ]; then echo "FUSION ARRÊTÉE : conflits restants :"; echo "$restants"; exit 1; fi
git commit -q --no-edit
git log --oneline -1
