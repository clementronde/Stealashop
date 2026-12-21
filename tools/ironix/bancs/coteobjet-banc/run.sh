#!/usr/bin/env bash
# Banc coteobjet (Cantin 18/12 et 21/12 : « la chance sur N du présentoir ne correspond pas à celle qu'on a eue dans le
# colis » ; Features.ItemKeepsOdds, Shared/KeptOdds) et mutations Disco / Meteor (Features.EventMutations, éteint). Chaque
# maillon avec le vrai service, chacun sur le faux Roblox d'un banc existant :
#   ouverture  vrais StoreHeistService et CarryService (a202) : le N porté = le N que le film affiche pour ce plan ;
#   rangement  vrais UnboxService, DataService… (a53) : payload → Items[uid].Odds, bornes, colis de zone offert ;
#   vol        vrais PvPService, CarryService, DisplayService (a32) : la cote passe de la victime au voleur ;
#   presentoir vrai DisplayService (a53) : attribut OpenedOdds du modèle exposé ;
#   socle      vrai VfxController (a161) : texte « 1 in N » du grand socle ;
#   pur        vrais KeptOdds, EventMutations, Mutations, LuckP3, ChanceDetails, ItemOdds et la fonction EventMutation de
#              StoreHeistService : bornes, règle de l'événement, tirage = vue (100 000 tirages), coupé = aucun tirage en plus.
# Passes : on (ItemKeepsOdds), off (coupé : comme avant) ; pur : EventMutations allumé puis coupé.
# Mutants : mutants.sh. Entrée du lanceur : "coteobjet:$REPO/tools/ironix/bancs/coteobjet-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   CO_PASSES="on off" ; CO_PARTS="ouverture rangement vol presentoir socle pur" ; VERBOSE=1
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
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc coteobjet (cote de l ouverture gardée par l objet, mutations d événement)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0

run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|absent de" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
# sources <racine src> <liste de chemins sous src>
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
A134="$N/a134-banc"
PRISE_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
entete() { # entete <passe>
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	echo "CO_PASS = \"$1\""
}
partouverture() {
	local OUT="$TMP/ouverture.$1.luau"
	{
		entete "$1"
		cat "$BASE202/stubs.luau" "$BASE202/../stub-anticheat.luau"
		sources "$2" "$PRISE_FILES"
		cat "$A134/levier-force.luau" "$A134/coups-en-rafale.luau" "$A202/pre.luau"
		tr -d '\r' < "$H/../carrynotlost-banc/pre.prise.luau"
		cat "$BASE202/setup.luau" "$N/a114-banc/autres-bancs/a103-banc/head.luau" "$A202/head.luau" "$N/a453-banc/harnais/head453.luau"
		tr -d '\r' < "$H/tests.ouverture.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	run "ouverture $1" "$OUT"
}
P584="$N/a584-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
H266="$N/a266-banc"
RANGEMENT_FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
assemble53() { # assemble53 <partie> <passe> <copie de src> : harnais d'a53, comme stowsave
	local OUT="$TMP/$1.$2.luau"
	{
		echo '--!nocheck'
		entete "$2"
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$3" "$RANGEMENT_FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$H/tests.$1.luau"
	} > "$OUT"
	run "$1 $2" "$OUT"
}
partrangement() { assemble53 rangement "$@"; }
partpresentoir() { assemble53 presentoir "$@"; }
A32="$N/a37-banc/autres-bancs/a32-banc"
VOL_FILES="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/PvP/RobRules.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
partvol() {
	local OUT="$TMP/vol.$1.luau" COPYV="$TMP/src-vol-$1"
	rm -rf "$COPYV"
	cp -r "$2" "$COPYV"
	perl -pi -e 's/^(\t)(ItemsV3|ItemsPrehistoGreece) = true,/${1}${2} = false,/' "$COPYV/shared/Config/Features.luau"
	{
		entete "$1"
		cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau"
		sources "$COPYV" "$VOL_FILES"
		cat "$A32/setup.luau"
		tr -d '\r' < "$H/tests.vol.luau"
	} > "$OUT"
	perl "$N/a265-banc/etape.pl" "$OUT"
	run "vol $1" "$OUT"
}
B60="$N/a62-banc/autres-bancs/a60-banc"
partsocle() {
	local OUT="$TMP/socle.$1.luau"
	{
		entete "$1"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$N/a75-banc/ext-a75.luau" "$N/a80-banc/ext-a80.luau" "$N/a161-banc/ext-a161.luau"
		sources "$2" "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/VfxController.luau"
		cat "$B60/setup.luau" "$B60/setup-a60.luau" "$N/a75-banc/setup-a75.luau"
		sed -n '1,101p' "$N/a80-banc/tests.vfx.luau"
		tr -d '\r' < "$H/tests.socle.luau"
	} > "$OUT"
	run "socle $1" "$OUT"
}
partpur() {
	local OUT="$TMP/pur.$1.luau"
	perl -pi -e "s/^(\\t)(EventMutations|EventMutationsDev) = (true|false),/\${1}\${2} = $([ "$1" = on ] && echo true || echo false),/" "$2/shared/Config/Features.luau"
	{
		entete "$1"
		echo 'SOURCES = {}'
		sources "$2" "shared server/Services/StoreHeistService.luau"
		sed -n '/^local checks, fails/,/^FAKES.workspace = /p' "$H/../luckp3-banc/tests.luau" | tr -d '\r'
		tr -d '\r' < "$H/tests.pur.luau"
	} > "$OUT"
	run "pur $1" "$OUT"
}

for PASS in ${CO_PASSES:-on off}; do
	VALUE=$([ "$PASS" = "on" ] && echo true || echo false)
	for PART in ${CO_PARTS:-ouverture rangement vol presentoir socle pur}; do
		COPY="$TMP/src-$PASS-$PART"
		cp -r "$SRC" "$COPY"
		F="$COPY/shared/Config/Features.luau"
		perl -pi -e "s/^(\\t)(ItemKeepsOdds|ItemKeepsOddsDev) = (true|false),/\${1}\${2} = $VALUE,/" "$F"
		if [ "$PASS" = "on" ] && [ "$(grep -cE "^	ItemKeepsOdds(Dev)? = true," "$F")" != "2" ]; then
			echo "  $PART $PASS : ItemKeepsOdds absent de Features"
			failed=$((failed + 1))
			continue
		fi
		"part$PART" "$PASS" "$COPY"
		rm -rf "$COPY"
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
