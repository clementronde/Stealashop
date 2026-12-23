-- 23/12 : l'écran UI_Quests est livré dans ce banc ; sans lui, QuestService n'envoie pas « Quest complete! Claim your reward. ».
make("ScreenGui", { Name = "UI_Quests" }, StarterGui)
--!nocheck
-- Banc quetesplus, avant chaque partie : faux services voisins qui annoncent un progrès, avec les signatures des vrais (run.sh
-- vérifie que chaque méthode demandée par QuestService existe dans le vrai service).
HITS, CAUGHT, BAT, ORIGINS, PROTECTED, SHIELDED, BOT_PLOT = {}, {}, {}, {}, {}, {}, nil
SOURCES["stub/WindowService"] = [==[
local WindowService = {}
function WindowService.OnBroken(fn) table.insert(BROKEN, fn) return function() end end
function WindowService.OnHit(fn) table.insert(HITS, fn) return function() end end
return WindowService
]==]
SOURCES["stub/GuardService"] = [==[
return { OnCatch = function(fn) table.insert(CAUGHT, fn) return function() end end }
]==]
SOURCES["stub/BatService"] = [==[
return { OnHit = function(fn) table.insert(BAT, fn) return function() end end }
]==]
SOURCES["stub/StoreHeistService"] = [==[
return { OriginOf = function(id) local o = ORIGINS[id] if o == nil then return nil, true end return o.zone, o.event == true end }
]==]
SOURCES["stub/NightCycleService"] = [==[
return { IsShielded = function(p) return SHIELDED[p] == true end }
]==]
SOURCES["stub/BotService"] = [==[
local BotService = {}
function BotService.OnTheft(fn) table.insert(BOT_THEFT, fn) return function() end end
function BotService.GetBotPlot() return BOT_PLOT end
return BotService
]==]
SOURCES["stub/PvPService"] = [==[
local PvPService = {}
function PvPService.OnTheftStarted(_fn) return function() end end
function PvPService.OnTheftEnded(fn) table.insert(PVP_ENDED, fn) return function() end end
function PvPService.IsBeginnerProtected(p) return PROTECTED[p] == true end
return PvPService
]==]
SOURCES["stub/TutorialService"] = [==[
return { Priority = 200, IsActive = function(p) return TUTORIAL_ACTIVE[p] == true end }
]==]
for _, name in { "GuardService", "BatService", "StoreHeistService", "NightCycleService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end

-- Un interrupteur forcé pour la suite : FORCE.<Nom> = true ou false.
FORCE = {}
function forceFeatures()
	local live = sharedModule("LiveFeatures")
	local on = live.On
	live.On = function(name)
		if FORCE[name] ~= nil then
			return FORCE[name]
		end
		return on(name)
	end
end
-- `n` magasins PNJ de la zone `zone` ; rend leurs modèles.
STORES = {}
function addStores(zone, n)
	for i = 1, n do
		local id = `STORE_Z{zone}_{i}`
		local model = make("Model", { Name = id })
		model:SetAttribute("Zone", zone)
		addTag(model, "NPCStore")
		model.Parent = MAP
		STORES[id] = model
		ORIGINS[id] = { zone = zone }
	end
end
-- Speed et arme : assez pour toutes les zones, sauf valeurs données.
function able(data, speed, tool)
	local strongest = sharedModule("Config/Tools").List[1]
	for _, def in sharedModule("Config/Tools").List do
		if def.Power > strongest.Power then
			strongest = def
		end
	end
	data.Stats.Speed = speed or 1e30
	data.Tools = { Owned = { "Fists", tool or strongest.Id }, Equipped = tool or strongest.Id }
end
-- `player` prend un objet du magasin (premier porteur) et le range chez lui ; `payload` : un objet déjà porté.
function bring(player, storeId, payload)
	payload = payload or { Kind = "NPCItem", StoreId = storeId, ItemId = "Z1_Brocoli" }
	CarryService.Give(player, payload); flush()
	fireList(STOWED, player, "u", "Z1_Brocoli", storeId)
	return payload
end
function profile(best, shown)
	local data = newProfile8()
	data.BestHeistZone = best
	able(data)
	for i = 1, shown or 0 do
		local list = {}
		for _, def in sharedModule("Config/Items").List do
			if def.Zone == math.max(best, 1) and not def.TutorialOnly then
				table.insert(list, def.Id)
			end
		end
		addItem(data, `s{i}`, list[(i - 1) % #list + 1], i, math.max(best, 1), 1)
	end
	return data
end
-- Pose des quêtes de Config/Quests.PlusList (portées par `carriers`), tirage du jour avec bonus dû.
function setPlus(player, ids, goals, zone) -- zone : meilleure zone figée au tirage
	local quests = dataOf(player).Quests
	local carriers = { "Heist", "OpenBoxes", "BreakWindow" }
	quests.List = {}
	for i, id in ids do
		local quest = Quests.ById[id]
		local plus = table.find(Quests.PlusList, quest) ~= nil
		quests.List[i] = { Id = if plus then carriers[i] else id, Plus = if plus then id else nil, Progress = 0, Goal = goals and goals[i] or quest.Goal, Claimed = 0, Zone = if id == "BestZone" or id == "BreakBest" then zone else nil }
	end
	quests.Plus = { Day = quests.Day, Bonus = 0, Seen = {} }
	advance(1.1)
end
function progress(player, slot)
	return dataOf(player).Quests.List[slot].Progress
end
function idsOf(player)
	return { player:GetAttribute("Quest1"), player:GetAttribute("Quest2"), player:GetAttribute("Quest3") }
end
-- Ids vus en `n` tirages, et une faute (genre en double, moins de 3 quêtes).
function draws(player, n)
	local seen, bad = {}, 0
	for _ = 1, n do
		dataOf(player).Quests.Day = 0
		local state = QuestService.GetState(player)
		local genres = {}
		for _, entry in state.List do
			seen[entry.Id] = (seen[entry.Id] or 0) + 1
			genres[GENRE[entry.Id]] = true
		end
		if countKeys(genres) ~= 3 or #state.List ~= 3 then
			bad += 1
		end
	end
	return seen, bad
end
-- Attendu indépendant : genre de chaque quête.
GENRE = {
	Heist = "vol", BestZone = "vol", NewStore = "vol", CleanHeist = "vol", OpenBoxes = "colis", RareItem = "colis", EarnCash = "argent",
	Collect = "argent", Treadmill = "tapis", TreadmillLong = "tapis", StealPlayer = "joueur", HitPlayer = "joueur", TeamBreak = "joueur",
	BreakWindow = "vitrine", BreakBest = "vitrine", HitTruck = "camion",
}
function sorted(seen)
	local names = {}
	for id in seen do
		table.insert(names, id)
	end
	table.sort(names)
	return table.concat(names, " ")
end
function literal(value)
	if type(value) == "table" then
		local parts = {}
		for k, v in value do
			table.insert(parts, `[{literal(k)}]={literal(v)}`)
		end
		table.sort(parts)
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return if type(value) == "string" then string.format("%q", value) else tostring(value)
end

function copyOf(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = copyOf(v)
	end
	return copy
end
-- Écouteurs du vrai DisplayService.OnCashOut gardés, pour simuler un ramassage sur une plaque.
CASHOUT = {}
do
	local base = startServer
	function startServer()
		local display = serverModule("DisplayService")
		local subscribe = display.OnCashOut
		display.OnCashOut = function(fn)
			table.insert(CASHOUT, fn)
			return subscribe(fn)
		end
		base()
	end
end
