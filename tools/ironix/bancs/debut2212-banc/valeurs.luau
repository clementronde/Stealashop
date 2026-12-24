--!nocheck
-- Partie « valeurs » de debut2212 (voir run.sh) : Config allumée et coupée. Monde repris du banc zone2easy. Attentes en littéraux
-- (prix 6b : étude docs/claude/notes/2026-12-12_equilibrage-debut-v4.md).
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 1e-3)
end
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame =
	ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local DEV_GAME = 10774974820 -- jeu DEV (Balance.Profiles.DevGameId)
local TEST_GAME = 10778712931 -- jeu TEST (CLAUDE.md)

-- Monde : vrais modules de src/shared dans un faux arbre ; `edit` change le texte de Config/Features.
local function world(gameId, subs)
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local replicated = { Shared = node("shared") }
	function replicated:WaitForChild(c) return assert(self[c], c) end
	function replicated:FindFirstChild() return nil end
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local shared = node("shared")
	return {
		Features = req(shared.Config.Features),
		Zones = req(shared.Config.Zones),
		Economy = req(shared.Config.Economy),
		Tools = req(shared.Config.Tools),
		AuraMerge = req(shared.Config.AuraMerge),
		Index = req(shared.Config.Index),
		Chase = req(shared.Config.Chase),
		AdvicePanel = req(shared.AdvicePanel),
		Weight = req(shared.Config.Weight),
		Tutorial = req(shared.Config.Tutorial),
		Items = req(shared.Config.Items),
		Monetization = req(shared.Config.Monetization),
		EconomyProfile = req(shared.EconomyProfile),
		Formulas = req(shared.Config.Formulas),
		Balance = req(shared.Config.Balance),
		Format = req(shared.Format),
		SkillTree = req(shared.Config.SkillTree),
	}
end

-- 24/12 (essai de Cantin) : le Hoverboard revient à la toute fin du tuto (TutoHoverboardEnd, DEV) ; TutorialGiftEarly éteint partout.
local NOMS = { "EarlyPrices", "Zone2Sign", "Zone3Sign", "Zone4Sign", "TutorialGiftEarly", "TutoHoverboardEnd" }
local function regle(valeur, dev)
	local subs = {}
	for _, nom in NOMS do
		table.insert(subs, { `\n\t{nom} = %a+,`, `\n\t{nom} = {valeur},` })
		table.insert(subs, { `\n\t{nom}Dev = %a+,`, `\n\t{nom}Dev = {dev},` })
	end
	return subs
end
local function eq(vu, voulu, quoi)
	check(vu == voulu, `{quoi} : {voulu} (vu {vu})`)
end
local function liste(vu, voulu, quoi)
	for i, v in voulu do
		eq(vu[i], v, `{quoi}[{i}]`)
	end
end

