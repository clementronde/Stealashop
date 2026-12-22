#!/usr/bin/env bash
# Banc correctifsvol (22/12, rapport bugs-vol.md B1, B2, B3, C3 ; Features.HeistFixes2212 / HeistFixes2212Dev).
#   evenement  B1 rayon d'événement (camion, fourgon, Fortune Tower) retiré pendant une ouverture ; C3 objet doublé quand
#              CarryService.StartCarry échoue après avoir inscrit le portage (faux Roblox d'a202, comme fvloot) ;
#   capture    B2 objet repris par le vigile, rangé quand même en zone safe (faux Roblox d'a53, comme stowsave) ;
#   vitrine    B3 magasin quitté librement encore publié au client (faux Roblox d'a202, comme greedyfix).
# Passes : on (interrupteurs à true dans une copie de src), off (à false : le défaut d'avant, décrit par les attentes).
# Puis un mutant par correctif, sur une copie : la partie visée doit rougir, sinon le banc échoue.
# Arbre sans l'interrupteur : « on » rougit (défauts reproduits), « off » passe ; CV_MUTANTS=0 pour sauter les mutants.
# Entrée du lanceur :  "correctifsvol:$REPO/tools/ironix/bancs/correctifsvol-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   CV_PASSES="on off" ; CV_PARTS="evenement capture vitrine" ; VERBOSE=1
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
LABEL="banc correctifsvol (HeistFixes2212 : ouverture d'événement, capture, vitrine, objet doublé)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
FILES202="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/FortuneTowerService.luau server/Services/Heist client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
P584="$N/a584-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
H266="$N/a266-banc"
FILES53="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/CarryService.luau server/Services/Guard/CatchPickUp.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"

assemble() { # assemble <partie> <passe> <copie de src> <sortie>
	{
		printf -- '--!nocheck\nCV_PASS = "%s"\n' "$2"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		if [ "$1" = "capture" ]; then
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$3" "$FILES53"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		else
			cat "$BASE202/stubs.luau"
			cat "$BASE202/../stub-anticheat.luau"
			sources "$3" "$FILES202"
			cat "$A134/levier-force.luau"
			cat "$A134/coups-en-rafale.luau"
			cat "$A202/pre.luau"
			cat "$BASE202/setup.luau"
			cat "$HEAD202"
			cat "$A202/head.luau"
			cat "$N/a453-banc/harnais/head453.luau"
		fi
		tr -d '\r' < "$H/tests.$1.luau"
	} > "$4"
	if [ "$1" != "capture" ]; then sed -E -i -f "$N/f56-banc/patches/a202.sed" "$4"; fi
}
copy() { # copy <passe> <destination>
	rm -rf "$2"
	cp -r "$SRC" "$2"
	local F="$2/shared/Config/Features.luau" V
	V=$([ "$1" = "on" ] && echo true || echo false)
	perl -pi -e "s/^(\\t)(HeistFixes2212|HeistFixes2212Dev) = (true|false),/\${1}\${2} = $V,/; s/^(\\t)(OneWindowAtATime|OneWindowAtATimeDev) = (true|false),/\${1}\${2} = false,/; s/^(\\t)(Index|RefusedHitNoFx|StoreReentryFree|NpcWindowRegen) = (true|false),/\${1}\${2} = true,/" "$F"
}
OUTTEXT=""
launch() { # launch <fichier> ; OUTTEXT et LINE
	OUTTEXT=$("$LUAU" "$(cygpath -w "$1")" 2>&1)
	LINE=$(printf '%s\n' "$OUTTEXT" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	C=$(printf '%s' "$LINE" | sed -E 's/^([0-9]+) vérif.*/\1/')
	F_=$(printf '%s' "$LINE" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
}
for PASS in ${CV_PASSES:-on off}; do
	copy "$PASS" "$TMP/src-$PASS"
	for PART in ${CV_PARTS:-evenement capture vitrine}; do
		OUT="$TMP/$PART.$PASS.luau"
		assemble "$PART" "$PASS" "$TMP/src-$PASS" "$OUT"
		launch "$OUT"
		if [ -z "$LINE" ]; then
			printf '%s\n' "$OUTTEXT" | tail -25 | sed "s/^/[$PART $PASS] /"
			echo "  $PART $PASS : arrêté avant la fin (erreur ci-dessus)"
			failed=$((failed + 1))
			continue
		fi
		if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$OUTTEXT"; else printf '%s\n' "$OUTTEXT" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PART $PASS] /" | head -40 || true; fi
		echo "  $PART $PASS : $C vérification(s), $F_ échec(s)"
		total=$((total + C))
		failed=$((failed + F_))
	done
done
# mutant <nom> <partie> <fichier sous src> <programme perl> : le correctif retiré d'une copie doit faire rougir sa partie.
mutant() {
	copy on "$TMP/src-m"
	local before after
	before=$(cksum < "$TMP/src-m/$3")
	perl -0pi -e "$4" "$TMP/src-m/$3"
	after=$(cksum < "$TMP/src-m/$3")
	total=$((total + 1))
	if [ "$before" = "$after" ]; then echo "  mutant $1 : ÉCHEC, rien à changer dans $3"; failed=$((failed + 1)); return; fi
	assemble "$2" on "$TMP/src-m" "$TMP/m.luau"
	launch "$TMP/m.luau"
	if [ -n "$LINE" ] && [ "$F_" -gt 0 ]; then
		echo "  mutant $1 : attrapé ($F_ échec(s) sur $C)"
	else
		echo "  mutant $1 : ÉCHEC, pas attrapé (${LINE:-arrêté avant la fin})"; failed=$((failed + 1))
	fi
}
if [ "${CV_MUTANTS:-1}" = "1" ]; then
	SH="server/Services/StoreHeistService.luau"
	mutant "B1 (retrait sans attendre l'ouverture)" evenement "$SH" 's/if opening ~= nil then(\r?\n\t\t\treturn Players:GetPlayerByUserId)/if false then$1/'
	mutant "B1 (plafond d attente retiré)" evenement "$SH" 's/os\.clock\(\) < limit/true/'
	mutant "B2 (capture pas regardée)" capture "server/Services/UnboxService.luau" 's/player:GetAttribute\("CatchPickUp"\) == true/false/'
	mutant "B3 (sortie libre pas regardée)" vitrine "server/Services/Heist/HeistStores.luau" 's/not \(isOut ~= nil and /not (false and /'
	mutant "C3 (portage à moitié inscrit laissé)" evenement "$SH" 's/CarryService\.FailNoDrop\(player, "StartCarryError"\)/local _ = nil/'
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
