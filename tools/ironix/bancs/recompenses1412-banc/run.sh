#!/usr/bin/env bash
# Banc recompenses1412 (L-904, Clément 14/12 : Daily v22 et temps de jeu v23 validés) : vrais RewardService, StatsService,
# MonetizationService, DataService, DisplayService, RewardsController et UI/UiAttrFx sur le harnais d'a53 et a166 (notes
# partagées), comme les bancs l860 et playtime7. Quatre interrupteurs, chacun X et XDev :
#   RewardCashSpeed   chaque argent du calendrier et du temps de jeu donne aussi autant de minutes de tapis en Vitesse ;
#   DailyDragonEgg    le 7e jour donne Dragon Egg (Z5_OeufDeDragon), une seule fois par réclamation ;
#   UiTwinkle         UIAnim = "Twinkle" fait scintiller l'étoile (UiAttrFx) ;
#   RewardsCardsV23   contour Today_DayN, contour Today_Preview_<i>, « READY! », case touchée = réclamée, RewardValue.
# Passes : on (les 8 allumés), off (les 8 coupés : comme avant). Base des deux passes : DailyJ2J7, Playtime7,
# PlaytimeFixedItem et HeistZoneReference allumés. Attentes en littéraux (tests.luau).
# Passes jour2 et jour2coupe (26/12, L-1063 ; tests.jour2.luau, après la mise en place de tests.luau) : les 8 allumés, et
# DailyDay2Item (Ninja Sushi au 2e jour) allumé puis coupé ; coupé aussi dans on et off.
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
LABEL="banc recompenses1412 (L-904 : vitesse avec l'argent, Dragon Egg au jour 7, étoiles, cases v23)"
if ! grep -q "RewardCashSpeed = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.RewardCashSpeed : 0 vérification(s), 0 échec(s)"
	exit 0
fi
H="$NOTES/a166-banc"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
SWITCHES="RewardCashSpeed|RewardCashSpeedDev|DailyDragonEgg|DailyDragonEggDev|UiTwinkle|UiTwinkleDev|RewardsCardsV23|RewardsCardsV23Dev"
total_checks=0
total_fails=0
for SCEN in on off jour2 jour2coupe; do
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
		case "$SCEN" in
			jour2*) tr -d '\r' < "$ME/tests.luau" | sed '/^section(`config (passe/,$d'; tr -d '\r' < "$ME/tests.jour2.luau" ;;
			*) tr -d '\r' < "$ME/tests.luau" ;;
		esac
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|Playtime7|PlaytimeFixedItem|HeistZoneReference) = false,/\1\2 = true,/" "$OUT"
	if [ "$SCEN" = "off" ]; then V=false; else V=true; fi
	sed -i -E "s/^(\t)($SWITCHES) = (true|false),/\1\2 = $V,/" "$OUT"
	if [ "$(grep -cE "^	($SWITCHES) = $V," "$OUT")" != "8" ]; then echo "  recompenses1412-$SCEN : interrupteurs pas posés"; total_fails=$((total_fails + 1)); rm -rf "$TMP"; continue; fi
	if [ "$SCEN" = "jour2" ]; then V2=true; else V2=false; fi
	sed -i -E "s/^(\t)(DailyDay2Item|DailyDay2ItemDev) = (true|false),/\1\2 = $V2,/" "$OUT"
	if [ "$(grep -cE "^	(DailyDay2Item|DailyDay2ItemDev) = $V2," "$OUT")" != "2" ]; then echo "  recompenses1412-$SCEN : DailyDay2Item pas posé"; total_fails=$((total_fails + 1)); rm -rf "$TMP"; continue; fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  recompenses1412-$SCEN : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  recompenses1412-$SCEN : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
