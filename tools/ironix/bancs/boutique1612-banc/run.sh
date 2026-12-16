#!/usr/bin/env bash
# Banc boutique1612 (16/12, retours de Clément sur la boutique Robux : L-929 point 3, L-935 points 14 et 20).
# Interrupteur : Features.RobuxShopFixes1612 (et …Dev). Vrai RobuxShopController (écran v2 d'a208, faux Roblox d'a39, comme
# boutique1412 partie boutique), plus les éléments de l'écran v26 en cause : GamepassesSection.VipFeatured (BuyButton, Price,
# ItemName), Crate.BuyRow.BuyButton1 en Frame (comme la v26 : clic par InputBegan), « + » du HUD (StatsPanel.CashRow.CashPlusButton,
# StatsPanel.SpeedRow.SpeedPlusButton). Passes :
#   on    interrupteur allumé : VipFeatured achète le VIP (fenêtre du gamepass, prix lu chez Roblox), VIP retiré de la grille,
#         BuyButton du haut caché quand le VIP est possédé ; « + » : boutique ouverte sur CashSection / SpeedSection ;
#   off   coupé : VipFeatured inerte, VIP dans la grille, « + » sans effet, ombres non écrites (comme avant) ;
#   test  allumé, jeu TEST (ProductIds.PurchasesDisabled) : « Not available in test », aucune fenêtre (VIP du haut, caisse) ;
#   blocked  allumé, achats fermés sur ce client (ProductIds.PurchasesBlocked, « Pending ») : de même ;
#   alt   allumé, HUD sans CashPlusButton / SpeedPlusButton : PlusIcon de CashRow et SpeedRow pris, leurre IncomeRow.PlusIcon ignoré.
# Partout : ombres F2R_Shadow_Price (VIP du haut) et F2R_Shadow_ItemName (carte ×2 Cash) écrites allumé ; VIP du haut acheté
# exactement une fois par clic après fermeture et réouverture (mutation « fenêtre ouverte sans buy() » : rouge en test et blocked).
# Dans les deux : lots de la caisse achetés par un bouton (TextButton) ou un cadre (Frame), aucune fenêtre d'achat sans clic.
# Attentes en littéraux (Ids PROD de Config/Monetization, prix, positions du faux écran).
#   bash run.sh [racine du dépôt]      PASSES="on off test blocked alt" ; VERBOSE=1 : sortie complète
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
LABEL="banc boutique1612 (VIP du haut achetable, VIP hors grille, « + » du HUD sur Cash / Speed, lots de la caisse)"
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
for PASS in ${PASSES:-on off test blocked alt}; do
	OUT="$TMP/b1612.$PASS.luau"
	{
		printf -- '--!nocheck\nB1612_PASS = "%s"\n' "$PASS"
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
