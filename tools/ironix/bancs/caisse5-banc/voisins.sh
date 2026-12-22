#!/usr/bin/env bash
# Bancs voisins de la caisse exclusive rejoués à 5 objets (L-985) : copie de src, ExclusiveCrateFive et …Dev allumés. Leurs
# attentes à 5 objets sont écrites à la main dans chacun (branche ExclusiveCrateFive). oddsfix a des échecs anciens sur les
# offres de Luck (relevés au 22/12) : seules ses lignes sur la caisse comptent ici.
#   bash voisins.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
B="$(cd "$ME/.." && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/five"
cp -r "$ROOT/src" "$TMP/five/src"
F="$TMP/five/src/shared/Config/Features.luau"
perl -pi -e 's/^(\t)(ExclusiveCrateFive|ExclusiveCrateFiveDev) = (true|false),/$1$2 = true,/' "$F"
total=0; failed=0
if [ "$(grep -cE '^	ExclusiveCrateFive(Dev)? = true,' "$F")" != "2" ]; then echo "  interrupteur pas posé"; failed=1; fi
joue() { # joue <nom> <script> <arguments…>
	local name="$1" out line c f; shift
	out="$(VERBOSE= bash "$@" 2>&1)"
	line="$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)"
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -8; echo "  $name : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	printf '%s\n' "$out" | grep "ÉCHEC" | sed "s/^/[$name] /" | head -10
	c="${line%% *}"; f="$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')"
	echo "  $name à 5 objets : $c contrôles, $f en échec"
	total=$((total + c)); failed=$((failed + f))
}
joue robuxcrate "$B/robuxcrate-banc/run.sh" "$TMP/five"
joue odds2 "$B/odds2-banc/run.sh" "$TMP/five"
joue luckp3 "$B/luckp3-banc/run.sh" "$TMP/five"
joue v29selection "$B/v29selection-banc/run.sh" "$TMP/five" on
joue l894-caisse "$B/l894-banc/caisse.sh" "$TMP/five" on
out="$(VERBOSE=1 VARIANTES=on bash "$B/oddsfix-banc/run.sh" "$TMP/five" 2>&1)"
bons="$(printf '%s\n' "$out" | grep -v "ÉCHEC" | grep -cE "(ok|OK) .*caisse")"
rouges="$(printf '%s\n' "$out" | grep "ÉCHEC" | grep -c "caisse")"
printf '%s\n' "$out" | grep "ÉCHEC" | grep "caisse"
if [ "$bons" -lt 8 ]; then echo "  ÉCHEC oddsfix : $bons lignes sur la caisse, 8 attendues au moins"; rouges=$((rouges + 1)); fi
echo "  oddsfix (caisse seule) à 5 objets : $bons contrôles, $rouges en échec"
total=$((total + bons)); failed=$((failed + rouges))
echo "voisins de caisse5 (6 bancs à 5 objets) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))
