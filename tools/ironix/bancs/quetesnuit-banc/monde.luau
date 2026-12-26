--!nocheck
-- Banc quetesnuit : interrupteurs, mutants et bouchons, puis démarrage du serveur. Scénarios : tests.luau.
MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local QUEST, NIGHT, TREE, TITLE = "server/Services/NightQuestService.luau", "server/Services/NightCycleService.luau", "server/Services/SkillTreeService.luau", "server/Services/PlayerTitleService.luau"
local CONFIG, TITLES, FEATURES = "shared/Config/NightQuests.luau", "shared/Config/Titles.luau", "shared/Config/Features.luau"
local LOCKUI, QUESTUI = "client/Controllers/ShopLockController.luau", "client/Controllers/NightQuestController.luau"
local SHOW, MARKER, DECOR = "client/Controllers/NightQuest/Show.luau", "client/Controllers/NightQuest/Marker.luau", "client/Controllers/NightQuest/Decor.luau"
local REVENGE = "server/Services/RevengeService.luau"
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
	hiernuitvide = { "choix", { QUEST, "\tchosenLastNight, chosenTonight = chosenTonight, {}\n", "" }, { QUEST, "\tlocal waiting: { Player } = {}\n", "\tchosenLastNight, chosenTonight = chosenTonight, {}\n\tlocal waiting: { Player } = {}\n" } },
	attente = { "choix", { QUEST, "then sinceA < sinceB", "then sinceA > sinceB" } },
	attenteremise = { "choix", { QUEST, "\twaitingSince[player] = os.clock()\n\tplot:", "\tplot:" } },
	-- verrou
	refus = { "verrou", { TREE, "if plot:GetAttribute(ALARM_ATTRIBUTE) == true then", "if false then" } },
	arret = { "verrou", { QUEST, "\tSkillTreeService.StopFreeLock(plot)\n", "" } },
	toutlever = { "verrou", { TREE, "if lockedFor(plot) > 0 and not SkillTreeService.HasPaidLock(plot) then", "if lockedFor(plot) > 0 then" } },
	rendu = { "verrou", { QUEST, "\t\tnight.Plot:SetAttribute(NightQuests.PlotAttribute, nil)\n", "" } },
	-- vols et rachats
	compte = { "vols", { QUEST, 'if result == "Stolen" and night.Taken[uid] then', "if false then" } },
	repris = { "vols", { QUEST, 'if result == "Stolen" and', "if" } },
	avantlanuit = { "vols", { QUEST, "if PvPService.IsInside(thief, night.Plot) then", "if true then" } },
	relais = { "vols", { QUEST, "\tnight.Carried[thief] = theft.ItemUid\n", "\tif PvPService.IsInside(thief, night.Plot) then night.Carried[thief] = theft.ItemUid end\n" } },
	perduquandmeme = { "vols", { QUEST, "elseif isRobbed(player, night) then", "elseif false then" } },
	revole = { "vols", { QUEST, "\t\t\t\town.Stolen[uid] = nil\n", "\t\t\t\tlocal _ = uid\n" } },
	revendu = { "vols", { QUEST, "\t\t\t\town.Stolen[uid] = nil\n", "\t\t\t\tlocal _ = uid\n" }, { QUEST, "if night.Stolen[uid] or", "if (night.Stolen[uid] and (DataService.Get(player) :: any).Items[uid] == nil) or" } },
	redonne = { "renaissance", { QUEST, "\t\t\t\town.Stolen[uid] = nil\n", "\t\t\t\tlocal _ = uid\n" }, { QUEST, "if night.Stolen[uid] or", "if (night.Stolen[uid] and (DataService.Get(player) :: any).Items[uid] == nil) or" } },
	enroute = { "vols", { QUEST, "DisplayService.IsHeld(player, uid) or", "false or" } },
	enroutesol = { "vols", { QUEST, " or UnboxService.IsFloorHeld(player, uid) then", " then" } },
	rachat = { "vols", { QUEST, "\t\t\tnight.Stolen[uid] = nil\n\t\t\treturn\n", "\t\t\treturn\n" } },
	rachattout = { "vols", { QUEST, "if theft.ItemId == itemId and theft.ThiefId == thiefId and math.abs(theft.At - stolenAt) <= 1 then\n\t\t\tnight.Stolen[uid] = nil\n\t\t\treturn\n", "if true then\n\t\t\tnight.Stolen[uid] = nil\n" } },
	rachatdujour = { "vols", { QUEST, " and math.abs(theft.At - stolenAt) <= 1 then", " then" } },
	-- objets rangés
	range = { "range", { QUEST, "\t\t\tnight.Void = true\n", "" }, { QUEST, '\t\t\tplayer:SetAttribute(NightQuests.StateAttribute, "Void")\n', "" } },
	rangetot = { "range", { CONFIG, "StashSeconds = 20", "StashSeconds = 1" } },
	rangepart = { "range", { CONFIG, "StashShare = 0.5", "StashShare = 0.3" } },
	rangevole = { "range", { QUEST, "if shown[uid] or night.Taken[uid] then", "if shown[uid] then" } },
	rangeremplace = { "range", { QUEST, "\t\t\tkept += item.Income\n", "" } },
	rangeavertit = { "range", { QUEST, "\t\t\tnight.Warned = true\n", "" } },
	-- ordre à l'aube
	fermedabord = { "erreur", { QUEST, "\t\tclose(player) -- l'alarme d'abord", "\t\t-- l'alarme d'abord" }, { QUEST, "present) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur\n", "present)\n\t\tif ok then close(player) end\n" } },
	rachatdit = { "vols", { REVENGE, "\t\ttask.spawn(listener, player, kept.Id, theft.Thief, theft.At)\n", "" } },
	-- nuits
	gagne = { "nuits", { QUEST, "+ 1\n\tdata.NightsSurvived", "\n\tdata.NightsSurvived" } },
	ecrit = { "nuits", { QUEST, "\tdata.NightsSurvived = count\n", "" } },
	sauve = { "nuits", { QUEST, "\tDataService.Save(player)\n", "" } },
	titre = { "nuits", { TITLE, "\tinfo.NightsSurvived = if data ~= nil then data.NightsSurvived else nil -- L-1043\n", "" } },
	titremontre = { "nuits", { QUEST, "\tPlayerTitleService.Republish(player)\n", "" } },
	titrechoisi = { "nuits", { QUEST, ' and Titles.Sanitize(data.Title) == ""', "" } },
	titreimpose = { "nuits", { QUEST, 'if tier and tier.Kind == "Title" and', 'if' } },
	titredonne = { "nuits", { TITLES, "Desc = title.Desc, Weekly = true })\n\tend\nend)\n\nlocal ById", "Desc = title.Desc })\n\tend\nend)\n\nlocal ById" } },
	-- départ, serveur privé, rue fermée, nuit forcée
	parti = { "depart", { QUEST, "\t\tclose(player)\n\t\twaitingSince", "\t\twaitingSince" }, { QUEST, "\tPlotService.OnPlotReleased(function(player: Player)\n\t\tclose(player)\n\tend)\n", "" } },
	aube = { "depart", { QUEST, "elseif present < NightQuests.MinPlayers and not night.Test then", "elseif false then" } },
	revenu = { "depart", { QUEST, "\t\tanchors[player] = nil\n\tend)", "\t\tanchors[player] = nil\n\t\tchosenTonight[player.UserId] = nil\n\tend)" } },
	prive = { "prive", { QUEST, " and not privateServer()", "" } },
	fermee = { "fermee", { QUEST, " and Workspace:GetAttribute(OPEN_ATTRIBUTE) == true", "" } },
	forcee = { "forcee", { QUEST, "NightCycleService.WasNightForced() and", "false and" } },
	ecourtee = { "forcee", { NIGHT, "\telseif previous == \"Night\" and forced then\n\t\tnightForced = true\n", "" } },
	naturelle = { "forcee", { NIGHT, "nightForced = forced == true", "nightForced = true" } },
	-- récompenses, essai, coupé
	seuil = { "livre", { CONFIG, "NightQuests.Count(value) >= index", "NightQuests.Count(value) > index" } },
	pasprete = { "livre", { CONFIG, "return tier.Live and NightQuests.Count(value)", "return NightQuests.Count(value)" } },
	essaiprod = { "essaiprod", { QUEST, "if not BaseShieldService.TestAllowed() then", "if false then" } },
	essaiseul = { "essai", { QUEST, " and not night.Test then", " then" } },
	skipdev = { "off", { NIGHT, 'live.On("NightQuests") == true', "true" } },
	longlock = { "verrou", { TREE, "\tfreeLockEnd[plot] = now + duration\n", "\tfreeLockEnd[plot] = if ownsLongLock(player) then nil else now + duration\n" } },
	coupe = { "off", { QUEST, 'active = LiveFeatures.On("NightQuests") and', "active =" } },
	titrecoupe = { "off", { TITLES, "if features.NightQuests == true or (features.NightQuestsDev == true and dev) then", "if true then" } },
	-- client
	doublon = { "client", { QUEST, "return gui ~= nil and gui:FindFirstChild(moment) ~= nil", "return false" } },
	promis = { "client", { SHOW, "local live = NightQuests.TierAt(night) ~= nil", "local live = true" } },
	rappeltoujours = { "client", { QUESTUI, 'can and stateOf(localPlayer) == "Holding"', "can" } },
	rejoue = { "client", { QUESTUI, "if not reminded then", "if true then" } },
	ouverture = { "client", { QUESTUI, ' or player:GetAttribute("RevealProtected") == true then', " then" } },
	horloge = { "client", { QUESTUI, "\thideHudClock(reminder)\n", "" } },
	gardezero = { "client", { QUESTUI, "Show.Visible(object, part, count > 0)", "Show.Visible(object, part, true)" } },
	tutoecran = { "autres", { QUESTUI, '(type(step) == "number" and step > 0) or ', "" } },
	rangee = { "autres", { QUESTUI, "\t\tHudMask.Pop(OWNER)\n", "" } },
	flechealenvers = { "autres", { MARKER, "if right >= 0 then 1 else -1", "if right >= 0 then -1 else 1" } },
	dedans = { "autres", { MARKER, "distance > SETTINGS.HideStuds", "true" } },
	decorgarde = { "autres", { DECOR, "\t\tif not broken[plot] then", "\t\tif false then" } },
	invite = { "panneau", { LOCKUI, "(current :: ProximityPrompt).Enabled = not broken", "local _ = broken" } },
	payedevant = { "panneau", { LOCKUI, ' and not (type(lockedUntil) == "number" and lockedUntil > Workspace:GetServerTimeNow())', "" } },
	dalle = { "panneau", { LOCKUI, "\t\t\t\tbutton.Color, button.Material = color, material\n", "" } },
	timer = { "panneau", { LOCKUI, "\t\t\t\t\tif clock then\n\t\t\t\t\t\tclock.Enabled = true\n\t\t\t\t\tend\n", "" } },
	porte = { "panneau", { LOCKUI, "\t\t\t\toutage.Door:Destroy()\n", "\t\t\t\tlocal _ = outage\n" } },
	etiquette = { "panneau", { LOCKUI, "label.Enabled = not broken", "label.Enabled = true" } },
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
elseif SCENARIO == "vols" or SCENARIO == "renaissance" then
	setFeature("DevPublishedPurchases", true) -- achats ouverts au DEV publié : Revenge se vend
