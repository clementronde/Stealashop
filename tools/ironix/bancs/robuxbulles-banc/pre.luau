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
