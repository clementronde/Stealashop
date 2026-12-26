#!/usr/bin/env bash
# Banc indexv20 (L-1064, Clément 26/12 ; Features.IndexV20 / IndexV20Dev) : l'Index v20 lu par IndexController et UI/IndexV20.
# Vrais IndexService (serveur), IndexController, UI/Motion et UI/IndexV20 (client) sur le faux Roblox du banc a207. L'écran est celui
# de Clément : sa table SPEC, ses attributs et sa fonction build, pris tels quels dans tools/clement/index-v20/exemple_ui_index_v20.luau.
# Scénarios (12 zones allumées, sauf dev et prod : celles du fichier) :
#   v20      allumé, UI_Index_v20 et UI_Index_F2R livrés : fonds, dispositions, cadrage, ombres, données, défilement, CLAIM, coût
#   renomme  allumé, le même écran renommé UI_Index : ouvert de même ; un vieil écran arrivé après reste éteint ; écran recréé
#   dev      réglages du fichier, dans le jeu DEV (ProductIds.IsDev) : la v20 s'ouvre avec ses 12 zones
#   coupe    IndexV20 et IndexV20Dev coupés, UI_Index_v20 livré : UI_Index_F2R comme avant, la v20 éteinte et pas touchée
#   prod     réglages du fichier (IndexV20 = false, IndexV20Dev = true) hors DEV : comme coupé
#   coupenom coupés, la v20 renommée UI_Index : ce que fait l'Index d'avant (à ne pas faire en PROD, voir le rapport)
#   absent   allumé, sans l'écran v20 : UI_Index_F2R comme avant
#   contrat  contrôle du contrat UI_Index (Contract/UI) sur l'écran v20 : 0 rouge
#   table    Config/IndexVisual = la table de Clément ; chaque objet des 12 zones y est ; le 145e objet du compteur
# Attentes en littéraux.   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : aussi les lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"
ROOT="${ROOT%/src}"
shift || true
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc indexv20 (Index v20, L-1064)"
B="$NOTES/a117-banc/autres-bancs/a40-v3"
A53="$NOTES/a53-banc"
CLEMENT="$ROOT/tools/clement/index-v20"
F2R="$ROOT/tools/ironix/bancs/indexf2r-banc/f2r_gui.py"
SCENARIOS="${*:-v20 renomme dev coupe prod coupenom absent contrat table}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SRC="$ROOT/src"
stop() { echo "$LABEL : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
[ -f "$CLEMENT/exemple_ui_index_v20.luau" ] || stop "écran de Clément introuvable"
# Écran v20 : BACKDROPS, RARITY_TEXT, SPEC et build de Clément, sans une retouche ; images nommées « img:<clé> ».
bloc() { tr -d '\r' < "$CLEMENT/exemple_ui_index_v20.luau" | awk -v a="$1" -v z="$2" 'index($0, a) == 1 { on = 1 } on { print } on && $0 == z { exit }'; }
{
	echo 'function buildIndexV20Gui(parent, screenName)'
	echo 'local Instance = InstanceAPI'
	echo 'local IMG = setmetatable({}, { __index = function(_, key) return "img:" .. key end })'
	bloc 'local BACKDROPS = {' '}'
	bloc 'local RARITY_TEXT = {' '}'
	bloc 'local SPEC = {' '	}}'
	echo 'local made = 0'
	bloc 'local function build(' 'end'
	cat <<-'FIN'
	local screen = Instance.new("ScreenGui")
	screen.Name = screenName or "UI_Index_v20"
	screen.Enabled = false
	screen.ResetOnSpawn = false
	screen:SetAttribute("UiLot", "index_v20")
	for name, key in BACKDROPS do
		screen:SetAttribute(name, IMG[key])
	end
	for name, hex in RARITY_TEXT do
		screen:SetAttribute(name, Color3.fromHex(hex))
	end
	build(SPEC, screen)
	screen:FindFirstChild("List", true).CanvasPosition = Vector2.new(0, 0) -- valeur d'origine de Roblox, absente du faux
	screen.Parent = parent
	return screen
	end
	FIN
} > "$TMP/gui20.luau"
grep -q 'n="ZonePanel"' "$TMP/gui20.luau" && grep -q 'Card_Common' "$TMP/gui20.luau" || stop "écran de Clément mal extrait"
python -X utf8 "$F2R" "$(cygpath -w "$ROOT/tools/clement/f2r_ui_index_code_pret.luau")" "$(cygpath -w "$TMP/gui.luau")" >/dev/null || stop "f2r_gui.py en échec"
INDEX_FILES="shared server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/IndexController.luau client/Controllers/UI/Motion.luau client/Controllers/UI/IndexV20.luau"
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
total=0
failed=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	{
		printf -- '--!nocheck\nSCENARIO = "%s"\n' "$name"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/stub-anticheat.luau" "$A53/ext51.luau" "$B/ext67.luau"
		tr -d '\r' < "$ME/ext.luau"
		sources "$INDEX_FILES"
		printf 'SOURCES["banc/IndexVisualClement"] = [==========[\n'
		tr -d '\r' < "$CLEMENT/IndexVisual.luau"
		printf '\n]==========]\n'
		cat "$B/features.luau"
		if [ "$name" != "prod" ] && [ "$name" != "dev" ]; then
			for zone in 7 8 9 10 11 12; do printf 'setFeature("Zone%s", true)\n' "$zone"; done
		fi
		case "$name" in
			prod) ;;
			dev) cat <<-'FIN' ;;
				do
					local key = "shared/Config/ProductIds.luau"
					local source, count = string.gsub(SOURCES[key], "IsDev = IS_DEV,", "IsDev = true,")
					assert(count == 1, "ProductIds.IsDev introuvable")
					SOURCES[key] = source
				end
			FIN
			coupe | coupenom) printf 'setFeature("IndexV20", false)\nsetFeature("IndexV20Dev", false)\n' ;;
			*) printf 'setFeature("IndexV20", true)\n' ;;
		esac
		cat "$B/setup.luau"
		printf 'moduleScript(CONTROLLERS.UI, "IndexV20", "client/Controllers/UI/IndexV20.luau")\n'
		cat "$A53/autres-bancs/compat51.luau" "$B/lib67.luau" "$TMP/gui.luau" "$TMP/gui20.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$name] /"
		echo "  $name : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|INFO" | sed "s/^/[$name] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
