#!/usr/bin/env bash
# Banc rewards1612 (Cantin 16/12 ~23 h 45 : « le sledgehammer en rewards, le texte il est en noir ») : vrais RewardService et
# RewardsController sur le harnais d'a53 et a166 (notes partagées), comme rewardsready. Interrupteur RewardsTextShadow /
# RewardsTextShadowDev : passes on (allumés) et off (coupés : comme avant, le symptôme est vérifié présent). Base des deux passes :
# calendrier du DEV (RewardsV2, DailyJ2J7, RewardsRealGain, RewardCashSpeed, DailyDragonEgg) et Free Gift (GroupJoinGift,
# GroupGiftClaim) et temps de jeu v23 (Playtime7, PlaytimeFixedItem, PlaytimePolish, RewardsCardsV23) allumés. Attentes en littéraux (tests.luau). Sur une base sans l'interrupteur, la passe on rougit (le symptôme).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; SCENS="on" : une passe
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
LABEL="banc rewards1612 (ombres des textes de UI_Rewards, Free Gift neutre au chargement)"
H="$NOTES/a166-banc"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
SWITCHES="RewardsTextShadow|RewardsTextShadowDev"
total_checks=0
total_fails=0
for SCEN in ${SCENS:-on off}; do
	TMP="$(mktemp -d)"
	SRC="$ROOT/src"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
	fi
	OUT="$TMP/run.luau"
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|DailyJ2J7Dev|RewardsV2|RewardsV2Dev|RewardsRealGain|RewardsRealGainDev|RewardCashSpeed|RewardCashSpeedDev|DailyDragonEgg|DailyDragonEggDev|GroupJoinGift|GroupJoinGiftDev|GroupGiftClaim|GroupGiftClaimDev|HeistZoneReference|Playtime7|PlaytimeFixedItem|PlaytimePolish|RewardsCardsV23|RewardsCardsV23Dev) = (true|false),/\1\2 = true,/" "$OUT"
	if [ "$SCEN" = "on" ]; then V=true; else V=false; fi
	sed -i -E "s/^(\t)($SWITCHES) = (true|false),/\1\2 = $V,/" "$OUT"
	if [ "$(grep -cE "^	($SWITCHES) = $V," "$OUT")" != "2" ]; then echo "  rewards1612-$SCEN : interrupteurs pas posés (base sans RewardsTextShadow ?)"; total_fails=$((total_fails + 1)); fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  rewards1612-$SCEN : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  rewards1612-$SCEN : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
