--!strict
-- SkyController (DEV-047, client) : ciel et lumière du cycle jour/nuit (Partie 1, 5.12 : « Ciel et
-- lumières animés côté client (Lighting.ClockTime), lampadaires allumés »).
--
-- Côté client seulement, pendant le jeu : Lighting est à Clément (2.1) et rien n'est enregistré dans
-- la place. Ce contrôleur ne change que la copie locale de Lighting, chez ce joueur.
--
-- Suit les attributs du Workspace posés par NightCycleService (NightPhase, NightPhaseEndsAt) :
--   - Day : les réglages de Clément, lus au démarrage (ClockTime, Brightness, Ambient,
--     OutdoorAmbient), jamais changés de jour.
--   - Warning : au fil de l'alerte, du jour au couchant (Night.Sky.DuskClockTime), l'ambiance
--     extérieure teintée de Night.Sky.DuskTint : « ciel qui rougit ».
--   - Night : en Night.Sky.TransitionTime s, vers la nuit (NightClockTime, NightBrightness,
--     NightAmbient, NightOutdoorAmbient), qui reste jusqu'à l'aube.
--   - Aube (Night → Day) : en TransitionTime s, retour aux réglages de Clément.
--   L'heure avance : la nuit tombe par le soir, l'aube passe par le matin. Un joueur qui arrive en
--   pleine nuit la voit tomber en TransitionTime s.
--
-- Lampadaires : proposition à Clément, absente du contrat 2.1 (liaison) : le tag `NightLight` sur la
-- partie lumineuse. La nuit, ses lumières (PointLight, SpotLight, SurfaceLight, enfants ou
-- descendants) s'allument et la pièce passe en Neon ; le jour, tout reprend l'état livré. Rien de
-- taggé : rien ne change.
--
-- Soirée d'un événement (L-1023, Clément 24/12 : DISCO) : ce contrôleur reste le seul à écrire Brightness, Ambient,
-- OutdoorAmbient, ExposureCompensation et EnvironmentDiffuseScale. EventDecorController donne une force (SetEvening, 0 à 1) ;
-- elle s'applique sur l'état du ciel du moment, multipliée par la part de jour : la nuit n'est jamais assombrie deux fois.
-- Force 0 : exactement les valeurs d'avant (exposition et lumière diffuse relues à la première soirée). Marche aussi cycle coupé.
--
-- Voile de la petite pluie (L-1038, Clément 24/12) : la part de lumière que ce contrôleur est seul à écrire (Brightness,
-- OutdoorAmbient). EventThemeController.SetVeil donne sa force et la recette de Clément (ZoneLife.RainLight). Il passe sous la
-- nuit et sous la soirée : il s'efface à mesure qu'elles entrent. Force 0 : exactement les valeurs d'avant.
--
-- Coupé par Config/Features.NightCycle = false (sauf SetEvening et SetVeil). API (client) :
--   SkyController.SetEvening(force)      SkyController.GetEvening() -> (force demandée, force écrite)
--   SkyController.SetVeil(force, recette)

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Night = require(Config:WaitForChild("Night"))
local EventDecor = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EventDecor"))

type Look = {
	Clock: number, -- heures, de 0 à 24
	Brightness: number,
	Ambient: Color3,
	Outdoor: Color3,
}

type LampState = {
	Material: Enum.Material,
	Lights: { [Light]: boolean }, -- Enabled d'origine
}

-- Posés par NightCycleService (mêmes noms là-bas).
local PHASE_ATTRIBUTE = "NightPhase"
local ENDS_AT_ATTRIBUTE = "NightPhaseEndsAt"
-- Partie lumineuse des lampadaires, posée par Clément (au contrat depuis a436 : Contract/Tags).
local LAMP_TAG = "NightLight"

local Sky = Night.Sky

local SkyController = {}

local base: Look? = nil -- réglages de Clément (le jour)
local phase: string? = nil
local fromLook: Look? = nil -- état au changement de phase
local changedAt = 0 -- os.clock() du changement de phase
local applied: Look? = nil -- dernier état écrit dans Lighting
local lampsOn = false
local started = false -- vague 72 (a246) : premier état lu au démarrage (arrivée en pleine nuit : aucun son)
local lamps: { [BasePart]: LampState } = setmetatable({}, { __mode = "k" }) :: any

