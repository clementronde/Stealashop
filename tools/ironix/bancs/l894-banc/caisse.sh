#!/usr/bin/env bash
# Banc l894 (caisse.sh <racine> <on|off>, ou <racine> scene : Reveal/Chest joué image par image, tests-scene.luau).
# Partie caisse (Cantin 14/12, Features.CrateEachReveal / CrateEachRevealDev) : un lot ×3 et un lot ×10 de la
# caisse exclusive jouent 3 et 10 ouvertures complètes l'une après l'autre (RevealStarted, RevealDone, la suivante), un
# objet chacune dans l'ordre du don, sans message « you got » ; coupé : une ouverture (la plus rare) et les messages des
# autres, comme avant. Vrai MonetizationService sur le harnais de robuxcrate-banc (faux Roblox d'a53, setup51, setup53,
# setup266, faux PolicyService d'a584) ; RobuxCrate posé à true, Ids de banc 8301 à 8303.
#   bash caisse.sh <racine du dépôt> <on|off>      VERBOSE=1 : sortie complète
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
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
PASS="${2:-on}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
sources() {
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
FILES="shared client/Controllers/Reveal/Chest.luau client/Controllers/Reveal/ChestPlan.luau server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
COPY="$TMP/src"
cp -r "$SRC" "$COPY"
M="$COPY/shared/Config/Monetization.luau"
F="$COPY/shared/Config/Features.luau"
TESTS="$ME/tests-caisse.luau"
if [ "$PASS" = "scene" ]; then TESTS="$ME/tests-scene.luau"; fi
if [ "$PASS" = "on" ]; then V=true; else V=false; fi
perl -pi -e "s/^(\\t)RobuxCrate = (true|false),/\${1}RobuxCrate = true,/; s/^(\\t)RobuxCrateDev = (true|false),/\${1}RobuxCrateDev = false,/; s/^(\\t)CrateEachReveal = (true|false),/\${1}CrateEachReveal = $V,/; s/^(\\t)CrateEachRevealDev = (true|false),/\${1}CrateEachRevealDev = false,/" "$F"
perl -pi -e 's/(\{ Count = 1, Price = \d+, Id = )\d+ \}/${1}8301 }/; s/(\{ Count = 3, Price = \d+, Id = )\d+ \}/${1}8302 }/; s/(\{ Count = 10, Price = \d+, Id = )\d+ \}/${1}8303 }/' "$M"
if ! grep -q "^	CrateEachReveal = $V," "$F"; then echo "  caisse-$PASS : CrateEachReveal absent ou pas posé : 0 vérification(s), 1 échec(s)"; exit 1; fi
OUT="$TMP/caisse.luau"
{
	printf -- '--!nocheck\nCE_PASS = "%s"\n' "$PASS"
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	cat "$P584/pre.luau"
	cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
	sources "$COPY" "$FILES"
	cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
	tr -d '\r' < "$TESTS"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "  caisse-$PASS : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -40 || true; fi
echo "  caisse-$PASS : $line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))
