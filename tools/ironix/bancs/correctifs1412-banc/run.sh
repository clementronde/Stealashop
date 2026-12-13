#!/usr/bin/env bash
# Comme achats1312 : la src testée est remise aux interrupteurs de main d'avant la sortie (sortie-lot1-banc/coupe.sh) ;
# chaque passe pose ensuite elle-même la boutique Robux, les packs de Speed et les deux interrupteurs des correctifs.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc correctifs1412 (14/12, points mineurs des relectures profondes du 13/12 ; Features.StarterPackToolCheck,
# SpeedAddSafe et leurs variantes …Dev ; Config/LiveFeatures.Hot : StowSaveNow).
#   on        les deux allumés : Starter Pack jamais livré sans son outil (outil refusé = tout le pack à refaire, une fois,
#             joueur parti compris) ; pack de Speed jamais redonné quand le rafraîchissement échoue ; Speed au-delà de 2^53
#             gardée (reste), infini refusé, reste oublié après une remise à zéro, rien de changé sous 2^53 ;
#   off       les deux coupés (PROD d'aujourd'hui) : le comportement d'avant, défauts compris ;
#   jumelles  vrais EventService, AdminAbuseService et PotionService : chaque accroche temporaire du revenu a sa jumelle dans
#             GetTemporaryIncomeMultiplier ; StowSaveNow (et sa variante Dev) dans LiveFeatures.Hot ;
#   preuve    coupés avec les attentes de « on », et jumelles avec la jumelle d'EventService retirée : doit échouer (preuve
#             du rouge ; pas dans les passes par défaut).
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
LABEL="banc correctifs1412 (outil du Starter Pack, Speed ajoutée protégée et au-delà de 2^53, jumelles des multiplicateurs, StowSaveNow à chaud)"
PASSES="${*:-on off jumelles}"
SWITCHES="StarterPackToolCheck SpeedAddSafe"
F0="$SRC/shared/Config/Features.luau"
for x in $SWITCHES; do
	if ! grep -q "^	$x = " "$F0" 2>/dev/null; then
		case " $PASSES " in
		*" preuve "*) ;;
		*)
			echo "$LABEL : SAUTÉ, pas de Features.$x : 0 vérification(s), 0 échec(s)"
			exit 0
			;;
		esac
	fi
done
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Copie de src : boutique Robux et packs de Speed allumés (coupe.sh peut remettre RobuxShop à false), GrantEffectLast allumé
# (valeur PROD d'aujourd'hui), les deux interrupteurs PROD des correctifs à la valeur voulue (…Dev tels quels : pas le DEV).
copy() { # copy <nom> <true|false>
	local dir="$TMP/src-$1" f x
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	f="$dir/shared/Config/Features.luau"
	perl -pi -e 's/^(\t)(RobuxShop|SpeedPacks|GrantEffectLast) = false,/${1}${2} = true,/' "$f"
	for x in RobuxShop SpeedPacks GrantEffectLast; do
		grep -q "^	$x = true," "$f" || { echo "  $1 : $x pas allumé" >&2; return 1; }
	done
	for x in $SWITCHES; do
		perl -pi -e "s/^(\\t)$x = (true|false),/\${1}$x = $2,/" "$f"
		if [ "$1" != "preuve" ] && ! grep -q "^	$x = $2," "$f"; then
			echo "  $1 : $x pas posé" >&2
			return 1
		fi
	done
	echo "$dir"
}
jumelles() { # jumelles <étiquette> <mutation : 0|1>
	local out="$TMP/jumelles.$1.luau" n k=0 bad=0
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		if [ "$2" = 1 ]; then echo "JUMELLES_MUTATION = true"; fi
		echo "SOURCES = {}"
		for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Config/Potions.luau \
			server/Services/AdminAbuseService.luau server/Services/EventService.luau server/Services/PotionService.luau; do
			printf 'SOURCES["src/%s"] = [==========[\n' "$f"
			tr -d '\r' < "$SRC/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$ME/jumelles.luau"
	} > "$out"
	run "$1" "$out"
	# StowSaveNow coupable à chaud : lu à chaque rangement (UnboxService.stowItem, live.On au moment de l'action).
	n=0
	for x in StowSaveNow StowSaveNowDev; do
		k=$((k + 1))
		if tr -d '\r' < "$SRC/shared/Config/LiveFeatures.luau" | grep -qE "^		$x = true,"; then
			[ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $x dans LiveFeatures.Hot"
		else
			[ "$2" = 1 ] || echo "[$1] ÉCHEC lu : $x absent de LiveFeatures.Hot"
			n=$((n + 1))
		fi
	done
	k=$((k + 1))
	if tr -d '\r' < "$SRC/server/Services/UnboxService.luau" | grep -q 'live.On("StowSaveNow") == true then'; then
		[ "${VERBOSE:-}" = "1" ] && echo "ok    lu : UnboxService lit StowSaveNow à chaque rangement"
	else
		echo "[$1] ÉCHEC lu : UnboxService ne lit plus StowSaveNow au rangement (à chaud impossible)"
		n=$((n + 1))
	fi
	if [ "$2" != 1 ]; then
		echo "  $1 (lu) : $k vérification(s), $n échec(s)"
		total=$((total + k))
		failed=$((failed + n))
	fi
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	case "$PASS" in
	on | off | preuve)
		V=$([ "$PASS" = "on" ] && echo true || echo false)
		COPY="$(copy "$PASS" "$V")" || { failed=$((failed + 1)); continue; }
		OUT="$TMP/c1412.$PASS.luau"
		{
			printf -- '--!nocheck\nC1412_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/tests.luau"
		} > "$OUT"
		run "$PASS" "$OUT"
		if [ "$PASS" = "preuve" ]; then
			jumelles "preuve-jumelles" 1
		fi
		;;
	jumelles)
		jumelles "jumelles" 0
		;;
	*)
		echo "  passe inconnue : $PASS"
		failed=$((failed + 1))
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
