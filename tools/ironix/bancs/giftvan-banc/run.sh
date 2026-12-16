#!/usr/bin/env bash
# Banc giftvan (T-805, Cantin 14/12, Features.GiftZoneVanWeekly) : le colis offert par le fourgon blindé (ArmoredVanService) et par
# le classement de la semaine (WeeklyLeaderboardService) prend la zone de la règle des cadeaux (BestHeistZone, bornée aux zones),
# par le VRAI chemin du cadeau : les deux vrais services montés dans le harnais du banc giftzone (vrais DataService,
# UnboxService.GiveZoneBoxItem, ZoneBoxOdds, Config, LiveFeatures ; faux : OrderedDataStore en mémoire, panneaux, WindowService,
# StoreHeistService, cycle jour/nuit). Classement : Step lit le top d'une semaine finie et règle Pending. Fourgon : départ par le
# crochet de Studio, coups, casse ; objet dans l'inventaire (rayon refusé) et colis posé sur un rayon d'événement.
# Interrupteurs posés par sed sur le fichier assemblé seulement : DailyJ2J7, RewardsV2, ZoneBoxEverywhere, Quests, Wheel = true,
# ArmoredVanV2 et ArmoredVanV2Dev = false (fourgon d'avant la V2 : seul chemin qui lit bestZone), puis :
#   on       GiftZoneVanWeekly et HeistZoneReference = true ;
#   off      GiftZoneVanWeekly et sa variante Dev coupés : exactement comme avant (meilleure zone des objets) ;
#   sansref  GiftZoneVanWeekly = true, HeistZoneReference et sa variante Dev coupés : comme avant ;
#   v2       ArmoredVanV2 = true comme en PROD, GiftZoneVanWeekly allumé : le fourgon V2 ne lit pas la règle (constat).
# Mutation (preuve que le banc rougit) : MUTATE=ancienne remet l'ancienne règle (meilleure zone des objets) dans les deux
# bestZone de l'arbre assemblé ; le scénario on doit alors échouer.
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
# Pas de coupe.sh (sortie-lot1) : il remet des interrupteurs à la valeur d'avant le relevé v1-candidate (ArmoredVanBurst, ArmoredVanV2) ; ici chaque interrupteur utile est posé par scénario.
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc giftvan (zone du colis du fourgon blindé et du classement de la semaine = plus haute zone braquée)"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
S266="$NOTES/a266-banc/setup266.luau"
LUAU="$HOME/.rokit/bin/luau.exe"
for f in "$B/stubs.luau" "$S266" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
if ! grep -q "GiftZoneVanWeekly" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "  (arbre sans Features.GiftZoneVanWeekly : le scénario on montre le défaut d'avant le correctif)"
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
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$S266" "$H/setup.luau" "$H/tests.luau"
	} > "$out"
	sed -i -E 's/^(\t)(DailyJ2J7|RewardsV2|ZoneBoxEverywhere|Quests|Wheel) = false,/\1\2 = true,/' "$out"
	# OrderedDataStore en mémoire dans les services du faux Roblox (DS_FAKE posé par setup.luau, lu à l'appel)
	sed -i '0,/^\t\tPlayers = Players,/s//\t\tPlayers = Players,\n\t\tDataStoreService = setmetatable({}, { __index = function(_, k) return DS_FAKE[k] end }),/' "$out"
	grep -q "DS_FAKE\[k\]" "$out" || { echo "  giftvan-$scen : injection de DataStoreService ratée : 0 contrôles, 1 raté(s)"; total_fails=$((total_fails + 1)); rm -rf "$tmp"; return; }
	case "$scen" in
		v2) sed -i -E -e 's/^(\t)(ArmoredVanV2|ArmoredVanV2Dev|ArmoredVanBurst|ArmoredVanBurstDev) = false,/\1\2 = true,/' -e 's/^(\t)(GiftZoneVanWeekly|GiftZoneVanWeeklyDev|HeistZoneReference) = false,/\1\2 = true,/' "$out" ;;
		*) sed -i -E -e 's/^(\t)(ArmoredVanV2|ArmoredVanV2Dev) = true,/\1\2 = false,/' -e 's/^(\t)(ArmoredVanBurst|ArmoredVanBurstDev) = false,/\1\2 = true,/' "$out" ;;
	esac
	case "$scen" in
		on) sed -i -E 's/^(\t)(GiftZoneVanWeekly|GiftZoneVanWeeklyDev|HeistZoneReference) = false,/\1\2 = true,/' "$out" ;;
		off) sed -i -E -e 's/^(\t)HeistZoneReference = false,/\1HeistZoneReference = true,/' -e 's/^(\t)(GiftZoneVanWeekly|GiftZoneVanWeeklyDev) = true,/\1\2 = false,/' "$out" ;;
		sansref) sed -i -E -e 's/^(\t)(GiftZoneVanWeekly|GiftZoneVanWeeklyDev) = false,/\1\2 = true,/' -e 's/^(\t)(HeistZoneReference|HeistZoneReferenceDev) = true,/\1\2 = false,/' "$out" ;;
	esac
	if [ "${MUTATE:-}" = "ancienne" ]; then
		sed -i 's/live\.On("GiftZoneVanWeekly") and live\.On("HeistZoneReference")/false and live.On("GiftZoneVanWeekly")/' "$out"
		[ "$(grep -c 'false and live.On("GiftZoneVanWeekly")' "$out")" = "2" ] || echo "  (mutation : attendu 2 remplacements, trouvé $(grep -c 'false and live.On("GiftZoneVanWeekly")' "$out"))"
	fi
	res=$("$LUAU" "$(cygpath -w "$out")" 2>&1)
	rm -rf "$tmp"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$res"; else printf '%s\n' "$res" | grep -E "ÉCHEC|ERREUR|error|^\[giftzone\]" | head -40; fi
	line=$(printf '%s\n' "$res" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$res" | tail -20
		echo "  giftvan-$scen : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		return
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  giftvan-$scen : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}

total_checks=0
total_fails=0
for s in ${SCENARIOS:-on off sansref v2}; do
	pass "$s"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))
