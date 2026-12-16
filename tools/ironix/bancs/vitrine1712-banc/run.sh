#!/usr/bin/env bash
# Banc vitrine1712 (Cantin 17/12, L-935 point 33, Clément 16/12) : la caisse exclusive du hub (ENV_Hub_ExclusiveShowcase,
# ExclusiveShowcaseController) ouvre la boutique Robux sur la section de la caisse (RobuxShopController.OpenOn, chemin des
# « + » du HUD) au lieu de la fenêtre d'achat de Roblox. Interrupteur : Features.ShowcaseOpensShop (et …Dev).
# Vrai RobuxShopController et vrai ExclusiveShowcaseController ; faux Roblox d'a39, écran v2 et caisse du hub d'a208
# (common.luau : addShowcase), comme boutique1612. Passes :
#   on      allumé : marcher sur PromptPart, puis cliquer le BuyButton du billboard : boutique ouverte, défilée sur Crate
#           (à 700 px du haut de List), aucune fenêtre d'achat ; le lot ×3 s'achète ensuite dans la boutique ;
#   off     coupé : la fenêtre d'achat du lot ×3 (Product 3744400534) au toucher et au clic, boutique fermée (comme avant) ;
#   noshop  allumé, écran UI_RobuxShop_v2 absent : la fenêtre d'achat directe (repli), une ligne dans la sortie.
# Attentes en littéraux (Id PROD du lot ×3 de Config/Monetization, positions du faux écran).
#   bash run.sh [racine du dépôt]      PASSES="on off noshop" ; VERBOSE=1 : sortie complète
#   Base (rouge attendu sur « on ») : PASSES=on bash run.sh <copie de la base, avec src/>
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
LABEL="banc vitrine1712 (caisse du hub : boutique Robux ouverte sur la caisse)"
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

CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/ExclusiveShowcaseController.luau"
for PASS in ${PASSES:-on off noshop}; do
	OUT="$TMP/v1712.$PASS.luau"
	{
		printf -- '--!nocheck\nV1712_PASS = "%s"\n' "$PASS"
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
