#!/usr/bin/env bash
# Banc lotd1612 (chantier de fidélité du 16/12, lot D : boutique Robux, écrans F2R et gerbes d'achat). Faux Roblox d'a39
# (stubs d'a164, ext29, ext38 avec MarketplaceService), écran v2 d'a208, Net remplacé par un faux qui note les envois
# (comme boutique1612). Vrais modules : Shared, Controllers/UI (Motion, FramewispFx, SpendFx, PressedState), HudController,
# RobuxShopController, WeaponShopController, FeedbackController. Passes (X = « on » : interrupteurs du lot allumés ; « off » :
# coupés, attentes = comportement d'avant) :
#   shop-on / shop-off    F-040 : un Rays FigmaSpin n'est tourné que par FramewispFx (une seule écriture de Rotation par
#                         image, +18°/s), un Rays sans FigmaSpin par la boutique (−11,25°/s) ; coupé : deux écritures par
#                         image. F-063 Robux : lot de la caisse cliqué puis PromptProductPurchaseFinished(acheté) = gerbe
#                         RobuxBit (10 à 14 copies avec Edge, du milieu du bouton, vers le haut) ; fenêtre fermée sans
#                         achat, achat sans clic, ou coupé : aucune ; jamais de fenêtre d'achat sans clic.
#   cash-on / cash-off    F-063 argent : BuyButton d'une arme puis OwnedTools = gerbe SpendBit dans UI_WeaponShop ; refus
#                         (rien d'acheté), confirmation après 5 s, ou coupé : aucune. SpendFx seul : Confirm sans Ask = rien.
#   ui-on / ui-off        F-047 : UI_Feedback de Clément arrivé après le Start : repli détruit, écran de Clément ouvert par
#                         Open ; coupé : repli gardé et ouvert, comme avant. F-042 : BUG / IDEA à Relief et Pressed (choix
#                         enfoncé, texte entre ses deux places, aucun SelectRing) ; PressedState sur les 3 onglets
#                         d'UI_Upgrades (écart lu dans la maquette), des onglets clonés tous en relief (texte immobile) et
#                         un bouton Relief + Selected (intouché) ; coupé : rien d'écrit.
# Attentes en littéraux (positions de la maquette f2r_ui_ameliorations_pret et f2r_ui_feedback_pret, valeurs de L-338).
#   bash run.sh [racine du dépôt]      PASSES="shop-on …" ; VERBOSE=1 : sortie complète
#   Base (rouge attendu sur les passes « on ») : PASSES="shop-on cash-on ui-on" bash run.sh <copie de la base, avec src/>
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
LABEL="banc lotd1612 (rayons, gerbes d'achat, écran Feedback, Relief / Pressed)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
[ -f "$A39/setup.luau" ] || { echo "$LABEL : faux Roblox d'a39 introuvable ($A39) : 0 vérification(s), 1 échec(s)"; exit 1; }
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
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/RobuxShop client/Controllers/WeaponShopController.luau client/Controllers/FeedbackController.luau"
for PASS in ${PASSES:-shop-on shop-off cash-on cash-off ui-on ui-off}; do
	OUT="$TMP/lotd.$PASS.luau"
	{
		printf -- '--!nocheck\nLOTD_PASS = "%s"\n' "$PASS"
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
