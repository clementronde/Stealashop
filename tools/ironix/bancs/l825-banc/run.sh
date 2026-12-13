#!/usr/bin/env bash
# Banc l825 (13/12, Clément 12/12 : « dès qu'on entre dans la zone au sol autour du tapis, on court » ; Features.TreadmillZoneEnter /
# TreadmillZoneEnterDev, Shared/TrainingZone.zoneEnter). Faux Roblox d'a65 (serveur) et d'a115 (client), lus dans les notes
# partagées ; vrais TrainingService, TrainingController, Shared/TrainingZone, Config/Training, MachineVariantService. Un faux
# Shared/LiveFeatures (On lit la table FLAGS) est inséré dans le harnais, comme le vrai le serait dans le jeu.
# Passes : on (allumé, TreadmillLock coupé), onlock (allumé et TreadmillLock allumé : la UseZone prend le pas sur le cercle),
# off (coupé : attentes d'a454, entrée par l'avant ou par un coin refusée), offlock (coupé, cercle d'L-608 comme avant).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : écrit aussi les lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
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
LABEL="banc l825 (tapis : entrer dans la UseZone fait monter)"
if ! grep -q "TreadmillZoneEnter = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.TreadmillZoneEnter : 0 vérification(s), 0 échec(s)"
	exit 0
fi
HARNESS="$NOTES/a134-banc/autres-bancs/a65/harness.luau"
EXT="$NOTES/a134-banc/autres-bancs/a115/ext.luau"
FILES="server/Services/TrainingService.luau shared/TrainingZone.luau server/Services/MachineVariantService.luau shared/Config/Training.luau shared/Config/Upgrades.luau shared/Config/DeepFreeze.luau shared/Net/RateLimiter.luau client/Controllers/TrainingController.luau"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for PASS in on onlock off offlock; do
	case "$PASS" in
		on) FLAGS='{ TreadmillZoneEnter = true, TreadmillLock = false }' ;;
		onlock) FLAGS='{ TreadmillZoneEnter = true, TreadmillLock = true }' ;;
		off) FLAGS='{ TreadmillZoneEnter = false, TreadmillLock = false }' ;;
		offlock) FLAGS='{ TreadmillZoneEnter = false, TreadmillLock = true }' ;;
	esac
	OUT="$TMP/l825.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MODE = \"nouveau\""
		echo "PASS = \"$PASS\""
		echo "FLAGS = $FLAGS"
		echo "SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$HARNESS" | sed 's/^module("TrainingZone", shared, "shared\/TrainingZone.luau")$/module("LiveFeatures", shared, nil, { On = function(name) return FLAGS[name] == true end })\n&/'
		tr -d '\r' < "$EXT"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if ! grep -q '^module("LiveFeatures"' "$OUT"; then echo "  $PASS : faux LiveFeatures pas inséré (harnais changé ?)"; failed=$((failed + 1)); continue; fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc l825 .*: [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out" | sed "s/^/[$PASS] /"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.*: ([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