end
-- Récompense livrée après coup : l'aura du 2e palier passe à Live = true entre deux serveurs.
if SCENARIO == "livre" then
	patch(CONFIG, 'Name = "BAT WINGS", Live = wingsPlaced', 'Name = "BAT WINGS", Live = true')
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
SOURCES["stub/MonetizationService"] = "return { HasPass = function(p, key) return PASSES[p] ~= nil and PASSES[p][key] == true end, IsEnabled = function() return true end, Revenge = { refresh = function() end } }"
patch("server/Services/RevengeService.luau", "local DAY = 86400", "local DAY = 1") -- une copie par jour entre deux joueurs : un jour d'une seconde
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
if SCENARIO == "renaissance" then -- la vraie renaissance ; ses voisins sans rôle ici ne font rien
	setFeature("Rebirth", true)
	setFeature("RebirthBT", true)
	SOURCES["stub/Muet"] = "return setmetatable({ Priority = 100 }, { __index = function() return function() return nil end end })"
	for _, name in { "CosmeticService", "IndexService", "InventoryService", "MachineVariantService", "RayonService", "ShopService", "TrainingService", "HeldItemService" } do
		moduleScript(SERVICES, name, "stub/Muet")
	end
	SOURCES["stub/ToolService"] = string.gsub(SOURCES["stub/ToolService"], "return ToolService%s*$", "function ToolService.Equip() return true end function ToolService.RefreshDamage() end return ToolService")
	SOURCES["stub/UnboxService"] = string.gsub(SOURCES["stub/UnboxService"], "return U%s*$", "function U.Refresh() end return U")
	moduleScript(SERVICES, "RebirthService", "server/Services/RebirthService.luau")
