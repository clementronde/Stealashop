#!/usr/bin/env bash
# Banc caisseraccords (Clément 18/12, L-966 : infobulles de la caisse du hub ; Features.ShowcaseTooltip et …Dev).
# Vrai ExclusiveShowcaseController sur le faux Roblox d'a39 et la caisse du hub d'a208 (common.luau : addShowcase), billboard
# complété de ses Tooltip (nom, revenu) et d'un faux UserInputService (toucher, dernier appareil). Passes :
#   on      allumé : survol d'une case = son Tooltip seul ; sortie = caché ; toucher = ouvert ; toucher ailleurs = fermé ;
#           aucun achat ni boutique (BuyButton, PromptPart intacts) ;
#   off     ShowcaseTooltip et …Dev coupés : rien ne s'ouvre, comme avant.
#   bash run.sh [racine du dépôt]      PASSES="on off" ; VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES=""
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc caisseraccords (caisse du hub : infobulle au survol et au toucher)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
if [ ! -f "$A39/stubs.luau" ]; then
	echo "$LABEL : arrêté, faux Roblox du banc a39 introuvable ($A39) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
sources() {
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/ExclusiveShowcaseController.luau"
for PASS in ${PASSES:-on off}; do
	OUT="$TMP/cr.$PASS.luau"
	{
		printf -- '--!nocheck\nCR_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
		sources "$SRC" "$CFILES"
		cat "$NOTES/a208-banc/common.luau"
		tr -d '\r' < "$ME/pre.luau"
		cat "$A39/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
