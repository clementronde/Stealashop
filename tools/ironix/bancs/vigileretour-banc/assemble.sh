#!/usr/bin/env bash
# Banc vigileretour (Cantin 18/12, GuardSafeReturnFade) : copie de gracefilm-banc/assemble.sh, elle-même copie de zonelight-banc/assemble.sh (harnais du banc vigile0812 : vrai
# GuardService, ronde, alerte, braquage sous surveillance, inspection, cône du serveur = cône vu), avec preretour.luau à la
# place de prevol.luau, rangevol.luau gardé (Guard/GlassMark, Guard/ClientView rangés comme ailleurs) et le 1er magasin du
# harnais toujours en zone 1, le 2e dans la zone ZONE_B (1 par défaut ; 3 pour le scénario zone3).
#   NOTES=<notes des bancs> bash assemble.sh <src> <tests> <scénario>
set -u
SRC="$1"
TESTS="$2"
NAME="${3:-zone1}"
HERE="$(cd "$(dirname "$0")" && pwd)"
VOL="$HERE/../vol-simple-banc"
NOTES="${NOTES:-${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}}"
ME0="$NOTES/vigile0812-banc"
NAV="$NOTES/nav-banc"
ME="$NOTES/a518-banc"
A252="$NOTES/a252-banc"
A249="$NOTES/a249-banc"
A250="$NOTES/a250-banc"
H="$NOTES/a193-banc"
A168="$NOTES/a168-banc"
B146="$NOTES/a146-banc"
A173="$NOTES/a174-banc/autres-bancs/a173"
X="$B146/autres-bancs/a36"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/PlotService.luau server/Services/ReturnBaseService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau server/Services/Guard client/Controllers/CatchScene client/Controllers/GuardLightConeController.luau client/Controllers/GuardNoticeCourseController.luau client/Controllers/WitnessController.luau"
if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
awk '/^\t\t\tif PATH_FAILS then$/ { print "\t\t\tif PATH_VIA250 then"; print "\t\t\t\tp.Status = \"Enum.PathStatus.Success\""; print "\t\t\t\tp._wps = PATH_VIA250(a, b)"; print "\t\t\t\treturn"; print "\t\t\tend" } { print }' "$X/stubs.luau"
cat "$B146/overlap-ajout.luau" "$X/ext29.luau" "$X/ext36.luau"
(cd "$SRC" && find $FILES 2>/dev/null -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
cat "$H/../a134-banc/levier-force.luau" "$H/../a134-banc/coups-en-rafale.luau" "$H/../a103-banc/ancien-deroule.luau"
echo "A193_SCENARIO = \"$NAME\""
cat "$A249/pre249.luau" "$A250/pre250.luau" "$A252/pre252.luau" "$ME/pre518.luau" "$ME0/pre0812.luau" "$HERE/preretour.luau"
# Le 2e magasin du harnais dans la zone ZONE_B (posée par preretour.luau), le reste de setup.luau tel quel.
sed 's/^STORE_B = buildStore("STORE_Z1_Kiosque", 1, 65, -1)/STORE_B = buildStore("STORE_Z1_Kiosque", ZONE_B or 1, 65, -1)/' "$X/setup.luau"
cat "$A168/commun.luau" "$A173/commun173.luau" "$A252/range252.luau" "$ME/range518.luau" "$NOTES/l602-banc/range602.luau" "$NOTES/rondefluide-banc/rangefluide.luau" "$NAV/rangenav.luau" "$ME0/range0812.luau" "$VOL/rangevol.luau" "$HERE/rangeretour.luau"
awk '/^if A193_SCENARIO == "hold" then/ { exit } { print }' "$H/tests.luau"
awk '/^if S249 == "spring" or S249 == "springoff" then/ { exit } { print }' "$A249/tests.a249.luau"
cat "$TESTS"