end
for _, name in { "SkillTreeService", "BaseShieldService", "PlayerTitleService", "RevengeService", "NightQuestService" } do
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
			elseif name == "MarketplaceService" then
				return { PromptProductPurchaseFinished = newSignal(), PromptProductPurchase = function() end }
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
if SCENARIO == "client" or SCENARIO == "autres" or SCENARIO == "panneau" then
	for _, name in { "HudMask", "TopSlot", "TopSpace" } do
		moduleScript(CONTROLLERS:FindFirstChild("UI"), name, `client/Controllers/UI/{name}.luau`)
	end
	local modules = folder(CONTROLLERS, "NightQuest")
	for _, name in { "Show", "Marker", "Decor" } do
		moduleScript(modules, name, `client/Controllers/NightQuest/{name}.luau`)
	end
	moduleScript(CONTROLLERS, "NightQuestController", QUESTUI)
	moduleScript(CONTROLLERS, "ShopLockController", LOCKUI)
end
startServer()
Quest, Night, SkillTree, Shield, TitleService = serverModule("NightQuestService"), serverModule("NightCycleService"), serverModule("SkillTreeService"), serverModule("BaseShieldService"), serverModule("PlayerTitleService")
NIGHT_QUESTS, TITLE_LIST = sharedModule("Config/NightQuests"), sharedModule("Config/Titles")
