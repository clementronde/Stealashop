--!nocheck
-- Banc quetesnuit : interrupteurs, mutants et bouchons, puis démarrage du serveur. Scénarios : tests.luau.
MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local QUEST, NIGHT, TREE, TITLE = "server/Services/NightQuestService.luau", "server/Services/NightCycleService.luau", "server/Services/SkillTreeService.luau", "server/Services/PlayerTitleService.luau"
local CONFIG, TITLES, FEATURES = "shared/Config/NightQuests.luau", "shared/Config/Titles.luau", "shared/Config/Features.luau"
local LOCKUI, QUESTUI = "client/Controllers/ShopLockController.luau", "client/Controllers/NightQuestController.luau"
local function patch(key, from, to)
	local source = SOURCES[key]
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch pas unique dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end

-- [mutant] = { scénario rejoué, { fichier, texte, remplacement }… } : une règle cassée à la fois.
local MUTANTS = {
	-- choix
	troisjoueurs = { "choix", { QUEST, "if #players < NightQuests.MinPlayers then", "if false then" } },
	deuxieme = { "choix", { QUEST, "if #players >= NightQuests.SecondAlarmPlayers then 2 else 1", "1" } },
	toujoursdeux = { "choix", { QUEST, "if #players >= NightQuests.SecondAlarmPlayers then 2 else 1", "2" } },
	tuto = { "choix", { QUEST, "TutorialService.IsActive(player)", "false" } },
	debutant = { "choix", { QUEST, "NightCycleService.IsShielded(player) or ", "" } },
	quinzemin = { "choix", { QUEST, " or PvPService.IsBeginnerProtected(player)", "" } },
	absent = { "choix", { QUEST, "elseif isAfk(player) then", "elseif false then" } },
	bouge = { "choix", { QUEST, "(root.Position - anchor.Position).Magnitude >= NightQuests.AfkStuds", "false" } },
	bouclier = { "choix", { QUEST, "elseif BaseShieldService.IsShielded(player) then", "elseif false then" } },
	verroupaye = { "choix", { QUEST, "elseif SkillTreeService.HasPaidLock(plot) then", "elseif false then" } },
	verrougratuit = { "choix", { TREE, "return lockedFor(plot) > 0 and plot:GetAttribute(Lock.UntilAttribute) ~= freeLockEnd[plot]", "return lockedFor(plot) > 0" } },
	vide = { "choix", { QUEST, "elseif next(DisplayService.GetExposed(player)) == nil then", "elseif false then" } },
	charge = { "choix", { QUEST, " or DisplayService.IsHidden(player)", "" } },
	hier = { "choix", { QUEST, "elseif chosenLastNight[player.UserId] then", "elseif false then" } },
	hiernuitvide = { "choix", { QUEST, "\tchosenLastNight, chosenTonight = chosenTonight, {}\n\tlocal players = Players:GetPlayers()\n\tif #players < NightQuests.MinPlayers then\n\t\treturn\n\tend\n", "\tlocal players = Players:GetPlayers()\n\tif #players < NightQuests.MinPlayers then\n\t\treturn\n\tend\n\tchosenLastNight, chosenTonight = chosenTonight, {}\n" } },
	attente = { "choix", { QUEST, "then sinceA < sinceB", "then sinceA > sinceB" } },
	attenteremise = { "choix", { QUEST, "\twaitingSince[player] = os.clock()\n\tplot:", "\tplot:" } },
	-- verrou
	refus = { "verrou", { TREE, "if plot:GetAttribute(ALARM_ATTRIBUTE) == true then", "if false then" } },
	arret = { "verrou", { QUEST, "\tSkillTreeService.StopFreeLock(plot)\n", "" } },
	toutlever = { "verrou", { TREE, "if lockedFor(plot) > 0 and not SkillTreeService.HasPaidLock(plot) then", "if lockedFor(plot) > 0 then" } },
	rendu = { "verrou", { QUEST, "\t\tnight.Plot:SetAttribute(NightQuests.PlotAttribute, nil)\n", "" } },
	-- vols
	compte = { "vols", { QUEST, "night.Taken[uid] and not night.Lost then", "false then" } },
	repris = { "vols", { QUEST, 'if result == "Stolen" and', "if" } },
	avantlanuit = { "vols", { QUEST, "if PvPService.IsInside(thief, night.Plot) then", "if true then" } },
	relais = { "vols", { QUEST, "\tnight.Carried[thief] = theft.ItemUid\n", "\tif PvPService.IsInside(thief, night.Plot) then night.Carried[thief] = theft.ItemUid end\n" } },
	perduquandmeme = { "vols", { QUEST, "\t\tif night.Lost then\n\t\t\tcontinue", "\t\tif false then\n\t\t\tcontinue" } },
	-- nuits
	gagne = { "nuits", { QUEST, "+ 1\n\tdata.NightsWon", "\n\tdata.NightsWon" } },
	ecrit = { "nuits", { QUEST, "\tdata.NightsWon = won\n", "" } },
	sauve = { "nuits", { QUEST, "\tDataService.Save(player)\n", "" } },
	titre = { "nuits", { TITLE, "\tinfo.NightsWon = if data ~= nil then data.NightsWon else nil -- L-1043\n", "" } },
	titremontre = { "nuits", { QUEST, "\tPlayerTitleService.Republish(player)\n", "" } },
	titrechoisi = { "nuits", { QUEST, ' and Titles.Sanitize(data.Title) == ""', "" } },
	titreimpose = { "nuits", { QUEST, 'if tier and tier.Kind == "Title" and', 'if' } },
	-- départ, serveur privé, rue fermée, nuit forcée
	parti = { "depart", { QUEST, "\t\tclose(player)\n\t\twaitingSince", "\t\twaitingSince" }, { QUEST, "\tPlotService.OnPlotReleased(close)\n", "" } },
	aube = { "depart", { QUEST, "elseif present < NightQuests.MinPlayers and not night.Test then", "elseif false then" } },
	revenu = { "depart", { QUEST, "\t\tanchors[player] = nil\n\tend)", "\t\tanchors[player] = nil\n\t\tchosenTonight[player.UserId] = nil\n\tend)" } },
	prive = { "prive", { QUEST, " and not privateServer()", "" } },
	fermee = { "fermee", { QUEST, " and Workspace:GetAttribute(OPEN_ATTRIBUTE) == true", "" } },
	forcee = { "forcee", { QUEST, "NightCycleService.WasNightForced() and", "false and" } },
	ecourtee = { "forcee", { NIGHT, "\telseif previous == \"Night\" and forced then\n\t\tnightForced = true\n", "" } },
	naturelle = { "forcee", { NIGHT, "nightForced = forced == true", "nightForced = true" } },
	-- récompenses, essai, coupé
	seuil = { "livre", { CONFIG, "return tier.Live and nights >= tier.Nights", "return tier.Live and nights > tier.Nights" } },
	pasprete = { "livre", { CONFIG, "return tier.Live and nights >= tier.Nights", "return nights >= tier.Nights" } },
	essaiprod = { "essaiprod", { QUEST, "if not BaseShieldService.TestAllowed() then", "if false then" } },
	essaiseul = { "essai", { QUEST, " and not night.Test then", " then" } },
	coupe = { "off", { QUEST, 'active = LiveFeatures.On("NightQuests") and', "active =" } },
	titrecoupe = { "off", { TITLES, "if features.NightQuests == true or (features.NightQuestsDev == true and dev) then", "if true then" } },
	-- client
	ecranjour = { "client", { QUESTUI, '\t\tand Workspace:GetAttribute(PHASE_ATTRIBUTE) == "Night"\n', "" } },
	decorgarde = { "client", { QUESTUI, "\t\tif not broken[plot] then\n\t\t\tclear(plot)", "\t\tif false then\n\t\t\tclear(plot)" } },
	invite = { "client", { LOCKUI, "	local broken = brokenText(plot)\n	if broken then\n		return broken\n	end\n	local readyAt = player", "	local readyAt = player" } },
}
if MUTANT then
	local entry = assert(MUTANTS[MUTANT], "mutant inconnu")
	for index = 2, #entry do
		patch(table.unpack(entry[index]))
	end
	SCENARIO = entry[1]
