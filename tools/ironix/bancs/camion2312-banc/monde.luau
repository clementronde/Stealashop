--!nocheck
-- Monde du banc camion2312 : ce qui précède setup.luau (interrupteurs, bouchons), puis (WORLD) la rue, l'écran, le joueur.
FLAGS = { TruckCutscene = CUTSCENE ~= false, TruckGuide = GUIDE ~= false }
SOURCES["shared/LiveFeatures.luau"] = [==[
return { On = function(name) return FLAGS[name] == true end, OnChanged = function() return function() end end }
]==]
-- Valeurs du fichier forcées pour ce banc : map courte du DEV (impact 2,205 s) sauf dans le scénario « long », masque du HUD du DEV.
FEATURES_FILE = SOURCES["shared/Config/Features.luau"]
do
	local forced = FEATURES_FILE
	for name, value in { HudMaskIntent = true, HudMaskIntentDev = true, ShortCorridor = not LONG, ShortCorridorDev = not LONG, LoadingReal = true } do
		local count
		forced, count = string.gsub(forced, `\n\t{name} = %a+`, `\n\t{name} = {value}`)
		assert(count == 1, name)
	end
	SOURCES["shared/Config/Features.luau"] = forced
end
time = function() return now() end -- LoadingGate : 60 s au plus
BUSY = {} -- réponses des bouchons, par nom
SOURCES["stub/GuardService"] = [==[
return { IsChased = function(p) return BUSY.GuardChased == p end, IsNightChased = function(p) return BUSY.NightChased == p end, IsStunned = function(p) return BUSY.Caught == p end, StartDriverChase = function() return nil end }
]==]
SOURCES["stub/PvPService"] = [==[
return { GetIntruders = function(victim) return if BUSY.IntruderOf and BUSY.IntruderOf[1] == victim then { BUSY.IntruderOf[2] } else {} end }
]==]
SOURCES["stub/BatService"] = [==[
local BatService = { listeners = {} }
function BatService.OnHit(fn) table.insert(BatService.listeners, fn) return function() end end
return BatService
]==]
SOURCES["stub/ChaseController"] = "return { IsChased = function() return BUSY.Chased == true end }"
SOURCES["stub/TheftAlertController"] = "return { IsShown = function() return BUSY.Alert == true end }"
SOURCES["stub/CatchSceneController"] = "return { GetState = function() return { Active = BUSY.CatchScene == true } end }"
if FIRST then
	local count
	SOURCES["shared/Config/TruckEvent.luau"], count = string.gsub(SOURCES["shared/Config/TruckEvent.luau"], "OnlyFirst = false", "OnlyFirst = true")
	assert(count == 1)
end
