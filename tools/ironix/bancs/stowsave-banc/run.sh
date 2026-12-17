#!/usr/bin/env bash
# Banc stowsave (13/12, audit sauvegardes S1 cause 2, lot L6c ; Features.StowSaveNow / StowSaveNowDev) : un objet rapporté
# d'un braquage est sauvegardé tout de suite à son arrivée en zone safe (UnboxService.stowItem, DataService.Save), une seule
# fois par objet rangé, jamais pour un rangement refusé. Vrais UnboxService, DataService, IndexService, RewardService,
# QuestService… sur le faux Roblox d'a53 (faux ProfileStore d'ext38 : SAVE_CALLS, SAVED) et le harnais d'indextool.
#   on    StowSaveNow allumé : une sauvegarde par objet rangé, qui contient l'objet, le braquage compté et l'Index ;
#   dev   copie où StowSaveNow = false et StowSaveNowDev = true (posés par la passe depuis l'alignement du 17/12 tard : le dépôt
#         a les deux à true ; avant : run.sh.avant-alignement), Config/ProductIds.IsDev forcé : comme « on » ;
#   off   les deux coupés : aucune sauvegarde demandée, comme avant (le défaut de l'audit).
# Mesure : 6 joueurs, un objet rangé toutes les 2 s chacun pendant 60 s (bien plus vite que le jeu) = nombre d'écritures.
# STOWSAVE_FORCE=1 : passes lancées même sans l'interrupteur (preuve du rouge sur un arbre d'avant).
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
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc stowsave (objet de braquage sauvegardé tout de suite)"
if [ -z "${STOWSAVE_FORCE:-}" ] && ! grep -q "StowSaveNow = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.StowSaveNow : 0 vérification(s), 0 échec(s)"
	exit 0
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|MESURE" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/BubbleService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in ${STOWSAVE_PASSES:-on dev off}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	perl -pi -e 's/^(\t)Index = (true|false),/${1}Index = true,/' "$F"
	# carrynotlost (14/12) : banc de StowSaveNow, CarryNeverLost coupé dans toutes les passes (rangement au-delà du plafond : banc carrynotlost).
	perl -pi -e 's/^(\t)(CarryNeverLost|CarryNeverLostDev) = (true|false),/${1}${2} = false,/' "$F"
	case "$PASS" in
		on) perl -pi -e 's/^(\t)StowSaveNow = (true|false),/${1}StowSaveNow = true,/' "$F" ;;
		off) perl -pi -e 's/^(\t)(StowSaveNow|StowSaveNowDev) = (true|false),/${1}${2} = false,/' "$F" ;;
		dev) perl -pi -e 's/^(\t)StowSaveNow = (true|false),/${1}StowSaveNow = false,/; s/^(\t)StowSaveNowDev = (true|false),/${1}StowSaveNowDev = true,/' "$F"
			perl -pi -e 's/^(\s*)IsDev = IS_DEV,/$1IsDev = true,/' "$COPY/shared/Config/ProductIds.luau"
			if ! grep -q "IsDev = true," "$COPY/shared/Config/ProductIds.luau"; then echo "  dev : IsDev pas forcé"; failed=$((failed + 1)); continue; fi ;;
	esac
	if [ -z "${STOWSAVE_FORCE:-}" ]; then
		want=$([ "$PASS" = "off" ] && echo "false false" || ([ "$PASS" = "on" ] && echo "true true" || echo "false true"))
		got="$(grep -oE "^	StowSaveNow = (true|false)," "$F" | grep -oE "true|false") $(grep -oE "^	StowSaveNowDev = (true|false)," "$F" | grep -oE "true|false")"
		if [ "$got" != "$want" ]; then echo "  $PASS : interrupteurs pas posés ($got au lieu de $want)"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/stowsave.$PASS.luau"
	{
		printf -- '--!nocheck\nSS_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
