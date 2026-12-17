#!/usr/bin/env bash
# Banc giftzone (Cantin 13/12, décision n° 1 de l'audit ; Features.GiftZoneFromHeist / GiftZoneFromHeistDev) : la roue et les
# quêtes (Prize/Grant, lots ZoneBox et Box) et les codes « Item » (CodeService) prennent la zone de leurs cadeaux d'après la
# plus haute zone braquée (BestHeistZone), comme RewardService (HeistZoneReference), et plus d'après la meilleure zone des
# objets possédés. Reproduction d'origine : agents/audit-1312/repro-recompenses (rapport recompenses-rapport.md, P1).
# Harnais du banc a266 (notes partagées : a150-banc/autres-bancs/a53-banc, a266-banc/setup266.luau) : vrais QuestService,
# WheelService, Prize/Grant, RewardService, CodeService (+ Code/GiftCodes, codes de test ajoutés par pre.luau),
# UnboxService, DataService… Interrupteurs posés par sed sur le fichier assemblé seulement (après sortie-lot1-banc/coupe.sh) :
# DailyJ2J7, RewardsV2, ZoneBoxEverywhere, Quests, Wheel = true dans tous les scénarios (valeurs PROD), puis :
#   on       GiftZoneFromHeist et HeistZoneReference = true : zone de référence = BestHeistZone ;
#   off      HeistZoneReference = true, GiftZoneFromHeist ET GiftZoneFromHeistDev = false : exactement comme avant
#            (meilleure zone des objets, cadeaux compris) ;
#   sansref  GiftZoneFromHeist = true, HeistZoneReference coupé : comme RewardService, la meilleure zone des objets.
# Attentes en littéraux (tests.luau). Sur un arbre sans l'interrupteur, « on » rougit sur le défaut (aucun saut exprès).
# 15/12 (audit du 15/12, Features.GiftZoneVanWeekly de Cantin le 14/12) : tests.vanweekly.luau, même passes (on : aussi
# GiftZoneVanWeekly ; off : GiftZoneVanWeekly et sa variante Dev coupés ; sansref : GiftZoneVanWeekly allumé) : la vraie
# fonction bestZone d'ArmoredVanService et de WeeklyLeaderboardService, extraite de leur source, avec les vrais Config/Items,
# Config/Zones, LiveFeatures, ZoneBoxOdds et règles des colis ; appels des chemins de don comptés. Rouge sur 0d0d292f^.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète      NOTES=<dossier des notes partagées> : forcer
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
export NOTES
if [ -z "${SORTIE_LOT1_COUPE:-}" ] && [ -f "$NOTES/sortie-lot1-banc/coupe.sh" ]; then
	exec bash "$NOTES/sortie-lot1-banc/coupe.sh" "$0" "$@"
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc giftzone (zone des cadeaux de la roue, des quêtes, des codes, du fourgon et du classement = plus haute zone braquée)"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
S266="$NOTES/a266-banc/setup266.luau"
LUAU="$HOME/.rokit/bin/luau.exe"
for f in "$B/stubs.luau" "$S266" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
if ! grep -q "GiftZoneFromHeist" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "  (arbre sans Features.GiftZoneFromHeist : le scénario on montre le défaut d'avant le correctif)"
fi
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/CodeService.luau server/Services/Code server/Services/RewardService.luau server/Services/ArmoredVanService.luau server/Services/WeeklyLeaderboardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"

pass() {
	local scen="$1" tmp src out res line c f
	tmp="$(mktemp -d)"
	src="$ROOT/src"
	if grep -q "ShelfOpen = true" "$src/shared/Config/Features.luau"; then
		cp -r "$src" "$tmp/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$tmp/src/shared/Config/Features.luau"; src="$tmp/src"
	fi
	out="$tmp/run.luau"
	{
		echo "SCENARIO = \"$scen\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$src" && find $FILES -name '*.luau' | sort) | awk -v root="$src" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$H/pre.luau" "$B/setup51.luau" "$B/setup53.luau" "$S266" "$H/setup.luau" "$H/tests.vanweekly.luau" "$H/tests.luau"
	} > "$out"
	sed -i -E 's/^(\t)(DailyJ2J7|RewardsV2|ZoneBoxEverywhere|Quests|Wheel) = false,/\1\2 = true,/' "$out"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : DailyDragonEgg (L-904, postérieur : J7 = Dragon Egg,
	# objet fixe ; bancs recompenses1412 et rewards1612) est allumé partout ; ce banc suit la zone du J7 Légendaire de L-738
	# (DailyJ2J7), sur une copie où DailyDragonEgg et DailyDragonEggDev sont remis à false.
	sed -i -E 's/^(\t)(DailyDragonEgg|DailyDragonEggDev) = true,/\1\2 = false,/' "$out"
	if [ "$(grep -cE "^	(DailyDragonEgg|DailyDragonEggDev) = false," "$out")" != "2" ]; then echo "  giftzone-$1 : DailyDragonEgg pas coupé : 0 contrôles, 1 raté(s)"; rm -rf "$tmp"; total_fails=$((total_fails + 1)); return; fi
	case "$scen" in
		on) sed -i -E 's/^(\t)(GiftZoneFromHeist|GiftZoneVanWeekly|HeistZoneReference) = false,/\1\2 = true,/' "$out" ;;
		off) sed -i -E -e 's/^(\t)HeistZoneReference = false,/\1HeistZoneReference = true,/' -e 's/^(\t)(GiftZoneFromHeist|GiftZoneFromHeistDev|GiftZoneVanWeekly|GiftZoneVanWeeklyDev) = true,/\1\2 = false,/' "$out" ;;
		sansref) sed -i -E -e 's/^(\t)(GiftZoneFromHeist|GiftZoneVanWeekly) = false,/\1\2 = true,/' -e 's/^(\t)(HeistZoneReference|HeistZoneReferenceDev) = true,/\1\2 = false,/' "$out" ;;
	esac
	res=$("$LUAU" "$(cygpath -w "$out")" 2>&1)
	rm -rf "$tmp"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$res"; else printf '%s\n' "$res" | grep -E "ÉCHEC|ERREUR|error|^\[giftzone\]" | head -40; fi
	line=$(printf '%s\n' "$res" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$res" | tail -20
		echo "  giftzone-$scen : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		return
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  giftzone-$scen : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}

total_checks=0
total_fails=0
for s in on off sansref; do
	pass "$s"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
