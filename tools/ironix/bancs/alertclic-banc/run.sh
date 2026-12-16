#!/usr/bin/env bash
# Banc alertclic (L-935 point 28, Clément 16/12, Cantin 17/12 : au clic sur le « ! », l'écran concerné s'ouvre directement) :
# Features.AlertBadgeOpens / AlertBadgeOpensDev et Controllers/UI/AlertClick (vrai module, faux Roblox du banc fideliteui avec
# InputBegan et UserInputService.InputEnded) : appui sur une pastille hors du bouton = un clic du bouton, jamais deux (appui
# aussi reçu par le bouton), pas de clic après un glissé, pastille cachée, pastille d'un bouton imbriqué, doigt différent ;
# choix de l'onglet (Pick). Mondes PROD, DEV, TEST, DEV avec AlertBadgeOpensDev coupé, PROD avec AlertBadgeOpens allumé :
# chaque scénario allumé et coupé. Câblage vérifié dans le texte de Motion et des contrôleurs (boutons du HUD, onglets,
# barre d'objets, Index, Rewards, Upgrades). Attentes en littéraux.
# Pas de « SAUTÉ » : sur un arbre sans ces changements, le banc est rouge (exprès).
# Entrée du lanceur :  "alertclic:$REPO/tools/ironix/bancs/alertclic-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc alertclic (pastilles « ! » cliquables, écran ouvert à l'endroit concerné, L-935 point 28)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/alertclic.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/UI/Motion.luau; echo client/Controllers/UI/AlertClick.luau; \
		for c in Index Rewards UpgradesList Hotbar Rebirth Quest Wheel Displayed; do echo "client/Controllers/${c}Controller.luau"; done; } | sort) | while read -r f; do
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