local ON = {
	{ "PROD", world(0, regle("true", "false")) },
	{ "DEV par …Dev", world(DEV_GAME, regle("false", "true")) },
	{ "fichier, DEV", world(DEV_GAME, nil) },
	{ "fichier, PROD", world(0, nil) },
}
for _, cas in ON do
	local tag, W = cas[1], cas[2]
	local T = W.Economy.Active
	liste(T.TreadmillCosts, { 150, 450, 6000, 10000, 30000, 100000, 250000, 500000, 1000000, 5300000, 9400000 }, tag .. " tapis")
	liste(T.DisplaySlotCosts, { 600, 1600, 6000, 20000, 3700000 }, tag .. " présentoirs")
	eq(T.Floor2Cost, 900000, tag .. " étage")
	liste(T.Floor2Costs, { 1600000, 7000000 }, tag .. " présentoirs de l'étage")
	eq(T.ToolPrices.Crowbar, 600000, tag .. " Crowbar")
	eq(T.ToolPrices.Plunger, 110, tag .. " Plunger (tuto)")
	eq(T.ToolPrices.Wrench, 400, tag .. " Wrench")
	eq(T.ToolPrices.StoneAxe, 210000, tag .. " StoneAxe")
	eq(T.ToolPrices.Shovel, 4700000, tag .. " Shovel")
	eq(T.CosmeticPrices.Fire, 400000, tag .. " Fire")
	eq(T.CosmeticPrices.Flame, 400000, tag .. " Flame")
	eq(W.Index.ZoneRewardCash(2), 1100000, tag .. " : récompense de l'Index de la zone 2 pas baissée")
	liste(T.SkillPrices.GlassThickness, { 1000, 15000, 7700000 }, tag .. " GlassThickness")
	liste(T.SkillPrices.GlassRegen, { 1500, 60000, 11000000 }, tag .. " GlassRegen")
	liste(T.SkillPrices.BoxLuck, { 5000, 250000, 940000000 }, tag .. " BoxLuck")
	eq(T.SkillPrices.OfflineTime1[1], 10000000, tag .. " OfflineTime1")
	eq(T.SkillPrices.OfflineTime2[1], 200e12, tag .. " OfflineTime2")
	-- 23/12 : prix vus dans Upgrades ; seul le niveau 1 d'Offline Time baisse (L-802)
	liste(W.SkillTree.ById.OfflineTime.Prices, { 10e6, 140e9, 200e12, 2.9e17 }, tag .. " Offline Time dans Upgrades")
	eq(T.Income.Common, 3, tag .. " revenu Common")
	eq(T.Income.Uncommon, 30, tag .. " revenu Uncommon")
	-- les modules qui revendent ces prix suivent la même table
	eq(W.AuraMerge.ToolPrice(W.Tools.ById.Crowbar), 1000000, tag .. " Crowbar en boutique (600K + aura fusionnée 400K)")
	eq(W.AuraMerge.ToolPrice(W.Tools.ById.Hammer), 250000000, tag .. " Hammer en boutique (40M + aura fusionnée 210M)")
	eq(T.CosmeticPrices.Lightning, 210000000, tag .. " Lightning (récompenses payées à son prix)")
	do -- prix de la boutique toujours croissants de l'arme de la zone 3 à celle de la zone 5
		local avant = 0
		for _, id in { "Crowbar", "Shovel", "CactusClub", "Pickaxe", "ShipOar", "Hammer", "Anchor" } do
			local prix = W.AuraMerge.ToolPrice(W.Tools.ById[id])
			check(prix > avant, `{tag} : {id} plus cher que l'arme d'avant ({avant} puis {prix})`)
			avant = prix
		end
	end
	liste({ W.Weight.TiersV2[1].Chance, W.Weight.TiersV2[2].Chance, W.Weight.TiersV2[4].Chance }, { 2, 8, 34 }, tag .. " poids")
	local somme = 0
	for _, t in W.Weight.TiersV2 do somme += t.Chance end
	check(near(somme, 100, 1e-6), `{tag} : somme des chances de poids 100 (vu {somme})`)
	-- panneau et rampe
	eq(W.Zones[2].SpeedRequired, 3000, tag .. " panneau zone 2")
	liste({ W.Zones[1].SpeedRequired, W.Zones[3].SpeedRequired, W.Zones[4].SpeedRequired, W.Zones[5].SpeedRequired, W.Zones[6].SpeedRequired }, { 0, 300000, 60000000, 19000000000, 30000000000000 }, tag .. " autres panneaux")
	eq(W.AdvicePanel.speedText(W.Zones[3]), "Speed 300K", tag .. " texte du panneau de la zone 3")
	eq(W.AdvicePanel.speedText(W.Zones[2]), "Speed 3K", tag .. " texte du panneau")
	eq(W.AdvicePanel.speedText(W.Zones[4]), "Speed 60M", tag .. " texte du panneau de la zone 4")
	check(W.Zones[3].GuardSpeed < W.Zones[4].GuardSpeed and W.Zones[4].GuardSpeed < W.Zones[5].GuardSpeed, tag .. " : vigile z3 < z4 < z5")
	check(W.AdvicePanel.levelOf(3000, W.Zones[2].SpeedRequired) == "Green" and W.AdvicePanel.levelOf(420, W.Zones[2].SpeedRequired) ~= "Green", tag .. " : 3 000 au vert, 420 non")
	check(W.Zones[1].GuardSpeed < W.Zones[2].GuardSpeed and W.Zones[2].GuardSpeed < W.Zones[3].GuardSpeed, tag .. " : vigile z1 < z2 < z3")
	local R = W.Chase.V3.Ramp
	check(R.Zones[2] == true and R.Zones[3] == true and R.Zones[6] == true and R.Zones[1] == nil and R.Zones[4] == nil and R.Zones[5] == nil, tag .. " : rampe en zones 2, 3 et 6 seulement")
	check(R.Margin[6].AtPanel == 3.8 and R.Margin[6].Slope == 120 and R.Margin[6].LawSlack == nil and R.Margin[3] == nil, tag .. " : zones 3 et 6 inchangées")
	-- cadeau
	local G = W.Tutorial.V5.Gift
	local tot, fin = string.find(tag, "fichier", 1, true) == nil, tag == "fichier, DEV" -- hors « fichier » : tous les interrupteurs forcés
	check(G.ItemId == (if tot or fin then "Z3_Hoverboard" else "Z3_ProjecteurGalaxie") and G.LockSeconds == (if tot or fin then 180 else 900) and G.Early == tot, tag .. " : cadeau (DEV : Hoverboard, 180 s, à la fin ; PROD : celui d'avant)")
	check(W.Items.ById.Z3_Hoverboard ~= nil and W.Items.ById.Z3_Hoverboard.Rarity == "Rare", tag .. " : Hoverboard au catalogue, Rare")
	eq(W.Formulas.RoundIncome(W.Formulas.ItemIncome("Z3_Hoverboard")), 6250, tag .. " revenu de base du Hoverboard")
	local palier = W.Monetization.OpenNowTier(180)
	check(palier ~= nil and palier.Skip == 180 and palier.Price == 39, tag .. " : Open Now à 180 s, palier de 3 min (39 R$)")
	palier = W.Monetization.OpenNowTier(60)
	check(palier ~= nil and palier.Skip == 60 and palier.Price == 19, tag .. " : Open Now à 60 s, palier d'1 min (19 R$)")
	-- 23/12 (L-821) : pendant le tuto, aucune offre Robux sur le cadeau au sol ; hors du tuto, l'offre revient
	local function joueur(etape)
		return { GetAttribute = function(_, nom) return if nom == "TutorialStep" then etape else nil end }
	end
	check(W.Monetization.LockedSkipTier(180, joueur(6)) == nil and W.Monetization.LockedSkipTierOffered(180, joueur(6)) == nil, tag .. " : tuto, pas d'Open Now")
	local offre = W.Monetization.LockedSkipTier(180, joueur(0))
	if string.find(tag, "DEV") == nil then -- dans le DEV publié, les achats Robux sont coupés (DevPublishedPurchases)
		check(offre ~= nil and offre.Price == 39 and W.Monetization.LockedSkipTier(180, joueur(nil)) ~= nil, tag .. " : hors du tuto, Open Now proposé")
	end
