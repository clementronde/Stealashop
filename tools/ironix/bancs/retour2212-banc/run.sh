#!/usr/bin/env bash
# Banc retour2212 (Cantin 22/12, lot « retour » : L-977 points 4, 5, 7 et 8, L-979 point 3) : cadeau du lendemain, accord et
# notifications, une sollicitation à la fois, Starter Pack après le premier encaissement, offre ×2 Speed, essais de gamepasses.
# Vrais MonetizationService, RewardService, NotificationService, FunnelService (serveur) et StarterPackOfferController,
# NotificationController, HelpInviteController, RewardsController, OfferGate, HudMask (client), sur le harnais de l467offres.
# Scénarios (tests.luau) : file, nouveau, tapis, capture, bouton, essai, notifs, vides, off.
# Mutants (rouges attendus, sur une copie de src) : R2212_MUTANT=<nom> bash run.sh ; tous d'un coup : R2212_MUTANTS=1.
# Attentes en littéraux (20 s, 45 s, 180 s, 86 400 s, textes, id du gamepass).
# Entrée du lanceur :  "retour2212:$REPO/tools/ironix/bancs/retour2212-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   R2212_SCENARIOS="file nouveau tapis capture bouton essai notifs vides off" ; VERBOSE=1 : sortie complète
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
LABEL="banc retour2212 (retour des joueurs)"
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

H166="$N/a166-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/NotificationService.luau server/Services/FunnelService.luau client/Controllers/RewardsController.luau client/Controllers/StarterPackOfferController.luau client/Controllers/NotificationController.luau client/Controllers/HelpInviteController.luau client/Controllers/TreadmillAdController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
scenario() { # scenario <nom>
	local SCEN="$1" S="$SRC" OUT="$TMP/r2212.$1.luau" VSP VQ
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		rm -rf "$TMP/src-r2212"; cp -r "$SRC" "$TMP/src-r2212"
		sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src-r2212/shared/Config/Features.luau"; S="$TMP/src-r2212"
	fi
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		tr -d '\r' < "$H/../l884-banc/stub.luau"
		tr -d '\r' < "$H/stub.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau"
		sources "$S" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H166/setup166.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim|FreeGiftAutoOpen) = false,/\1\2 = true,/" "$OUT"
	# Nos interrupteurs : allumés, ou tous coupés (scénario off) ; XDev coupé (le harnais n'est pas le jeu DEV).
	V=true; [ "$SCEN" = off ] && V=false
	for X in OneOfferAtATime TomorrowGift NotificationAskAtGift ReturnNotifications StarterPackAfterCash SpeedOfferOnCatch PassTrials; do
		sed -i -E "s/^(\t)$X = (true|false),/\1$X = $V,/; s/^(\t)${X}Dev = (true|false),/\1${X}Dev = false,/" "$OUT"
	done
	sed -i -E "s/^(\t)(StarterPackAuto|AutoOfferQueue|ExperienceNotifications|RobuxShop|Analytics|TreadmillAd) = (true|false),/\1\2 = true,/; s/^(\t)(StarterPackAutoDev|AutoOfferQueueDev|FreeGiftAutoOpenDev) = (true|false),/\1\2 = false,/" "$OUT"
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub, AvatarEditorService = AvatarEditorStub, MemoryStoreService = MemoryStoreStub, ExperienceNotificationService = OptInStub, AnalyticsService = AnalyticsStub,/" \
		-e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	run "$SCEN" "$OUT"
}

# Mutants : la règle cassée dans une copie de src ; le banc doit rougir.
mutant() { # mutant <nom>
	local M="$TMP/mutant-$1" F E
	case "$1" in
		sansecart) F=shared/AutoOffer.luau; E='s/^AutoOffer.Between = 20/AutoOffer.Between = 0/' ;;
		cartereste) F=shared/AutoOffer.luau; E='s/^AutoOffer.Yields = \{ TreadmillAd = true \}/AutoOffer.Yields = {}/' ;;
		sansordre) F=shared/AutoOffer.luau; E='s/orderOf\(other\) < mine and/false and/' ;;
		pendanttuto) F=shared/AutoOffer.luau; E='s/math.max\(freeAt, cash \+ AutoOffer.StarterAfterCash\)/cash/' ;;
		essaigarde) F=server/Services/MonetizationService.luau; E='s/if kind == "Trial" then/if kind == "Jamais" then/' ;;
		essaijamaisrelu) F=server/Services/MonetizationService.luau; E='s/if state.trial ~= nil and os.clock\(\)/if false and os.clock()/' ;;
		deuxparjour) F=server/Services/NotificationService.luau; E='s/math.min\(giftAt \+ DAY \+ Notifications.DayGap, latest\)/giftAt + 3600/' ;;
		demaindeuxfois) F=server/Services/RewardService.luau; E='s/^(\t);\(data :: any\).TomorrowTold = os.time\(\)/\1local _ = 0/' ;;
		speedpartout) F=client/Controllers/HelpInviteController.luau; E='s/return speed ~= "Green" and/return/' ;;
		*) echo "mutant $1 inconnu"; exit 2 ;;
	esac
	rm -rf "$M"; mkdir -p "$M"; cp -r "$SRC" "$M/src"
	sed -i -E "$E" "$M/src/$F"
	if diff -q <(tr -d '\r' < "$SRC/$F") <(tr -d '\r' < "$M/src/$F") > /dev/null; then echo "mutant $1 : rien de changé dans $F"; exit 2; fi
	SRC="$M/src"
}
if [ "${R2212_MUTANTS:-}" = "1" ]; then
	bad=0
	# mutant:scénarios qui doivent le voir
	for spec in "sansecart:file nouveau" "cartereste:tapis" "sansordre:nouveau" "pendanttuto:file" "essaigarde:essai" "essaijamaisrelu:essai" "deuxparjour:notifs" "demaindeuxfois:nouveau" "speedpartout:capture"; do
		m="${spec%%:*}"
		r=$(R2212_MUTANTS= R2212_MUTANT=$m R2212_SCENARIOS="${spec#*:}" bash "$0" "$ROOT" 2>&1)
		n=$(printf '%s\n' "$r" | tail -1 | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
		first=$(printf '%s\n' "$r" | grep -m1 "ÉCHEC" | cut -c1-150)
		if [ "${n:-0}" -gt 0 ] && [ -n "$first" ]; then echo "mutant $m : ROUGE ($n) $first"; else echo "mutant $m : VERT, le banc ne le voit pas"; bad=1; fi
	done
	exit $bad
fi
[ -n "${R2212_MUTANT:-}" ] && mutant "$R2212_MUTANT"
for SCEN in ${R2212_SCENARIOS:-file nouveau tapis capture bouton essai notifs vides off}; do
	scenario "$SCEN"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
