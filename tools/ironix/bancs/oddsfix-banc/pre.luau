--!nocheck
-- Banc oddsfix (d'après le pre.luau de l885) : interrupteurs selon VARIANTE, écrits dans les vraies sources avant leur
-- chargement. Un remplacement introuvable arrête le banc.
local function replaceIn(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `oddsfix : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local FEATURES = "shared/Config/Features.luau"
-- L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet dans ses sources.
for _, name in { "ServerOffersHidden", "ServerOffersHiddenDev" } do
	SOURCES[FEATURES] = string.gsub(SOURCES[FEATURES], "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
end
-- Valeurs du dépôt lues avant toute retouche.
REPO_SWITCHES = {}
for _, name in { "OddsViewFix", "OddsViewFixDev", "OddsRarityTint", "OddsRarityTintDev", "ChanceDetailsView", "ChanceDropScreen", "ChanceHeadingTitles" } do
	REPO_SWITCHES[name] = string.match(SOURCES[FEATURES], "\n\t" .. name .. " = (%a+),")
end
local function turnOn(name)
	if string.find(SOURCES[FEATURES], "\n\t" .. name .. " = true,", 1, true) == nil then
		replaceIn(FEATURES, "\n\t" .. name .. " = false,", "\n\t" .. name .. " = true,")
	end
end
local function turnOff(name)
	if string.find(SOURCES[FEATURES], "\n\t" .. name .. " = false,", 1, true) == nil then
		replaceIn(FEATURES, "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
	end
end
-- Boutique ouverte, Server Luck, modèle de chance V2 (×3 Luck en vente), caisse exclusive et vue des chances allumés, comme
-- le DEV d'aujourd'hui (jeu PROD du banc : les variantes Dev ne comptent pas). ChanceDropScreen et ChanceHeadingTitles :
-- valeurs du dépôt.
for _, name in { "RobuxShop", "RobuxCrate", "ServerLuck", "LuckModelV2", "ChanceDetailsView" } do
	turnOn(name)
end
-- avantp3 : la vue corrigée avec les chances d'avant LuckP3 (Cantin 18/12 soir) ; mêmes contrôles que « on ».
if VARIANTE == "avantp3" then
	turnOff("LuckP3")
	turnOff("LuckP3Dev")
end
if VARIANTE == "off" then
	turnOff("OddsViewFix")
	turnOff("OddsViewFixDev")
end
-- notint : vue corrigée, mais pastilles non teintées (L-967, OddsRarityTint et …Dev coupés).
if VARIANTE == "notint" then
	turnOff("OddsRarityTint")
	turnOff("OddsRarityTintDev")
end

-- Faux Net du client (comme l885 : pas de serveur ni de dossier Remotes).
NET_FIRES = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function()
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]

-- Faux ZoneGateController : le joueur est en zone FAKE_ZONE.
FAKE_ZONE = 0
SOURCES["oddsfix/ZoneGateController"] = [==[
return {
	GetZone = function()
		return FAKE_ZONE
	end,
	OnZoneChanged = function(callback)
		return function() end
	end,
}
]==]
