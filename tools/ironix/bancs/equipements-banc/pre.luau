-- Banc equipements, avant le faux monde du banc tutodefend : interrupteur de la passe et DataService.
if GEAR_PASS == "on" then
	local patched, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\tGearDev = false", "\tGearDev = true")
	assert(n == 1, "GearDev introuvable dans Features")
	SOURCES["shared/Config/Features.luau"] = patched
end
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
