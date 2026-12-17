#!/usr/bin/env bash
# Banc telephone (Cantin 17/12 tard : sur téléphone, la barre du bas passe de 7 cases à 5 au clic sur un objet) :
# Features.HotbarPhoneFix / HotbarPhoneFixDev et le vrai Controllers/HotbarController (vrais Shared, faux InventoryController
# et faux UI/Motion, faux Roblox du banc alertclic avec une boucle de 0,25 s relancée à la main). Appareil connu comme
# téléphone après le premier dessin : allumé, la barre prend 4 cases + sac au tour suivant, sans clic ; coupé, 6 + sac
# jusqu'au changement d'inventaire (comme avant). Mondes PROD, DEV, TEST, DEV avec HotbarPhoneFixDev coupé, PROD avec
# HotbarPhoneFix allumé. Attentes en littéraux (SlotCount 6, TouchSlotCount 4 : relevé de la place DEV du 17/12).
# Pas de « SAUTÉ » : sur un arbre sans ces changements, le banc est rouge (exprès).
# Entrée du lanceur :  "telephone:$REPO/tools/ironix/bancs/telephone-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc telephone (barre du bas : nombre de cases qui suit l'appareil, HotbarPhoneFix)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/telephone.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/HotbarController.luau; } | sort) | while read -r f; do
		[ -f "$SRC/$f" ] || continue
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
