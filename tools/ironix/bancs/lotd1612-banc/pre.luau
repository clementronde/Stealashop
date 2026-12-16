--!nocheck
-- lotd1612 : interrupteurs posés dans les sources (passe LOTD_PASS), Net remplacé par un faux qui note les envois (comme
-- boutique1612). Interrupteurs du lot absents (base d'avant le lot) : rien de posé, les contrôles « on » doivent rougir.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `lotd1612 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value, optional)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	if cur == nil and optional then
		return false
	end
	assert(cur == "true" or cur == "false", `lotd1612 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
	return true
end
for _, name in { "RobuxShop", "VIPPass", "RobuxCrate", "FeedbackBox", "FeedbackKind", "FramewispFx", "UiAttrFx" } do
	switch(name, true)
end
LOTD_ON = string.sub(LOTD_PASS, -3) == "-on"
LOTD_GROUP = string.match(LOTD_PASS, "^(%a+)")
LOTD_SWITCHES = {}
for _, name in { "RobuxShopRaysOwner", "FeedbackWaitScreen", "SpendFxL338", "F2RPressedStates" } do
	LOTD_SWITCHES[name] = switch(name, LOTD_ON, true)
	switch(name .. "Dev", LOTD_ON, true)
end

-- Faux Roblox d'a39 : FindFirstAncestorOfClass manque (UI/FramewispFx s'en sert pour savoir si un élément est affiché).
if Methods.FindFirstAncestorOfClass == nil then
	function Methods.FindFirstAncestorOfClass(self, class)
		local inst = rawget(self, "_parent")
		while inst do
			if inst.ClassName == class then
				return inst
			end
			inst = rawget(inst, "_parent")
		end
		return nil
	end
end

NET_FIRES = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function(_self, fn)
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]
