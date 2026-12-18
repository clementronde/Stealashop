#!/usr/bin/env bash
# Banc nuitnettoie (Cantin 18/12, Features.NightClearsCorridor / …Dev : la nuit vide le couloir des objets abandonnés) :
# harnais du banc a426 (a426-banc/autres-bancs/a36z : stubs, ext29, ext36, setup ; vrais NightCycleService, CarryService,
# StoreHeistService, GuardService, PlotService, AntiCheatService…), comme le banc nuitmaison.
# Scénarios (chacun dans son luau) : on (fichier tel quel), off (NightClearsCorridor et …Dev coupés : comme avant),
# noteleport (nettoyage allumé, NightTeleportHome coupé : un porteur reste dans le couloir et garde son objet).
# « SAUTÉ » sur un arbre sans Features.NightClearsCorridor.
#   bash run.sh [racine du dépôt]   VERBOSE=1 : tout ; NOTES_BANCS=<dossier des notes de bancs> pour forcer
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ -z "${NOTES_BANCS:-}" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && NOTES_BANCS="$d"
	done
fi
B="$NOTES_BANCS"
Z="$B/a426-banc/autres-bancs/a36z"
if ! grep -q "NightClearsCorridor = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc nuitnettoie : SAUTÉ, Features.NightClearsCorridor absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
SCENARIOS="${NUITNETTOIE_SCENARIOS:-on off noteleport}"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau"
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
		tr -d '\r' < "$H/pre.$name.luau"
		cat "$Z/setup.luau"
		tr -d '\r' < "$H/tests.luau"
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
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc nuitnettoie : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