local function lerpNumber(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Heure de `a` à `b` : en avançant (`forward`), sinon par le plus court.
local function lerpClock(a: number, b: number, t: number, forward: boolean): number
	local delta = (b - a) % 24
	if not forward and delta > 12 then
		delta -= 24
	end
	return (a + delta * t) % 24
end

local function lerpLook(a: Look, b: Look, t: number, forward: boolean): Look
	return {
		Clock = lerpClock(a.Clock, b.Clock, t, forward),
		Brightness = lerpNumber(a.Brightness, b.Brightness, t),
		Ambient = a.Ambient:Lerp(b.Ambient, t),
		Outdoor = a.Outdoor:Lerp(b.Outdoor, t),
	}
end

local function duskLook(day: Look): Look
	return {
		Clock = Sky.DuskClockTime,
		Brightness = day.Brightness,
		Ambient = day.Ambient,
		Outdoor = day.Outdoor:Lerp(Sky.DuskTint, math.clamp(Sky.DuskTintAmount, 0, 1)),
	}
end

local NIGHT_LOOK: Look = {
	Clock = Sky.NightClockTime,
	Brightness = Sky.NightBrightness,
	Ambient = Sky.NightAmbient,
	Outdoor = Sky.NightOutdoorAmbient,
}

local function sameLook(a: Look, b: Look): boolean
	return a.Clock == b.Clock and a.Brightness == b.Brightness and a.Ambient == b.Ambient and a.Outdoor == b.Outdoor
end

local appliedAt = 0 -- os.clock() de la dernière écriture (a283)

-- L-1023 : soirée d'un événement.
local evening = 0 -- force demandée (SetEvening)
local eveningApplied = 0 -- force écrite : demandée × part de jour
local nightShare = 0 -- 0 le jour, 1 la nuit, suit le fondu du ciel
local fromShare = 0
local baseExposure = 0
local baseDiffuse = 1
local eveningRead = false
local running = false -- le Heartbeat du cycle tourne

-- L-1038 : voile de la petite pluie.
type VeilRecipe = { BrightnessCut: number, OutdoorAmbient: Color3, OutdoorBlend: number }
local veil = 0 -- force demandée (SetVeil)
local veilApplied = 0 -- force écrite : demandée × part de jour × part sans soirée
local veilRecipe: VeilRecipe? = nil

local function veiled(look: Look, force: number): Look
	local recipe = veilRecipe
	if force == 0 or recipe == nil then
		return look
	end
	return {
		Clock = look.Clock,
		Brightness = look.Brightness * (1 - recipe.BrightnessCut * force),
		Ambient = look.Ambient,
		Outdoor = look.Outdoor:Lerp(recipe.OutdoorAmbient, recipe.OutdoorBlend * force),
	}
end

-- Vague GC3 (a283, audit a271 point 6) : un état en cours de fondu (`final` faux) n'est écrit que si l'heure a bougé
-- d'au moins Sky.ClockStep ou Sky.ApplyInterval s après la dernière écriture ; l'état final l'est toujours.
local function apply(look: Look, final: boolean?)
	local dusk = evening * (1 - nightShare)
	local rain = veil * (1 - nightShare) * (1 - dusk) -- L-1038 : la nuit et la soirée passent devant
	local last = applied
	if last and sameLook(last, look) and dusk == eveningApplied and rain == veilApplied then
		return
	end
	local now = os.clock()
	if not final and dusk == eveningApplied and last ~= nil and now - appliedAt < Sky.ApplyInterval then
		local moved = math.abs(look.Clock - last.Clock)
		if math.min(moved, 24 - moved) < Sky.ClockStep then
			return
		end
	end
	applied = look
	appliedAt = now
	local under = veiled(look, rain)
	Lighting.ClockTime = look.Clock
	if dusk == 0 then
		Lighting.Brightness = under.Brightness
		Lighting.Ambient = under.Ambient
		Lighting.OutdoorAmbient = under.Outdoor
		if eveningApplied ~= 0 then
			Lighting.ExposureCompensation = baseExposure
			Lighting.EnvironmentDiffuseScale = baseDiffuse
		end
	else
		local brightness, ambient, outdoor, exposure, diffuse = EventDecor.Disco.Evening(under.Brightness, under.Ambient, under.Outdoor, baseExposure, baseDiffuse, dusk)
		Lighting.Brightness = brightness
		Lighting.Ambient = ambient
		Lighting.OutdoorAmbient = outdoor
		Lighting.ExposureCompensation = exposure
		Lighting.EnvironmentDiffuseScale = diffuse
	end
	eveningApplied = dusk
	veilApplied = rain
end

-- Lampadaires --------------------------------------------------------------------------------

local function setLamp(part: BasePart, on: boolean)
	local state = lamps[part]
	if on then
		if state == nil then
			local lights: { [Light]: boolean } = {}
			for _, descendant in part:GetDescendants() do
				if descendant:IsA("Light") then
					lights[descendant :: Light] = (descendant :: Light).Enabled
				end
			end
			state = { Material = part.Material, Lights = lights }
			lamps[part] = state
		end
		part.Material = Enum.Material.Neon
		for light in (state :: LampState).Lights do
			light.Enabled = true
		end
	elseif state then
		lamps[part] = nil
		part.Material = state.Material
		for light, enabled in state.Lights do
			light.Enabled = enabled
		end
	end
end

local function setLamps(on: boolean)
	lampsOn = on
	for _, instance in CollectionService:GetTagged(LAMP_TAG) do
		if instance:IsA("BasePart") then
			setLamp(instance :: BasePart, on)
		end
	end
	-- a318 (L-300) : un lampadaire allumé puis sorti du streaming n'est plus tagué dans le Workspace : éteint quand même,
	-- pour qu'il ne revienne pas allumé en plein jour.
	if not on then
		for part in table.clone(lamps) do
			setLamp(part, false)
		end
	end
end

-- Vague 72 (a246) : son 2D par Shared/Anim/MarkerSounds, s'il est là (absent : rien).
local function playSound(name: string)
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local anim = if shared then shared:FindFirstChild("Anim") else nil
	local module = if anim then anim:FindFirstChild("MarkerSounds") else nil
	if module and module:IsA("ModuleScript") then
		pcall(function()
			(require(module) :: any).play(name, nil)
		end)
	end
end

-- Ciel ---------------------------------------------------------------------------------------

local function current(): Look
	return applied or base or NIGHT_LOOK
end

local function onPhaseChanged()
	local newPhase = Workspace:GetAttribute(PHASE_ATTRIBUTE)
	local name = if type(newPhase) == "string" then newPhase else nil
	if name == phase then
		return
	end
	-- Vague 72 (a246, L-229 B) : Night_Start à la tombée de la nuit, Night_End à l'aube (2D, Config/Night.Sounds).
	if started and name == "Night" then
		playSound(Night.Sounds.Start)
	elseif started and phase == "Night" then
		playSound(Night.Sounds.End)
	end
	phase = name
	fromShare = nightShare
	fromLook = current()
	changedAt = os.clock()
	setLamps(name == "Night")
end

local function update()
	local day = base
	if day == nil then
		return
	end
	local transition = math.max(Sky.TransitionTime, 1e-3)
	local t = math.clamp((os.clock() - changedAt) / transition, 0, 1)
	local from = fromLook or day
	nightShare = lerpNumber(fromShare, if phase == "Night" then 1 else 0, t)
	if phase == "Warning" then
		local endsAt = Workspace:GetAttribute(ENDS_AT_ATTRIBUTE)
		local length = math.max(Night.WarningDuration, 1e-3)
		local left = if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() else length
		local progress = math.clamp(1 - left / length, 0, 1)
		apply(lerpLook(day, duskLook(day), progress, false), progress >= 1)
	elseif phase == "Night" then
		apply(if t >= 1 then NIGHT_LOOK else lerpLook(from, NIGHT_LOOK, t, true), t >= 1)
	else
		-- Day (ou phase inconnue) : retour aux réglages de Clément, par le matin s'il faisait nuit.
		apply(if t >= 1 then day else lerpLook(from, day, t, true), t >= 1)
	end
end

-- Réglages de Clément, relus une fois (au démarrage, ou à la première soirée si le cycle est coupé).
local function capture(): Look
	local known = base
	if known ~= nil then
		return known
	end
	local look: Look = {
		Clock = Lighting.ClockTime,
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		Outdoor = Lighting.OutdoorAmbient,
	}
	base = look
	applied = look
	return look
end

function SkyController.SetEvening(force: number)
	local wanted = math.clamp(force, 0, 1)
	if wanted == evening then
		return
	end
	capture()
	if not eveningRead then -- exposition et lumière diffuse de Clément, relues à la première soirée (jamais écrites avant)
		eveningRead = true
		baseExposure = Lighting.ExposureCompensation
		baseDiffuse = Lighting.EnvironmentDiffuseScale
	end
	evening = wanted
	if not running then -- cycle coupé : pas de Heartbeat, écrit tout de suite
		apply(current(), true)
	end
end

function SkyController.GetEvening(): (number, number)
	return evening, eveningApplied
end

-- L-1038 : appelé par EventThemeController.SetVeil seulement.
function SkyController.SetVeil(force: number, recipe: VeilRecipe)
	local wanted = math.clamp(force, 0, 1)
	if wanted == veil then
		return
	end
	capture()
	veil, veilRecipe = wanted, recipe
	if not running then -- cycle coupé : pas de Heartbeat, écrit tout de suite
		apply(current(), true)
	end
end

function SkyController.Start()
	if not Features.NightCycle then
		return
	end
	base = capture()
	applied = base
	fromLook = base
	phase = "Day"
	Workspace:GetAttributeChangedSignal(PHASE_ATTRIBUTE):Connect(onPhaseChanged)
	onPhaseChanged()
	started = true
	CollectionService:GetInstanceAddedSignal(LAMP_TAG):Connect(function(instance: Instance)
		-- Pièce arrivée (streaming) : allumée en pleine nuit, remise de jour (a318 : un lampadaire qui revient peut avoir
		-- perdu, ou gardé, ce que ce client y avait changé).
		if instance:IsA("BasePart") then
			setLamp(instance :: BasePart, lampsOn)
		end
	end)
	running = true
	RunService.Heartbeat:Connect(update)
end

return SkyController
