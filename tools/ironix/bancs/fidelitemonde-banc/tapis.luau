--!nocheck
-- Banc fidelitemonde, point 3 : tapis Gold, attributs de course de Clément (prototype tools/clement/tapis_gold_proto.luau,
-- L-460 point 2). Vrai TreadmillFxController, vrais Config/TreadmillFX, Settings, Music, DeepFreeze, Features (MODE = "on" :
-- ProtoFidelityWorld = true ; "off" : false, hors DEV) et Shared/TreadmillRhythm ; Shared/LiveFeatures simulé (LIVE).
-- Tapis Gold comme dans Assets du DEV (relevé MCP du 15/12) : RunBurstPoint/RunBurst (éteint, Rate 3,5, RunOnly),
-- StepGlint et RunStep (Rate 0, StepEmit 1), GoldFX/PorticoSparkle/ArchSparkle (Rate 3, RunRate 3), Frame/SunCenter/ArchHalo
-- (Rate 0,4, RunRate 0,5), GoldGlow.
-- Attendus (littéraux) : allumé, ArchHalo à 0,5 en course et 0,4 à l'arrêt ; 1 éclat et 1 pièce par apparition du gain :
-- 6 par crédit (GainPops, 6 par seconde), 12 à ×2 avec le rythme (6 × 2), 20 à ×10 au téléphone (plafond 20) ; rien sans
-- hausse de Speed ni à la baisse. Coupé : aucun Emit, ArchHalo à 0,4, comme avant.
local ON = MODE == "on"
print(`== Tapis Gold (interrupteur {if ON then "allumé" else "coupé"})`)

LIVE = { TreadmillRhythm = false }
for _, name in { "DeepFreeze", "Music", "Settings", "TreadmillFX", "Features" } do
	addModule("Config", name, SOURCES["shared/Config/" .. name .. ".luau"])
end
addModule("Config", "ProductIds", "return { IsDev = false }")
addModule("Shared", "LiveFeatures", "return { On = function(name) return LIVE[name] == true end }")
addModule("Shared", "PerfLite", SOURCES["shared/PerfLite.luau"]) -- vrai module (MobilePerfLite, Cantin 18/12) ; LIVE sans lui : coupé
addModule("Shared", "TreadmillRhythm", SOURCES["shared/TreadmillRhythm.luau"])
local Ctl = loadSource(SOURCES["client/Controllers/TreadmillFxController.luau"], "TreadmillFxController")
local me = Players.LocalPlayer

local plot = newInst("Model", "Plot", workspace)
plot:SetAttribute("OwnerUserId", 1)
CollectionService:AddTag(plot, "PlayerPlot")
local m = newInst("Model", "Treadmill")
setp(m, "Pivot", CFrame.new(0, 0, 10))
local belt = newInst("Part", "Belt", m)
newInst("Texture", "BeltTexture", belt)
local point = newInst("Attachment", "RunBurstPoint", belt)
local function emitter(name, parent, enabled, rate, attrs)
	local e = newInst("ParticleEmitter", name, parent)
	setp(e, "Enabled", enabled)
	setp(e, "Rate", rate)
	for k, v in attrs do
		e:SetAttribute(k, v)
	end
	return e
end
local burst = emitter("RunBurst", point, false, 3.5, { RunOnly = true })
local glint = emitter("StepGlint", point, true, 0, { StepEmit = 1 })
local coin = emitter("RunStep", point, true, 0, { StepEmit = 1 })
local goldFx = newInst("Folder", "GoldFX", m)
for i = 1, 4 do
	newInst("Part", "Halo" .. i, goldFx)
end
newInst("PointLight", "WingLight", newInst("Part", "WingFX", goldFx))
local arch = emitter("ArchSparkle", newInst("Part", "PorticoSparkle", goldFx), true, 3, { RunRate = 3 })
local frame = newInst("Part", "Frame", m)
local halo = emitter("ArchHalo", newInst("Attachment", "SunCenter", frame), true, 0.4, { RunRate = 0.5 })
newInst("UnionOperation", "GoldGlow", m):SetAttribute("PulseOnStep", true)
m.Parent = plot
CollectionService:AddTag(m, "Treadmill")

Ctl.Start()
me:SetAttribute("Speed", 100)
me:SetAttribute("TrainingMachine", "Treadmill")
tick(1 / 60, 2)
check(Ctl.IsAnimating(m), "course : tapis Gold animé")
check(burst.Enabled == true, "RunBurst allumé en course (comme avant)")
check(near(halo.Rate, if ON then 0.5 else 0.4), `ArchHalo en course : {if ON then "RunRate 0,5" else "0,4 comme avant"} (lu : {halo.Rate})`)
check(arch.Rate == 3, "ArchSparkle : 3 (RunRate 3 = Rate)")
check(glint._emits == 0 and coin._emits == 0, "aucun éclat avant le premier gain")

local function credit(speed, frames)
	me:SetAttribute("Speed", speed)
	tick(1 / 60, frames or 60)
end
-- Crédit d'une seconde, pops du tapis (GainPops : 6 apparitions).
credit(110)
check(glint._emits == (if ON then 6 else 0) and coin._emits == (if ON then 6 else 0), `crédit sans bulle : {if ON then 6 else 0} éclats et pièces sur la seconde (lu : {glint._emits}, {coin._emits})`)
tick(1 / 60, 60)
check(glint._emits == (if ON then 6 else 0), "plus rien sans nouveau gain")
credit(105)
check(glint._emits == (if ON then 6 else 0), "baisse de Speed : rien")
-- Rythme du tapis allumé, bulle ×2 : 12 apparitions.
LIVE.TreadmillRhythm = true
me:SetAttribute("TreadmillMultiplier", 2)
credit(200)
check(glint._emits == (if ON then 18 else 0), `rythme ×2 : {if ON then 12 else 0} de plus (lu : {glint._emits})`)
-- Téléphone, bulle ×10 : 60 → plafond 20.
UserInputService.TouchEnabled, UserInputService.KeyboardEnabled = true, false
me:SetAttribute("TreadmillMultiplier", 10)
credit(400)
check(coin._emits == (if ON then 38 else 0), `téléphone ×10 : {if ON then 20 else 0} de plus, plafond du téléphone (lu : {coin._emits})`)
-- Fin de la course : tout revient.
me:SetAttribute("TrainingMachine", nil)
tick(1 / 60, 2)
check(not Ctl.IsAnimating(m), "fin de la course")
check(near(halo.Rate, 0.4) and burst.Enabled == false, "à l'arrêt : ArchHalo à 0,4, RunBurst éteint")
local before = glint._emits
me:SetAttribute("Speed", 500)
tick(1 / 60, 60)
check(glint._emits == before, "hors course : aucune émission")

print(`tapis {MODE} : {CHECKS} vérification(s), {FAILS} échec(s)`)