end

-- Où tourne le serveur : jeu DEV hors Studio (les valeurs du dépôt : NightQuestsDev), sauf les scénarios de la PROD.
local PROD = SCENARIO == "prod" or SCENARIO == "forcee" or SCENARIO == "essaiprod"
STUDIO = SCENARIO == "forcee" or SCENARIO == "essaiprod" -- Studio ouvert sur la place PROD : SkipTo y marche
for _, key in { "shared/Config/GameEnv.luau", "shared/Config/ProductIds.luau" } do
	patch(key, 'return if ok and type(id) == "number" then id else nil', "return " .. if PROD then "10774998269" else "10774974820")
end
if SCENARIO == "off" then
	setFeature("NightQuestsDev", false)
elseif SCENARIO == "forcee" or SCENARIO == "essaiprod" then
	setFeature("NightQuests", true)
	setFeature("NightStreetOpen", true)
elseif SCENARIO == "fermee" then
	setFeature("NightStreetOpenDev", false)
end
-- Récompense livrée après coup : l'aura du 2e palier passe à Live = true entre deux serveurs.
if SCENARIO == "livre" then
	patch(CONFIG, 'Name = "AURA", Live = false', 'Name = "AURA", Live = true')
end
-- Sans rapport, et le faux Roblox d'a32 ne les suit pas : boutique cachée au chargement, portée du verrou (lockshoprange-banc).
for _, name in { "LockShopServerRange" } do
	setFeature(name, false)
	setFeature(name .. "Dev", false)
