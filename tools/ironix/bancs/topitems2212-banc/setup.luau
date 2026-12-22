--!nocheck
-- Banc topitems2212 : montage après setup266. Faux DataStoreService et UserService (injectés par run.sh), JSON réel,
-- protections réglables, LeaderboardService réduit à IsHidden, écrans de Clément selon la fiche du rapport.
STORE = {} -- [nom] = { [clé] = entier }
REQUESTS = {} -- { kind, key }
DS_DOWN = {} -- [« write » | « read »] = true : panne
DS_BUDGET = {} -- [nom de l'enum] = budget (100 par défaut)
DS_OPENED = 0
local function request(kind, key)
	table.insert(REQUESTS, { kind = kind, key = key })
	if DS_DOWN[kind] then
		error("502: API Services rejected request")
	end
end
function countRequests(kind)
	local n = 0
	for _, r in REQUESTS do
		n += if r.kind == kind then 1 else 0
	end
	return n
end
DS_FAKE = {
	GetOrderedDataStore = function(_, name)
		DS_OPENED += 1
		STORE[name] = STORE[name] or {}
		local data = STORE[name]
		return {
			SetAsync = function(_, key, value)
				assert(type(value) == "number" and value == math.floor(value) and value >= 0 and value < 2 ^ 53, "entier attendu")
				assert(#key <= 50, "clé trop longue")
				request("write", key)
				data[key] = value
			end,
			RemoveAsync = function(_, key)
				request("remove", key)
				data[key] = nil
			end,
			GetSortedAsync = function(_, ascending, size)
				assert(size >= 1 and size <= 100, "page de 1 à 100")
				request("read")
				local list = {}
				for k, v in data do
					table.insert(list, { key = k, value = v })
				end
				table.sort(list, function(a, b)
					return if ascending then a.value < b.value else a.value > b.value
				end)
				while #list > size do
					table.remove(list)
				end
				return { GetCurrentPage = function() return list end }
			end,
		}
	end,
	GetRequestBudgetForRequestType = function(_, kind)
		return DS_BUDGET[string.match(tostring(kind), "%.(%w+)$")] or 100 -- le faux Enum est un texte
	end,
}
NAMES = {} -- [UserId] = pseudo affiché rendu par UserService
US_FAKE = {
	GetUserInfosByUserIdsAsync = function(_, ids)
		table.insert(REQUESTS, { kind = "names", key = table.concat(ids, ",") })
		if DS_DOWN.names then
			error("502")
		end
		local list = {}
		for _, id in ids do
			table.insert(list, { Id = id, Username = `user{id}`, DisplayName = NAMES[id] or `Name{id}` })
		end
		return list
	end,
}

---------------------------------------------------------------- JSON (le faux Roblox rend « {} »)
local function encode(v)
	if type(v) == "table" then
		local parts = {}
		for _, x in ipairs(v) do
			table.insert(parts, encode(x))
		end
		return "[" .. table.concat(parts, ",") .. "]"
	elseif type(v) == "number" then
		return string.format("%.17g", v)
	end
	return '"' .. string.gsub(string.gsub(v, "\\", "\\\\"), '"', '\\"') .. '"'
end
local function decode(text)
	local pos = 1
	local function value()
		local c = string.sub(text, pos, pos)
		if c == "[" then
			local list = {}
			pos += 1
			while string.sub(text, pos, pos) ~= "]" do
				table.insert(list, value())
				if string.sub(text, pos, pos) == "," then
					pos += 1
				end
			end
			pos += 1
			return list
		elseif c == '"' then
			local out = ""
			pos += 1
			while string.sub(text, pos, pos) ~= '"' do
				if string.sub(text, pos, pos) == "\\" then
					pos += 1
				end
				assert(pos <= #text, "JSON coupé")
				out ..= string.sub(text, pos, pos)
				pos += 1
			end
			pos += 1
			return out
		end
		local digits = string.match(text, "^[%-%d%.e%+]+", pos)
		assert(digits, "JSON illisible")
		pos += #digits
		return tonumber(digits)
	end
	return value()
end
HttpService.JSONEncode = function(_, v) return encode(v) end
HttpService.JSONDecode = function(_, t) return decode(t) end

---------------------------------------------------------------- services du banc
PROTECTED = {} -- [service] = { [Player] = true } ; « ERROR » : la fonction plante
HIDDEN = {} -- [UserId] = true : comptes des développeurs
local function guard(name)
	return `PROTECTED.{name} and (PROTECTED.{name} == "ERROR" and error("panne") or PROTECTED.{name}[player]) == true`
end
SOURCES["stub/LeaderboardService"] = [==[
local S = {}
function S.IsHidden(userId) return HIDDEN[userId] == true end
return S
]==]
SOURCES["stub/NightCycleService"] = `local S = \{}\nfunction S.IsShielded(player) return {guard("NightCycleService")} end\nreturn S`
SOURCES["stub/BaseShieldService"] = `local S = \{}\nfunction S.IsShielded(player) return {guard("BaseShieldService")} end\nreturn S`
SOURCES["stub/PvPService"] = string.gsub(SOURCES["stub/PvPService"], "return PvPService%s*$", `function PvPService.IsBeginnerProtected(player) return {guard("PvPService")} end\nreturn PvPService`)
SOURCES["stub/TutorialService"] = string.gsub(SOURCES["stub/TutorialService"], "return TutorialService%s*$", `function TutorialService.IsActive(player) return {guard("TutorialService")} end\nreturn TutorialService`)
moduleScript(SERVICES, "LeaderboardService", "stub/LeaderboardService")
moduleScript(SERVICES, "NightCycleService", "stub/NightCycleService")
moduleScript(SERVICES, "BaseShieldService", "stub/BaseShieldService")
moduleScript(SERVICES, "TopItemsService", "server/Services/TopItemsService.luau")
moduleScript(CONTROLLERS, "TopItemsController", "client/Controllers/TopItemsController.luau")
moduleScript(CONTROLLERS, "UpdateLogController", "client/Controllers/UpdateLogController.luau")

---------------------------------------------------------------- écrans de la fiche
function buildScreens(player)
	local gui = player:FindFirstChild("PlayerGui")
	local S = { hud = {}, tabs = {} }
	local hud = gui:FindFirstChild("UI_HUD")
	for _, name in { "LeftRail", "LeftRailTouch" } do
		local rail = make("Frame", { Name = name }, hud)
		table.insert(S.hud, make("TextButton", { Name = "TopItemsButton", Visible = false }, rail))
		S.updates = make("TextButton", { Name = "UpdatesButton", Visible = false }, rail)
	end
	local top = make("ScreenGui", { Name = "UI_TopItems", Enabled = true }, nil)
	local window = make("Frame", { Name = "Window" }, top)
	S.top, S.topClose = top, make("TextButton", { Name = "CloseButton" }, window)
	local tabs = make("Frame", { Name = "Tabs" }, window)
	for _, name in { "ServerTab", "WorldTab" } do
		S.tabs[name] = make("TextButton", { Name = name }, tabs)
		make("Frame", { Name = "Selected", Visible = true }, S.tabs[name])
	end
	S.empty = make("TextLabel", { Name = "EmptyLabel", Text = "" }, window)
	S.topList = make("ScrollingFrame", { Name = "List" }, window)
	local line = make("Frame", { Name = "Template", Visible = true }, S.topList)
	for _, name in { "RankLabel", "PlayerName", "ItemName", "ValueLabel", "RarityLabel", "WeightLabel", "WhereLabel" } do
		make("TextLabel", { Name = name, Text = "x" }, line)
	end
	make("ImageLabel", { Name = "Avatar", Image = "" }, line)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, line)
	make("Frame", { Name = "You", Visible = true }, line)
	top.Parent = gui

	local log = make("ScreenGui", { Name = "UI_UpdateLog", Enabled = true }, nil)
	local logWindow = make("Frame", { Name = "Window" }, log)
	S.log, S.logClose = log, make("TextButton", { Name = "CloseButton" }, logWindow)
	S.logList = make("ScrollingFrame", { Name = "List" }, logWindow)
	local entry = make("Frame", { Name = "Template", Visible = true }, S.logList)
	for _, name in { "UpdateTitle", "NumberLabel", "LinesLabel" } do
		make("TextLabel", { Name = name, Text = "x" }, entry)
	end
	make("Frame", { Name = "Latest", Visible = true }, entry)
	log.Parent = gui
	return S
end
