#!/usr/bin/env bash
# Banc shopshield (L-981, 23/12) : cartes Shop Shield de l'écran v38 et prix des cartes à paliers centré avec son icône.
# Vrai RobuxShopController sur le faux Roblox d'a39 (comme boutiquev26). Tailles et positions relevées dans la place DEV le 23/12
# (UI_RobuxShop_v2 et UI_RobuxShop_v2_F2R), largeurs des chiffres mesurées dans Studio (Montserrat Heavy, taille 100). Ce sont des
# exemples d'écran : le code lit les tailles sur l'écran et n'en garde aucune.
#   v38      ShieldSection, bouclier en vente (Ids de BANC 9101 à 9103, posés sur la copie : aucun Id dans le dépôt) ;
#   v26      écran d'aujourd'hui, sans ShieldSection : le bouclier reste dans BoostsSection ;
#   eteint   v38, BaseShieldShop coupé ; id0 : allumé, produits pas créés ; partiel : Template_BaseShield24h absent ;
#   coupe    v38, Features.RobuxPriceCenter coupé : places de la maquette.
#   MUTANT=<n> (mutants.sh) : défaut posé dans les sources lues, le banc doit rougir. Attentes en littéraux.
#   bash run.sh [racine du dépôt]      PASSES="v38 v26 eteint id0 partiel coupe" ; VERBOSE=1 : sortie complète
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
LABEL="banc shopshield (cartes Shop Shield, prix des paliers centré)"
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
for PASS in ${PASSES:-v38 v26 eteint id0 partiel coupe}; do
	OUT="$TMP/shopshield.$PASS.luau"
	{
		printf -- '--!nocheck\nSS_PASS = "%s"\nSS_MUTANT = %s\nSS_TEXT_SERVICE = {}\n' "$PASS" "${MUTANT:-0}"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 TextService = SS_TEXT_SERVICE,/'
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
