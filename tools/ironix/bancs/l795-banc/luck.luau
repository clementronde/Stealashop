--!nocheck
-- Simulation L-795 point 2 : ×3 Luck de l'admin abuse sur les caisses de rayon. Modules réels (SOURCES) : DeepFreeze,
-- Features, Rarities, ShelfOpen, ShelfBoxes. Formule de la chance (PROD : LuckModelV2 et LuckAdditive allumés, rien
-- d'acheté) : chance = ×N tiré dans ShelfOpen.LuckTable × AdminAbuseShelfLuck (Event) ; drawItemRarity recopié de
-- StoreHeistService (ContentWeights avec la zone, roll × total).
local cache = {}
local stubType = setmetatable({}, { __index = function() return function() return {} end end })
Color3 = stubType
ColorSequence = stubType
NumberSequence = stubType
Vector3 = stubType
UDim2 = stubType
Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function() return {} end }) end })
local function node(path)
	local self = { _path = path }
	self.Name = string.match(path, "([^/]+)$")
	function self:FindFirstChild(name)
		local p = self._path .. "/" .. name
		if SOURCES[p .. ".luau"] then
			return node(p)
		end
		return nil
	end
	return setmetatable(self, {
		__index = function(t, k)
			if k == "Parent" then
				return node(string.match(path, "^(.*)/[^/]+$"))
			end
			local c = t:FindFirstChild(k)
			if c == nil then
				error("enfant absent : " .. path .. "/" .. tostring(k))
			end
			return c
		end,
	})
end
local function req(mod)
	local key = mod._path .. ".luau"
	if cache[key] ~= nil then
		return cache[key]
	end
	local src = SOURCES[key]
	assert(src, "source absente : " .. key)
	local fn = assert(loadstring(src, key))
	local env = setmetatable({ script = node(mod._path), require = req, Color3 = Color3, ColorSequence = ColorSequence, NumberSequence = NumberSequence, Vector3 = Vector3, UDim2 = UDim2, Enum = Enum }, { __index = _G })
	setfenv(fn, env)
	local result = fn()
	cache[key] = result
	return result
end
local Config = node("shared/Config")
local Rarities = req(Config.Rarities)
local ShelfOpen = req(Config.ShelfOpen)
local ShelfBoxes = req(Config.ShelfBoxes)
local Features = req(Config.Features)
assert(Features.ItemsV3 == true and Features.LuckModelV2 == true and Features.LuckAdditive == true, "drapeaux PROD attendus")

math.randomseed(795)
local rng = { NextNumber = function() return math.random() end }
local function pick(entries) -- { {key, weight} }
	local total = 0
	for _, e in entries do
		total += math.max(e[2], 0)
	end
	local roll = rng:NextNumber() * total
	local last = nil
	for _, e in entries do
		local w = math.max(e[2], 0)
		if w > 0 then
			last = e[1]
			if roll < w then
				return e[1]
			end
			roll -= w
		end
	end
	return last
end
local luckEntries = {}
for _, e in ShelfOpen.LuckTable do
	table.insert(luckEntries, { math.max(e.Luck, 1), e.Weight })
end
local function boxEntries(zone)
	local out = {}
	for _, r in Rarities.List do
		local v = ShelfBoxes.ZoneOdds[zone][r.Id]
		if v and v > 0 then
			table.insert(out, { r.Id, v })
		end
	end
	return out
end
local function drawItemRarity(boxRarity, luck, zone)
	local weights = ShelfBoxes.ContentWeights(boxRarity, luck, zone)
	local out = {}
	for _, r in Rarities.List do
		local w = weights[r.Id] or 0
		if w > 0 then
			table.insert(out, { r.Id, w })
		end
	end
	return pick(out)
