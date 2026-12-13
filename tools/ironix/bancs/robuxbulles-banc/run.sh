#!/usr/bin/env bash
# Banc robuxbulles (13/12, lot ROBUX-BULLES : L-890 affichage et L-861, demandes de Clément ; Features.RobuxTierCards /
# RobuxTierCardsDev). Vrai RobuxShopController (écran v2) et vrai BubbleController sur le faux Roblox du banc a39 (comme
# serverluckstairs/boutique.sh) ; jeu DEV, boutique allumée, Ids de banc.
#   boutique on     une seule carte Server Luck (×2 ; ×4 quand un ×2 tourne ; ×8 quand un ×4 tourne ; ×8 quand un ×8
#                   tourne), jamais « Needs ×N » ni carte grisée ; une seule carte Speed et une seule Cash, palier suivant
#                   après l'achat confirmé (attribut Pass<Clé>), « MAX » au dernier palier possédé (un autre gamepass
#                   possédé garde « OWNED ») ; produits proposés au clic identiques à la passe coupée ;
#   boutique coupe  RobuxTierCardsDev = false : comme avant (×2 et ×4 ensemble quand un ×2 tourne, « Needs ×N » sans
#                   HideNext, « OWNED » au dernier palier) ; mêmes produits proposés au clic ;
#   boutique ongris / coupegris  ServerLuckHideNext coupé : allumé, toujours une seule carte et aucun « Needs » ; coupé,
#                   les trois cartes, ×4 et ×8 « Needs ×N » comme avant ;
#   bulles on       bulle payante (modèle BB_TrainBubblePaid et repli doré) : ni prix ni cadre du prix, « ×N » gardé, le
#                   clic envoie ClaimBubble (fenêtre d'achat ouverte par le serveur, comme avant) ;
#   bulles coupe    prix affiché comme avant (PriceLabel « N », repli « N » au-dessus du disque).
# Les attentes sont des littéraux (Ids de banc, textes). Arbre sans Features.RobuxTierCards : la passe s'arrête en échec.
#   bash run.sh [racine du dépôt]   PARTS="boutique bulles" ; VERBOSE=1
set -u
H="$(cd "$(dirname "$0")" && pwd)"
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
NAME="banc robuxbulles (une carte par échelle, bulle payante sans prix : L-890, L-861)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
count() {
	local name="$1" out="$2" line c f
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror|attempt to" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  $name : arrêté avant la fin"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
FILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/BubbleController.luau"
for part in ${PARTS:-boutique bulles}; do
	scs="on coupe"
	[ "$part" = "boutique" ] && scs="on coupe ongris coupegris"
	for sc in $scs; do
		OUT="$TMP/run.$part.$sc.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
			(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
			cat "$NOTES/a208-banc/common.luau"
			echo "VARIANTE = \"$sc\""
			tr -d '\r' < "$H/pre.luau"
			cat "$A39/setup.luau"
			tr -d '\r' < "$H/tests.$part.luau"
		} > "$OUT"
		if [ "$part" = "boutique" ]; then
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { count "$part $sc" "ÉCHEC uis.pl"; continue; }
		fi
		out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
		count "$part $sc" "$out"
	done
done
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
