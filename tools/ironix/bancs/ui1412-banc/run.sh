#!/usr/bin/env bash
# Banc ui1412 (14/12) : L-853, barres créées par le code au style « barre de PV » de Clément (Features.BarsHpStyle /
# BarsHpStyleDev ; Config/BarStyle, Controllers/UI/BarStyle) et L-900, ce que le code écrivait par-dessus les écrans validés
# (Features.UiMatchMockups / UiMatchMockupsDev ; Controllers/UI/UiMatch, UI/PanelFocus et 6 contrôleurs).
# Vrais modules de src dans le faux arbre d'instances de tests.luau ; mondes PROD, DEV, TEST (fichier), DEV avec les …Dev
# coupés, PROD avec X allumés : chaque correction allumée et coupée. Attentes en littéraux.
# Entrée du lanceur :  "ui1412:$REPO/tools/ironix/bancs/ui1412-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc ui1412 (barres du code au style PV, écarts maquettes / jeu venus du code)"
if ! grep -q "UiMatchMockups = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.UiMatchMockups : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/ui1412.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; ls client/Controllers/UI/*.luau; echo client/Controllers/TutorialV4Controller.luau; \
		echo client/Controllers/RobuxShopController.luau; echo client/Controllers/OfflineController.luau; \
		echo client/Controllers/RewardsController.luau; echo client/Controllers/UpgradesListController.luau; } | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$LABEL : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | head -60 || true; fi
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$LABEL : $line"
[ "$f" = "0" ]
