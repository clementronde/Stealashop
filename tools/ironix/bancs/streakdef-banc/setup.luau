--!nocheck
-- Banc streakdef : montage après setup266 et le setup de robuxweek (WeeklyLeaderboardService, OrderedDataStore, panneaux).
-- Faux BatService et GuardService (écouteurs gardés, tirés par le banc) ; faux CarryService du harnais complété de l'objet au
-- sol (DropStolen, GetDrop : même table de payload que le vrai) ; faux PvPService qui, comme le vrai, pose RobRules.Recover
-- dans son Init : seul le propriétaire (VictimUserId) reprend son objet.
BAT_HIT, BAT_BOT, CATCH, GROUND = {}, {}, {}, {}
SOURCES["stub/BatService"] = [==[
local S = {}
function S.OnHit(fn) table.insert(BAT_HIT, fn) return function() end end
function S.OnBotHit(fn) table.insert(BAT_BOT, fn) return function() end end
return S
]==]
SOURCES["stub/GuardService"] = [==[
local S = {}
function S.OnCatch(fn) table.insert(CATCH, fn) return function() end end
return S
]==]
do
	local patched, n = string.gsub(SOURCES["stub/CarryService"], "return CarryService%s*$", [==[
function CarryService.GetDrop(id) return GROUND[id] end
function CarryService.FailNoDrop(player, reason) return finish(player, "Failed", reason) ~= nil end
function CarryService.DropStolen(player, id)
	GROUND[id] = carrying[player]
	finish(player, "Dropped", "Bat")
end
return CarryService
]==])
	assert(n == 1, "faux CarryService pas complété")
	SOURCES["stub/CarryService"] = patched
end
SOURCES["stub/PvPService"] = [==[
local S = { Priority = 120 }
function S.OnTheftStarted(_fn) return function() end end
function S.OnTheftEnded(fn) table.insert(PVP_ENDED, fn) return function() end end
function S.Init()
	local rules = require(script.Parent.PvP.RobRules)
	rules.Recover = function(owner, id)
		local payload = GROUND[id]
		if payload == nil or payload.VictimUserId ~= owner.UserId then
			return false
		end
		GROUND[id] = nil
		return true
	end
end
return S
]==]
moduleScript(SERVICES, "BatService", "stub/BatService")
moduleScript(SERVICES, "GuardService", "stub/GuardService")
moduleScript(SERVICES, "StealStreakService", "server/Services/StealStreakService.luau")
moduleScript(folder(SERVICES, "PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
moduleScript(CONTROLLERS, "StealStreakAuraController", "client/Controllers/StealStreakAuraController.luau")
