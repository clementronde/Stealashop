#!/usr/bin/env bash
# Comme l807 : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ; chaque
# passe pose ensuite elle-même Features.SleepGuardsBoost.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc sleepguards (13/12, Cantin : « la carte zZz Sleeping Guards, il faudrait que ça soit disponible » ;
# Features.SleepGuardsBoost / SleepGuardsBoostDev, Guard/Sleep, MonetizationService.SleepGuards).
#   mon-on     interrupteur allumé : reçu livré (sommeil 60 s, annonce à tous, aucune recharge), reçu rejoué sans rien
#              redonner, rachat à 30 s restantes livré (fin remise à 60 s du rachat, sans cumul), réveil à cette fin
#   mon-off    coupé : Ready faux, reçu NotProcessedYet, rien ne dort, aucun attribut
#   garde      vrai GuardService (harnais d'a518 et L-602) : poursuite finie, vigile sur place, pas de capture, rachat à
#              30 s restantes, pas de vigile ni de policier pour un nouveau vol, réveil 60 s après le rachat
#   gardeoff   même déroulé sans sommeil (mesure « avant » : capture, vigile pour le 2e vol)
#   garderonde vigile de ronde figé 60 s, puis il reprend sa ronde
#   gardecatch achat pendant une capture (Catch) : figé, puis au réveil il rentre et reprend sa ronde (ni objet suivi, ni
#              départ pour qui le ramasse)
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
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
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc sleepguards (boost Robux Sleeping Guards)"
PASSES="${*:-mon-on mon-off garde gardeoff garderonde gardecatch}"
if ! [ -f "$SRC/server/Services/Guard/Sleep.luau" ] || ! grep -q "SleepGuardsBoost = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Guard/Sleep : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
L602="$NOTES/l602-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé> [corrige]
	local label="$1" file="$2" out line c f
	if [ "${3:-}" = "corrige" ]; then
		out=$(bash "$NOTES/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$file")" 2>&1)
	else
		out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	fi
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Copie de src avec SleepGuardsBoost (PROD) à la valeur voulue ; la variante Dev reste celle du fichier.
copy() { # copy <nom> <true|false>
	local dir="$TMP/src-$1"
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	perl -pi -e "s/^(\\t)SleepGuardsBoost = (true|false),/\${1}SleepGuardsBoost = $2,/" "$dir/shared/Config/Features.luau"
	# Cantin 17/12 : annonce du réveil (SleepWakeAnnounce, PROD) à la même valeur que le boost.
	perl -pi -e "s/^(\\t)SleepWakeAnnounce = (true|false),/\${1}SleepWakeAnnounce = $2,/" "$dir/shared/Config/Features.luau"
	# Boutique Robux allumée (coupe.sh la remet à false, l'état de main d'avant la sortie).
	perl -pi -e 's/^(\t)RobuxShop = false,/${1}RobuxShop = true,/' "$dir/shared/Config/Features.luau"
	if ! grep -q "^	SleepGuardsBoost = $2," "$dir/shared/Config/Features.luau"; then
		echo "  $1 : interrupteur pas posé" >&2
		return 1
	fi
	echo "$dir"
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/Guard/Sleep.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	case "$PASS" in
	mon-on | mon-off)
		V=$([ "$PASS" = "mon-on" ] && echo true || echo false)
		COPY="$(copy "$PASS" "$V")" || { failed=$((failed + 1)); continue; }
		OUT="$TMP/sg.$PASS.luau"
		{
			printf -- '--!nocheck\nSG_PASS = "%s"\n' "${PASS#mon-}"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/tests.mon.luau"
		} > "$OUT"
		run "$PASS" "$OUT"
		;;
	garde | gardeoff | garderonde | gardecatch)
		COPY="$(copy "$PASS" false)" || { failed=$((failed + 1)); continue; }
		if [ "$PASS" = "garderonde" ] || [ "$PASS" = "gardecatch" ]; then
			# Vigiles de ronde (Features.GuardDayPatrol, remis à false par coupe.sh : état de main d'avant la sortie).
			perl -pi -e 's/^(\t)GuardDayPatrol = false,/${1}GuardDayPatrol = true,/' "$COPY/shared/Config/Features.luau"
			grep -q "^	GuardDayPatrol = true," "$COPY/shared/Config/Features.luau" || { echo "  $PASS : GuardDayPatrol pas posé"; failed=$((failed + 1)); continue; }
		fi
		OUT="$TMP/sg.$PASS.luau"
		bash "$ME/assemble.sh" "$NOTES" "$COPY" "$ME/tests.garde.luau" "$PASS" > "$OUT"
		if grep -q "ShelfOpen = true" "$COPY/shared/Config/Features.luau" 2>/dev/null; then
			run "$PASS" "$OUT"
		else
			run "$PASS" "$OUT" corrige
		fi
		;;
	*)
		echo "  passe inconnue : $PASS"
		failed=$((failed + 1))
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
