#!/usr/bin/env bash
# Banc boutiquev26 (16/12 tard, Cantin et Clément : « le shop n'est pas pareil que ce que Clément a sorti » ; rapport
# agents/protocole/boutique-rapport.md). Interrupteur : Features.RobuxShopV26Fixes1612 (et …Dev). Vrai RobuxShopController
# (écran v2 d'a208 sur le faux Roblox d'a39, comme boutique1612), dont GamepassesSection et BoostsSection sont refaites comme la
# v26 posée dans le DEV (tools/clement/f2r_ui_boutique_v9_code_pret.luau + boutique_v26_layouts.luau) : chaque modèle est un cadre
# Template { Shadow, Card } ; les textes ont leur ombre sœur F2R_Shadow_<Nom> ; le Template des gamepasses n'a ni Owned ni
# TitleMult ; celui des boosts a TitleMult, GainFrom, Gain, GainArrow ; Template_Cash, Template_Speed, Template_OpenNow.
# Passes :
#   on    allumé : ombres de GainFrom, Gain, TitleMult cachées avec leur texte (Lock 10 min, Sleeping Guards) ; dernier palier de Cash (×64, L-950) et
#         ×64 Speed possédés : BuyButton montré, Price « MAX », RobuxIcon caché, clic sans fenêtre ;
#   avant950  allumé, sans le catalogue de L-950 (RobuxCatalogL950, Cantin 17/12) : le dernier palier Cash est ×16, plus ×64 ;
#   off   coupé : comme avant (ombres seules visibles, bouton des derniers paliers caché).
# Partout : carte ×2 Cash (Template_Cash) inchangée (GainFrom et son ombre visibles) ; ×2 Cash (gamepass) pas possédé : prix
# et une fenêtre par clic ; Auto Collect possédé : bouton caché (la v26 n'a pas d'état « possédé » : demande à Clément).
# Attentes en littéraux (Ids PROD de Config/Monetization, prix, textes).
#   bash run.sh [racine du dépôt]      PASSES="on off" ; VERBOSE=1 : sortie complète
#   Base (rouge attendu sur les contrôles « on ») : PASSES=on bash run.sh <copie de la base, avec src/>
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
LABEL="banc boutiquev26 (ombres des textes cachés, MAX des derniers paliers sur la v26)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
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

CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
for PASS in ${PASSES:-on avant950 off}; do
	OUT="$TMP/bv26.$PASS.luau"
	{
		printf -- '--!nocheck\nBV26_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
		sources "$SRC" "$CFILES"
		cat "$NOTES/a208-banc/common.luau"
		tr -d '\r' < "$ME/pre.luau"
		cat "$A39/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
