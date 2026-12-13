#!/usr/bin/env bash
# Banc invisible, partie vigiles (L-832) : celui de L-602 (l602-banc/assemble.sh des notes : harnais d'a518, a252, a250, a249,
# a193), plus range.invisible.luau (Guard/Sleep, Guard/Invisible et InvisibleService rangés avant le démarrage).
#   bash assemble.sh <notes> <src> <tests> <scénario>
set -u
NOTES="$1"
SRC="$2"
TESTS="$3"
NAME="${4:-garde}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ME0="$NOTES/l602-banc"
ME="$NOTES/a518-banc"
A252="$NOTES/a252-banc"
A249="$NOTES/a249-banc"
A250="$NOTES/a250-banc"
H="$NOTES/a193-banc"
A168="$NOTES/a168-banc"
B146="$NOTES/a146-banc"
A173="$NOTES/a174-banc/autres-bancs/a173"
X="$B146/autres-bancs/a36"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/PlotService.luau server/Services/ReturnBaseService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau server/Services/Guard server/Services/InvisibleService.luau client/Controllers/CatchScene"
if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
awk '/^\t\t\tif PATH_FAILS then$/ { print "\t\t\tif PATH_VIA250 then"; print "\t\t\t\tp.Status = \"Enum.PathStatus.Success\""; print "\t\t\t\tp._wps = PATH_VIA250(a, b)"; print "\t\t\t\treturn"; print "\t\t\tend" } { print }' "$X/stubs.luau"
cat "$B146/overlap-ajout.luau" "$X/ext29.luau" "$X/ext36.luau"
(cd "$SRC" && find $FILES 2>/dev/null -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
cat "$H/../a134-banc/levier-force.luau" "$H/../a134-banc/coups-en-rafale.luau" "$H/../a103-banc/ancien-deroule.luau"
echo "A193_SCENARIO = \"$NAME\""
cat "$A249/pre249.luau" "$A250/pre250.luau" "$A252/pre252.luau" "$ME/pre518.luau" "$ME0/pre602.luau" "$X/setup.luau" "$A168/commun.luau" "$A173/commun173.luau" "$A252/range252.luau" "$ME/range518.luau" "$ME0/range602.luau"
tr -d '\r' < "$HERE/range.invisible.luau"
awk '/^if A193_SCENARIO == "hold" then/ { exit } { print }' "$H/tests.luau"
awk '/^if S249 == "spring" or S249 == "springoff" then/ { exit } { print }' "$A249/tests.a249.luau"
tr -d '\r' < "$TESTS"
