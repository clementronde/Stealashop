#!/usr/bin/env bash
# Mutants du banc oddsfix (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire rougir la variante « on ».
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
VIEW="client/Controllers/RobuxShop/ChanceView.luau"
DETAILS="shared/ChanceDetails.luau"
names=(
	"items-toujours"
	"exemples-gardes"
	"objets-empiles"
	"chances-caisse"
	"teinte-absente"
	"teinte-fausse"
	"teinte-sans-interrupteur"
)
files=("$VIEW" "$VIEW" "$VIEW" "$DETAILS" "$VIEW" "$VIEW" "$VIEW")
variantes=(on on on on on on notint)
froms=(
	'not fix or not crate, not fix or crate'
	'			tidySection(section)'
	'					placeRows(current.items, itemRows)'
	'local percent = 100 * weights[index] / total'
	'			tintPill(frame, rarityOf(line))'
	'local color: Color3 = info.Color'
	'LiveFeatures.On("OddsRarityTint")'
)
tos=(
	'not fix or not crate, true'
	'			-- mutant'
	'					-- mutant'
	'local percent = 100 * weights[index] / total * (if index == 1 then 1.1 else 1)'
	'			-- mutant'
	'local color: Color3 = Color3.new(1, 0, 1)'
	'true'
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	F="$TMP/src/${files[$i]}" FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO} } $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/${files[$i]}"
	if [ $? -ne 0 ]; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif VARIANTES="${variantes[$i]}" bash "$H/run.sh" "$TMP" >"$TMP/out.txt" 2>&1; then
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	else
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$TMP/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC' "$TMP/out.txt" | sed 's/^ *//')"
	fi
	rm -rf "$TMP"
done
echo "mutants oddsfix : ${#names[@]} mutant(s), $bad non vu(s)"
exit $((bad > 0))
