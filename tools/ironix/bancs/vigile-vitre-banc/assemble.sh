#!/usr/bin/env bash
# Banc vigile-vitre (Cantin 17/12 tard) : copie de vol-simple-banc/assemble.sh (L-933), elle-même copie de l806-banc/assemble.sh, elle-même copie de vigile0812-banc/assemble.sh (notes des bancs : harnais du déplacement des vigiles,
# vrai GuardService, Guard/DayAlert, Inspect, PatrolSmooth, Nav, Notice, Readable, StoreRun), avec prevol.luau après
# pre0812.luau et rangevol.luau après range0812.luau (Guard/GlassMark rangé avant le require de GuardService, BB_GuardSuspicious).
#   NOTES=<notes des bancs> bash assemble.sh <src> <tests> <scénario>
set -u
SRC="$1"
TESTS="$2"
NAME="${3:-course}"
HERE="$(cd "$(dirname "$0")" && pwd)"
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
cat "$A249/pre249.luau" "$A250/pre250.luau" "$A252/pre252.luau" "$ME/pre518.luau" "$ME0/pre0812.luau" "$HERE/../vol-simple-banc/prevol.luau" "$HERE/previtre.luau" "$X/setup.luau" "$A168/commun.luau" "$A173/commun173.luau" "$A252/range252.luau" "$ME/range518.luau" "$NOTES/l602-banc/range602.luau" "$NOTES/rondefluide-banc/rangefluide.luau" "$NAV/rangenav.luau" "$ME0/range0812.luau" "$HERE/../vol-simple-banc/rangevol.luau"
awk '/^if A193_SCENARIO == "hold" then/ { exit } { print }' "$H/tests.luau"
awk '/^if S249 == "spring" or S249 == "springoff" then/ { exit } { print }' "$A249/tests.a249.luau"
cat "$TESTS"
