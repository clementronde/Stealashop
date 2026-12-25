#!/usr/bin/env bash
# Banc ecrans2512 (25/12, L-1050 points 6, 7, 8, 9 et 19 ; Features.Screens2512 et StoreInfoNear). Attentes écrites à la main d'après
# docs/claude/notes/2026-12-25_retours_test_dev_clement.md et 2026-12-25_retours_shop_code.md.
#   carte      vrai PurchasedCardController (harnais de bandeau2212) : chaque ligne du tableau de Clément, caisse après les ouvertures ;
#   serveur, serveuroff   vrais MonetizationService et DataService : une carte par achat livré, jamais pour un reçu rappelé, un cadeau,
#              un essai, une passe relue à l'arrivée ; Screens2512 coupé : les packs d'argent seuls ;
#   upgrades   vrai UpgradesListController : ancien et nouvel écran de Clément, 4 et 5 défenses, allumé et coupé ;
#   trails     vrai fitCanvas d'AuraShopController, ancien et nouvel écran, allumé et coupé ;
#   odds, oddsoff         vrais RobuxShopController et ChanceView : la boutique figée derrière ODDS ;
#   panneaux, panneauxoff vrai StoreInfoController : de près seulement, au-dessus de la barre de PV ; tuto comme avant.
# Mutants : mutants.sh (MUTANT=<nom>, posé sur une copie de src).
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	NOTES="${NOTES_BANCS:-}"
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	[ -n "$NOTES" ] || for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-carte serveur serveuroff upgrades trails odds oddsoff panneaux panneauxoff}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc ecrans2512 (cartes d'achat, listes, ODDS, panneaux de magasin)"
B22="$ME/../bandeau2212-banc"; ODDS="$ME/../oddsfix-banc"; COUPE="$ME/../sortie-lot1-banc/coupe.sh"
B60="$NOTES/a62-banc/autres-bancs/a60-banc"; A75="$NOTES/a85-banc/autres-bancs/a75-banc"; P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"; H266="$NOTES/a266-banc"; A32="$NOTES/a37-banc/autres-bancs/a32-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"; S52="$NOTES/a83-banc/autres-bancs/a52-banc/stubs.luau"
for f in "$B60/stubs.luau" "$B53/stubs.luau" "$A32/setup.luau" "$A39/stubs.luau" "$S52"; do
	[ -f "$f" ] || { echo "$LABEL : faux Roblox introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
if ! grep -q "Screens2512 = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then echo "  ÉCHEC Features.Screens2512 absent"; echo "$LABEL : 1 vérification(s), 1 échec(s)"; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
CLIENT="shared client/Controllers/UI client/Controllers/Escape client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/PurchasedCardController.luau"
SERVER="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
UPG="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/SkillTreeService.luau client/Controllers/UpgradesListController.luau client/Controllers/SkillTreeController.luau client/Controllers/SkillTree client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
SHOP="shared client/Controllers/UI client/Controllers/RobuxShop client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
sources() { # <src> <chemins>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <Screens2512> : src avec l'interrupteur posé (…Dev coupé), PurchasedCard allumé, et le mutant ; pose COPY
	COPY="$TMP/src-$1"; [ -d "$COPY" ] && return 0
	cp -r "$ROOT/src" "$COPY"
	local F="$COPY/shared/Config/Features.luau"
	perl -pi -e "s/^(\\tScreens2512 = )(true|false),/\${1}$1,/; s/^(\\tPurchasedCard = )(true|false),/\${1}true,/; s/^(\\t(?:Screens2512|PurchasedCard)Dev = )true,/\${1}false,/; s/^(\\tRobuxShop = )false,/\${1}true,/; s/^(\\tServerOffersHidden(?:Dev)? = )true,/\${1}false,/" "$F"
	if ! grep -q "^	Screens2512 = $1," "$F" || ! grep -q "^	PurchasedCard = true," "$F"; then echo "  interrupteurs pas posés"; failed=$((failed + 1)); return 1; fi
	if [ -n "${MUTANT:-}" ] && ! perl "$ME/mutant.pl" "$MUTANT" "$COPY"; then echo "  mutant $MUTANT pas posé"; failed=$((failed + 1)); return 1; fi
	return 0
}
joue() { # <étiquette> <fichier>
	local out line c f
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20 | cut -c1-300; echo "  $1 : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out" | cut -c1-300; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -40 | cut -c1-300; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
}
for part in $PARTS; do
	OUT="$TMP/$part.luau"
	case "$part" in
	carte)
		copie true || continue
		{ echo 'MODE = "on"'; cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"; tr -d '\r' < "$B22/pre.luau"; sources "$COPY" "$CLIENT"
			cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
			tr -d '\r' < "$B22/carte.luau" | awk '/^print\("\\n== M\. Montant et textes"\)/ { exit } { print }' # sa mise en place seule
			tr -d '\r' < "$ME/carte.luau"; } > "$OUT"
		joue "$part" "$OUT" ;;
	serveur | serveuroff)
		if [ "$part" = serveur ]; then copie true || continue; passe=on; else copie false || continue; passe=off; fi
		{ printf -- '--!nocheck\nB_PASS = "%s"\n' "$passe"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"; cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$SERVER"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"; tr -d '\r' < "$ME/serveur.luau"; } > "$OUT"
		joue "$part" "$OUT" ;;
	upgrades)
		copie true || continue
		for s in ancien-5-on ancien-4-on neuf-4-on neuf-5-on ancien-5-off neuf-4-off neuf-5-off; do
			{ [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"; echo "SCENARIO = \"$s\""; cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau"
				sources "$COPY" "$UPG"; cat "$A32/setup.luau"; tr -d '\r' < "$ME/upgrades.luau"; } > "$OUT"
			joue "$part $s" "$OUT"
		done ;;
	trails)
		copie true || continue
		{ [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
			echo 'SWITCH = true; Enum = { ScrollingDirection = { X = "X" }, AutomaticSize = { None = "None", X = "X" } }'
			echo 'local Shared = { FindFirstChild = function(_, name) return name end }'
			sed -n '/^local UD = {}/,/^for name, make/p' "$ME/trails.luau" | tr -d '\r'
			echo 'local FIT = (function()'
			echo 'local UDim2 = UD; local function require(name) return { On = function(key) return name == "LiveFeatures" and key == "Screens2512" and SWITCH end } end'
			tr -d '\r' < "$COPY/client/Controllers/AuraShopController.luau" | awk '/^local baseCellSize/ { on = 1 } /^local function bind\(/ { exit } on { print }'
			echo 'return function() return fitCanvas end end)()'
			tr -d '\r' < "$ME/trails.luau" | awk '/^local UD = {}/ { skip = 1 } !skip { print } /^for name, make/ { skip = 0 }'; } > "$OUT"
		joue "$part" "$OUT" ;;
	odds | oddsoff)
		if [ "$part" = odds ]; then copie true || continue; v=true; else copie false || continue; v=false; fi
		{ [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"; cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"; sources "$COPY" "$SHOP"; cat "$NOTES/a208-banc/common.luau"
			echo 'VARIANTE = "on"'; echo "ODDS_ON = $v"; tr -d '\r' < "$ODDS/pre.luau"; cat "$A39/setup.luau"; tr -d '\r' < "$ME/odds.luau"; } > "$OUT"
		perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $part : uis.pl a échoué"; failed=$((failed + 1)); continue; }
		joue "$part" "$OUT" ;;
	panneaux | panneauxoff)
		copie true || continue
		{ echo "NEAR_ON = $([ "$part" = panneaux ] && echo true || echo false)"; cat "$S52"; sources "$COPY" "shared client/Controllers/StoreInfoController.luau"; tr -d '\r' < "$ME/panneaux.luau"; } > "$OUT"
		joue "$part" "$OUT" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
