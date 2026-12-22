#!/usr/bin/env bash
# Banc foule1612 (Clément, 16/12 ; L-933 : on voit à travers les murs ; L-935 point 21 : passants trop linéaires).
# Parties : wall (Shared/CameraWall.Resolve, Config/Camera, Features : pur, sans harnais), puis on / prodon / cut / off pour les
# passants (vrai PasserbyService sur le faux Roblox du banc a590 : allumé en DEV, allumé en PROD, les deux coupés, PROD coupée).
# « SAUTÉ » sans Config/Passerby.Variety (avant ce lot).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : chaque contrôle
set -u
H="$(cd "$(dirname "$0")" && pwd)"
A590="${A590:-C:/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/a590-banc}"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc foule1612"
if ! grep -q "Variety = {" "$SRC/shared/Config/Passerby.luau" 2>/dev/null; then
	echo "$NAME (caméra et passants) : SAUTÉ, pas de Passerby.Variety : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0; fails=0
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
run() { # part, fichier luau
	local part="$1" out line c f
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $part : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $part : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "$line"
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + c)); fails=$((fails + f))
}
# wall : pur
OUT="$TMP/wall.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	src WALL_SOURCE shared/CameraWall.luau
	src CAMERA_SOURCE shared/Config/Camera.luau
	src DEEPFREEZE_SOURCE shared/Config/DeepFreeze.luau
	src FEATURES_SOURCE shared/Config/Features.luau
	src CONTROLLER_SOURCE client/Controllers/CameraWallController.luau
	tr -d '\r' < "$H/wall.luau"
} > "$OUT"
run wall "$OUT"
FILES="server/Services/PasserbyService.luau server/Services/Npc/NpcAvoid.luau"
for m in DeepFreeze Features Passerby Witness; do FILES="$FILES shared/Config/$m.luau"; done
for m in Animations Find; do FILES="$FILES shared/Contract/$m.luau"; done
FILES="$FILES shared/Anim/MarkerSounds.luau"
for part in on prodon cut off; do
	OUT="$TMP/$part.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "PART = \"$part\""
		if [ "$part" = "off" ] || [ "$part" = "prodon" ]; then echo "IS_DEV_START = false"; else echo "IS_DEV_START = true"; fi
		echo "SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		# 22/12 : CrowdVariety vaut true partout (Cantin 17/12, f0cd3ef2) : cut coupe X et …Dev, off (jeu PROD) coupe X.
		if [ "$part" = "cut" ]; then echo 'SOURCES["shared/Config/Features.luau"] = (string.gsub(SOURCES["shared/Config/Features.luau"], "(\n%s+CrowdVariety%w*) = true", "%1 = false"))'; fi
		if [ "$part" = "off" ]; then echo 'SOURCES["shared/Config/Features.luau"] = (string.gsub(SOURCES["shared/Config/Features.luau"], "(\n%s+CrowdVariety) = true", "%1 = false"))'; fi
		tr -d '\r' < "$A590/harness.luau"
		echo "IS_DEV = IS_DEV_START"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	run "$part" "$OUT"
done
echo "$NAME (caméra et passants) : $total vérification(s), $fails échec(s)"
exit $((fails > 0))
