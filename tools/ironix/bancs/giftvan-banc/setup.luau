--!nocheck
-- Banc giftvan : montage, après setup266, des VRAIS ArmoredVanService et WeeklyLeaderboardService (Loader.start les lance
-- avec les autres services : Init, Start, boucles). Faux : DataStoreService (OrderedDataStore en mémoire, injecté par run.sh
-- dans les services du faux Roblox, via DS_FAKE), LeaderboardService et LeaderboardStatueService (panneaux), NightCycleService
-- (toujours jour), StoreHeistService (AddEventShelf : note le rayon, ou refuse selon SHELF_MODE), WindowService (écouteurs
-- OnHit / OnBroken gardés, AddTarget). Vrais : DataService, UnboxService.GiveZoneBoxItem, ZoneBoxOdds, Config, LiveFeatures.
SHELF_MODE = "ok" -- "ok" : le rayon d'événement accepte ; "refuse" : l'objet va dans l'inventaire
SHELVES = {}
WIN_HIT, WIN_BROKEN = {}, {}
STORE = {} -- [nom] = { data = { [clé] = valeur }, reads = n }
DS_FAKE = {
	GetOrderedDataStore = function(_, name)
		STORE[name] = STORE[name] or { data = {}, reads = 0 }
		local s = STORE[name]
		return {
			SetAsync = function(_, key, value) s.data[key] = value end,
			GetSortedAsync = function(_, _ascending, size)
				s.reads += 1
				local list = {}
				for k, v in s.data do table.insert(list, { key = k, value = v }) end
				table.sort(list, function(a, b) return a.value > b.value end)
				while #list > size do table.remove(list) end
				return { GetCurrentPage = function() return list end }
			end,
		}
	end,
	GetRequestBudgetForRequestType = function() return 100 end,
}
SOURCES["stub/WindowService"] = [==[
local WindowService = {}
function WindowService.OnHit(fn) table.insert(WIN_HIT, fn) return function() end end
function WindowService.OnBroken(fn) table.insert(WIN_BROKEN, fn) return function() end end
function WindowService.AddTarget(model, maxHP) return "Event_ArmoredVan" end
function WindowService.RemoveTarget() end
return WindowService
]==]
SOURCES["stub/LeaderboardService"] = [==[
local S = {}
function S.AddBoard() end
function S.RecordIncome() return 0 end
return S
]==]
SOURCES["stub/LeaderboardStatueService"] = [==[
local S = {}
function S.Show() end
return S
]==]
SOURCES["stub/NightCycleService"] = [==[
local S = {}
function S.GetPhase() return "Day" end
function S.GetPhaseEndsAt() return 1e12 end
function S.OnPhaseChanged() return function() end end
return S
]==]
SOURCES["stub/StoreHeistService"] = [==[
local S = {}
function S.AddEventShelf(options)
	table.insert(SHELVES, options)
	if SHELF_MODE == "ok" then return {} end
	return nil
end
return S
]==]
moduleScript(SERVICES, "LeaderboardService", "stub/LeaderboardService")
moduleScript(SERVICES, "LeaderboardStatueService", "stub/LeaderboardStatueService")
moduleScript(SERVICES, "NightCycleService", "stub/NightCycleService")
moduleScript(SERVICES, "StoreHeistService", "stub/StoreHeistService")
moduleScript(SERVICES, "ArmoredVanService", "server/Services/ArmoredVanService.luau")
moduleScript(SERVICES, "WeeklyLeaderboardService", "server/Services/WeeklyLeaderboardService.luau")
