#!/usr/bin/env bash
# Banc luckpaliers (L-1035, Clément ; décidé par Cantin le 24/12 ; Features.LuckLadder / LuckLadderDev) : Luck permanente par paliers,
# ×2 à ×64, comme Cash et Speed. Trois parties, sur le vrai code ; attentes calculées à part (attentes.py) ou en littéraux.
#   chances   Luck comptée partout où le gamepass compte ; colis de rayon, rayon d'événement, caisse payante et roue : tiré = montré =
#             calcul à part, à chaque palier. Passes : dev et prod (le fichier tel quel dans chaque jeu ; prod : la ×2 à 199 R$, paliers
#             à l'Id 0, rien de vendu), coupe (éteint : comme avant, un palier payé compte), sansgarde (PaidEffectKept éteint aussi) ;
#   boutique  vrais RobuxShopController et ChanceView : la carte, son texte, son prix, son achat, ODDS, MAX, compte restreint, essai ;
#             écrans v38 (cartes de Clément du 24/12, puis replis) et celui d'aujourd'hui. Passes : voir tests.boutique.luau ;
#   serveur   vrai MonetizationService : achat d'un palier, retour, Id 0, caisse payante achetée avec ×4 et ×64.
# Mutants : mutants.sh.
#   bash run.sh [racine du dépôt]      PARTS="chances boutique serveur" ; PASSES="…" ; MUTANT=<n> ; VERBOSE=1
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
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc luckpaliers (Luck permanente ×2 à ×64)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
if ! grep -q '^	LuckLadder = ' "$ROOT/src/shared/Config/Features.luau"; then
	echo "  ÉCHEC Features.LuckLadder absent de $ROOT"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
SRC="$ROOT/src"
if [ -n "${MUTANT:-}" ]; then
	cp -r "$SRC" "$TMP/src"
	SRC="$TMP/src"
	perl "$ME/mutant.pl" "$MUTANT" "$SRC" || { echo "$LABEL : mutant $MUTANT pas posé, 0 vérification(s), 1 échec(s)"; exit 1; }
fi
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
sources() { # sources <liste de chemins sous src>
	(cd "$SRC" && find $1 -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
poser() { # poser <fichier assemblé> <interrupteur> <true|false> : dans la source de Config/Features
	perl -pi -e "s/^(\\t)$2 = (true|false),/\${1}$2 = $3,/" "$1"
	grep -q "^	$2 = $3," "$1" || { echo "  $2 pas posé à $3"; return 1; }
}
jeu() { # jeu <passe> : GameId et place du faux jeu (prod* : le jeu PROD, sinon le DEV)
	local id=10774974820 place=131580149465482
	case "$1" in prod*) id=10774998269 place=121215476173365 ;; esac
	sed -E "s/^(\t+)IsLoaded = function\(\)/\1GameId = $id, PlaceId = $place, IsLoaded = function()/; s/^(\t*games\.client = \{)/\1 GameId = $id,/"
}
for PART in ${PARTS:-chances boutique serveur}; do
	case "$PART" in
		chances) LIST="dev prod coupe sansgarde" ;;
		boutique) LIST="deals famille secours actuel prod prodactuel zero" ;;
		serveur) LIST="dev prod prodechelle" ;;
	esac
	for PASS in ${PASSES:-$LIST}; do
		OUT="$TMP/$PART.$PASS.luau"
		if [ "$PART" = "chances" ]; then
			{
				printf -- '--!nocheck\nPASSE = "%s"\nSOURCES = {}\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				sources "shared/Config $(cd "$SRC" && ls shared/*.luau | grep -v LiveFeatures | tr '\n' ' ') server/Services/StoreHeistService.luau server/Services/MonetizationService.luau server/Services/WheelService.luau client/Controllers/WheelController.luau"
				tr -d '\r' < "$ME/attentes.luau"
				tr -d '\r' < "$ME/tests.chances.luau"
			} > "$OUT"
			if [ "$PASS" = "coupe" ] || [ "$PASS" = "sansgarde" ]; then poser "$OUT" LuckLadderDev false || { failed=$((failed + 1)); continue; }; fi
			if [ "$PASS" = "sansgarde" ]; then { poser "$OUT" PaidEffectKept false && poser "$OUT" PaidEffectKeptDev false; } || { failed=$((failed + 1)); continue; }; fi
		elif [ "$PART" = "boutique" ]; then
			{
				printf -- '--!nocheck\nLP_PASS = "%s"\nSS_TEXT_SERVICE = {}\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 TextService = SS_TEXT_SERVICE,/' | jeu "$PASS"
				sources "shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShop client/Controllers/RobuxShopController.luau"
				cat "$NOTES/a208-banc/common.luau" | jeu "$PASS"
				tr -d '\r' < "$ME/pre.boutique.luau"
				cat "$A39/setup.luau" | jeu "$PASS"
				case "$PASS" in
					*actuel) # écran v26 et modèles de Clément du banc catalogue950 (tout ce qui précède sa section B1)
						tr -d '\r' < "$ME/../catalogue950-banc/tests.boutique.luau" | sed '/^-* B1 gamepass/,$d' | sed 's/^startClient()$/LP_AVANT()\nstartClient()/'
						tr -d '\r' < "$ME/tests.actuel.luau" ;;
					*) tr -d '\r' < "$ME/tests.boutique.luau" ;;
				esac
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  boutique $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
		else
			{
				printf -- '--!nocheck\nLP_PASS = "%s"\nC950_PASS = "on"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$NOTES/a584-banc/pre.luau"
				cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/' | jeu "$PASS"
				sources "shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox client/Controllers/VipChatTagController.luau"
				cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$NOTES/a266-banc/setup266.luau"
				tr -d '\r' < "$ME/../catalogue950-banc/pre.serveur.luau"
				tr -d '\r' < "$ME/tests.serveur.luau"
			} > "$OUT"
			for name in RobuxShop RobuxCrate; do poser "$OUT" $name true || failed=$((failed + 1)); done
			if [ "$PASS" = "prodechelle" ]; then # jour de la publication PROD (Cantin, 25/12) : l'ancien pass devient la ×8, ×2 neuve à 19 R$
				poser "$OUT" LuckLadder true || failed=$((failed + 1))
				# 26/12 : les Ids PROD sont dans Config/Monetization ; l'échelle allumée suffit à faire l'échange.
				[ "$(grep -cE 'Key = "(DoubleLuck", Id = if LUCK_TIERS then 2133098066 else 2130518376|LuckTier8", Id = if LUCK_TIERS then 2130518376 else 0),' "$OUT")" = 2 ] || { echo "  prodechelle : échange des Ids absent"; failed=$((failed + 1)); }
			fi
		fi
		run "$PART $PASS" "$OUT"
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
