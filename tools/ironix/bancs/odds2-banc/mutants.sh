#!/usr/bin/env bash
# Mutants du banc odds2 (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire rougir la variante « on ».
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
DETAILS="shared/ChanceDetails.luau"
MONEY="server/Services/MonetizationService.luau"
BOXES="shared/Config/ShelfBoxes.luau"
names=(
	"after-sans-gamepass"
	"vue-sans-chance-perso"
	"caisse-fixe-affichee"
	"caisse-tirage-fixe"
	"caisse-sans-cadeau"
	"caisse-objets-pas-raretes"
	"tirage-chance-sur-la-caisse"
)
files=("$DETAILS" "$DETAILS" "$DETAILS" "$MONEY" "$DETAILS" "$DETAILS" "$BOXES")
froms=(
	'pass > 1 and pass < math.huge then factor * pass else factor'
	'				combineParts.Personal = parts.Personal'
	'	local shifted = OpenLuck.StockOdds(byRarity, Rarities.List, luck)'
	'table.insert(got, drawCrate(luckOdds))'
	'local combine: any = { Table = 1, Event = nil, Server = parts.Server, Skill = parts.Skill, Gift = parts.Gift }'
	'weights[index] * math.max(shifted[rarity] or 0, 0) / base'
	'if rarity.Order > threshold then weight * boost else weight'
)
tos=(
	'pass > 1 and pass < math.huge then factor else factor'
	'				combineParts.Personal = nil'
	'	local shifted = byRarity'
	'table.insert(got, drawCrate())'
	'local combine: any = { Table = 1, Event = nil, Server = parts.Server, Skill = parts.Skill }'
	'math.max(shifted[rarity] or 0, 0) / 2'
	'if rarity.Order >= threshold then weight * boost else weight'
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO} } $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/${files[$i]}"
	if [ $? -ne 0 ]; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif VARIANTES="on" bash "$H/run.sh" "$TMP" >"$TMP/out.txt" 2>&1; then
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	else
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$TMP/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC\|arrêté' "$TMP/out.txt" | sed 's/^ *//' | cut -c1-170)"
	fi
	rm -rf "$TMP"
done
echo "mutants odds2 (chaque mutant doit rougir) : ${#names[@]} vérification(s), $bad échec(s)"
exit $((bad > 0))
