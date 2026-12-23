--!nocheck
-- Banc l885 (copie du pre.luau de chancesvue) : interrupteurs selon VARIANTE, écrits dans les vraies sources avant leur chargement. Un
-- remplacement introuvable arrête le banc.
local function replaceIn(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `chancesvue : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local FEATURES = "shared/Config/Features.luau"
-- L-984 (Cantin 22/12) : ce banc teste les offres de serveur, retirées de la boutique ; il les remet dans ses sources.
for _, name in { "ServerOffersHidden", "ServerOffersHiddenDev" } do
	SOURCES[FEATURES] = string.gsub(SOURCES[FEATURES], "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
end
-- Valeurs du dépôt lues avant toute retouche (PROD coupé, DEV allumé : décision C2).
REPO_SWITCHES = {}
for _, name in { "ChanceDetailsView", "ChanceDetailsViewDev", "ChanceDropScreen", "ChanceDropScreenDev", "OddsViewFix" } do -- OddsViewFix : 18/12
	REPO_SWITCHES[name] = string.match(SOURCES[FEATURES], "\n\t" .. name .. " = (%a+),")
end
-- Toutes les variantes : boutique ouverte, Server Luck, modèle de chance V2 (×3 Luck en vente) et caisse exclusive
-- allumés, comme le DEV d'aujourd'hui (jeu PROD du banc : les variantes Dev ne comptent pas).
-- Allumé dans le dépôt ou non : l'interrupteur finit allumé ; absent du fichier : arrêt (remplacement introuvable).
local function turnOn(name)
	if string.find(SOURCES[FEATURES], "\n\t" .. name .. " = true,", 1, true) == nil then
		replaceIn(FEATURES, "\n\t" .. name .. " = false,", "\n\t" .. name .. " = true,")
	end
end
for _, name in { "RobuxShop", "RobuxCrate", "ServerLuck", "LuckModelV2", "ChanceDetailsView" } do
	turnOn(name)
end
-- Depuis T-819 (Cantin 14/12) ChanceDropScreen est allumé dans le dépôt : "on"/"clement" l'allument (déjà vrai : rien à
-- changer), "off" coupe X ET XDev (un remplacement introuvable arrête le banc).
local function turnOff(name)
	if string.find(SOURCES[FEATURES], "\n\t" .. name .. " = false,", 1, true) == nil then
		replaceIn(FEATURES, "\n\t" .. name .. " = true,", "\n\t" .. name .. " = false,")
	end
end
-- OddsWithoutWith (Cantin 18/12) : colonnes « WITHOUT » / « WITH ». clementavant : coupé, tout le reste comme « clement ».
WITHOUT_WITH = VARIANTE ~= "clementavant"
if not WITHOUT_WITH then
	VARIANTE = "clement"
	turnOff("OddsWithoutWith")
	turnOff("OddsWithoutWithDev")
end
if VARIANTE == "on" or VARIANTE == "clement" or VARIANTE == "clementoff" then
	turnOn("ChanceDropScreen")
else
	turnOff("ChanceDropScreen")
	turnOff("ChanceDropScreenDev")
end

-- Faux Net du client (comme l617 : pas de serveur ni de dossier Remotes).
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

-- Faux ZoneGateController (variante on) : le joueur est en zone FAKE_ZONE ; OnZoneChanged retenu.
FAKE_ZONE = 0
ZONE_LISTENERS = {}
SOURCES["chancesvue/ZoneGateController"] = [==[
return {
	GetZone = function()
		return FAKE_ZONE
	end,
	OnZoneChanged = function(callback)
		table.insert(ZONE_LISTENERS, callback)
		return function() end
	end,
}
]==]

-- L-583 (poses2417) : ChanceHeadingTitles allumé pour on et clement, coupé (X ET XDev) pour off et clementoff.
if VARIANTE == "on" or VARIANTE == "clement" then
	turnOn("ChanceHeadingTitles")
else
	turnOff("ChanceHeadingTitles")
	turnOff("ChanceHeadingTitlesDev")
end
