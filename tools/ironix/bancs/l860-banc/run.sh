#!/usr/bin/env bash
# Banc l860 (L-860, Clément 13/12, accepté par Cantin le 14/12 ; Features.GroupGiftItem / GroupGiftItemDev, avec GroupJoinGift
# et GroupGiftClaim allumés) : vrais GroupGiftService, RewardService, DataService, DisplayService… sur le harnais du banc
# freegift (j2j7, a166, a53 : notes partagées), faux GroupService de ../j2j7-banc/groupstub.luau (Config/Admin.GroupId = 777).
#   on    GroupGiftItem et GroupGiftItemDev allumés : CLAIM d'un membre = Golden Reindeer (Z3_RenneDore) dans l'inventaire,
#         une seule fois (2e CLAIM, reconnexion) ; pas membre : rien ; inventaire plein : rien de perdu ni de noté, CLAIM
#         encore possible ensuite ; aucune chance ×2 ; textes de la page (RewardLabel, repli) ; une chance prise avant
#         continue ;
#   off   les deux coupés : ×2 LUCK pendant 30 min comme avant, aucun objet, textes d'avant.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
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
export NOTES
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc l860 (cadeau du groupe : Golden Reindeer au CLAIM)"
if ! grep -q "GroupGiftItem = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.GroupGiftItem : 0 vérification(s), 0 échec(s)"
	exit 0
fi
J="$ME/../j2j7-banc"
H="$NOTES/a166-banc"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total_checks=0
total_fails=0
for SCEN in on avantp3 off; do
	TMP="$(mktemp -d)"
	SRC="$ROOT/src"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
	fi
	OUT="$TMP/run.luau"
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$J/groupstub.luau"
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim) = false,/\1\2 = true,/" "$OUT"
	if [ "$SCEN" != "off" ]; then V=true; else V=false; fi
	# 23/12 : le refus d'un non-membre gardé 10 s (GroupGiftClaimCache, audit 13/12) est coupé : ce banc fait entrer le joueur dans le groupe
	# aussitôt après (allumé : freegift, passe « cache »). LuckP3 (Cantin 18/12 : le cadeau ne donne plus aucune chance) : allumé dans « on »,
	# coupé dans « avantp3 » et « off ».
	CUT="GroupGiftClaimCache"; [ "$SCEN" = "on" ] || CUT="$CUT LuckP3"
	for x in $CUT; do
		sed -i -E "s/^(\t)($x|${x}Dev) = true,/\1\2 = false,/" "$OUT"
		if [ "$(grep -cE "^	($x|${x}Dev) = false," "$OUT")" != "2" ]; then echo "  l860-$SCEN : $x pas coupé"; total_fails=$((total_fails + 1)); fi
	done
	sed -i -E "s/^(\t)(GroupGiftItem|GroupGiftItemDev) = (true|false),/\1\2 = $V,/" "$OUT"
	if [ "$(grep -cE "^	(GroupGiftItem|GroupGiftItemDev) = $V," "$OUT")" != "2" ]; then echo "  l860-$SCEN : interrupteurs pas posés"; total_fails=$((total_fails + 1)); rm -rf "$TMP"; continue; fi
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub,/" -e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  l860-$SCEN : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  l860-$SCEN : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
