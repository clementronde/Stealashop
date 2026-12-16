--!nocheck
-- lotl1612 : interrupteurs posés dans les sources (passe LOTL_PASS), Net remplacé par un faux qui note les envois et garde
-- les écouteurs (les tests appellent NET_HANDLERS.LockpickRound comme le serveur). Interrupteurs du lot absents (base
-- d'avant le lot) : assert, la passe rougit.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `lotl1612 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `lotl1612 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
end
LOTL_ON = LOTL_PASS == "on"
-- Le faux jeu n'est pas le DEV (ProductIds.IsDev faux) : la paire est posée à la valeur de la passe.
switch("FallbackSignal", LOTL_ON)
switch("FallbackSignalDev", LOTL_ON)
-- Fonctions des contrôleurs essayés, allumées dans les deux passes : seule la paire FallbackSignal change.
for _, name in { "FeedbackBox", "FeedbackWaitScreen", "Lockpick" } do
	switch(name, true)
end
for _, name in { "FeedbackKind", "FeedbackKindDev", "LockpickOnOpen", "LockpickOnOpenDev" } do
	switch(name, false)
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
			return { Disconnect = function() NET_HANDLERS[name] = nil end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]

-- Services du client que le faux Roblox d'a39 n'a pas (LockpickController) : ContextActionService (liaisons notées),
-- ProximityPromptService (Enabled), UserInputService s'il manque.
CAS_BOUND = {}
do
	local base = games.client
	local extra = {
		ContextActionService = {
			BindActionAtPriority = function(_self, name, fn)
				CAS_BOUND[name] = fn
			end,
			BindAction = function(_self, name, fn)
				CAS_BOUND[name] = fn
			end,
			UnbindAction = function(_self, name)
				CAS_BOUND[name] = nil
			end,
		},
		ProximityPromptService = { Enabled = true },
	}
	games.client = {
		GetService = function(_self, name)
			if extra[name] then
				return extra[name]
			end
			local ok, found = pcall(base.GetService, base, name)
			if ok then
				return found
			end
			if name == "UserInputService" then
				extra.UserInputService = { TouchEnabled = false, KeyboardEnabled = true, InputBegan = newSignal(), InputEnded = newSignal(), PreferredInput = nil }
				return extra.UserInputService
			end
			error(found)
		end,
		IsLoaded = function()
			return true
		end,
		Loaded = base.Loaded,
	}
end
-- Enum.ContextActionPriority.High.Value (LockpickController) : le faux Enum d'a39 rend des textes.
rawset(Enum, "ContextActionPriority", { Default = { Value = 1000 }, Medium = { Value = 1000 }, Low = { Value = 1000 }, High = { Value = 2000 } })
