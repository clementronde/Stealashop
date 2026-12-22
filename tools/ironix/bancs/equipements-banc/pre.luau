-- Banc equipements, avant le faux monde du banc tutodefend : interrupteur de la passe, DataService et TelemetryService.
if GEAR_PASS ~= "off" and GEAR_PASS ~= "repos" then
	local patched, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\tGearDev = false", "\tGearDev = true")
	assert(n == 1, "GearDev introuvable dans Features")
	SOURCES["shared/Config/Features.luau"] = patched
end
-- Télémétrie : relevé des envois ; un genre absent du vrai Config/Telemetry n'envoie rien, comme le vrai service.
ECO = {}
CARRY_STARTED = {} -- écouteurs du début d'un portage (CarryService.OnCarryStarted)
ECO_BROKEN = false
SOURCES["server/Services/TelemetryService.luau"] = [==[
return {
	LogEconomy = function(player, kind, amount, sku, fields)
		if ECO_BROKEN then error("télémétrie en panne") end
		local known = require(game:GetService("ReplicatedStorage").Shared.Config.Telemetry).Economy[kind]
		if known == nil then return false end
		local data = require(script.Parent.DataService).Get(player)
		table.insert(ECO, { player = player, kind = kind, flow = known.Flow, amount = amount, sku = sku, fields = fields, balance = data.Cash })
		return true
	end,
}
]==]
if GEAR_PASS == "achat" then
	-- Vrai DataService (posé par run.sh) sur un faux ProfileStore : SAVED = ce qui est écrit à la fin de la session.
	SAVED = {}
	SOURCES["server/Packages/ProfileStore.luau"] = [==[
local ProfileStore = { DataStoreState = "Access", IsClosing = false }
local function copy(value)
	if type(value) ~= "table" then return value end
	local out = {}
	for k, v in value do out[k] = copy(v) end
	return out
end
local function fill(target, template)
	for k, v in template do
		if target[k] == nil then
			target[k] = copy(v)
		elseif type(target[k]) == "table" and type(v) == "table" then
			fill(target[k], v)
		end
	end
end
function ProfileStore.New(_name, template)
	local store = {}
	function store.StartSessionAsync(_self, key)
		local profile = { Data = copy(SAVED[key] or template), Key = key, active = true, OnAfterSave = newSignal(), OnSessionEnd = newSignal() }
		function profile.IsActive(self) return self.active end
		function profile.Reconcile(self) fill(self.Data, template) end
		function profile.AddUserId() end
		function profile.Save(self) SAVED[key] = copy(self.Data) end
		function profile.EndSession(self)
			if self.active then
				self.active = false
				SAVED[key] = copy(self.Data)
			end
		end
		return profile
	end
	return store
end
return ProfileStore
]==]
else
	PROFILES = {}
	PROFILE_LOADED = {}
	SOURCES["server/Services/DataService.luau"] = [==[
return {
	Get = function(p) return PROFILES[p] end,
	SpendCash = function(p, n)
		local d = PROFILES[p]
		if d == nil or d.Cash < n then return false end
		d.Cash -= n
		return true
	end,
	OnProfileLoaded = function(fn) table.insert(PROFILE_LOADED, fn) return function() end end,
}
]==]
end
