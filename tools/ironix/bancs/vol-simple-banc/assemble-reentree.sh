#!/usr/bin/env bash
# Banc vol-simple, point 5 (Cantin 16/12, StoreReentryFree) : copie de vitrepnj-banc/assemble.sh (même harnais, même
# vitrepnj-banc/pre.luau : NpcWindowRegen allumé), plus prereentree.luau (StoreReentryFree du scénario).
# vitrepnj (14/12) : copie de a599-banc/assemble.sh (harnais d a193/a249/a252/a518/a599, vrais StoreHeistService,
# WindowService, GuardService et Guard/ShutterPass) ; en plus : pre.luau (interrupteurs du scénario) avant setup.luau, et le
# faux PhysicsService d a599 (range599.luau) après.
#   bash assemble.sh <src> <tests> <scénario> <dossier des notes de bancs>
set -u
SRC="$1"
TESTS="$2"
NAME="$3"
NOTES="$4"
ME="$(cd "$(dirname "$0")" && pwd)"
A599="$NOTES/a599-banc"
A518="$NOTES/a518-banc"
A252="$NOTES/a252-banc"
A249="$NOTES/a249-banc"
A250="$NOTES/a250-banc"
H="$NOTES/a193-banc"
A168="$NOTES/a168-banc"
B146="$NOTES/a146-banc"
A173="$NOTES/a174-banc/autres-bancs/a173"
X="$B146/autres-bancs/a36"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/PlotService.luau server/Services/ReturnBaseService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau server/Services/Guard server/Services/PvPChaseFeelService.luau client/Controllers/CatchScene"
if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
awk '/^\t\t\tif PATH_FAILS then$/ { print "\t\t\tif PATH_VIA250 then"; print "\t\t\t\tp.Status = \"Enum.PathStatus.Success\""; print "\t\t\t\tp._wps = PATH_VIA250(a, b)"; print "\t\t\t\treturn"; print "\t\t\tend" } { print }' "$X/stubs.luau"
cat "$B146/overlap-ajout.luau" "$X/ext29.luau" "$X/ext36.luau"
(cd "$SRC" && find $FILES 2>/dev/null -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
cat "$NOTES/a134-banc/levier-force.luau" "$NOTES/a134-banc/coups-en-rafale.luau" "$NOTES/a103-banc/ancien-deroule.luau"
echo "A193_SCENARIO = \"$NAME\""
cat "$A249/pre249.luau" "$A250/pre250.luau" "$A252/pre252.luau" "$A518/pre518.luau" "$A599/pre599.luau"
tr -d '\r' < "$ME/../vitrepnj-banc/pre.luau"
tr -d '\r' < "$ME/prereentree.luau"
cat "$X/setup.luau" "$A168/commun.luau" "$A173/commun173.luau" "$A252/range252.luau" "$A518/range518.luau" "$A599/range599.luau"
awk '/^if A193_SCENARIO == "hold" then/ { exit } { print }' "$H/tests.luau"
awk '/^if S249 == "spring" or S249 == "springoff" then/ { exit } { print }' "$A249/tests.a249.luau"
tr -d '\r' < "$TESTS"
