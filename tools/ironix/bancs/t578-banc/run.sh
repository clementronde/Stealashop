#!/usr/bin/env bash
# Banc t578 (16/12, agent de test, fiche T-578 ; Features.LeaderboardHideDevs) : les comptes des développeurs ne sont ni
# écrits, ni lus, ni montrés (classement de tout temps, de la semaine, statue du n° 1). Vrais LeaderboardService et
# WeeklyLeaderboardService sur le faux Roblox d'a53, assemblés comme le banc l6record (faux DataStoreService de
# l6record-banc/pre.luau). Passes : on (fichier tel quel) et off (LeaderboardHideDevs = false : ils réapparaissent).
# PAS inscrit au lanceur (à faire par le chef s'il le garde) :  "t578:$REPO/tools/ironix/bancs/t578-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc t578 (développeurs cachés des classements et des statues)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
L6="$ROOT/tools/ironix/bancs/l6record-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() {
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() {
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/LeaderboardService.luau server/Services/WeeklyLeaderboardService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)LeaderboardHideDevs = true,/${1}LeaderboardHideDevs = false,/' "$F"
		if ! grep -q "^	LeaderboardHideDevs = false," "$F"; then echo "  off : interrupteur pas coupé"; failed=$((failed + 1)); continue; fi
	elif ! grep -q "^	LeaderboardHideDevs = true," "$F"; then
		echo "  on : LeaderboardHideDevs n'est pas à true dans le fichier"; failed=$((failed + 1)); continue
	fi
	OUT="$TMP/t578.$PASS.luau"
	{
		printf -- '--!nocheck\nT578_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau" "$L6/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY, DataStoreService = FAKE_DSS,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if ! grep -q "DataStoreService = FAKE_DSS," "$OUT"; then echo "  $PASS : faux DataStoreService pas branché"; failed=$((failed + 1)); continue; fi
	run "$PASS" "$OUT"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
