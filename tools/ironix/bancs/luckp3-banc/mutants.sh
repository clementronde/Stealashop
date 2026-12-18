#!/usr/bin/env bash
# Mutants du banc luckp3 (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire rougir la variante « on ».
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
R="shared/LuckP3.luau"
C="shared/Config/LuckP3.luau"
S="server/Services/StoreHeistService.luau"
D="shared/ChanceDetails.luau"
names=("sans-D1" "D1-a-l-envers" "reference-rarete" "reference-poids" "coefficient-mutation" "evenement-ignore" "plafond-50-remis" "boosts-additifs" "rayon-sans-plafond-de-crans" "rayon-ancienne-regle" "mutation-avec-luck-de-rarete" "mutations-plafond-100" "vue-sans-crochetage" "cote-ancienne-regle" "exposant-rainbow" "tirage-toujours-4-sur-4" "caisse-saturee" "caisse-additive" "mesure-valeur-fixe" "appareil-non-borne")
files=("$R" "$R" "$C" "$C" "$C" "$C" "$R" "$C" "$R" "shared/OpenLuck.luau" "$S" "$C" "$D" "shared/ItemOdds.luau" "$C" "$S" "$D" "$D" "$S" "shared/Net/Definitions.luau")
froms=(
	'weights[rarity.Id] = weight * downgrade'
	'local downgrade = luck ^ -Rules.DowngradeExponent'
	'RarityReference = 1.66,'
	'WeightReference = 1.584,'
	'Mutation = { 0.36, 0.49, 0.64, 0.81, 1 },'
	'factor(boosts.Event, 1e-3) * factor(boosts.Gift, 1)'
	'return if finite(total) and total > 0 then total else 1'
	'return factor(boosts.Personal, 1) * factor(boosts.Server, 1) *'
	'math.min(index - (lowest :: number), Rules.ShelfMaxSteps)'
	'if ok and type(rule) == "table" and rule.On() == true then
		return rule.ShelfOdds(odds, list, multiplier)'
	'return p3.Rule.RollEffect(random, p3.Mutation,'
	'return natural * x ^ exponent'
	'return rule.Lucks(boost, p.Picks)'
	'local weights = if p3 ~= nil then p3.ContentWeights(boxRarity, 1, zone) else ShelfBoxes.ContentWeights(boxRarity, luck, zone)'
	'Rainbow = 0.50,'
	'if picked ~= nil then picked.Hits else 0)'
	'	if p3Rule() ~= nil then
		-- Luck P3 : plus de saturation.'
	'	local rule = p3Rule()
	if rule ~= nil then
		-- Luck P3 : les bonus du joueur multipliés'
	'				}, hits)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },'
)
tos=(
	'weights[rarity.Id] = weight'
	'local downgrade = luck ^ Rules.DowngradeExponent'
	'RarityReference = 1.7,'
	'WeightReference = 1.6,'
	'Mutation = { 0.6, 0.7, 0.8, 0.9, 1 },'
	'factor(boosts.Gift, 1)'
	'return if finite(total) and total > 0 then math.min(total, 50) else 1'
	'return factor(boosts.Personal, 1) + factor(boosts.Server, 1) *'
	'(index - (lowest :: number))'
	'if false then
		return rule.ShelfOdds(odds, list, multiplier)'
	'return p3.Rule.RollEffect(random, p3.Rarity,'
	'return natural * math.min(x, 100) ^ exponent'
	'return rule.Lucks(boost, 4)'
	'local weights = ShelfBoxes.ContentWeights(boxRarity, luck, zone)'
	'Rainbow = 0.60,'
	'if picked ~= nil then 4 else 4)'
	'	if false then
		-- Luck P3 : plus de saturation.'
	'	local rule = nil
	if rule ~= nil then
		-- Luck P3 : les bonus du joueur multipliés'
	'				}, 1)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 99, Optional = true },'
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO} } s/\r\n/\n/g; $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/${files[$i]}"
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
echo "mutants luckp3 (chaque mutant doit rougir) : ${#names[@]} vérification(s), $bad échec(s)"
exit $((bad > 0))
