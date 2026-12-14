#!/usr/bin/env bash
# Pastilles des boosts achetés (L-875) et fin de L-851, coupées : le banc d'avant (l851, dans le dépôt) tourne sur une copie
# de src où Features.BoostPillsAll, BoostPillsAllDev, EventPillsV4Finish et EventPillsV4FinishDev sont remis à false :
# preuve que, coupé, les pastilles d'événements restent celles d'avant. Allumé : pastilles-banc/run.sh.
#   bash coupe.sh [racine du dépôt]
set -u
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
F="$REPO/src/shared/Config/Features.luau"
BANC="$REPO/tools/ironix/bancs/l851-banc/run.sh"
[ -f "$BANC" ] || { echo "pastilles coupe : banc l851 introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
# Arbre d'avant (sans les interrupteurs) : le banc tel quel.
grep -q "BoostPillsAll = " "$F" 2>/dev/null || exec bash "$BANC" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
perl -0pi -e 's/^(\s)(BoostPillsAll|BoostPillsAllDev|EventPillsV4Finish|EventPillsV4FinishDev) = true,/$1$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\s(BoostPillsAll|EventPillsV4Finish)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "pastilles coupe : interrupteur pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$BANC" "$T/repo"
