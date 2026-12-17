#!/usr/bin/env bash
# Banc camerabox1712 (Cantin 17/12 tard : dans les magasins des zones 2, 4, 5 et 6, le dézoom voit à l'extérieur ; « comme le
# Mini Mart »). Pur, sans harnais : Shared/CameraWall.BoxExit (attentes en littéraux, géométrie des magasins lue dans la
# place DEV le 17/12 : Bounds 67,5 x 14,04 x 94,5, vitrine x -23,1..23,1, y -6,7..13,7), Features (CameraStoreWalls),
# texte du contrôleur (interrupteur, coupé = rien).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : chaque contrôle
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc camerabox1712"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
OUT="$TMP/box.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	src WALL_SOURCE shared/CameraWall.luau
	src DEEPFREEZE_SOURCE shared/Config/DeepFreeze.luau
	src FEATURES_SOURCE shared/Config/Features.luau
	src CONTROLLER_SOURCE client/Controllers/CameraWallController.luau
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
