#!/usr/bin/env bash
# Passe coupée du banc unboxcinemav2 (L-843, modèle vitreferme-banc/coupe.sh) : le banc d'avant de la mise en scène
# (unboxcamera-banc, L-768) tourne sur une copie de src où Features.UnboxCinemaV2 et UnboxCinemaV2Dev sont remis à false :
# preuve que, coupé, la mise en scène de L-768 ne change pas. Allumé : unboxcinemav2-banc/run.sh (sa section D relève
# aussi, image par image, les valeurs coupées contre des littéraux de 3d4b1ca5).
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
BANC="$REPO/tools/ironix/bancs/unboxcamera-banc/run.sh"
[ -f "$BANC" ] || { echo "unboxcinemav2 coupe : $BANC introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "UnboxCinemaV2 = " "$F" 2>/dev/null || exec bash "$BANC" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
for p in tools/ironix/sortie-v1-candidate.changements.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)UnboxCinemaV2 = true,/$1UnboxCinemaV2 = false,/m; s/^(\s)UnboxCinemaV2Dev = true,/$1UnboxCinemaV2Dev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sUnboxCinemaV2(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "unboxcinemav2 coupe : UnboxCinemaV2 pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -qE "^\sUnboxCinemaV2Dev = false," "$T/repo/src/shared/Config/Features.luau" \
	|| { echo "unboxcinemav2 coupe : UnboxCinemaV2Dev introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$BANC" "$T/repo"
