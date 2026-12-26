#!/usr/bin/env bash
# Banc achatsessai (Cantin 26/12 : « les achats dans le team test » ; Features.TeamTestPurchases) : achat d'essai dans Studio, place du DEV.
# Vrais MonetizationService (TestBuy), DataService, Net et Config sur le faux Roblox d'a53 ; classement de la semaine en bouchon.
#   on          Studio, place du DEV, interrupteurs du fichier : un achat demandé est livré une fois, sans fenêtre de Roblox ;
#   coupe       pareil, interrupteur éteint : la fenêtre de Roblox, comme avant ;
#   publie      jeu DEV publié (hors Studio) ; prod, test, lab : ces jeux ouverts dans Studio ; autreplace : autre place du jeu DEV.
#               Interrupteur FORCÉ allumé : rien n'est donné sans reçu de Roblox ;
#   offres      comme « on », offres de serveur remises en boutique : l'escalier des Server Luck ;
#   opennow     vrais reçus d'Open Now à 59 et 99 R$ : objet visé, volé pendant l'achat, deux fenêtres, autre serveur : jamais de temps perdu ;
#   client      vrai RobuxShopController (écran du banc luckpaliers) : la demande part au serveur, ou la fenêtre de Roblox s'ouvre ;
#   mut-*       une garde du vrai code retirée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc achatsessai (achats d'essai dans Studio)"
if ! grep -q "TeamTestPurchases = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.TeamTestPurchases : 0 vérification(s), 0 échec(s)"
	exit 0
