#!/usr/bin/env bash
# Banc indexf2r (L-910 point 8, Cantin 15/12 ; L-917 : Index v18c, toutes les zones dans une liste, Features.IndexF2R / IndexF2RDev).
# Vrais IndexService (serveur) et IndexController (client) sur le faux Roblox du banc a207 (a117-banc/autres-bancs/a40-v3) ;
# l'écran validé est construit depuis tools/clement/f2r_ui_index_code_pret.luau (celui qui sera posé, sans aperçus) et, pour le
# scénario apercus, depuis tools/clement/f2r_ui_index_pret.luau (Preview_Zone1..6) ; f2r_gui.py : mêmes noms, classes, arbre.
# Scénarios :
#   f2r      allumé, UI_Index_F2R et UI_Index_v3 livrés : l'écran validé s'ouvre, l'ancien reste éteint ; une ZoneSection
#            clonée par zone (ordre de Config), couleurs d'en-tête, ZoneName, ZoneIcon, ZoneBar, prix de zone (LOCKED, CLAIM,
#            CLAIMED), cartes (trouvées, pas trouvées, dégradé et texte de rareté, Selected), ItemPanel, onglets (Label qui
#            descend), MUTATIONS, CLAIM ALL (N), ClaimIndexReward envoyé, ScrollThumb, fermeture
#   renomme  allumé, le même écran renommé UI_Index : lu de même
#   apercus  allumé, l'écran avec les aperçus de la maquette : Preview_* retirés, rien d'aperçu cloné
#   sansicone allumé, aucun Decal UI_Icon_Zone<n> : l'image de l'écran reste, avertissement par zone, le reste marche (L-931)
#   contrat  le contrôle de contrat de Clément (Contract/UI, Find) rejoué sur f2r_ui_index_code_pret.luau nommé UI_Index : 0 rouge
#   coupe    IndexF2R et IndexF2RDev coupés : UI_Index_v3 comme avant, l'écran validé pas touché, UI_Index éteint
#   ancien   allumé, seul UI_Index_v3 livré : comme avant
#   v19ap v19av v19nom  F-050 (Lot E) : v18c et v19 ensemble (v19 arrivée après, avant, ou les deux là au départ sous des noms
#            croisés) : la v19 (ZonePanel) s'ouvre, la v18c reste éteinte et vide
#   v19coupe IndexPreferV19 coupé, v18c puis v19 là au départ : le premier trouvé (la v18c) s'ouvre, comme avant
# Arbre sans l'interrupteur (base) : il est ajouté à la copie, le banc rougit sur ce qui n'est pas branché.
# Attentes en littéraux (textes, couleurs de la note de Clément, images de banc, tailles).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : aussi les lignes ok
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
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc indexf2r (Index validé v19 UI_Index_F2R, L-910, L-917, L-930, L-931)"
B="$NOTES/a117-banc/autres-bancs/a40-v3"
A53="$NOTES/a53-banc"
PRET="$ROOT/tools/clement/f2r_ui_index_code_pret.luau"
APERCUS="$ROOT/tools/clement/f2r_ui_index_pret.luau"
for f in "$PRET" "$APERCUS"; do
	[ -f "$f" ] || { echo "$LABEL : $f introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
done
SCENARIOS="${*:-f2r renomme apercus sansicone contrat coupe ancien v19ap v19av v19nom v19coupe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SRC="$TMP/src"
cp -r "$ROOT/src" "$SRC"
F="$SRC/shared/Config/Features.luau"
if ! grep -q "^	IndexF2R = " "$F"; then # base : interrupteur ajouté à la copie (coupé), le banc le pose
	perl -0pi -e 's/\r?\n\}\r?\n\r?\nexport type Features/\n\tIndexF2R = false,\n\tIndexF2RDev = false,\n}\n\nexport type Features/' "$F"
	grep -q "^	IndexF2R = " "$F" || { echo "$LABEL : interrupteur pas ajouté : 0 vérification(s), 1 échec(s)"; exit 1; }
fi
if ! grep -q "^	IndexPreferV19 = " "$F"; then # base : interrupteur du Lot E ajouté à la copie (coupé)
	perl -0pi -e 's/\r?\n\}\r?\n\r?\nexport type Features/\n\tIndexPreferV19 = false,\n\tIndexPreferV19Dev = false,\n}\n\nexport type Features/' "$F"
fi
python -X utf8 "$ME/f2r_gui.py" "$(cygpath -w "$PRET")" "$(cygpath -w "$TMP/gui.luau")" >/dev/null || { echo "$LABEL : f2r_gui.py en échec : 0 vérification(s), 1 échec(s)"; exit 1; }
python -X utf8 "$ME/f2r_gui.py" "$(cygpath -w "$APERCUS")" "$(cygpath -w "$TMP/gui-apercus.luau")" buildIndexF2RPreviewGui >/dev/null || { echo "$LABEL : f2r_gui.py (aperçus) en échec : 0 vérification(s), 1 échec(s)"; exit 1; }
INDEX_FILES="shared server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/PvPService.luau server/Services/ContractChecker.luau server/Services/CosmeticService.luau server/Services/InventoryService.luau client/Controllers/IndexController.luau client/Controllers/UI/Motion.luau"
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
total=0
failed=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	{
		printf -- '--!nocheck\nINDEXF2R_SCENARIO = "%s"\n' "$name"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/stub-anticheat.luau" "$A53/ext51.luau" "$B/ext67.luau"
		sources "$INDEX_FILES"
		cat "$B/features.luau"
		printf 'setFeature("Index", true)\n' # pre.on d'a40-v3 sans le pack Cash10 (Ids du Creator Hub, a444)
		if [ "$name" = "coupe" ]; then
			printf 'setFeature("IndexF2R", false)\nsetFeature("IndexF2RDev", false)\n'
		else
			printf 'setFeature("IndexF2R", true)\n'
		fi
		if [ "$name" = "v19coupe" ]; then printf 'setFeature("IndexPreferV19", false)\nsetFeature("IndexPreferV19Dev", false)\n'; else printf 'setFeature("IndexPreferV19", true)\n'; fi
		cat "$B/setup.luau" "$A53/autres-bancs/compat51.luau" "$B/lib67.luau" "$TMP/gui.luau" "$TMP/gui-apercus.luau"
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$name] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
