#!/usr/bin/env bash
# Banc carrynotlost (décision de Cantin du 14/12, « la 4, oui, tu corriges » ; Features.CarryNeverLost / CarryNeverLostDev) :
# un objet porté n'est plus jamais perdu parce que l'inventaire est plein. Trois parties, chacune sur son faux Roblox :
#   prise      vrais StoreHeistService, CarryService, BatService (faux Roblox d'a202, comme fullguard ; faux DisplayService
#              piloté) : GrabItem d'un objet sorti sur un rayon d'événement et GrabDropped d'un objet au sol (pluie d'objets),
#              inventaire plein : refusés au début et à la fin du maintien, objet resté, un seul message ; place faite : pris ;
#   rangement  vrais UnboxService, DataService, DisplayService… (faux Roblox d'a53, comme stowsave) : inventaire plein (30)
#              à l'arrivée en zone safe : objet rangé quand même (31), braquage compté, plafond toujours atteint ;
#   vol        vrais PvPService, BatService, CarryService, DisplayService, RobRules (faux Roblox d'a32, comme robrules) :
#              inventaire rempli pendant la fuite, dépôt quand même chez le voleur ; voleur frappé, objet au sol : un tiers
#              à l'inventaire plein ne le ramasse pas ; le propriétaire à l'inventaire plein le reprend (présentoir).
# Passes : on (CarryNeverLost et …Dev à true dans une copie de src) et off (les deux à false : comme avant, l'objet repart).
# Interrupteurs posés par le banc sur une copie de src : pas d'enveloppe sortie-lot1-banc/coupe.sh.
# Arbre sans Features.CarryNeverLost : « on » rougit (défaut reproduit), « off » passe.
# Entrée du lanceur :  "carrynotlost:$REPO/tools/ironix/bancs/carrynotlost-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   CN_PASSES="on off" ; CN_PARTS="prise rangement vol" ; VERBOSE=1 : sortie complète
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
LABEL="banc carrynotlost (objet porté jamais perdu, inventaire plein : CarryNeverLost)"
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

# Partie prise : faux Roblox d'a202 (copie a30 d'a66, head d'a103 copie a114), comme fullguard.
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
PRISE_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
partPrise() { # partPrise <passe> <copie de src>
	local OUT="$TMP/prise.$1.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "CN_PASS = \"$1\""
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$2" "$PRISE_FILES"
		cat "$A134/levier-force.luau"
		cat "$A134/coups-en-rafale.luau"
		cat "$A202/pre.luau"
		tr -d '\r' < "$H/pre.prise.luau"
		cat "$BASE202/setup.luau"
		cat "$HEAD202"
		cat "$A202/head.luau"
		cat "$N/a453-banc/harnais/head453.luau" # OpenShelfBox et GrabItem avec étapes Begin / End (a265)
		tr -d '\r' < "$H/tests.prise.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	run "prise $1" "$OUT"
}

# Partie rangement : faux Roblox d'a53 (faux ProfileStore d'ext38, harnais d'indextool), comme stowsave.
P584="$N/a584-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
H266="$N/a266-banc"
RANGEMENT_FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
partRangement() { # partRangement <passe> <copie de src>
	local OUT="$TMP/rangement.$1.luau"
	perl -pi -e 's/^(\t)Index = (true|false),/${1}Index = true,/' "$2/shared/Config/Features.luau"
	{
		printf -- '--!nocheck\nCN_PASS = "%s"\n' "$1"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$2" "$RANGEMENT_FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$H/tests.rangement.luau"
	} > "$OUT"
	run "rangement $1" "$OUT"
}

# Partie vol : faux Roblox d'a32 (copie a37), comme robrules ; ThiefHitByAnyone forcé à true, catalogue v3 coupé (les objets
# Z1_ du banc a32 n'y sont pas).
A32="$N/a37-banc/autres-bancs/a32-banc"
VOL_FILES="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/PvP/RobRules.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
partVol() { # partVol <passe> <copie de src>
	local OUT="$TMP/vol.$1.luau"
	local COPYV="$TMP/src-vol-$1"
	rm -rf "$COPYV"
	cp -r "$2" "$COPYV"
	perl -pi -e 's/^(\t)ThiefHitByAnyone = (true|false),/${1}ThiefHitByAnyone = true,/; s/^(\t)(ItemsV3|ItemsPrehistoGreece) = true,/${1}${2} = false,/' "$COPYV/shared/Config/Features.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "CN_PASS = \"$1\""
		cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau"
		cat "$A32/../stub-anticheat.luau"
		sources "$COPYV" "$VOL_FILES"
		cat "$A32/setup.luau"
		tr -d '\r' < "$H/tests.vol.luau"
	} > "$OUT"
	perl "$N/a265-banc/etape.pl" "$OUT" # a265 : étape du maintien des appels StealItem du faux Roblox (comme robrules)
	run "vol $1" "$OUT"
}

for PASS in ${CN_PASSES:-on off}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	VALUE=$([ "$PASS" = "on" ] && echo true || echo false)
	perl -pi -e "s/^(\\t)(CarryNeverLost|CarryNeverLostDev) = (true|false),/\${1}\${2} = $VALUE,/" "$F"
	if [ "$PASS" = "on" ]; then
		got="$(grep -cE "^	CarryNeverLost(Dev)? = true," "$F")"
		if [ "$got" != "2" ]; then echo "  $PASS : CarryNeverLost absent de Features (défaut d'avant reproduit)"; failed=$((failed + 1)); continue; fi
	fi
	for PART in ${CN_PARTS:-prise rangement vol}; do
		case "$PART" in
		prise) partPrise "$PASS" "$COPY" ;;
		rangement) partRangement "$PASS" "$COPY" ;;
		vol) partVol "$PASS" "$COPY" ;;
		*) echo "  partie inconnue : $PART"; failed=$((failed + 1)) ;;
		esac
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
