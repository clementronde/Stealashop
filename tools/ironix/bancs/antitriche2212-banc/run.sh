#!/usr/bin/env bash
# Banc antitriche2212 (22/12, Features.AntiCheat2212 / AntiCheat2212Dev) : vrai AntiCheatService, vraies Config, et la vraie
# fonction verifyCarry d'UnboxService, sur un faux Roblox réduit où client et serveur ont chacun leur position (retard, trous
# de réseau, images du serveur). Autonome : rien hors du dépôt, sauf luau.exe.
#   on       interrupteur allumé : les trajets impossibles sont refusés, tous les trajets honnêtes passent ;
#   off      coupé : comme avant (les trous d'avant sont encore là, mêmes résultats) ;
#   mutants  la même passe « on » sur une copie abîmée, une règle à la fois : chacune doit rougir.
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok ; PARTIES=<n> : parties au hasard (250)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
if ! grep -q "AntiCheat2212 = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc antitriche2212 : SAUTÉ, Features.AntiCheat2212 absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FILES="$(cd "$SRC" && ls shared/Config/*.luau) server/Services/AntiCheatService.luau server/Services/UnboxService.luau"
(cd "$SRC" && for f in $FILES; do printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$f"; printf '\n]==========]\n'; done) > "$TMP/sources.luau"

passe() { # passe <nom> <mode on|off> [mutant]
	{
		echo "SOURCES = {} MODE = \"$2\" MUTANT = \"${3:-}\" PARTIES = ${PARTIES:-250} VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		cat "$TMP/sources.luau"
		tr -d '\r' < "$H/faux.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$TMP/run.$1.luau"
	timeout 300 "$LUAU" "$(cygpath -w "$TMP/run.$1.luau")" > "$TMP/$1.log" 2>&1
}
total=0; rates=0
for mode in ${*:-on off mutants}; do
	if [ "$mode" != mutants ]; then
		passe "$mode" "$mode"
		line="$(grep -E '^résumé : [0-9]+ vérification' "$TMP/$mode.log" | tail -1)"
		if [ -z "$line" ]; then tail -20 "$TMP/$mode.log"; echo "  $mode : arrêté avant la fin"; rates=$((rates + 1)); continue; fi
		if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$mode.log"; else grep -E "ÉCHEC" "$TMP/$mode.log" || true; fi
		c="$(echo "$line" | sed -E 's/^résumé : ([0-9]+) .*/\1/')"; f="$(echo "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')"
		echo "  $mode : $c contrôles, $f raté(s)"
		total=$((total + c)); rates=$((rates + f))
	else
		PARTIES=0
		for m in excuse-tout excuse-rien sans-somme sans-fini sans-fenetre sans-poussee sans-suite sans-fige sans-attente depart-libre arret-libre attente-longue attente-mobile; do
			passe "m-$m" on "$m"
			line="$(grep -E '^résumé : [0-9]+ vérification' "$TMP/m-$m.log" | tail -1)"
			f="$(echo "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')"
			total=$((total + 1))
			if [ -n "$line" ] && [ "$f" -gt 0 ]; then
				echo "  mutant $m : attrapé ($f) : $(grep -m1 ÉCHEC "$TMP/m-$m.log" | cut -c1-150)"
			else
				echo "  ÉCHEC mutant $m : pas attrapé"; tail -3 "$TMP/m-$m.log"; rates=$((rates + 1))
			fi
		done
	fi
done
echo "banc antitriche2212 : $total vérification(s), $rates échec(s)"
exit $((rates > 0))
