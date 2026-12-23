#!/usr/bin/env bash
# Banc robuxweek (Cantin 18/12, L-975 ; Features.WeeklyRobuxBoard / WeeklyRobuxBoardDev) : classement de la semaine
# « TOP ROBUX WEEK » (stat WeeklyRobux). Vrais MonetizationService, WeeklyLeaderboardService, DataService, UnboxService et
# Config sur le faux Roblox d'a53 (harnais du banc cadeau, sans GiftService) ; faux : OrderedDataStore en mémoire (DS_FAKE,
# injecté dans les services du faux Roblox), LeaderboardService et LeaderboardStatueService (panneaux, statues).
# Passes (copie de src par passe) :
#   on    interrupteur allumé : reçu produit → +prix une fois ; reçu rejoué → rien de plus ; gamepass confirmé par Roblox → +prix,
#         une fois ; client menteur (fin d'achat sans possession, gamepass inconnu, produit inconnu) → rien ; écriture dans le
#         classement de la semaine, rang du joueur ; nouvelle semaine → zéro, aucune récompense de rang ;
#   off   WeeklyRobuxBoard et WeeklyRobuxBoardDev coupés : achat livré comme avant, rien compté, aucun champ Robux, aucun store ;
#   test  achats coupés (jeu TEST) : reçu refusé, rien compté.
# Attentes en littéraux (prix 29 R$ et 99 R$ écrits à la main). ROBUXWEEK_MUTANT=<nom> pose un défaut dans la copie
# (mutants.sh : chacun doit rougir).
#   bash run.sh [racine du dépôt]      PASSES="on off test" ; VERBOSE=1 : sortie complète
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
LABEL="banc robuxweek (classement TOP ROBUX WEEK, Features.WeeklyRobuxBoard)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
for f in "$B53/stubs.luau" "$H266/setup266.luau" "$P584/pre.luau" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Remplace dans un fichier de la copie ; échoue si le motif n'y est pas exactement `n` fois.
subst() { # subst <fichier> <n> <motif perl> <remplacement perl>
	local file="$1" n="$2" from="$3" to="$4" got
	got=$(FROM="$from" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$file")
	if [ "$got" != "$n" ]; then echo "  mutant ou réglage : motif « $from » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$from" TO="$to" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
prepare() { # prepare <copie> <passe>
	local COPY="$1" PASS="$2" F P S W V name
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	P="$COPY/shared/Config/ProductIds.luau"
	S="$COPY/server/Services/MonetizationService.luau"
	W="$COPY/server/Services/WeeklyLeaderboardService.luau"
	grep -q "WeeklyRobuxBoard" "$F" || { echo "  arbre sans Features.WeeklyRobuxBoard (avant L-975) : le banc montre l'absence du classement"; }
	V=true; [ "$PASS" = "off" ] && V=false
	perl -pi -e "s/^(\\t)(WeeklyRobuxBoard|WeeklyRobuxBoardDev) = (true|false),/\${1}\${2} = $V,/" "$F"
	if grep -q "WeeklyRobuxBoard" "$F" && [ "$(grep -cE "^	(WeeklyRobuxBoard|WeeklyRobuxBoardDev) = $V,\r?$" "$F")" != "2" ]; then echo "  interrupteur WeeklyRobuxBoard pas posé"; return 1; fi
	for name in RobuxShop WeeklyLeaderboards; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$F"
		grep -qE "^	$name = true," "$F" || { echo "  interrupteur $name pas posé"; return 1; }
	done
	if [ "$PASS" = "test" ]; then
		perl -pi -e 's/^local PURCHASES_OFF = IS_TEST or PURCHASES_CUT\r?$/local PURCHASES_OFF = true -- banc robuxweek : jeu TEST/' "$P"
		grep -q "^local PURCHASES_OFF = true" "$P" || { echo "  achats coupés pas posés"; return 1; }
	fi
	case "${ROBUXWEEK_MUTANT:-}" in
		"") ;;
		# le compte part à chaque reçu, rejoué compris (hors de la branche « PurchaseId tout neuf »)
		rejoue) subst "$S" 1 '^\t\t\tMonetizationService\.WeeklyRobux\(player, sale\) -- L-975 : une fois par PurchaseId[^\n]*\n' '' \
			&& subst "$S" 1 '^\tlocal saved = DataService\.SaveAsync\(player, function\(last: any\): boolean' $'\tMonetizationService.WeeklyRobux(player, sale)\n\tlocal saved = DataService.SaveAsync(player, function(last: any): boolean' || return 1 ;;
		# un gamepass déjà possédé est recompté à chaque fin d'achat
		passdouble) subst "$S" 1 'local counted = if entry ~= nil then entry\.count else not hasPass\(player, pass\.Key\)' 'local counted = true' || return 1 ;;
		# fin d'achat de gamepass crue sans vérification de Roblox
		menteur) subst "$S" 1 '^local function onGamePassPurchaseFinished\(player: Player, passId: number, wasPurchased: boolean\)\r?\n\tlocal pass = passesById\[passId\]\r?$' $'local function onGamePassPurchaseFinished(player: Player, passId: number, wasPurchased: boolean)\n\tlocal pass = passesById[passId]\n\tif pass and wasPurchased then MonetizationService.WeeklyRobux(player, pass) end' || return 1 ;;
		# pas de remise à zéro au changement de semaine
		semaine) subst "$W" 1 '^\t\tif board\.Robux ~= nil then\r?\n\t\t\tboard\.Robux = 0\r?\n\t\tend\r?\n' '' || return 1 ;;
		# interrupteur ignoré
		coupe) subst "$W" 1 'if stat ~= "WeeklyRobux" or ROBUX_ON then' 'if true then' && subst "$W" 1 'if not ENABLED or not ROBUX_ON then' 'if not ENABLED then' && subst "$W" 1 'return if ROBUX_ON then count\(board\.Robux\) else 0' 'return count(board.Robux)' || return 1 ;;
		*) echo "  mutant inconnu : $ROBUXWEEK_MUTANT"; return 1 ;;
	esac
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/WeeklyLeaderboardService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in ${PASSES:-on off test}; do
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/robuxweek.$PASS.luau"
	{
		printf -- '--!nocheck\nROBUXWEEK_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	# OrderedDataStore en mémoire dans les services du faux Roblox (DS_FAKE posé par setup.luau, lu à l'appel), comme giftvan
	sed -i '0,/^\t\tPlayers = Players,/s//\t\tPlayers = Players,\n\t\tDataStoreService = setmetatable({}, { __index = function(_, k) return DS_FAKE[k] end }),/' "$OUT"
	grep -q "DS_FAKE\[k\]" "$OUT" || { echo "  $PASS : injection de DataStoreService ratée : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; }
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
