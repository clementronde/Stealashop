#!/usr/bin/env bash
# Banc preroll1712 (lot PREROLL-1712, Cantin 17/12 : pub de chargement selon la recommandation Roblox du 14/12 ;
# Features.PreRollWait, Shared/PreRoll, DataService.loadProfile/awaitPreRoll). Le profil se charge PENDANT la pub et n'est
# donné au jeu qu'à Player.Presence = Connected ; secours 30 s depuis l'arrivée ; aucune sauvegarde écrasée.
# Vrais DataService, PlotService, PreRoll… sur le faux Roblox d'a53 (montage des bancs l911 et ref1712-preroll), copie du
# DEV de référence vue PROD (ref1712-commun/config.sh prod). Deux passes :
#   on    PreRollWait allumé (vue PROD de référence) ;
#   off   PreRollWait et PreRollWaitDev coupés (comportement d'avant).
# MUTANT=<nom> (mutants.sh) : défaut injecté dans les deux copies. Cas : tests.luau.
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
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc preroll1712 (profil chargé pendant la pub de chargement, secours 30 s)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
for f in "$P584/pre.luau" "$B53/stubs.luau" "$H266/setup266.luau" "$ME/../ref1712-commun/config.sh"; do
	[ -f "$f" ] || { echo "$LABEL : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mutate() { # mutate <copie src>
	[ -n "${MUTANT:-}" ] || return 0
	local file from to
	case "$MUTANT" in
	sequentiel) file="server/Services/DataService.luau"; from='	local arrived = os.clock() -- PREROLL-1712'; to='	local arrived = os.clock(); awaitPreRoll(player, arrived) -- mutant' ;;
	sansgarde) file="server/Services/DataService.luau"; from='	if not stays or not profile:IsActive() then'; to='	if false then' ;;
	delai120) file="shared/PreRoll.luau"; from='PreRoll.MaxWait = 30 '; to='PreRoll.MaxWait = 120 ' ;;
	logpc) file="server/Services/DataService.luau"; from='presence == "Connected" and waited >= step then'; to='presence == "Connected" and waited > 0 then' ;;
	sansplancher) file="server/Services/DataService.luau"; from='math.max(0, PreRoll.MaxWait - (os.clock() - arrived))'; to='PreRoll.MaxWait - (os.clock() - arrived)' ;;
	*) echo "mutant inconnu : $MUTANT"; exit 3 ;;
	esac
	perl -pi -e 's/\r$//' "$1/$file"
	FROM="$from" TO="$to" perl -e 'my $p = shift; open(my $h, "<:raw", $p) or exit 9; local $/; my $s = <$h>; close $h; my $n = ($s =~ s/\Q$ENV{FROM}\E/$ENV{TO}/); exit 7 unless $n; open($h, ">:raw", $p) or exit 9; print $h $s; close $h; exit 0' "$1/$file" || { echo "mutant $MUTANT pas posé"; exit 3; }
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
FILES="shared first/LoadingConfig.luau server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/AdRewardService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/TreadmillAdController.luau"
total=0; failed=0
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	bash "$ME/../ref1712-commun/config.sh" "$ROOT/src" "$COPY" prod || { echo "$LABEL : copie impossible : 0 vérification(s), 1 échec(s)"; exit 1; }
	if [ "$PASS" = "off" ]; then
		perl -pi -e 's/^(\t)PreRollWait(Dev)? = true,/${1}PreRollWait$2 = false,/' "$COPY/shared/Config/Features.luau"
		n=$(grep -cE "^	PreRollWait(Dev)? = false," "$COPY/shared/Config/Features.luau")
		[ "$n" -eq 2 ] || { echo "$LABEL : passe off, interrupteurs pas coupés ($n) : 0 vérification(s), 1 échec(s)"; exit 1; }
	fi
	mutate "$COPY"
	OUT="$TMP/preroll-$PASS.luau"
	{
		printf -- '--!nocheck\n'
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "PASS = \"$PASS\""
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -oE "^banc preroll1712 \($PASS\) : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin"
		failed=$((failed + 1))
		continue
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$total" -gt 0 ] && [ "$failed" -eq 0 ]