end

local AVANT = { { "PROD coupé", world(0, regle("false", "false")) }, { "DEV coupé", world(DEV_GAME, regle("false", "false")) } }
for _, cas in AVANT do
	local tag, W = cas[1], cas[2]
	local T = W.Economy.Active
	liste(T.TreadmillCosts, { 150, 450, 34000, 70000, 150000, 480000, 970000, 1400000, 2900000, 5300000 }, tag .. " tapis")
	liste(T.DisplaySlotCosts, { 600, 1600, 34000, 68000 }, tag .. " présentoirs")
	eq(T.Floor2Cost, 3700000, tag .. " étage")
	eq(T.Floor2Costs[1], 6200000, tag .. " étage 1")
	eq(T.ToolPrices.Crowbar, 1900000, tag .. " Crowbar")
	eq(T.CosmeticPrices.Fire, 1100000, tag .. " Fire")
	eq(W.Index.ZoneRewardCash(2), 1100000, tag .. " : récompense de l'Index de la zone 2")
	liste(T.SkillPrices.GlassThickness, { 2600, 140000 }, tag .. " GlassThickness")
	liste(T.SkillPrices.GlassRegen, { 3500, 1100000 }, tag .. " GlassRegen")
	liste(T.SkillPrices.BoxLuck, { 22000, 4600000 }, tag .. " BoxLuck")
	eq(T.SkillPrices.OfflineTime1[1], 98000000, tag .. " OfflineTime1")
	eq(T.Income.Common, 1, tag .. " Common")
	eq(T.Income.Uncommon, 25, tag .. " Uncommon")
	liste({ W.Weight.TiersV2[1].Chance, W.Weight.TiersV2[2].Chance, W.Weight.TiersV2[4].Chance }, { 6, 14, 24 }, tag .. " poids")
	eq(W.Zones[2].SpeedRequired, 15000, tag .. " panneau zone 2")
	eq(W.Zones[3].SpeedRequired, 1600000, tag .. " panneau zone 3")
	eq(W.Zones[4].SpeedRequired, 170000000, tag .. " panneau zone 4")
	eq(W.AuraMerge.ToolPrice(W.Tools.ById.Hammer), 420000000, tag .. " Hammer en boutique")
	check(W.Chase.V3.Ramp.Zones[2] == nil and W.Chase.V3.Ramp.Margin[2] == nil, tag .. " : pas de rampe en zone 2")
	local G = W.Tutorial.V5.Gift
	check(G.ItemId == "Z3_ProjecteurGalaxie" and G.LockSeconds == 900 and G.Early == false, tag .. " : cadeau d'avant (Galaxy Projector, 900 s)")
end

-- Anciens profils : la conversion rend exactement la même somme allumé ou coupé ; donc jamais moins, avec des prix plus bas.
local on, off = ON[1][2], AVANT[1][2]
for _, somme in { 10, 400, 5000, 34000, 250000, 1900000, 5e6, 3e9 } do
	for _, depuis in { 1, 2 } do
		local a, b = on.EconomyProfile.ConvertMoney(somme, depuis, 3), off.EconomyProfile.ConvertMoney(somme, depuis, 3)
		check(a == b and a > 0, `conversion de {somme} $ (table {depuis}) identique : {b} (vu {a})`)
	end
end
eq(on.Economy.ProfileTables[3].ToolPrices.Crowbar, 1900000, "repère de conversion Crowbar")
eq(on.Economy.ProfileTables[3].SpeedRequired[2], 15000, "repère de conversion Speed zone 2")
eq(on.Economy.ProfileTables[3].SpeedRequired[3], 1600000, "repère de conversion Speed zone 3")
eq(on.Economy.ProfileTables[3].SpeedRequired[4], 170000000, "repère de conversion Speed zone 4")
eq(on.Economy.ProfileTables[3].ToolPrices.Hammer, 210000000, "repère de conversion Hammer")

print(`{checks} vérification(s), {fails} échec(s)`)
