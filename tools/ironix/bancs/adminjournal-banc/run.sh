#!/usr/bin/env bash
# Banc adminjournal (13/12, audit X1, K4, X3 ; Features.AdminDenyLogThrottle, AdminFeatureLog, AdminAllowedExact) : journal admin (AdminLog_v1) saturé par un non-admin, trace de /feature, liste blanche de PROD sans exception par section.
# Vrai AdminService et LiveFeaturesService (LiveFeatures bouché), configs réelles, faux Roblox et bouchons du banc a98 (harness.luau,
# lu sur place), faux DataStoreService, faux os.clock (le temps du banc). Usage : bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc adminjournal"
HARNESS="$H/../notes/a98-banc/harness.luau"
FILES="shared/ItemWeight.luau server/Services/AdminService.luau server/Services/LiveFeaturesService.luau shared/Config/LiveFeatures.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
	FILES="$FILES shared/Config/$m.luau"
done
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	tr -d '\r' < "$HARNESS"
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
echo "$line"
printf '%s' "$line" | grep -qE " 0 échec"