fi
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
subst() { # subst <fichier> <motif perl> <remplacement> : le motif doit y être exactement une fois
	local got
	got=$(FROM="$2" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$1")
	if [ "$got" != "1" ]; then echo "  mutant : motif « $2 » trouvé $got fois dans $(basename "$1")"; return 1; fi
	FROM="$2" TO="$3" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$1"
}
flag() { # flag <Features.luau> <nom> <valeur>
	perl -pi -e "s/^(\\t)$2 = (true|false),/\${1}$2 = $3,/" "$1"
	grep -qE "^	$2 = $3," "$1" || { echo "  interrupteur $2 pas posé"; return 1; }
}
jeu() { # jeu <passe> : GameId et PlaceId du faux jeu
	local id=10774974820 place=131580149465482
	case "$1" in
		prod) id=10774998269 place=121215476173365 ;;
		test) id=10778712931 place=94785952318518 ;;
		lab) id=10779757060 ;; # même place que le DEV : seul le jeu les distingue ici
		autreplace) place=1 ;;
	esac
	sed -E "s/^(\t+)IsLoaded = function\(\)/\1GameId = $id, PlaceId = $place, JobId = \"banc\", IsLoaded = function()/; s/^(\t*games\.client = \{)/\1 GameId = $id, PlaceId = $place,/"
}
prepare() { # prepare <copie> <passe> <mutant>
	local F="$1/shared/Config/Features.luau" S="$1/server/Services/MonetizationService.luau"
	cp -r "$SRC" "$1"
	flag "$F" RobuxShop true || return 1
	case "$2" in
		on | client) ;;
		offres) flag "$F" ServerOffersHidden false && flag "$F" ServerOffersHiddenDev false || return 1 ;;
		coupe | opennow) flag "$F" TeamTestPurchasesDev false || return 1 ;;
		*) flag "$F" TeamTestPurchases true || return 1 ;;
	esac
	case "$3" in
		"") ;;
		studio) subst "$S" 'return IS_STUDIO and ok and here == true' 'return ok and here == true' ;;
		place) subst "$S" ' and \(game :: any\)\.PlaceId == MonetizationService\.TestBuy\.PlaceId' '' ;;
		jeu) subst "$S" '\(require :: any\)\(Shared\.Config\.GameEnv\)\.IsDev == true and \(game :: any\)' '(game :: any)' ;;
		classement) subst "$S" 'local real = not MonetizationService\.TestBuy\.is\(purchaseId\)' 'local real = true' ;;
		trace) subst "$S" 'if real then\r?\n\t\t\tpurchases\[purchaseId\] = os\.time\(\)' $'purchases[purchaseId] = os.time()\n\t\tif real then' ;;
		etage) subst "$S" 'if pass ~= nil and pass\.Key == "ExtraStands" and Monetization\.ExtraStands\.Gate then' 'if false then' ;;
		retiree) subst "$S" ' or Monetization\.ServerOfferHidden\(product\.Key\) then' ' then' ;;
		palier) subst "$S" 'elseif sale\.product\.Luck ~= nil or sale\.product\.Server ~= nil then' 'elseif false then' ;;
		bouton) subst "$S" 'MonetizationService\.LevelSkip\.finished\(player\.UserId, id, false\)' 'local _ = nil' ;;
		chaud) subst "$S" 'MonetizationService\.Audit\.live\.OnChanged\(MonetizationService\.TestBuy\.publish\)' 'local _ = nil' ;;
		profil) subst "$S" 'tested\[pass\.Key\] = true' 'local _ = nil' ;;
		vole) subst "$S" '(?<=\[target\] ~= nil then target else )nil' 'bench' ;;
		reste) subst "$S" 'if spare >= 1 then' 'if false then' ;;
		cible) subst "$S" 'local targets = skipTargets\[player\] or \{\}' 'local targets = {}' ;;
		copie) subst "$S" '\(sale\.revenge ~= nil and proposed ~= true\)' 'false' ;;
		regle) subst "$S" 'if \(pass ~= nil and Monetization\.IsLuckPass\(pass\.Key\)\) or \(sale ~= nil and isPaidRandom\(sale\)\) then' 'if false then' ;;
		*) echo "  mutant inconnu : $3"; return 1 ;;
	esac
}
SERVICES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for NAME in ${*:-on offres opennow coupe publie prod test lab autreplace client mut-studio mut-place mut-jeu mut-classement mut-trace mut-profil mut-regle mut-etage mut-retiree mut-palier mut-bouton mut-chaud mut-copie mut-vole mut-reste mut-cible}; do
	MUT=""
	PASS="$NAME"
	case "$NAME" in
		mut-studio) MUT=studio PASS=publie ;;
		mut-place) MUT=place PASS=autreplace ;;
		mut-jeu) MUT=jeu PASS=lab ;;
		mut-vole | mut-reste | mut-cible) MUT="${NAME#mut-}" PASS=opennow ;;
		mut-palier) MUT=palier PASS=offres ;;
		mut-*) MUT="${NAME#mut-}" PASS=on ;;
	esac
	COPY="$TMP/src-$NAME"
	if ! prepare "$COPY" "$PASS" "$MUT"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/$NAME.luau"
	if [ "$PASS" = client ]; then
		{
			printf -- '--!nocheck\nLP_PASS = "deals"\nSS_TEXT_SERVICE = {}\n'
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 TextService = SS_TEXT_SERVICE,/' | jeu dev
			sources "$COPY" "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShop client/Controllers/RobuxShopController.luau"
			cat "$NOTES/a208-banc/common.luau" | jeu dev
			tr -d '\r' < "$ME/../luckpaliers-banc/pre.boutique.luau"
			cat "$A39/setup.luau" | jeu dev
			tr -d '\r' < "$ME/../luckpaliers-banc/tests.boutique.luau" | sed '/^local function own(/,$d' # l'écran et ses outils
			tr -d '\r' < "$ME/tests.client.luau"
		} > "$OUT"
		perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  client : uis.pl en échec"; failed=$((failed + 1)); continue; }
	else
		{
			printf -- '--!nocheck\nAE_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$NOTES/a584-banc/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/' | jeu "$PASS"
			sources "$COPY" "$SERVICES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$NOTES/a266-banc/setup266.luau"
			tr -d '\r' < "$ME/tests.luau"
		} > "$OUT"
	fi
	rm -rf "$COPY"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$NAME] /"
		echo "  $NAME : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	c="${line%% *}"
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ -n "$MUT" ]; then
		total=$((total + 1))
		if [ "$f" = "0" ]; then echo "  ÉCHEC $NAME : resté vert"; failed=$((failed + 1)); else echo "  $NAME : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed -E 's/^ *//' | cut -c1-150))"; fi
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$NAME] /" | head -40 || true; fi
	echo "  $NAME : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
