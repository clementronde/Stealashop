#!/usr/bin/env bash
# Mutants du banc luckp3, Luck additive règle B (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire
# rougir la variante « on ». Mutants d'avant (P3 multiplicatif) : mutants.avant-additif.sh.
#   bash mutants.sh [racine du dépôt]   MUTANTS="nom1 nom2" : seulement ceux-là
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
names=("sans-D1" "D1-a-l-envers" "reference-rarete" "reference-poids" "coefficient-mutation" "somme-redevient-produit" "base-ajoutee-aux-bonus" "plafond-global-remis" "evenement-ignore" "admin-ignore" "mega-ignore" "mega-multiplie" "luck-utile-sans-moins-un" "luck-utile-multipliee" "poids-sans-bonus" "rayon-ancien-exposant" "rayon-trois-crans" "rayon-ancienne-regle" "mutations-penchant-nul" "mutations-total-ancien" "mutations-boostees-ancienne-formule" "mutations-sans-plancher" "exposant-rainbow" "tirage-mutation-avec-luck-de-rarete" "tirage-mutation-sans-plancher" "tirage-toujours-4-sur-4" "vue-sans-crochetage" "vue-mutations-sans-plancher" "vue-dose-fois-gamepass" "tirage-dose-fois-gamepass" "cadeau-du-groupe-compte" "cadeau-du-groupe-relance" "dose-jamais-finie" "evenement-fois-admin" "evenement-seul-non-publie" "compte-restreint-server-luck" "crochetage-1-5-par-reussite" "crochetage-regle-publiee-gardee" "roue-ancienne-regle" "roue-avec-evenement" "caisse-avec-evenement" "caisse-saturee" "vue-somme-apres-fausse" "cote-ancienne-regle" "texte-gamepass-ancien" "mesure-valeur-fixe" "appareil-non-borne")
files=("shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "server/Services/StoreHeistService.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/OpenLuck.luau" "shared/Config/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "server/Services/GroupGiftService.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "server/Services/EventService.luau" "shared/OpenLuck.luau" "shared/Config/Lockpick.luau" "shared/Lockpick.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ItemOdds.luau" "shared/Config/Monetization.luau" "server/Services/StoreHeistService.luau" "shared/Net/Definitions.luau")
froms=(
	'weights[rarity.Id] = weight * downgrade'
	'local downgrade = luck ^ -Rules.DowngradeExponent'
	'RarityReference = 1.66,'
	'WeightReference = 1.584,'
	'Mutation = { 0.36, 0.49, 0.64, 0.81, 1 },'
	'			if bonus > 1 then
				total += bonus
			end'
	'return if total > 0 then total else 1'
	'return if total > 0 then total else 1'
	'		add(boosts.Event)
'
	'		add(boosts.Admin)
'
	'		add(boosts.Mega)
'
	'				p3Parts.Mega = boost
				luck = p3Rule.Boosts(p3Parts)'
	'local extra = if finite(sum) and sum > 1 then sum - 1 else 0'
	'Rarity = LuckP3.Coefficient("Rarity", picks, steps) + extra,'
	'Weight = LuckP3.Coefficient("Weight", picks, steps) + extra,'
	'ShelfExponent = 1.1,'
	'ShelfMaxSteps = 2,'
	'	if rule ~= nil then
		return rule.ShelfOdds(odds, list, multiplier)'
	'MutationTilt = 0.5,'
	'local total = math.min(natural * luck, 100)'
	'if floor == nil or not finite(floor) or floor <= 0 then'
	'chances[index] = math.max(if finite(chance) then chance else 0, freeChance(entry, floor))'
	'Rainbow = 0.50,'
	'return p3.Rule.RollEffect(random, p3.Mutation,'
	'return p3.Rule.RollEffect(random, p3.Mutation, p3.MutationFloor)'
	'if picked ~= nil then picked.Hits else 0)'
	'return rule.Lucks(ChanceDetails.P3Sum(p), p.Picks)'
	'return effectLines(p3Rule(), lucks.Mutation, lucks.MutationFloor)'
	'		Dose = p.Dose,
		Pass = p.Pass,'
	'		Dose = OpenLuck.DoseFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),'
	'		Dose = OpenLuck.DoseFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),'
	'if left > 0 and not (Rewards.GroupGiftItemOn == true and LiveFeatures.On("LuckP3")) then'
	'if type(endsAt) ~= "number" or endsAt ~= endsAt or endsAt <= now then'
	'(workspace :: any):GetAttribute(OpenLuck.OwnShelfLuckAttribute) else nil'
	'Workspace:SetAttribute(LiveEvents.OwnShelfLuckAttribute, if ownLuck ~= 1 then ownLuck else nil)'
	'	return if player:GetAttribute("PaidRandomItems") == "allowed" then value else nil'
	'P3 = { LuckStep = 1, LuckMax = 4 },'
	'	if not (ok and on) then
		return Config.OnOpen
	end'
	'		return rule.Boosts(OpenLuck.P3Parts(player, false))'
	'		return rule.Boosts(OpenLuck.P3Parts(player, false))'
	'	local boost = ChanceDetails.P3Sum(parts, false)
	if boost ~= nil then'
	'	if p3Rule() ~= nil then
		-- Luck P3 : plus de saturation.'
	'		after.Dose = factor -- Luck P3 additive'
	'local weights = if p3 ~= nil then p3.ContentWeights(boxRarity, 1, zone) else ShelfBoxes.ContentWeights(boxRarity, luck, zone)'
	'Effect = if LUCK_P3_TEXTS then "×2 Luck on shelf boxes, forever · adds up" else'
	'				}, hits)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },'
)
tos=(
	'weights[rarity.Id] = weight'
	'local downgrade = luck ^ Rules.DowngradeExponent'
	'RarityReference = 1.7,'
	'WeightReference = 1.6,'
	'Mutation = { 0.6, 0.7, 0.8, 0.9, 1 },'
	'			if bonus > 1 then
				total = math.max(total, 1) * bonus
			end'
	'return total + 1'
	'return if total > 0 then math.min(total, 20) else 1'
	''
	''
	''
	'				luck *= boost'
	'local extra = if finite(sum) and sum > 1 then sum else 0'
	'Rarity = LuckP3.Coefficient("Rarity", picks, steps) * (1 + extra),'
	'Weight = LuckP3.Coefficient("Weight", picks, steps),'
	'ShelfExponent = 0.4,'
	'ShelfMaxSteps = 3,'
	'	if false then
		return rule.ShelfOdds(odds, list, multiplier)'
	'MutationTilt = 0,'
	'local total = math.min(natural * luck ^ 0.5, 100)'
	'if true then'
	'chances[index] = if finite(chance) then chance else 0'
	'Rainbow = 0.60,'
	'return p3.Rule.RollEffect(random, p3.Rarity,'
	'return p3.Rule.RollEffect(random, p3.Mutation, nil)'
	'if picked ~= nil then 4 else 4)'
	'return rule.Lucks(ChanceDetails.P3Sum(p), 4)'
	'return effectLines(p3Rule(), lucks.Mutation, nil)'
	'		Dose = (p.Dose or 1) * (p.Pass or 1),
		Pass = nil,'
	'		Dose = OpenLuck.PersonalFactorOf(player),
		Pass = nil,'
	'		Dose = OpenLuck.DoseFactorOf(player) * OpenLuck.GiftFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),'
	'if left > 0 then'
	'if type(endsAt) ~= "number" or endsAt ~= endsAt then'
	'(workspace :: any):GetAttribute("LiveEventShelfLuck") else nil'
	'Workspace:SetAttribute(LiveEvents.OwnShelfLuckAttribute, nil)'
	'	return value'
	'P3 = { LuckStep = 1.5, LuckMax = 6 },'
	'	if true then
		return Config.OnOpen
	end'
	'		return OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(player), Personal = OpenLuck.PersonalFactorOf(player) })'
	'		return rule.Boosts(OpenLuck.P3Parts(player))'
	'	local boost = ChanceDetails.P3Sum(parts)
	if boost ~= nil then'
	'	if false then
		-- Luck P3 : plus de saturation.'
	'		after.Dose = factor * (base.Pass or 1) -- Luck P3 additive'
	'local weights = ShelfBoxes.ContentWeights(boxRarity, luck, zone)'
	'Effect = if false then "×2 Luck on shelf boxes, forever · adds up" else'
	'				}, 1)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 99, Optional = true },'
)
bad=0
count=0
for i in "${!names[@]}"; do
	if [ -n "${MUTANTS:-}" ] && ! printf ' %s ' "$MUTANTS" | grep -q " ${names[$i]} "; then continue; fi
	count=$((count + 1))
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
echo "mutants luckp3 (chaque mutant doit rougir) : $count vérification(s), $bad échec(s)"
exit $((bad > 0))
