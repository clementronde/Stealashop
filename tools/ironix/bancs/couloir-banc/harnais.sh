#!/usr/bin/env bash
# couloir : harnais du banc a426 (a426-banc/autres-bancs/a36z : stubs, ext29, ext36, setup ; mêmes vrais services que le
# banc storespeed), plus Guard/StoreSpeed et Guard/Switch, avec les scénarios d'ici : pre.<nom>.luau puis tests.couloir.luau.
# Chaque scénario dans son propre luau.
#   bash harnais.sh <racine du dépôt>   scénarios : COULOIR_SCENARIOS (défaut « couloir couloiroff »)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
B="$NOTES_BANCS"
Z="$B/a426-banc/autres-bancs/a36z"
ROOT="${1:-/c/StealAShop}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${COULOIR_SCENARIOS:-couloir couloiroff}"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/Guard/StoreSpeed.luau server/Services/Guard/Switch.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau"

sources() {
	(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$Z/stubs.luau" "$Z/ext29.luau" "$Z/ext36.luau"
		sources
		if [ -f "$B/a147-banc/retour-base-actif.luau" ]; then cat "$B/a147-banc/retour-base-actif.luau"; fi
		cat "$B/a134-banc/levier-force.luau"
		cat "$B/a134-banc/coups-en-rafale.luau"
		cat "$B/a103-banc/ancien-deroule.luau"
		cat "$H/pre.$name.luau"
		cat "$Z/setup.luau"
		cat "$H/tests.couloir.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^    " || true
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc couloir (joueurs) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
