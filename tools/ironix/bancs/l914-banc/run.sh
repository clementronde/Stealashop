#!/usr/bin/env bash
# Banc l914 (15/12, L-914, Clément ; Cantin : « teinte unique » ; Features.BubblePaidTints / BubblePaidTintsDev). Vrai
# BubbleController sur le faux Roblox du banc a39 (harnais de robuxbulles) ; jeu DEV, bulles payantes allumées.
#   on     BubblePaidTintsDev = true : ×10 fond violet (Fill recoloré, clair en haut, sombre en bas), ×20 rouge, immobiles ;
#          ×50 et ×100 arc-en-ciel (5 et 10 couleurs de la planche) qui part de 45° et tourne de 90° par seconde ; Shine
#          caché sur ces copies ; ×7 et bulle gratuite comme avant ; modèle de Clément jamais touché ; repli doré teinté ;
#   coupe  BubblePaidTintsDev = false : exactement comme avant (Fill bleu, Shine visible dès ×10, éclat à 80° par seconde).
# Les attentes sont des littéraux (couleurs relevées sur les planches de Clément, angles à la main).
#   bash run.sh [racine du dépôt]   VERBOSE=1
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc l914 (bulles payantes à la couleur de leur icône : L-914)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
count() {
	local name="$1" out="$2" line c f
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror|attempt to" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  $name : arrêté avant la fin"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
FILES="shared client/Controllers/BubbleController.luau"
for part in bulles; do
	scs="on coupe"
	for sc in $scs; do
		OUT="$TMP/run.$part.$sc.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
			(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
			cat "$NOTES/a208-banc/common.luau"
			echo "VARIANTE = \"$sc\""
			tr -d '\r' < "$H/pre.luau"
			cat "$A39/setup.luau"
			tr -d '\r' < "$H/tests.luau"
		} > "$OUT"
		out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
		count "$part $sc" "$out"
	done
done
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
