--!nocheck
-- robuxbulles : jeu DEV, boutique Robux allumée, Ids de banc ; VARIANTE = on (RobuxTierCardsDev du dépôt, allumé) ou
-- coupe (RobuxTierCardsDev = false). Vraies sources modifiées en texte avant leur chargement ; un remplacement introuvable
-- arrête la passe (arbre sans l'interrupteur : rouge). Faux Net du client : NET_FIRES (envois) et NET_HANDLERS (écoutes).
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `robuxbulles : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
-- L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet dans ses sources.
for _, name in { "ServerOffersHidden", "ServerOffersHiddenDev" } do
	SOURCES[F] = string.gsub(SOURCES[F], "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
end
-- Interrupteur `name` posé à `value` (true ou false), quelle que soit sa valeur dans l'arbre ; absent : la passe s'arrête.
local function switch(name, value)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `robuxbulles : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
end
-- Le décor de la boutique d'aujourd'hui (posé ici pour ne pas dépendre d'un changement ailleurs).
for _, name in { "RobuxShop", "ServerLuck", "ServerLuckStairs", "ServerLuckHideNext", "TrainingTiers", "CashTiers", "BubblesPaid" } do
	switch(name, true)
end
-- Variantes « gris » : ServerLuckHideNext coupé (partout et en DEV) : la boutique d'avant montrait « Needs ×N ».
if string.find(VARIANTE, "gris", 1, true) then
	switch("ServerLuckHideNext", false)
	switch("ServerLuckHideNextDev", false)
end
-- L-890 et L-861 : PROD éteint (C2) ; DEV allumé (on…) ou coupé (coupe…).
switch("RobuxTierCards", false)
switch("RobuxTierCardsDev", string.sub(VARIANTE, 1, 2) == "on")
replace("shared/Config/ProductIds.luau", `local ENVIRONMENT: Environment = "Auto"`, `local ENVIRONMENT: Environment = "Dev"`)
BANC_IDS = {
	ServerLuck2 = 7702, ServerLuck4 = 7704, ServerLuck8 = 7708,
	DoubleSpeed = 9102, DoubleTraining = 9104, TrainingTier8 = 9108, TrainingTier16 = 9116, TrainingTier32 = 9132, TrainingTier64 = 9164,
	DoubleCash = 9202, CashTier4 = 9204, CashTier8 = 9208, CashTier16 = 9216,
	AutoCollect = 9301,
}
for key, id in BANC_IDS do
	local cur = string.match(SOURCES["shared/Config/ProductIds.luau"], `\n\t{key} = (%d+),`)
	assert(cur, `robuxbulles : {key} introuvable dans ProductIds`)
	replace("shared/Config/ProductIds.luau", `\n\t{key} = {cur},`, `\n\t{key} = {id},`)
end

NET_FIRES = {}
NET_HANDLERS = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function(_self, fn)
			NET_HANDLERS[name] = fn
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]

-- Le faux Color3 d'a39 n'a pas ToHSV : ajouté (teinte, saturation, valeur entre 0 et 1, comme Roblox).
do
	local mt = getmetatable(Color3.new(0, 0, 0))
	mt.__index.ToHSV = function(c)
		local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		local d = mx - mn
		local h = 0
		if d > 0 then
			if mx == c.R then
				h = ((c.G - c.B) / d) % 6
			elseif mx == c.G then
				h = (c.B - c.R) / d + 2
			else
				h = (c.R - c.G) / d + 4
			end
			h /= 6
		end
		return h, (if mx == 0 then 0 else d / mx), mx
	end
end
