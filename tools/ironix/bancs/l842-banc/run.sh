#!/usr/bin/env bash
# Banc l842 (L-842, demande de Clément du 12/12 ; Features.InventoryFullAlert / InventoryFullAlertDev) : le refus « inventaire
# plein » part avec le genre « InventoryFull » (alerte rouge au centre de l'écran et son d'erreur côté client), une fois par
# tentative ; coupé : le « Warning » d'avant. Quatre parties, chacune sur son faux Roblox :
#   prise      vrais StoreHeistService, CarryService, BatService (faux Roblox d'a202, comme carrynotlost et fullguard) :
#              colis d'un rayon d'événement ouvert, objet sorti pris, objet de pluie ramassé, inventaire plein ;
#   rangement  vrais UnboxService, InventoryService, DataService, DisplayService… (faux Roblox d'a53, comme carrynotlost) :
#              objet porté refusé à l'arrivée en zone safe (CarryNeverLost coupé), objet repris d'un présentoir ;
#   cadeau     vrais GroupGiftService, RewardService… (harnais du banc l860) : cadeau du groupe (objet), inventaire plein ;
#   client     vrais NotifyController, UI/Motion, UI/InventoryFullAlert (faux Roblox d'a60) : alerte, textes, couleur,
#              police et contour de UI_Toast, son et repli, une seule alerte par tentative, « Warning » comme avant.
# Passes : on (InventoryFullAlert et …Dev à true dans une copie de src) et off (les deux à false) pour prise, rangement et
# cadeau ; client une fois (le client n'a pas d'interrupteur : il suit le genre envoyé par le serveur).
# Interrupteurs posés par le banc sur une copie de src : pas d'enveloppe coupe.sh.
# Arbre sans Features.InventoryFullAlert : « on » rougit (défaut reproduit), « off » passe.
# Entrée du lanceur :  "l842:$REPO/tools/ironix/bancs/l842-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   L842_PASSES="on off" ; L842_PARTS="prise rangement cadeau client" ; VERBOSE=1 : sortie complète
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
LABEL="banc l842 (inventaire plein : alerte rouge au centre et son d'erreur, InventoryFullAlert)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
PARTS="${L842_PARTS:-prise rangement cadeau client}"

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
# setf <fichier Features> <valeur> <noms…> : pose les interrupteurs ; échec si l'un manque.
setf() {
	local file="$1" value="$2" name
	shift 2
	for name in "$@"; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = $value,/" "$file"
		if ! grep -qE "^	$name = $value," "$file"; then echo "  interrupteur absent de Features : $name"; return 1; fi
	done
}

# Partie prise : faux Roblox d'a202 (copie a30 d'a66, head d'a103 copie a114), comme carrynotlost et fullguard.
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
PRISE_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
partPrise() { # partPrise <passe> <copie de src>
	local OUT="$TMP/prise.$1.luau" COPY="$TMP/src-prise-$1"
	rm -rf "$COPY"
	cp -r "$2" "$COPY"
	setf "$COPY/shared/Config/Features.luau" true CarryNeverLost CarryNeverLostDev UnboxFullInventoryGuard UnboxFullInventoryGuardDev || { failed=$((failed + 1)); return; }
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "L842_PASS = \"$1\""
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$COPY" "$PRISE_FILES"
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

# Partie rangement : faux Roblox d'a53 (faux ProfileStore d'ext38, harnais d'indextool), comme carrynotlost rangement.
P584="$N/a584-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
H266="$N/a266-banc"
RANGEMENT_FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
partRangement() { # partRangement <passe> <copie de src>
	local OUT="$TMP/rangement.$1.luau" COPY="$TMP/src-rangement-$1"
	rm -rf "$COPY"
	cp -r "$2" "$COPY"
	setf "$COPY/shared/Config/Features.luau" false CarryNeverLost CarryNeverLostDev || { failed=$((failed + 1)); return; }
	perl -pi -e 's/^(\t)Index = (true|false),/${1}Index = true,/' "$COPY/shared/Config/Features.luau"
	{
		printf -- '--!nocheck\nL842_PASS = "%s"\n' "$1"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$RANGEMENT_FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$H/tests.rangement.luau"
	} > "$OUT"
	run "rangement $1" "$OUT"
}

# Partie cadeau : harnais du banc l860 (j2j7, a166, a53), faux GroupService de ../j2j7-banc/groupstub.luau.
J="$H/../j2j7-banc"
H166="$N/a166-banc"
CADEAU_FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
partCadeau() { # partCadeau <passe> <copie de src>
	local OUT="$TMP/cadeau.$1.luau" COPY="$TMP/src-cadeau-$1"
	rm -rf "$COPY"
	cp -r "$2" "$COPY"
	perl -pi -e 's/^(\t)ShelfOpen = true,/${1}ShelfOpen = false,/' "$COPY/shared/Config/Features.luau" # comme l860
	setf "$COPY/shared/Config/Features.luau" true DailyJ2J7 RewardsV2 HeistZoneReference GroupJoinGift GroupGiftClaim GroupGiftItem GroupGiftItemDev || { failed=$((failed + 1)); return; }
	{
		echo "SCENARIO = \"$1\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$J/groupstub.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau"
		sources "$COPY" "$CADEAU_FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H166/setup166.luau"
		tr -d '\r' < "$H/tests.cadeau.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT" # comme l860
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub,/" -e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	run "cadeau $1" "$OUT"
}

# Partie client : faux Roblox d'a60 (stubs, ext-motion, ext-a60, setup, setup-a60), comme l794.
B60="$H/../notes/a62-banc/autres-bancs/a60-banc"
CLIENT_FILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau"
partClient() { # partClient <copie de src>
	local OUT="$TMP/client.luau"
	{
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau"
		tr -d '\r' < "$H/ext-client.luau"
		sources "$1" "$CLIENT_FILES"
		cat "$B60/setup.luau" "$B60/setup-a60.luau"
		tr -d '\r' < "$H/tests.client.luau"
	} > "$OUT"
	run "client" "$OUT"
}

for PASS in ${L842_PASSES:-on off}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	VALUE=$([ "$PASS" = "on" ] && echo true || echo false)
	if ! setf "$COPY/shared/Config/Features.luau" "$VALUE" InventoryFullAlert InventoryFullAlertDev; then
		echo "  $PASS : InventoryFullAlert absent de Features (défaut d'avant reproduit)"
		[ "$PASS" = "on" ] && failed=$((failed + 1))
		continue
	fi
	for PART in $PARTS; do
		case "$PART" in
		prise) partPrise "$PASS" "$COPY" ;;
		rangement) partRangement "$PASS" "$COPY" ;;
		cadeau) partCadeau "$PASS" "$COPY" ;;
		client) [ "$PASS" = "on" ] && partClient "$COPY" ;;
		*) echo "  partie inconnue : $PART"; failed=$((failed + 1)) ;;
		esac
	done
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
