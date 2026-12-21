#!/usr/bin/env bash
# Banc hors Studio « un coup vu sur la vitrine compte » (Cantin, 21/12 ; Features.WindowHitSmooth) : vrais HitController,
# WindowController, Net, RateLimiter et WindowService sur le faux Roblox du banc a16 (copie a44), avec
# latence de 0 à 250 ms, gigue, paquets retenus et place du joueur en retard. Passes : allumé, coupé, et 5 mutants (une
# pièce du correctif retirée) qui doivent rougir.
#   bash run.sh [racine du dépôt] [modes…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc vitrecoups (coup vu = coup compté : WindowHitSmooth)"
if ! grep -q "WindowHitSmooth = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, arbre sans Features.WindowHitSmooth : 0 vérification(s), 0 échec(s)"
	exit 0
fi
MODES="${*:-allume coupe mut_debit mut_place mut_attente mut_tard mut_barre}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
FILES="shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/HitController.luau"
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
: "${R1_D:=$(d="${R1_RUN:-${TMPDIR:-/tmp}/r1-bancs}"; mkdir -p "$d" && mktemp -d "$d/b.XXXXXX")}"
sources "$FILES" > "$R1_D/sources.luau"
checks=0
fails=0
for mode in $MODES; do
	OUT="$R1_D/run.$mode.luau"
	{
		[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
		echo "VC_MODE = \"$mode\""
		cat "$A16/stubs.luau" "$A16/../../ext-carve.luau" "$R1_D/sources.luau"
		tr -d '\r' < "$H/pre.luau"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" -O2 --codegen "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "ÉCHEC mode $mode : arrêté avant la fin"
		fails=$((fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	case "$mode" in
	mut_*)
		checks=$((checks + 1))
		if [ "$f" -gt 0 ] && ! printf '%s\n' "$out" | grep -q "ÉCHEC erreur"; then
			echo "  ok   mutant $mode : rouge ($f)"
		else
			printf '%s\n' "$out" | grep "ÉCHEC erreur"
			echo "ÉCHEC mutant $mode : pas vu par le banc"
			fails=$((fails + 1))
		fi
		;;
	*)
		if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|TOTAL|perdus" || true; fi
		echo "  $mode : $c contrôles, $f raté(s)"
		checks=$((checks + c))
		fails=$((fails + f))
		;;
	esac
done
echo "$LABEL : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
