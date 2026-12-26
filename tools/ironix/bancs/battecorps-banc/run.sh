#!/usr/bin/env bash
# Banc battecorps (26/12 ; Features.BatFullSwing) : à l'arrêt le joueur frappe avec tout le corps (SwingBat_Full), en mouvement avec le
# haut du corps (SwingBat) ; s'il se met à marcher pendant le coup, SwingBat finit le geste. Vrais BatController, AnimationController,
# AnimPlayer, BodyHits, StrikeFeel, MarkerSounds et RefusedHit, sur le faux Roblox et les pistes simulées du banc coups2212. Le serveur
# n'y est pas : le banc regarde ce qui se voit, ce qui s'entend et l'heure du coup envoyé.
#   on         allumé, SwingBat_Full posée, avec BatSeenHit (souffle au clic)
#   marqueur   pareil, BatSeenHit coupé : souffle et coup au marqueur Impact
#   off        coupé, SwingBat_Full posée : SwingBat toujours        absente   allumé, SwingBat_Full pas posée : SwingBat toujours
#   <scénario>:<mutant>   une ligne du vrai code cassée : au moins un échec attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète      GARDER=<dossier> : y copie les journaux (clics et suites)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"; shift || true
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$(cd "$ROOT" && pwd)/src" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"; LABEL="banc battecorps"
SCENARIOS="${*:-on marqueur off absente on:partout on:relais on:arret on:souffle on:etourdi on:tapis marqueur:deuxsons off:interrupteur}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
{
	cat "$A16/stubs.luau" "$A16/../../ext-carve.luau" | tr -d '\r'
	(cd "$SRC" && find shared client/Controllers/BatController.luau -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'; tr -d '\r' < "$SRC/client/Controllers/AnimationController.luau"; printf '\n]==========]\n'
	tr -d '\r' < "$H/pre.luau"
	echo 'EVENTS.Running = true'
	tr -d '\r' < "$H/../coups2212-banc/pre.luau" | awk '/^-- Pistes simulées/ { on = 1 } on { print }'
	tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
	tr -d '\r' < "$H/tests.luau"
} > "$T/corps.luau"
total=0; fails=0
for name in $SCENARIOS; do
	{ echo "SCENARIO = \"$name\""; cat "$T/corps.luau"; } > "$T/run.luau"
	f="$T/$(printf '%s' "$name" | tr ':' '-').txt"
	"$LUAU" "$(cygpath -w "$T/run.luau")" 2>&1 | tr -d '\r' > "$f"
	if [ "${VERBOSE:-}" = 1 ]; then cat "$f"; fi
	if [ -n "${GARDER:-}" ]; then grep '^JOURNAL ' "$f" > "$GARDER/$(basename "$f")"; fi
	line=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$f" | tail -1)
	if [ -z "$line" ]; then tail -15 "$f" | cut -c1-300; echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"; total=$((total + 1)); fails=$((fails + 1)); continue; fi
	c=${line%% *}; r=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')
	if [ "$name" != "${name#*:}" ]; then
		total=$((total + 1))
		if [ "$r" = 0 ] || grep -qE "ÉCHEC erreur|ERREUR dans" "$f"; then echo "  ÉCHEC mutant $name : resté vert ou en erreur"; fails=$((fails + 1))
		else echo "  mutant $name : rouge comme attendu ($r) : $(grep -m1 ÉCHEC "$f" | sed 's/.*ÉCHEC //' | cut -c1-170)"; fi
		continue
	fi
	grep -E "ÉCHEC|ERREUR" "$f" | cut -c1-300
	if grep -q "ERREUR dans" "$f"; then r=$((r + 1)); fi
	echo "  $name : $c contrôles, $r raté(s)"; total=$((total + c)); fails=$((fails + r))
done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))