end

-- Bouchons ---------------------------------------------------------------------------------------------------------------------
IN_TUTO, HIDDEN, PASSES, FLOOR, RESETS = {}, {}, {}, {}, {}
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/AdminService"] = "local A = {} function A.IsAdmin(p) return true end return A"
SOURCES["stub/MonetizationService"] = "return { HasPass = function(p, key) return PASSES[p] ~= nil and PASSES[p][key] == true end }"
SOURCES["stub/GuardService"] = "return { StartNightPatrol = function() return 0 end, StopNightPatrol = function() end }"
SOURCES["stub/StoreHeistService"] = "return { ResetAll = function() table.insert(RESETS, os.clock()) return 12 end, RefillAll = function() return 12 end }"
-- Objets au sol sous antivol : FLOOR[uid] = { Owner, Position, ItemId, Held }.
SOURCES["stub/UnboxService"] = [==[
local U = {}
local function of(owner, uid) local f = FLOOR[uid] return if f and f.Owner == owner then f else nil end
function U.GetFloorItem(owner, uid)
	local f = of(owner, uid)
	return if f and not f.Held then { Uid = uid, ItemId = f.ItemId, Rarity = "Common", Income = 1, Position = f.Position, UnlockAt = 0 } else nil
end
function U.IsStealable(owner, uid) local f = of(owner, uid) return f ~= nil and not f.Held end
function U.HoldFloorItem(owner, uid) local f = of(owner, uid) if f == nil or f.Held then return false end f.Held = true return true end
function U.ReleaseFloorItem(owner, uid) local f = of(owner, uid) if f then f.Held = false end return f ~= nil end
function U.TakeFloorItem(owner, uid) FLOOR[uid] = nil return true end
function U.IsFloorHeld(owner, uid) local f = of(owner, uid) return f ~= nil and f.Held == true end
return U
]==]
for _, name in { "TelemetryService", "TutorialService", "AdminService", "MonetizationService", "GuardService", "StoreHeistService", "UnboxService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end
SOURCES["stub/NightCycleService"] = SOURCES[NIGHT] -- a32 range déjà ce nom : le vrai service à la place du sien
for _, name in { "SkillTreeService", "BaseShieldService", "PlayerTitleService", "NightQuestService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")

-- Le saut d'un personnage R15 (StatsService.SetJumpFactor, au portage) : absent du faux Roblox d'a32.
do
	local base = spawnCharacter
	spawnCharacter = function(player, position, look)
		local character = base(player, position, look)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		humanoid.JumpHeight, humanoid.JumpPower = 7.2, 50
		return character
	end
end

-- game : Studio ou serveur en ligne, propriétaire du serveur privé, groupe du studio.
do
	local base = games.server
	local run = table.clone(base:GetService("RunService"))
	run.IsStudio = function()
		return STUDIO
	end
	games.server = {
		PrivateServerOwnerId = if SCENARIO == "prive" then 4242 else 0,
		CreatorType = Enum.CreatorType.Group,
		CreatorId = 7,
		GetService = function(_, name)
			if name == "RunService" then
				return run
			elseif name == "GroupService" then
				return { GetGroupsAsync = function() return {} end }
			end
			return base:GetService(name)
		end,
		IsLoaded = base.IsLoaded,
		Loaded = base.Loaded,
	}
end
-- Bouton au sol du verrou (contrat PlayerPlot) dans la boutique de la première arrivée, et ce que NightQuestController demande.
FLOOR_BUTTON = make("Part", { Name = "LockButton", Anchored = true, Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(0, 0.5, 90) }, SHOPS[1].model)
if SCENARIO == "client" then
	moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
	moduleScript(CONTROLLERS, "NightQuestController", QUESTUI)
	moduleScript(CONTROLLERS, "ShopLockController", LOCKUI)
end
startServer()
Quest, Night, SkillTree, Shield, TitleService = serverModule("NightQuestService"), serverModule("NightCycleService"), serverModule("SkillTreeService"), serverModule("BaseShieldService"), serverModule("PlayerTitleService")
NIGHT_QUESTS, TITLE_LIST = sharedModule("Config/NightQuests"), sharedModule("Config/Titles")
