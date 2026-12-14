#!/usr/bin/env bash
# Banc clement1412 (demandes de Clément du 14/12, transmises par Cantin), chaque point derrière son interrupteur :
#   sol      (1) « Laisser objet infiniment au sol quand attraper par guard » (Features.GuardDropForever / …Dev) : vrais
#            CarryService, StoreHeistService, GuardService, BatService sur le faux Roblox du banc a202 (comme carrynotlost) ;
#            passes on (X et Dev à true dans une copie de src) et off (les deux à false : 15 s au sol, comme avant) ;
#   zones    (2) « Trop de pv fenetre zone 1 mettre 5 » (Features.Zone1WindowHP5 / …Dev) : vrais modules de src/shared dans un
#            faux arbre (comme zone2easy), PROD / DEV / TEST / Dev coupé / PROD allumé ; et (3) la règle pure
#            Shared/FreeGiftAutoOpen (Due, OtherWindow) ;
#   cadeau   (3) « Apres 10 min de jeu montrer la fentre free gift » (Features.FreeGiftAutoOpen / …Dev) : vrai
#            RewardsController sur le harnais du banc l884 ; scénarios on, claimed (cadeau déjà pris) et off.
# Attentes écrites en littéraux dans les tests.*.luau (jamais recalculées avec la formule du jeu).
# Entrée du lanceur :  "clement1412:$REPO/tools/ironix/bancs/clement1412-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   C14_PARTS="sol zones cadeau" ; VERBOSE=1 : sortie complète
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
LABEL="banc clement1412 (objet au sol sans limite, vitrine zone 1 à 5 PV, Free Gift ouverte après 10 min)"
if ! grep -q "FreeGiftAutoOpen" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, interrupteurs du 14/12 pas encore fusionnés : 0 vérification(s), 0 échec(s)"
	exit 0
fi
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

# (1) sol : faux Roblox d'a202 (copie a30 d'a66, head d'a103 copie a114), comme carrynotlost « prise ».
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
SOL_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
partSol() { # partSol <passe>
	local PASS="$1" COPY="$TMP/src-sol-$1" OUT="$TMP/sol.$1.luau" VALUE got
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	VALUE=$([ "$PASS" = "on" ] && echo true || echo false)
	perl -pi -e "s/^(\\t)(GuardDropForever|GuardDropForeverDev) = (true|false),/\${1}\${2} = $VALUE,/" "$COPY/shared/Config/Features.luau"
	got="$(grep -cE "^	GuardDropForever(Dev)? = $VALUE," "$COPY/shared/Config/Features.luau")"
	if [ "$got" != "2" ]; then echo "  sol $PASS : GuardDropForever absent de Features"; failed=$((failed + 1)); return; fi
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "S_PASS = \"$PASS\""
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$COPY" "$SOL_FILES"
		cat "$A134/levier-force.luau"
		cat "$A134/coups-en-rafale.luau"
		cat "$A202/pre.luau"
		tr -d '\r' < "$H/pre.sol.luau"
		cat "$BASE202/setup.luau"
		cat "$HEAD202"
		cat "$A202/head.luau"
		cat "$N/a453-banc/harnais/head453.luau"
		tr -d '\r' < "$H/tests.sol.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	run "sol $PASS" "$OUT"
}

# (2) et (3, règle) zones : vrais modules de src/shared dans un faux arbre.
partZones() {
	local OUT="$TMP/zones.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		(cd "$SRC" && find shared -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.zones.luau"
	} > "$OUT"
	run "zones" "$OUT"
}

# (3) cadeau : harnais du banc l884 (a53 et a166 des notes, faux GroupService de ../l884-banc/stub.luau).
H166="$N/a166-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
CADEAU_FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
partCadeau() { # partCadeau <scénario>
	local SCEN="$1" S="$SRC" OUT="$TMP/cadeau.$1.luau" V
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		rm -rf "$TMP/src-cadeau"; cp -r "$SRC" "$TMP/src-cadeau"
		sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src-cadeau/shared/Config/Features.luau"; S="$TMP/src-cadeau"
	fi
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		tr -d '\r' < "$H/../l884-banc/stub.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau"
		sources "$S" "$CADEAU_FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H166/setup166.luau"
		tr -d '\r' < "$H/tests.cadeau.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim) = false,/\1\2 = true,/" "$OUT"
	# Notre interrupteur : X selon le scénario, XDev coupé (le harnais n'est pas le jeu DEV).
	if [ "$SCEN" = "off" ]; then V=false; else V=true; fi
	sed -i -E "s/^(\t)FreeGiftAutoOpen = (true|false),/\1FreeGiftAutoOpen = $V,/; s/^(\t)FreeGiftAutoOpenDev = (true|false),/\1FreeGiftAutoOpenDev = false,/" "$OUT"
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub, AvatarEditorService = AvatarEditorStub,/" \
		-e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	run "cadeau $SCEN" "$OUT"
}

for PART in ${C14_PARTS:-sol zones cadeau}; do
	case "$PART" in
		sol) for P in on off; do partSol "$P"; done ;;
		zones) partZones ;;
		cadeau) for S in on claimed off; do partCadeau "$S"; done ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
