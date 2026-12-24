#!/usr/bin/env bash
# a294 (caisse exclusive : chances, DEV seulement, ouverture). RobuxCrate vaut true partout depuis le 18/12 (Cantin : « tu réactives
# dans le dev et je teste l'achat réel », ded7b422) : le banc prouve la coupure en PROD, il tourne sur une copie de src où
# RobuxCrate est remis à false et RobuxCrateDev gardé à true ; puis coupe.sh (CrateEachReveal, UnboxChestV5).
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo/tools/ironix"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in commun sortie-v1-candidate.changements.tsv; do [ -e "$REPO/tools/ironix/$p" ] && cp -r "$REPO/tools/ironix/$p" "$T/repo/tools/ironix/$p"; done
F="$T/repo/src/shared/Config/Features.luau"
perl -pi -e 's/^(\s)RobuxCrate = true,/$1RobuxCrate = false,/' "$F"
# 24/12 (L-1008) : caisse à 6 objets, celle de la PROD ; à 5 objets : banc caisse5.
perl -pi -e 's/^(\s)ExclusiveCrateFive(Dev)? = true,/$1ExclusiveCrateFive$2 = false,/' "$F"
grep -qE "^\sExclusiveCrateFiveDev = false," "$F" || { echo "a294-coupe : ExclusiveCrateFiveDev pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -qE "^\sRobuxCrate = false," "$F" && grep -qE "^\sRobuxCrateDev = true," "$F" \
	|| { echo "a294-coupe : RobuxCrate pas coupé ou RobuxCrateDev éteint : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$H/coupe.sh" f105-bancs/a294/run.sh "$T/repo"
