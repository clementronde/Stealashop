#!/usr/bin/env bash
# Banc effetsarmes (23/12, L-993, L-1016 ; Features.WeaponHitFx) : effet de coup propre à chaque arme sur les vitres. Vrais
# HitController, ShatterController, WeaponFx/WeaponHitFx, WindowController et WindowService sur le faux Roblox du banc a16
# (copie a44). Modèles FX_Hit_* aux nombres relevés dans la place DEV v2882. Passes : allumé, coupé, absent (module retiré),
# et 10 mutants qui doivent rougir.
#   bash run.sh [racine du dépôt] [modes…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(git rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc effetsarmes (effet de coup propre à chaque arme)"
if ! grep -q "WeaponHitFx = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, arbre sans Features.WeaponHitFx : 0 vérification(s), 0 échec(s)"
	exit 0
fi
MODES="${*:-allume coupe absent mut_double mut_arme mut_rapide mut_gouttes mut_casse mut_fuite mut_autres mut_contact mut_commun mut_rien}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
(cd "$SRC" && find shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/HitController.luau client/Controllers/ShatterController.luau client/Controllers/WeaponFx -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources.luau"
checks=0; fails=0
for mode in $MODES; do
	{
		echo "EA_MODE = \"$mode\""
		tr -d '\r' < "$A16/stubs.luau"
		tr -d '\r' < "$A16/../../ext-carve.luau"
		cat "$TMP/sources.luau"
		tr -d '\r' < "$H/pre.luau"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/tests.luau"
	} > "$TMP/run.luau"
	out=$(timeout 200 "$LUAU" -O2 "$(cygpath -w "$TMP/run.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "ÉCHEC mode $mode : arrêté avant la fin"; fails=$((fails + 1)); continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	case "$mode" in
	mut_*)
		checks=$((checks + 1))
		if [ "$f" -gt 0 ] && ! printf '%s\n' "$out" | grep -q "ERREUR dans une tâche"; then
			echo "  ok   mutant $mode : rouge ($f)"
			[ "${VERBOSE:-}" = 1 ] && printf '%s\n' "$out" | grep "ÉCHEC"
		else
			printf '%s\n' "$out" | grep -A3 "ERREUR" | head -5
			echo "ÉCHEC mutant $mode : pas vu par le banc"; fails=$((fails + 1))
		fi ;;
	*)
		if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
		echo "  $mode : $c contrôles, $f raté(s)"
		checks=$((checks + c)); fails=$((fails + f)) ;;
	esac
done
echo "$LABEL : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))
