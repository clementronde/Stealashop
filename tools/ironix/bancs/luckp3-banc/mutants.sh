#!/usr/bin/env bash
# Mutants du banc luckp3, Luck additive règle B (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire
# rougir la variante « on ». Mutants d'avant (P3 multiplicatif) : mutants.avant-additif.sh.
# 23/12 (la liste dépassait 1500 s) : le banc est assemblé une seule fois par run.sh, chaque mutant est posé dans une copie du fichier
# assemblé. Deux passages : rapide (TIRAGES = 200, sans les fréquences mesurées), puis complet pour un mutant que le rapide ne voit pas.
# Aucun mutant ni contrôle en moins ; l'arbre sans mutant doit être vert aux deux passages (témoins).
#   bash mutants.sh [racine du dépôt]   MUTANTS="nom1 nom2" : seulement ceux-là
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
names=("sans-D1" "D1-a-l-envers" "reference-rarete" "reference-poids" "coefficient-mutation" "somme-redevient-produit" "base-ajoutee-aux-bonus" "plafond-global-remis" "evenement-ignore" "admin-ignore" "mega-ignore" "mega-multiplie" "luck-utile-sans-moins-un" "luck-utile-multipliee" "poids-sans-bonus" "rayon-ancien-exposant" "rayon-trois-crans" "rayon-ancienne-regle" "mutations-penchant-nul" "mutations-total-ancien" "mutations-boostees-ancienne-formule" "mutations-sans-plancher" "exposant-rainbow" "tirage-mutation-avec-luck-de-rarete" "tirage-mutation-sans-plancher" "tirage-toujours-4-sur-4" "vue-sans-crochetage" "vue-mutations-sans-plancher" "vue-dose-fois-gamepass" "tirage-dose-fois-gamepass" "cadeau-du-groupe-compte" "cadeau-du-groupe-relance" "dose-jamais-finie" "evenement-fois-admin" "evenement-seul-non-publie" "compte-restreint-server-luck" "crochetage-1-5-par-reussite" "crochetage-regle-publiee-gardee" "roue-ancienne-regle" "roue-avec-evenement" "caisse-avec-evenement" "caisse-saturee" "vue-somme-apres-fausse" "cote-ancienne-regle" "texte-gamepass-ancien" "mesure-valeur-fixe" "appareil-non-borne" "event-plancher-s-ajoute" "event-plancher-en-luck-utile" "event-coefficient-0-sur-4" "event-mutations-ancienne-formule" "event-mega-multiplie" "event-plancher-dans-la-somme" "event-tirage-publie" "event-poids-a-la-luck-montree" "event-sans-luck-rush" "pluie-server-sur-la-rarete" "pluie-mutations-sans-server" "pluie-poids-a-la-somme" "pluie-xn-toujours-tire" "vue-event-sous-la-caisse" "vue-pluie-poids-a-la-somme" "fortune-poids-a-la-somme-brute" "fourgon-montre-le-plancher-publie" "fourgon-poids-plancher-a-part" "vue-fourgon-montre-le-plancher-publie" "claim-donne-encore-la-chance" "annonce-server-luck-ancienne")
files=("shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "server/Services/StoreHeistService.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/Config/LuckP3.luau" "shared/OpenLuck.luau" "shared/Config/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/Config/LuckP3.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "server/Services/GroupGiftService.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "server/Services/EventService.luau" "shared/OpenLuck.luau" "shared/Config/Lockpick.luau" "shared/Lockpick.luau" "shared/OpenLuck.luau" "shared/OpenLuck.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "shared/ItemOdds.luau" "shared/Config/Monetization.luau" "server/Services/StoreHeistService.luau" "shared/Net/Definitions.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "shared/LuckP3.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "shared/ChanceDetails.luau" "shared/ChanceDetails.luau" "server/Services/StoreHeistService.luau" "server/Services/StoreHeistService.luau" "shared/LuckP3.luau" "shared/ChanceDetails.luau" "server/Services/GroupGiftService.luau" "shared/Config/Announce.luau")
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
	'p3.Rule.RollEffect(random, p3.Mutation,'
	'p3.Rule.RollEffect(random, p3.Mutation, p3.MutationFloor)'
	'if picked ~= nil then picked.Hits else 0)'
	'return rule.Lucks(ChanceDetails.P3Sum(p), p.Picks)'
	'return effectLines(p3Rule(), lucks.Mutation, lucks.MutationFloor)'
	'		Dose = p.Dose,
		Pass = p.Pass,'
	'		Dose = OpenLuck.DoseFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),'
	'		Dose = OpenLuck.DoseFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),'
	'if left > 0 and not LiveFeatures.On("LuckP3") then'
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
	'Effect = if LUCK_P3_TEXTS then "×2 Luck: shelf boxes, wheel & crate, forever · adds up" else'
	'				}, hits)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },'
	'rarity = math.max(rarity, minLuck / Rules.RarityReference)'
	'rarity = math.max(rarity, minLuck / Rules.RarityReference)'
	'local rarity, weight = s, s'
	'MutationFloor = if s > 1 then 1 else nil }'
	'				p3Parts.Mega = boost
				p3Sum = p3Rule.Boosts(p3Parts)'
	'opening.P3 = { Rule = p3Rule, Sum = p3Sum,'
	'nextChance ~= nil or box.Zone ~= nil, opener, store.ExactRarity, p3)'
	'StoreHeistService.BoxWeight.Fill(final, if p3 ~= nil then p3.WeightLuck else luck)'
	'		p3Parts = OpenLuck.P3Parts(player, true, true)'
	'{ Rule = p3Rule, Rarity = base.Rarity, Mutation = boosted.Mutation,'
	'Mutation = boosted.Mutation, MutationFloor = boosted.MutationFloor })'
	'StoreHeistService.BoxWeight.Fill(drawn, p3Rule.WeightLuck(base.Weight))'
	'		if p3Rule ~= nil then
			local sum = p3Rule.Boosts({ Server = OpenLuck.ServerLuckFor(nil) })'
	'weight > 0 and rarity.Order >= box.Order then'
	'Weights = weightLines(rule, base.Weight) }'
	'return roller(random, if p3 ~= nil and p3.WeightLuck ~= nil then p3.WeightLuck else luck, if mutation'
	'		luck = p3Rule.EventLucks(p3Sum, minLuck).Rarity
	elseif'
	'		weight = rarity'
	'	return { Sum = lucks.Rarity,'
	'	fresh.GroupGift = true
	if LiveFeatures.On("LuckP3") then'
	'ServerLuckDetail = if LUCK_P3_TEXTS then'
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
	'p3.Rule.RollEffect(random, p3.Rarity,'
	'p3.Rule.RollEffect(random, p3.Mutation, nil)'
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
	'Effect = if false then "×2 Luck: shelf boxes, wheel & crate, forever · adds up" else'
	'				}, 1)'
	'{ Name = "device", Kind = "int", Min = 1, Max = 99, Optional = true },'
	'rarity = rarity + minLuck / Rules.RarityReference'
	'rarity = math.max(rarity, minLuck)'
	'local rarity, weight = s - 0.4, s - 0.2'
	'MutationFloor = nil }'
	'				p3Sum *= boost'
	'opening.P3 = { Rule = p3Rule, Sum = luck,'
	'nextChance ~= nil or box.Zone ~= nil, opener, store.ExactRarity)'
	'StoreHeistService.BoxWeight.Fill(final, luck)'
	'		p3Parts = OpenLuck.P3Parts(player, false)'
	'{ Rule = p3Rule, Rarity = boosted.Rarity, Mutation = boosted.Mutation,'
	'Mutation = base.Mutation, MutationFloor = base.MutationFloor })'
	'StoreHeistService.BoxWeight.Fill(drawn, p3Rule.WeightLuck(boosted.Weight))'
	'		if false then
			local sum = p3Rule.Boosts({ Server = OpenLuck.ServerLuckFor(nil) })'
	'weight > 0 then'
	'Weights = weightLines(rule, boosted.Weight) }'
	'return roller(random, luck, if mutation'
	'		luck = math.max(p3Sum, minLuck or 1)
	elseif'
	'		weight = math.max(weight, minLuck / Rules.WeightReference)'
	'	return { Sum = math.max(sum, minLuck or 1),'
	'	fresh.GroupGift = true
	if false then'
	'ServerLuckDetail = if false then'
)
bad=0
count=0
LUAU="$HOME/.rokit/bin/luau.exe"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
VARIANTES="on" SORTIE="$T/base.luau" bash "$H/run.sh" "$ROOT" >/dev/null 2>&1
[ -s "$T/base.luau" ] || { echo "mutants luckp3 : banc pas assemblé : 0 vérification(s), 1 échec(s)"; exit 1; }
rouge() { # $1 fichier assemblé : 0 s'il est rouge (échec, ou arrêté avant la fin) ; sortie du banc dans out.txt
	"$LUAU" "$(cygpath -w "$1")" >"$T/out.txt" 2>&1
	! tr -d '\r' <"$T/out.txt" | grep -qE "^[1-9][0-9]* vérification\(s\), 0 échec\(s\)$"
}
voir() { # $1 fichier assemblé : rouge au passage rapide, sinon au passage complet
	{ echo "TIRAGES = 200"; cat "$1"; } >"$T/rapide.luau"
	rouge "$T/rapide.luau" || rouge "$1"
}
if voir "$T/base.luau"; then echo "  ÉCHEC témoin (sans mutant) : rouge"; bad=$((bad + 1)); else echo "  témoin (sans mutant) : vert"; fi
count=$((count + 1))
for i in "${!names[@]}"; do
	if [ -n "${MUTANTS:-}" ] && ! printf ' %s ' "$MUTANTS" | grep -q " ${names[$i]} "; then continue; fi
	count=$((count + 1))
	cp "$T/base.luau" "$T/mutant.luau"
	# Remplacement littéral, une fois, dans le seul fichier visé.
	if ! FICHIER="${files[$i]}" FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { ($f, $t, $p) = @ENV{qw(FROM TO FICHIER)}; $n = 0 } s{(SOURCES\["\Q$p\E"\] = \[==========\[\n)(.*?)(\n\]==========\]\n)}{ my ($a, $s, $b) = ($1, $2, $3); $n = ($s =~ s/\Q$f\E/$t/); $a . $s . $b }es; END { exit 7 unless $n }' "$T/mutant.luau"; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif voir "$T/mutant.luau"; then
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$T/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC\|attempt\|error' "$T/out.txt" | sed 's/^ *//' | cut -c1-170)"
	else
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	fi
done
echo "mutants luckp3 (chaque mutant doit rougir) : $count vérification(s), $bad échec(s)"
exit $((bad > 0))
