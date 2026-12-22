#!/usr/bin/env bash
# Banc topitems2212 (Cantin 21/12 ; Features.TopItems et UpdateLogTab) : « les joueurs qui ont un gros objet » (serveur et
# tous serveurs) et l'onglet des mises à jour. Vrais TopItemsService, TopItemsController, UpdateLogController, DataService,
# DisplayService, PlotService, Loader, Motion et Config sur le faux Roblox d'a53 (harnais du banc robuxweek) ; faux :
# OrderedDataStore en mémoire (pannes et budget réglables, requêtes comptées), UserService, protections (réglables par
# joueur), LeaderboardService.IsHidden, écrans de Clément.
# Passes (copie de src par passe) :
#   on    interrupteurs allumés : tout ;
#   off   coupés : aucun store ouvert, aucun attribut, aucun bouton montré, écrans jamais touchés.
# Attentes en littéraux (codes calculés à part, en Python). TOPITEMS_MUTANT=<nom> pose un défaut dans la copie (mutants.sh).
#   bash run.sh [racine du dépôt]      PASSES="on off" ; VERBOSE=1 : sortie complète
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
LABEL="banc topitems2212 (gros objets et mises à jour, Features.TopItems, UpdateLogTab)"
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
		printf '%s\n' "$out" | tail -${TAIL:-25} | sed "s/^/[$label] /"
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
	local COPY="$1" PASS="$2" F T C V name
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	T="$COPY/server/Services/TopItemsService.luau"
	C="$COPY/shared/Config/TopItems.luau"
	[ -f "$T" ] || { echo "  arbre sans TopItemsService"; return 1; }
	V=true; [ "$PASS" = "off" ] && V=false
	for name in TopItems TopItemsDev UpdateLogTab UpdateLogTabDev; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = $V,/" "$F"
		grep -qE "^	$name = $V," "$F" || { echo "  interrupteur $name pas posé"; return 1; }
	done
	case "${TOPITEMS_MUTANT:-}" in
		"") ;;
		tri) subst "$T" 2 'return a\.Income > b\.Income' 'return a.Income < b.Income' || return 1 ;;
		protege) subst "$T" 1 'best ~= nil and not isProtected\(player\)' 'best ~= nil' || return 1 ;;
		vole) subst "$T" 1 'if data\.Items\[item\.Uid\] ~= nil then' 'if true then' || return 1 ;;
		quota) subst "$T" 1 'if written\[userId\] == code or isHidden\(userId\) then' 'if isHidden(userId) then' || return 1 ;;
		panne) subst "$T" 1 '^\tif ok then\r?\n\t\twritten\[userId\] = code' $'\tif true then\n\t\twritten[userId] = code' || return 1 ;;
		arrivee) subst "$T" 1 'now - since >= TopItems\.SettleSeconds' 'true' || return 1 ;;
		arrondi) subst "$C" 1 'math\.round\(income / unit\) \* unit' 'income' || return 1 ;;
		coupe) subst "$T" 1 'if not LiveFeatures\.On\("TopItems"\) then' 'if false then' || return 1 ;;
		*) echo "  mutant inconnu : $TOPITEMS_MUTANT"; return 1 ;;
	esac
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/TopItemsService.luau client/Controllers/TopItemsController.luau client/Controllers/UpdateLogController.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in ${PASSES:-on off}; do
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/topitems.$PASS.luau"
	{
		printf -- '--!nocheck\nTOPITEMS_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	# DataStoreService et UserService dans les services du faux Roblox (DS_FAKE, US_FAKE posés par setup.luau, lus à l'appel)
	sed -i '0,/^\t\tPlayers = Players,/s//\t\tPlayers = Players,\n\t\tDataStoreService = setmetatable({}, { __index = function(_, k) return DS_FAKE[k] end }),\n\t\tUserService = setmetatable({}, { __index = function(_, k) return US_FAKE[k] end }),/' "$OUT"
	grep -q "DS_FAKE\[k\]" "$OUT" || { echo "  $PASS : injection de DataStoreService ratée : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; }
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
