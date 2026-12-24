-- Banc quetesnuit, scénario « profil » : la nuit gagnée dans un vrai profil. Attendus écrits à la main.
local total, echecs = 0, 0
local function verifie(ok, label)
	total += 1
	if not ok then
		echecs += 1
		print("  ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok   " .. label)
	end
end
local SERVICE, FEATURES = "Services/NightQuestService.luau", "shared/Config/Features.luau"
local function casse(version, key, from, to)
	local source = SOURCES[version][key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, "patch introuvable : " .. from)
	SOURCES[version][key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
if SCENARIO == "mut-profilsauve" then
	casse("actuel", SERVICE, "\tDataService.Save(player)\n", "")
elseif SCENARIO == "mut-profilecrit" then
	casse("actuel", SERVICE, "\tdata.NightsSurvived = count\n", "")
elseif SCENARIO == "mut-profilcoupe" then
	casse("actuel", SERVICE, "\tDataService.OnProfileLoaded(publish)\n", "")
end
SOURCES.coupe = table.clone(SOURCES.actuel) -- le même code, interrupteur coupé au DEV aussi
casse("coupe", FEATURES, "\tNightQuestsDev = true,", "\tNightQuestsDev = false,")

local DEV, ID = 10774974820, 4101
local VRAIS = { "DataService", "PlayerTitleService", "NightCycleService", "NightQuestService", "PlotService" }
local BOUCHONS = {
	BaseShieldService = function()
		return { TestAllowed = function() return true end, IsShielded = function() return false end }
	end,
	DisplayService = function() -- aucun objet exposé : rien à voler ni à ranger
		return { GetExposed = function() return {} end, IsHeld = function() return false end, IsHidden = function() return false end }
	end,
	RevengeService = function()
		return { OnDelivered = function() end }
	end,
	StoreHeistService = function()
		return { ResetAll = function() return 0 end }
	end,
}
local function serveur(version)
	return Serveur({ version = version, gameId = DEV, vrais = VRAIS, bouchons = BOUCHONS, passKo = true })
end
local STORE
local function sauve()
	local e = Base[STORE] and Base[STORE]["Player_" .. ID]
	return if e then e.Data else {}
end

local s = serveur("actuel")
STORE = s.Data.GetStoreName()
local ada = s.arrive("Ada", ID)
Attendre(5)
verifie(s.Data.Get(ada) ~= nil and s.Data.Get(ada).NightsSurvived == nil and ada:GetAttribute("NightsSurvived") == 0, "profil neuf : champ absent, lu comme 0")
local quest = s.module("Services/NightQuestService")
local function nuit()
	local ok, message = quest.Test(ada, "break")
	verifie(ok == true, "(la nuit de panne : " .. tostring(message) .. ")")
	Attendre(3)
	quest.Test(ada, "dawn")
	Attendre(10)
end
nuit()
verifie(s.Data.Get(ada).NightsSurvived == 1, "une nuit gagnée dans le profil")
verifie(sauve().NightsSurvived == 1 and sauve().Title == "NightSurvivor", "déjà écrite dans le magasin 10 s après l'aube, avec le titre montré")
s.plante() -- coupé net : aucune écriture de fin

s = serveur("actuel")
ada = s.arrive("Ada", ID)
Attendre(5)
verifie(s.Data.IsLoaded(ada) and s.Data.Get(ada).NightsSurvived == 1, "serveur planté juste après : la nuit n'est pas perdue")
local titles = s.module("Services/PlayerTitleService").Owned(ada) or {}
verifie(table.find(titles, "NightSurvivor") ~= nil and ada:GetAttribute("PlayerTitle") == "NightSurvivor" and ada:GetAttribute("NightsSurvived") == 1, "titre possédé et montré sur l'autre serveur")
quest = s.module("Services/NightQuestService")
nuit()
s.part(ada)
Attendre(10)
verifie(sauve().NightsSurvived == 2, "deuxième nuit, départ normal : 2 dans le magasin")
s.arret()

s = serveur("coupe")
ada = s.arrive("Ada", ID)
Attendre(5)
verifie(s.Data.Get(ada).NightsSurvived == 2 and ada:GetAttribute("NightsSurvived") == nil and ada:GetAttribute("PlayerTitle") == nil, "interrupteur coupé : rien de montré")
s.part(ada)
Attendre(10)
verifie(sauve().NightsSurvived == 2 and sauve().Title == "NightSurvivor", "coupé : nuits et titre choisi gardés dans le magasin")
s.arret()

s = serveur("actuel")
ada = s.arrive("Ada", ID)
Attendre(5)
verifie(ada:GetAttribute("NightsSurvived") == 2 and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "rallumé : tout revient seul")
verifie(#Erreurs == 0, "aucune erreur dans les services (" .. tostring(Erreurs[1]) .. ")")
print(`scénario {SCENARIO} : {total} vérification(s), {echecs} échec(s)`)