end
-- Probabilité exacte (somme sur les caisses et la table du ×N).
local function exact(zone, event)
	local p = {}
	local boxes = boxEntries(zone)
	local bt, lt = 0, 0
	for _, b in boxes do bt += b[2] end
	for _, l in luckEntries do lt += l[2] end
	for _, b in boxes do
		for _, l in luckEntries do
			local weights = ShelfBoxes.ContentWeights(b[1], l[1] * event, zone)
			local wt = 0
			for _, w in weights do wt += w end
			for id, w in weights do
				p[id] = (p[id] or 0) + (b[2] / bt) * (l[2] / lt) * (w / wt)
			end
		end
	end
	return p
end
local N = tonumber(N_DRAWS) or 100000
local order = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }
local function line(zone, event)
	local counts = {}
	local boxes = boxEntries(zone)
	for _ = 1, N do
		local box = pick(boxes)
		local luck = pick(luckEntries) * event
		local r = drawItemRarity(box, luck, zone)
		counts[r] = (counts[r] or 0) + 1
	end
	local function share(ids)
		local c = 0
		for _, id in ids do c += counts[id] or 0 end
		return c / N * 100
	end
	local ex = exact(zone, event)
	local function exs(ids)
		local c = 0
		for _, id in ids do c += ex[id] or 0 end
		return c * 100
	end
	local up = { "Legendary", "Mythic", "Secret", "Divine" }
	local epicUp = { "Epic", "Legendary", "Mythic", "Secret", "Divine" }
	print(string.format("zone %d, ×%g admin : Commun %.3f %% | Peu commun %.3f %% | Rare %.3f %% (exact %.4f) | Épique %.4f %% | Légendaire+ %.4f %% | Épique ou mieux %.4f %% (exact %.5f) | Peu commun ou mieux exact %.4f %%",
		zone, event, share({ "Common" }), share({ "Uncommon" }), share({ "Rare" }), exs({ "Rare" }), share({ "Epic" }), share(up), share(epicUp), exs(epicUp), 100 - exs({ "Common" })))
end
print("raretés de la zone 1 : " .. table.concat(ShelfBoxes.ZoneRarities[1], ", ") .. " ; zone 3 : " .. table.concat(ShelfBoxes.ZoneRarities[3], ", "))
for _, zone in { 1, 3, 4, 5, 6 } do
	for _, event in { 1, 3 } do
		line(zone, event)
	end
end
-- V0 candidate A : le ×3 de l'admin aussi sur la rareté des colis mis en rayon (comme la Server Luck : OpenLuck.StockOdds,
-- raretés au-dessus de la plus basse de la zone × 3, prises sur la plus basse), en plus du contenu.
local function stockShift(zone, f)
	local odds = ShelfBoxes.ZoneOdds[zone]
	local base = nil
	local out = {}
	local added = 0
	for _, r in Rarities.List do
		local w = odds[r.Id] or 0
		if w > 0 then
			if base == nil then
				base = r.Id
				out[r.Id] = w
			else
				out[r.Id] = w * f
				added += w * (f - 1)
			end
		end
	end
	out[base] = math.max(0, out[base] - added)
	return out
end
local function exactWith(zone, event, stockF)
	local odds = stockShift(zone, stockF)
	local p = {}
	local bt, lt = 0, 0
	for _, w in odds do bt += w end
	for _, l in luckEntries do lt += l[2] end
	for box, bw in odds do
		if bw > 0 then
			for _, l in luckEntries do
				local weights = ShelfBoxes.ContentWeights(box, l[1] * event, zone)
				local wt = 0
				for _, w in weights do wt += w end
				for id, w in weights do
					p[id] = (p[id] or 0) + (bw / bt) * (l[2] / lt) * (w / wt)
				end
			end
		end
	end
	return p
end
for _, zone in { 1, 3, 4, 6 } do
	local base = exactWith(zone, 1, 1)
	local a = exactWith(zone, 3, 3)
	local ids = ShelfBoxes.ZoneRarities[zone]
	local parts = {}
	for _, id in ids do
		table.insert(parts, string.format("%s %.2f → %.2f %%", id, (base[id] or 0) * 100, (a[id] or 0) * 100))
	end
	print(string.format("V0 A zone %d (sans → ×3 contenu + rayon) : %s", zone, table.concat(parts, " | ")))
end
