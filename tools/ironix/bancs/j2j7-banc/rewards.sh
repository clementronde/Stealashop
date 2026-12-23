#!/usr/bin/env bash
# Banc j2j7 (L-738), partie RewardService, UnboxService et RewardsController (harnais du banc a598 : vrais RewardService,
# UnboxService, DataService, DisplayService… sur le faux Roblox d a150-banc/autres-bancs/a53-banc et a166-banc).
# Interrupteurs posés par sed sur le fichier assemblé seulement, selon le scénario :
#   on    DailyJ2J7, RewardsV2, HeistZoneReference = true (et ceux d a467-bancs/allume.sh)
#   v1    DailyJ2J7, HeistZoneReference = true
#   off   RewardsV2, HeistZoneReference = true
#   prod  tels quels (X = false en PROD, XDev ignorés : ProductIds.IsDev est faux dans ce faux Roblox)
#   group     (11/12) on + GroupJoinGift + DailyJ2OGTitle, tests-group.luau : cadeau du groupe (vrai GroupGiftService, faux
#             GroupService de groupstub.luau, Config/Admin.GroupId = 777) et titre OG au jour 2 ;
#   groupoff  (11/12) on sans GroupJoinGift ni DailyJ2OGTitle, tests-group.luau : rien de lu, rien de donné, J2 sans OG.
#   bash rewards.sh <racine du dépôt> <scénario>      NOTES=<dossier des notes partagées> (posé par run.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
N="${NOTES:?NOTES : dossier des notes partagées (run.sh le pose)}"
H="$N/a166-banc"
B="$N/a150-banc/autres-bancs/a53-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SCEN="${2:-on}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
	cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
fi
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
OUT="$TMP/run.luau"
TESTS="tests.luau"
case "$SCEN" in group|groupoff) TESTS="tests-group.luau" ;; esac
{
	echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	if [ -f "$SRC/server/Services/GroupGiftService.luau" ]; then cat "$ME/groupstub.luau"; fi
	cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau" "$ME/$TESTS"
} > "$OUT"
sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
case "$SCEN" in
	on) sed -i -E 's/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference) = false,/\1\2 = true,/' "$OUT" ;;
	v1) sed -i -E 's/^(\t)(DailyJ2J7|HeistZoneReference) = false,/\1\2 = true,/' "$OUT" ;;
	off) sed -i -E 's/^(\t)(RewardsV2|HeistZoneReference) = false,/\1\2 = true,/' "$OUT" ;;
	group) sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|DailyJ2OGTitle) = false,/\1\2 = true,/" "$OUT" ;;
	groupoff) sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference) = false,/\1\2 = true,/" "$OUT" ;;
esac
# 12/12 (Features.GroupGiftClaim, copie d avant : rewards.sh.avant-1212f) : ces scénarios vérifient le don automatique d avant,
# celui qu on retrouve GroupGiftClaim coupé ; le Free Gift par CLAIM a son banc (tools/ironix/bancs/freegift-banc).
sed -i -E "s/^(\t)GroupGiftClaim = true,/\1GroupGiftClaim = false,/" "$OUT"
# 23/12 : ce banc garde les règles du 10/12, sur une copie où les décisions postérieures sont coupées (X et XDev) : DailyDragonEgg (L-904,
# Clément 14/12 : J7 = Dragon Egg ; allumé : bancs l884, a598, recompenses1412), RewardCashSpeed et RewardsRealGain (textes des jours d'argent, L-904 et L-549 ; allumés : recompenses1412)
# et VIPPass, PaidEffectKept (L-804 et Cantin 13/12 : la réponse de Roblox remet aussi les titres, un Republish de plus à l'arrivée ; allumé : l804).
for x in DailyDragonEgg RewardCashSpeed RewardsRealGain VIPPass PaidEffectKept; do
	sed -i -E "s/^(\t)($x|${x}Dev) = true,/\1\2 = false,/" "$OUT"
	[ "$(grep -cE "^	($x|${x}Dev) = false," "$OUT")" = "2" ] || { echo "  $x pas coupé"; echo "  rewards-$SCEN : 0 contrôles, 1 raté(s)"; exit 1; }
done
# 11/12 : faux GroupService dans les services du faux Roblox (groupstub.luau) et groupe du studio fixé (Config/Admin.GroupId).
sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub,/" -e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  rewards-$SCEN : 0 contrôles, 1 raté(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  rewards-$SCEN : $c contrôles, $f raté(s)"
exit $((f > 0))
