#!/usr/bin/env bash
# Banc fideliteui (15/12, audit copie conforme, docs/claude/notes/2026-12-15_audit-copie-conforme.md, parties A1, A2, D) :
# Features.ProtoFidelityUi / ProtoFidelityUiDev et Config/UiMotion.ProtoFidelity : onglets (Motion.Swap), réglages (×1,35,
# Knob.Halo, clic au lâcher, ChoiceLabel), CounterPop, choix du receleur, Wiggle amorti, UI_Offline, survol de l'Icon de
# l'inventaire, RUN!. Valeurs des prototypes de Clément en littéraux ; mondes PROD, DEV, TEST, DEV avec ProtoFidelityUiDev
# coupé, PROD avec ProtoFidelityUi allumé : chaque calcul allumé et coupé ; câblage vérifié dans le texte des contrôleurs.
# Pas de « SAUTÉ » : sur un arbre sans ces changements, le banc est rouge (exprès).
# Entrée du lanceur :  "fideliteui:$REPO/tools/ironix/bancs/fideliteui-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc fideliteui (prototypes de Clément : écarts d'interface corrigés, audit du 15/12)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/fideliteui.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/UI/Motion.luau; echo client/Controllers/UI/UiAttrFx.luau; \
		for c in Inventory Rewards UpgradesList Settings Gain PawnShop Offline UiFeel; do echo "client/Controllers/${c}Controller.luau"; done; } | sort) | while read -r f; do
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
