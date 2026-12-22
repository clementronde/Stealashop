#!/usr/bin/env bash
# Banc caisse5 (L-985, Cantin 22/12 : « on passe à 5 objets comme Clément le propose » ; Features.ExclusiveCrateFive / …Dev) :
# caisse exclusive à 5 objets, 60 / 25 / 10 / 4 / 1, sans Golden Rocket, Golden Gramophone Légendaire. L'interrupteur est posé
# par passe sur une copie de src : le banc reste valable le jour où le dépôt l'allume.
#   serveur (tests-serveur.luau, harnais de robuxcrate) : cinq, coupee, devseul (…Dev seul dans un jeu vu comme la PROD = coupée),
#     devjeu (…Dev seul dans le vrai jeu DEV : GameId et Ids du DEV = 5 objets) ;
#     contenu, revenu des possesseurs, aucun autre tirage, chances montrées = tirées à ×1, ×2, ×2,5, ×3, ×5, vrais achats, cote de
#     l'ouverture, achat payé avant la bascule (dette et reçu tardif), fusée possédée posée, encaissée et vendue (vrais
#     DisplayService et PawnShopService), clé Configs refusée ;
#   ecrans (tests-ecrans.luau, faux écrans d'a208) : cinq, coupee et devjeu, écrans à 6 et à 5 cases, boutique et caisse du hub :
#     autant de cases que d'objets = vendue, chances justes ; sinon pas vendue, un seul avertissement par écran.
# Mutants : mutants.sh ; bancs voisins à 5 objets : voisins.sh.
#   bash run.sh [racine du dépôt]   PARTS="serveur ecrans" PASSES="cinq coupee devseul devjeu" CELLS="6 5" MUTANT=<n> ; VERBOSE=1
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES=""
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc caisse5 (caisse exclusive à 5 objets)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
if [ ! -f "$B53/stubs.luau" ] || [ ! -f "$A39/stubs.luau" ]; then
	echo "$LABEL : arrêté, faux Roblox introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if ! grep -q '^	ExclusiveCrateFive = ' "$SRC/shared/Config/Features.luau"; then
	echo "  ÉCHEC Features.ExclusiveCrateFive absent de $ROOT"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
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
SFILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/PawnShopService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/ExclusiveShowcaseController.luau"
copie() { # copie <passe> : src avec l'interrupteur posé (et le mutant), Ids de banc
	local pass="$1" five=false dev=false
	COPY="$TMP/src-$pass"
	[ -d "$COPY" ] && return 0
	mkdir -p "$COPY"
	cp -r "$SRC/." "$COPY/"
	case "$pass" in cinq) five=true; dev=true ;; devseul|devjeu) dev=true ;; esac
	local F="$COPY/shared/Config/Features.luau" M="$COPY/shared/Config/Monetization.luau"
	perl -pi -e "s/^(\\t)ExclusiveCrateFive = (true|false),/\${1}ExclusiveCrateFive = $five,/; s/^(\\t)ExclusiveCrateFiveDev = (true|false),/\${1}ExclusiveCrateFiveDev = $dev,/; s/^(\\t)RobuxCrate = false,/\${1}RobuxCrate = true,/" "$F"
	if ! grep -q "^	ExclusiveCrateFive = $five," "$F" || ! grep -q "^	ExclusiveCrateFiveDev = $dev," "$F"; then echo "  $pass : interrupteur pas posé"; failed=$((failed + 1)); return 1; fi
	if [ -n "${MUTANT:-}" ] && ! perl "$ME/mutant.pl" "$MUTANT" "$COPY"; then echo "  $pass : mutant $MUTANT pas posé"; failed=$((failed + 1)); return 1; fi
	return 0
}
jeu() { # jeu <passe> : GameId du faux jeu (devjeu : le jeu DEV), lu par Config/GameEnv
	if [ "$1" = "devjeu" ]; then sed -E 's/^(\t+)IsLoaded = function\(\)/\1GameId = 10774974820, IsLoaded = function()/; s/^(\t*games\.client = \{)/\1 GameId = 10774974820,/'; else cat; fi
}
for PART in ${PARTS:-serveur ecrans}; do
	for PASS in ${PASSES:-cinq coupee devseul devjeu}; do
		copie "$PASS" || continue
		if [ "$PART" = "serveur" ]; then
			S="$TMP/srv-$PASS"
			mkdir -p "$S"
			cp -r "$COPY/." "$S/"
			perl -pi -e 's/(\{ Count = 1, Price = \d+, Id = )\d+ \}/${1}8301 }/; s/(\{ Count = 3, Price = \d+, Id = )\d+ \}/${1}8302 }/; s/(\{ Count = 10, Price = \d+, Id = )\d+ \}/${1}8303 }/' "$S/shared/Config/Monetization.luau"
			if [ "$(grep -cE "Count = (1|3|10), Price = [0-9]*, Id = 830[123] }" "$S/shared/Config/Monetization.luau")" != "3" ]; then echo "  serveur $PASS : Ids de banc pas posés"; failed=$((failed + 1)); continue; fi
			OUT="$TMP/serveur.$PASS.luau"
			{
				printf -- '--!nocheck\nC5_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$P584/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/' | jeu "$PASS"
				sources "$S" "$SFILES"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
				tr -d '\r' < "$ME/tests-serveur.luau"
			} > "$OUT"
			if ! grep -q "PolicyService = SERVER_POLICY" "$OUT"; then echo "  serveur $PASS : faux PolicyService pas posé"; failed=$((failed + 1)); continue; fi
			run "serveur $PASS" "$OUT"
		elif [ "$PASS" != "devseul" ]; then
			for N in ${CELLS:-6 5}; do
				OUT="$TMP/ecrans.$PASS.$N.luau"
				{
					printf -- '--!nocheck\nC5_PASS = "%s"\nC5_CELLS = %s\n' "$PASS" "$N"
					if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
					cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | jeu "$PASS"
					sources "$COPY" "$CFILES"
					cat "$NOTES/a208-banc/common.luau" | jeu "$PASS"
					tr -d '\r' < "$ME/pre-ecrans.luau"
					cat "$A39/setup.luau" | jeu "$PASS"
					tr -d '\r' < "$ME/tests-ecrans.luau"
				} > "$OUT"
				perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  ecrans $PASS $N : uis.pl en échec"; failed=$((failed + 1)); continue; }
				run "ecrans $PASS, $N cases" "$OUT"
			done
		fi
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
