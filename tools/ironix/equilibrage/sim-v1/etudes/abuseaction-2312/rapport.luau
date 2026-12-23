--!nocheck
-- Étude abuseaction-2312 (voir lance.sh). Trois mesures par joueur :
--   1. son revenu normal ($/s) dans sa zone (médiane au moment de chacun de ses braquages) ;
--   2. la valeur d'un événement : N caisses, au prix du receleur (Pawn.PriceFactor s de revenu de l'objet), en minutes de ce revenu ;
--      à côté, la même mesure pour N caisses volées dans un magasin de sa zone ;
--   3. l'avance prise : le même joueur (même graine), avec et sans un événement de 6 min en arrivant dans la zone (il ne fait que
--      ça pendant 6 min), comparé à l'heure de son premier braquage dans la zone suivante.
local Monde = charge("Outil/monde")
Monde.Remplace("Outil/joueur", "		local cycle = (s.t + lever) // cycleLength\n", [[
		if o.Evenement and out.Evenement == nil and s.zone == o.Evenement.Zone and s.t >= (o.Evenement.T or 0) and #s.stands > 0 then
			out.Evenement = s.t
			for i = 1, o.Evenement.Caisses do
				advance(o.Evenement.Duree / o.Evenement.Caisses / p.Flanerie, false)
				placeRaw(o.Evenement.Tire(flux(Jeu, seed, 2500000, i)))
			end
		end
		local cycle = (s.t + lever) // cycleLength
]])
local Jeu, Joueur = charge("Outil/jeu"), charge("Outil/joueur")
local J = Jeu.Monde({ Env = "dev" })
local LuckP3 = charge("LuckP3")
local CONFIG = if SOURCES["Config/EventActions"] ~= nil then charge("Config/EventActions") else nil
local CAISSES = if OPTIONS.Caisses > 0 then OPTIONS.Caisses else CONFIG.Waves
-- ExactRarity (Config/EventActions) : l'objet est de la rareté de sa caisse ; sinon la rareté de la caisse est un minimum.
local EXACTE = if OPTIONS.Exacte ~= nil then OPTIONS.Exacte else CONFIG.ExactRarity
local PROFILS = Joueur.Profils(J)

local function parmi(weights, rng, minimum)
	local total = 0
	for _, r in J.Rarities.List do
		if r.Order >= minimum then
			total += weights[r.Id] or 0
		end
	end
	local roll, dernier = rng:NextNumber() * total, nil
	for _, r in J.Rarities.List do
		local w = if r.Order >= minimum then weights[r.Id] or 0 else 0
		if w > 0 then
			dernier = r.Id
			if roll < w then
				return r.Id
			end
			roll -= w
		end
	end
	return dernier
end

-- Une caisse d'événement de la zone, ouverte à la somme de Luck `somme` (1 : aucun bonus ; METEOR SHOWER : 1,5).
local function caisse(zone, rng, somme)
	local boite = parmi(J.ShelfBoxes.ZoneOdds[zone], rng, 1)
	local x = LuckP3.EventLucks(somme)
	local voulue = if EXACTE then boite else parmi(LuckP3.ContentWeights(boite, x.Rarity, nil), rng, J.Rarities.ById[boite].Order)
	local id = nil
	for ordre = J.Rarities.ById[voulue].Order, 1, -1 do
		local rarete = J.Rarities.List[ordre].Id
		local toutes = J.Items.AllZones[rarete]
		if toutes == nil then
			local liste = (J.Items.ByZone[zone] or {})[rarete] or {}
			if #liste > 0 then
				id = liste[rng:NextInteger(1, #liste)].Id
			end
		elseif J.Rarities.Allows(zone, rarete) then
			local item = J.Items.Pick(zone, rarete, rng)
			id = if item then item.Id else nil
		end
		if id then
			break
		end
	end
	assert(id, `rien en zone {zone} pour {voulue}`)
	local mutation = LuckP3.RollEffect(rng, x.Mutation, x.MutationFloor)
	local kg = J.ItemWeight.Roll(rng, LuckP3.WeightLuck(x.Weight))
	return { Id = id, Zone = zone, Revenu = J.IncomeOf(id, mutation, kg), Source = "evenement" }
end

local function quantile(list, q)
	table.sort(list)
	return list[math.max(1, math.ceil(q * #list))]
end
local function court(x)
	return J.Format.short(x)
end
local DUREE = 360
print(`Étude abuseaction-2312 : {CAISSES} caisses par joueur et par événement de {DUREE / 60} min, {OPTIONS.Graines} parties, {OPTIONS.Tirages} événements tirés`)
for _, cas in {
	{ Nom = "débutant (zone 1)", Zone = 1, P = PROFILS.Debutant },
	{ Nom = "débutant (zone 2)", Zone = 2, P = PROFILS.Debutant },
	{ Nom = "joueur de zone 3", Zone = 3, P = PROFILS.Moyen },
	{ Nom = "joueur de zone 6", Zone = 6, P = PROFILS.Moyen },
} do
	local revenus, base, parties = {}, {}, {}
	for graine = 1, OPTIONS.Graines do
		local out = Joueur.Jouer(Jeu, J, cas.P, graine, {})
		parties[graine] = out
		for _, h in out.Heists do
			if h.HeistZone == cas.Zone and h.Before > 0 then
				table.insert(revenus, h.Before)
			end
		end
	end
	local revenu = quantile(revenus, 0.5)
	for _, somme in { 1, 1.5 } do
		local rng = Jeu.Graine(4242)
		local minutes, magasin = {}, {}
		for _ = 1, OPTIONS.Tirages do
			local total, vol = 0, 0
			for _ = 1, CAISSES do
				total += J.Pawn.PriceFactor * caisse(cas.Zone, rng, somme).Revenu
				vol += J.Pawn.PriceFactor * J.Colis(cas.Zone, rng).Revenu
			end
			table.insert(minutes, total / revenu / 60)
			table.insert(magasin, vol / revenu / 60)
		end
		local avances = {}
		for graine = 1, OPTIONS.Graines do
			local avec = Joueur.Jouer(Jeu, J, cas.P, graine, { Evenement = { Zone = cas.Zone, Caisses = CAISSES, Duree = DUREE, Tire = function(r) return caisse(cas.Zone, r, somme) end } })
			local a, b = parties[graine].Z[cas.Zone + 1].PremierBraquage, avec.Z[cas.Zone + 1].PremierBraquage
			if a and b then
				table.insert(avances, (a.T - b.T) / 60)
			end
		end
		local suivante = {}
		for graine = 1, OPTIONS.Graines do
			local a = parties[graine].Z[cas.Zone + 1].PremierBraquage
			if a then table.insert(suivante, a.T / 60) end
		end
		print(string.format("%-20s Luck ×%.1f | revenu $%s/s | %d caisses = %.1f min de revenu en médiane (P90 %.1f) ; magasin : %.1f (P90 %.1f) | zone suivante à %.0f min, avance %.1f min (P10 %.1f, P90 %.1f)",
			cas.Nom, somme, court(revenu), CAISSES, quantile(minutes, 0.5), quantile(minutes, 0.9), quantile(magasin, 0.5), quantile(magasin, 0.9), quantile(suivante, 0.5), quantile(avances, 0.5), quantile(avances, 0.1), quantile(avances, 0.9)))
	end
end
