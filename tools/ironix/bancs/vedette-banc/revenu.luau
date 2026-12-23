--!nocheck
-- Magasin vedette (Config/FeaturedStore) : $/s ajoutés par un colis garanti, avec les vrais Config du jeu (sim-v1).
--   ENV=prod RAPPORT_LUAU=tools/ironix/bancs/vedette-banc/revenu.luau bash tools/ironix/equilibrage/sim-v1/sim.sh
-- Tirage de référence de Luck P3 (toutes les réussites au crochetage, aucun boost) : rareté de l'objet à la Luck
-- RarityReference, poids à WeightReference, mutations naturelles ; facteur moyen poids × mutation tiré 200 000 fois.
-- Hypothèses : une aube toutes les DayDuration + EmptyCorridorRemaining s (NightTeleportHome vide le couloir) ; le colis
-- relevé remplace un colis tiré sous la rareté garantie ; part égale entre les joueurs du serveur.
local Jeu = charge("Outil/jeu")
local J = Jeu.Monde({ Env = OPTIONS.Env })
local P3, S, R = charge("Config/LuckP3"), charge("Config/FeaturedStore"), J.Rarities
local GUARANTEED = { "Uncommon", "Uncommon", "Rare", "Rare", "Epic", "Legendary", "Mythic" } -- littéraux du banc vedette
local rng, factor, N, factors = Jeu.Graine(1), 0, 200000, {}
for i = 1, N do
	factors[i] = J.Mutations.IncomeMultiplier(J.Mutations.Roll(rng), J.ItemWeight.Roll(rng, P3.WeightReference))
	factor += factors[i]
end
factor /= N
table.sort(factors)
local function boxIncome(box, zone)
	local total, sum = 0, 0
	for rarity, weight in J.ShelfBoxes.ContentWeights(box, P3.RarityReference, zone, true) do
		local poolWeight, income = 0, 0
		for _, item in J.Items.PoolFor(zone, rarity) do
			poolWeight += item.DrawWeight
			income += item.DrawWeight * J.Formulas.ItemIncome(item.Id)
		end
		total += weight
		sum += weight * income / poolWeight
	end
	return sum / total * factor
end
local dawns = 3600 / (J.Night.DayDuration + J.Night.EmptyCorridorRemaining)
local f = J.Format.short
print(string.format("facteur poids x mutation : moyen %.2f, median %.2f ; aubes par heure : %.2f (nuit entiere : %.2f)", factor, factors[N // 2], dawns, 3600 / (J.Night.DayDuration + J.Night.NightDuration)))
print("| Zone | Garanti | Colis moyen $/s | Colis garanti $/s | Ajoute par colis $/s | x colis moyen | stock de la zone | +$/s par heure, seul | +$/s par heure, a 6 | $ gagnes dans l'heure, seul | a 6 |")
for zone = 1, #J.Zones do
	local id, order = GUARANTEED[zone], R.ById[GUARANTEED[zone]].Order
	local mean, total, low, lowTotal = 0, 0, 0, 0
	for rarity, percent in J.ShelfBoxes.ZoneOdds[zone] do
		local value = boxIncome(rarity, zone)
		mean += percent * value
		total += percent
		if R.ById[rarity].Order < order then
			low += percent * value
			lowTotal += percent
		end
	end
	mean /= total
	low /= lowTotal
	local value = boxIncome(id, zone)
	local added = value - low
	local boxes = S.BoxesByZone[zone] or S.Boxes
	local solo = added * boxes * dawns
	print(`| {zone} | {id} | {f(mean)} | {f(value)} | {f(added)} | {string.format("%.1f", value / mean)} | +{string.format("%.0f", added * boxes / (20 * mean) * 100)} % | {f(solo)} | {f(solo / 6)} | {f(solo * 3600 / 2)} | {f(solo / 6 * 3600 / 2)} |`)
end
