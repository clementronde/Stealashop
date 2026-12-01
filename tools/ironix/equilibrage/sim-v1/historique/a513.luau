-- a513 : prix lus dans Config/Economy (table 2, ou celle du poids V2 avec A513_W), facteur par bande de prix (A513_K).
local function round2(value)
	if value <= 0 then return 0 end
	local step = 10 ^ (math.floor(math.log10(value)) - 1)
	return math.floor(value / step + 0.5) * step
end
A513_ROUND2 = round2
function A513_ECO(eco)
	local E = Config.Economy
	local T = if A513_W then E.WeightV2Table else E.Tables[2]
	local function f(p)
		if A513_K == nil or p <= 0 then return p end
		return round2(p * A513_K(p))
	end
	for i = 1, #eco.TreadCost do eco.TreadCost[i] = f(T.TreadmillCosts[i]) end
	local d = T.DisplaySlotCosts
	eco.StandCost = { f(d[1]), f(d[2]), f(d[3]), f(d[4]), f(T.Floor2Cost) }
	for _, c in T.Floor2Costs do table.insert(eco.StandCost, f(c)) end
	for _, tool in eco.Tools do tool.Price = f(T.ToolPrices[tool.Id] or 0) end
	for _, a in eco.Auras do a.Price = f(T.CosmeticPrices[a.Id] or 0) end
	for _, t in eco.Trails do t.Price = f(T.CosmeticPrices[t.Id] or 0) end
	return eco
end
function A513_PROFILS(P)
	local list = {}
	if A513_BONUS then
		local b = table.clone(P.Moyen)
		b.Id, b.Cantin = "Joueur moyen avec x3 LUCK, serveur x2 et arbre x1,5 tout le temps", { Rule = "R2", Perso = 3, Skill = 1.5, Server = 2 }
		table.insert(list, b)
		local m = table.clone(P.Moyen)
		m.Id, m.Cantin = "Joueur moyen avec x3 LUCK, serveur x8 et arbre x1,5 tout le temps", { Rule = "R2", Perso = 3, Skill = 1.5, Server = 8 }
		table.insert(list, m)
	end
	return list
end
-- A513_DUMP : écrit les prix de la table 2 × K (texte Luau à coller dans Config/Economy) et la liste avant / après.
local function num(v)
	if v == 0 then return "0" end
	if v >= 1e9 then
		local exp = math.floor(math.log10(v) + 1e-9)
		local unit = if exp >= 15 then 15 elseif exp >= 12 then 12 else 9
		local m = v / 10 ^ unit
		local s = string.format("%.2f", m):gsub("0+$", ""):gsub("%.$", "")
		return s .. "e" .. unit
	end
	local s = string.format("%d", math.floor(v + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1_"):reverse()
	return (out:gsub("^_", ""))
end
function A513_DUMPT()
	local T = Config.Economy.Tables[2]
	local function f(p) if A513_K == nil or p <= 0 then return p end return A513_ROUND2(p * A513_K(p)) end
	local function list(t) local o = {} for i, v in t do o[i] = num(f(v)) end return "{ " .. table.concat(o, ", ") .. " }" end
	local function keyed(t, order) local o = {} for _, k in order do if t[k] ~= nil then table.insert(o, `{k} = {num(f(t[k]))}`) end end return o end
	print("DUMP\tTreadmillCosts = " .. list(T.TreadmillCosts) .. ",")
	print("DUMP\tDisplaySlotCosts = " .. list(T.DisplaySlotCosts) .. ",")
	print("DUMP\tFloor2Cost = " .. num(f(T.Floor2Cost)) .. ",")
	print("DUMP\tFloor2Costs = " .. list(T.Floor2Costs) .. ",")
	print("DUMP\tToolPrices = { " .. table.concat(keyed(T.ToolPrices, { "Fists", "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe", "AngleGrinder" }), ", ") .. " },")
	print("DUMP\tCosmeticPrices = {")
	for _, k in { "Shine", "Fire", "Storm", "Poison", "Tornado", "Angel", "Demon", "Chained", "Spark", "Flame", "Lightning", "Plasma", "Galaxy", "Royal", "Dust", "Wind", "Turbo", "Comet", "Hyperspace" } do
		if T.CosmeticPrices[k] then print(`DUMP\t\t{k} = {num(f(T.CosmeticPrices[k]))},`) end
	end
	print("DUMP\t},")
	print("DUMP\tSkillPrices = {")
	for _, k in { "Walls", "GlassThickness", "GlassRegen", "Cameras", "Bodyguards", "PotionLuck", "Curtain", "DoorGuard", "PotionTime", "Traps", "BoxLuck", "FittingRoom", "OfflineTime1", "OfflineTime2" } do
		print(`DUMP\t\t{k} = {list(T.SkillPrices[k])},`)
	end
	print("DUMP\t},")
	print("DUMP\tRebirthCash = " .. list(T.RebirthCash) .. ",")
	-- liste avant / après pour la page
	local function row(name, a) if a > 0 then print(`LISTE|{name}|{Format.short(a)}|{Format.short(f(a))}|{string.format("%.2g", f(a) / a)}`) end end
	for i, v in T.TreadmillCosts do row(`TreadmillCosts[{i}] (niveau {i + 1} du tapis)`, v) end
	for i, v in T.DisplaySlotCosts do row(`DisplaySlotCosts[{i}]`, v) end
	row("Floor2Cost", T.Floor2Cost)
	for i, v in T.Floor2Costs do row(`Floor2Costs[{i}]`, v) end
	for _, k in { "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe", "AngleGrinder" } do row(`ToolPrices.{k}`, T.ToolPrices[k]) end
	for _, k in { "Shine", "Fire", "Storm", "Poison", "Tornado", "Angel", "Demon", "Chained", "Spark", "Flame", "Lightning", "Plasma", "Galaxy", "Royal", "Dust", "Wind", "Turbo", "Comet", "Hyperspace" } do row(`CosmeticPrices.{k}`, T.CosmeticPrices[k]) end
	for _, k in { "Walls", "GlassThickness", "GlassRegen", "Cameras", "Bodyguards", "PotionLuck", "Curtain", "DoorGuard", "PotionTime", "Traps", "BoxLuck", "FittingRoom", "OfflineTime1", "OfflineTime2" } do
		for i, v in T.SkillPrices[k] do row(`SkillPrices.{k}[{i}]`, v) end
	end
	for i, v in T.RebirthCash do row(`RebirthCash[{i}]`, v) end
end
local ECO0 = A513_ECO
function A513_ECO(eco)
	if A513_DUMP then A513_DUMPT() end
	return ECO0(eco)
end
-- Bonus additifs (Shared/OpenLuck, Features.LuckAdditive) : somme des bonus actifs (> ×1), ×1 sans aucun.
function A513_SUM(list)
	local total = 0
	for _, b in list do
		if b > 1 then total += b end
	end
	return if total > 0 then total else 1
end
