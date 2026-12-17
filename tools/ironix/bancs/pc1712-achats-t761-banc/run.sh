#!/usr/bin/env bash
# Banc pc1712-achats-t761 (17/12 tard, parcours T-761 vérifié par Claude, exception de Cantin) : Auto Collect toutes les
# 10 s sans double et repris au retour ; échelle ×2/×4/×16 Cash et VIP (×16 seul, 18,4 avec le VIP) gardée au retour ;
# Starter Pack, 10 Minutes of Speed, Crowbar et Wind en Robux : effets une fois, tous là au retour, reçus rejoués sans effet.
# Faux Roblox d'a53 et vrais services (comme boutique1412, partie serveur), sur une copie de src TELLE QU'AU COMMIT
# (interrupteurs de la PROD d'aujourd'hui, aucun coupe.sh).
#   on    src tel quel ;
#   off   Features.AutoCollectEvery et AutoCollectEveryDev coupés : encaissement chaque seconde, comme avant (section A seule) ;
#   m1 m2 m3   mutants (preuve du rouge, pas dans les passes par défaut ; chacune doit ÉCHOUER) :
#         m1 AUTO_COLLECT_SECONDS = 5 ; m2 autoCollectDue toujours vrai (chaque seconde) ; m3 paliers Cash multipliés.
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
LABEL="banc pc1712-achats-t761 (Auto Collect 10 s, échelle Cash et VIP, Starter Pack, Speed, arme et trail Robux au retour)"
PASSES="${*:-on off}"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
DSF="server/Services/DisplayService.luau"
if ! grep -q "^local AUTO_COLLECT_SECONDS = 10" "$SRC/$DSF" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas d'AUTO_COLLECT_SECONDS = 10 dans DisplayService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
mutants_red=0
run() { # run <étiquette> <fichier assemblé> ; écrit c et f
	local label="$1" file="$2" out line
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		c=0; f=1
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
prepare() { # prepare <copie> <passe>
	local COPY="$1" PASS="$2" F
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	case "$PASS" in
	off)
		perl -pi -e 's/^(\t)(AutoCollectEvery|AutoCollectEveryDev) = true,/${1}${2} = false,/' "$F"
		[ "$(grep -cE "^	(AutoCollectEvery|AutoCollectEveryDev) = false," "$F")" = "2" ] || { echo "  off : AutoCollectEvery pas coupé"; return 1; }
		;;
	m1)
		perl -pi -e 's/^local AUTO_COLLECT_SECONDS = 10\b/local AUTO_COLLECT_SECONDS = 5/' "$COPY/$DSF"
		grep -q "^local AUTO_COLLECT_SECONDS = 5" "$COPY/$DSF" || { echo "  m1 : mutant pas posé"; return 1; }
		;;
	m2)
		perl -0pi -e 's/(local function autoCollectDue\(player: Player, now: number\): boolean\r?\n)/${1}\tif true then return true end\n/' "$COPY/$DSF"
		grep -q "^	if true then return true end" "$COPY/$DSF" || { echo "  m2 : mutant pas posé"; return 1; }
		;;
	m3)
		perl -pi -e 's/^(\t\t\tresult = )math\.max\(result, factor\)/${1}result * factor/' "$COPY/shared/Config/Monetization.luau"
		grep -q "^			result = result \* factor" "$COPY/shared/Config/Monetization.luau" || { echo "  m3 : mutant pas posé"; return 1; }
		;;
	esac
	return 0
}
FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in $PASSES; do
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/pc761.$PASS.luau"
	{
		printf -- '--!nocheck\nPC_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	run "$PASS" "$OUT"
	case "$PASS" in
	m1 | m2 | m3)
		if [ "$f" -gt 0 ]; then
			mutants_red=$((mutants_red + 1))
			echo "  mutant $PASS : $c vérification(s), $f échec(s) : ROUGE comme attendu"
		else
			echo "  mutant $PASS : $c vérification(s), 0 échec : PAS ATTRAPÉ"
			failed=$((failed + 1))
		fi
		;;
	*)
		echo "  $PASS : $c vérification(s), $f échec(s)"
		total=$((total + c))
		failed=$((failed + f))
		;;
	esac
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
