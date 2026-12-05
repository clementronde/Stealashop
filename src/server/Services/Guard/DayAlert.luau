--!strict
-- Guard/DayAlert (serveur, 05/12 ; liaison L-602) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre
-- pas). Interrupteur Features.GuardAlert (PROD) / GuardAlertDev (DEV et TEST) ; valeurs : Config/Guards.Alert. Calculs,
-- jauge et lampe seulement : GuardService dit qui est dans le magasin, qui est dans le cône, et lance la poursuite.
--
-- Clément (03/12) : « quand on rentre dans une boutique, le vigile passe en mode alerte […] il a une lampe torche […]
-- quand on est dans cette zone de lampe torche, le point d'interrogation augmente comme les PNJ dehors […] quand il est
-- à fond, c'est là qu'il nous braque ». V0 (05/12) :
--   - le vigile de ronde (GuardDayPatrol, état Patrol) passe en alerte dès qu'un joueur est dans le volume Bounds de son
--     magasin : lampe allumée, bulle « ? » vide au-dessus de lui (état Watch) ;
--   - la jauge monte de vide à plein en Alert.FillTime s tant qu'au moins un joueur du magasin est dans le cône de sa
--     lampe (Alert.Range studs, Alert.ConeAngle degrés autour de son avant, à l'horizontale) et qu'il le voit (même
--     ligne de vue que la poursuite) ; sinon elle redescend (de plein à vide en Alert.EmptyTime s) ;
--   - pleine : GuardService lance la poursuite d'intrus (ChaseIntruder) sur le joueur vu le plus proche ; « ! » (état
--     Call) pendant toute poursuite d'un vigile de jour (Wait, Chase), lampe allumée ;
--   - personne dans le magasin et jauge vide : bulle retirée (Stroll), lampe éteinte ; hors ronde et hors poursuite
--     (capture, essoufflé, retour, garde d'un objet au sol) : pareil, et la jauge repart de zéro à la ronde suivante.
-- Discrétion (Clément, 05/12 ; GuardService._StealthTake) : un objet pris hors de sa vue ne le fait plus partir ; il
-- part dès qu'il voit le porteur dans le magasin, sans attendre la jauge.
--
-- Jauge : les attributs et la lecture de Shared/WitnessGauge (WitnessState, WitnessFill, WitnessRate, WitnessAt, en
-- heure du serveur), écrits seulement quand la pente ou l'état change, sous le tag WitnessGauge.GuardTag ;
-- WitnessController l'affiche (BB_GuardAlert, sinon BB_Witness).
--
-- API :
--   DayAlert.On() -> boolean
--   DayAlert.Config() -> table                    Config/Guards.Alert
--   DayAlert.InBox(box, position) -> boolean      dans le pavé (Bounds)
--   DayAlert.InCone(look, offset) -> boolean      à Range studs au plus, dans le demi-angle ConeAngle (à l'horizontale)
--   DayAlert.New(model) -> Gauge                  jauge d'un vigile (tag posé)
--   DayAlert.Step(gauge, inside, seen, t) -> boolean   t : heure du serveur ; true = jauge pleine
--   DayAlert.Set(gauge, state, t)                 "Stroll" (repos, jauge à 0) ou "Call" (« ! »)
--   DayAlert.Clear(gauge)                         interrupteur coupé : tag, attributs et lampe du code retirés
--   DayAlert.ServerNow() -> number
--   DayAlert.Stealth() -> boolean                 L-616 : GuardAlert et StoreStealth allumés (lampe qui dit vrai : cône en 3D,
--                                                 SpotLight du code dans le HumanoidRootPart avec ombres, voir tuneLamps)
--   DayAlert.StealthConfig() -> table             Config/Guards.Stealth

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local WitnessGauge = require(Shared.WitnessGauge) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardAlert"
local STEALTH_SWITCH = "StoreStealth" -- L-616 : lampe qui dit vrai (cône en 3D, lampe dans le HumanoidRootPart, ombres)
local CODE_LIGHT_SUFFIX = "_Code" -- la SpotLight de remplacement : <LampName>_Code

export type State = "Stroll" | "Watch" | "Call"

export type Gauge = {
	model: Model,
	state: State,
	fill: number, -- remplissage à l'instant `at`
	rate: number, -- pente (par s)
	at: number, -- heure du serveur de la dernière écriture
	nextScanAt: number, -- os.clock : prochain repérage (GuardService)
	retryAt: number, -- os.clock : prochain essai de poursuite, jauge pleine
	lampOn: boolean,
	lamps: { Instance }?, -- Light, Beam, ParticleEmitter allumés en alerte (nil : pas encore cherchés)
	codeLight: Instance?, -- la SpotLight du code, s'il a fallu
}

local DayAlert = {}

local function cfg(): any
	return Guards.Alert
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function DayAlert.On(): boolean
	return Switch.On(SWITCH)
end

function DayAlert.Config(): any
	return cfg()
end

-- L-616 : braquage sous surveillance (Features.StoreStealth / StoreStealthDev) ; demande aussi GuardAlert.
function DayAlert.Stealth(): boolean
	return Switch.On(SWITCH) and Switch.On(STEALTH_SWITCH)
end

-- L-616 : Config/Guards.Stealth (nil sur un arbre plus ancien).
function DayAlert.StealthConfig(): any
	return (Guards :: any).Stealth
end

function DayAlert.ServerNow(): number
	local ok, value = pcall(function(): number
		return Workspace:GetServerTimeNow()
	end)
	return if ok and type(value) == "number" then value else os.clock()
end

function DayAlert.InBox(box: BasePart, position: Vector3): boolean
	local p = box.CFrame:PointToObjectSpace(position)
	local half = box.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

function DayAlert.InCone(look: Vector3, offset: Vector3): boolean
	local c = cfg()
	if offset.Magnitude > c.Range then
		return false
	end
	-- L-616 (StoreStealth) : le cône de la SpotLight, en 3D autour de son avant (la lampe dit vrai).
	if Switch.On(STEALTH_SWITCH) then
		if look.Magnitude < 1e-3 or offset.Magnitude < 1e-3 then
			return true
		end
		return look.Unit:Dot(offset.Unit) >= math.cos(math.rad(math.clamp(c.ConeAngle, 0, 180)))
	end
	local ahead = flat(look)
	local direction = flat(offset)
	if ahead.Magnitude < 1e-3 or direction.Magnitude < 1e-3 then
		return true -- juste au-dessus ou en dessous de lui
	end
	return ahead.Unit:Dot(direction.Unit) >= math.cos(math.rad(math.clamp(c.ConeAngle, 0, 180)))
end

-- Lampe ----------------------------------------------------------------------------------------------------------

local function switchable(inst: Instance): boolean
	return inst:IsA("Light") or inst:IsA("Beam") or inst:IsA("ParticleEmitter")
end

local function findLamps(gauge: Gauge): { Instance }
	local found = gauge.lamps
	if found then
		return found
	end
	local list: { Instance } = {}
	local c = cfg()
	local holder = gauge.model:FindFirstChild(c.LampName, true)
	if holder then
		if switchable(holder) then
			table.insert(list, holder)
		end
		for _, inst in holder:GetDescendants() do
			if switchable(inst) then
				table.insert(list, inst)
			end
		end
	end
	if #list == 0 and c.FallbackLight then
		-- Pas de lampe livrée : une SpotLight du code dans la Head, vers l'avant, aux dimensions du cône.
		local head = gauge.model:FindFirstChild("Head") or gauge.model:FindFirstChild("HumanoidRootPart")
		if head and head:IsA("BasePart") then
			local light = Instance.new("SpotLight")
			light.Name = c.LampName .. CODE_LIGHT_SUFFIX
			light.Face = Enum.NormalId.Front
			light.Range = math.clamp(c.Range, 0, 60)
			light.Angle = math.clamp(c.ConeAngle * 2, 0, 180)
			light.Brightness = c.FallbackBrightness
			light.Color = c.FallbackColor
			light.Shadows = false
			light.Enabled = false
			light.Parent = head
			gauge.codeLight = light
			table.insert(list, light)
		end
	end
	gauge.lamps = list
	return list
end

-- L-616 : la lampe dit vrai. Braquage sous surveillance allumé : la SpotLight du code part du HumanoidRootPart (là d'où
-- part la détection), vers son avant, avec ombres ; une SpotLight livrée (AlertLamp) prend la portée et l'angle de la
-- détection (Clément garde teinte, intensité et habillage). Coupé : la lampe du code revient dans la Head, comme avant.
local function tuneLamps(gauge: Gauge, list: { Instance })
	local c = cfg()
	local stealth = Switch.On(STEALTH_SWITCH)
	local s = (Guards :: any).Stealth
	for _, inst in list do
		if inst.Parent ~= nil and inst:IsA("SpotLight") and stealth then
			inst.Range = math.clamp(c.Range, 0, 60)
			inst.Angle = math.clamp(c.ConeAngle * 2, 0, 180)
		end
	end
	local light = gauge.codeLight
	if light == nil or light.Parent == nil then
		return
	end
	local spot = light :: SpotLight
	local root = gauge.model:FindFirstChild("HumanoidRootPart")
	local head = gauge.model:FindFirstChild("Head") or root
	local holder = if stealth then root else head
	if holder and holder:IsA("BasePart") and spot.Parent ~= holder then
		spot.Parent = holder
	end
	spot.Face = Enum.NormalId.Front
	spot.Shadows = if stealth and s ~= nil then s.LampShadows == true else false
	spot.Brightness = if stealth and s ~= nil then s.LampBrightness else c.FallbackBrightness
end

local function setLamp(gauge: Gauge, on: boolean)
	if gauge.lampOn == on then
		return
	end
	gauge.lampOn = on
	if on then
		tuneLamps(gauge, findLamps(gauge))
	end
	for _, inst in findLamps(gauge) do
		if inst.Parent ~= nil then
			(inst :: any).Enabled = on
		end
	end
end

-- Jauge ----------------------------------------------------------------------------------------------------------

local function publish(gauge: Gauge)
	local model = gauge.model
	model:SetAttribute(WitnessGauge.StateAttribute, gauge.state)
	model:SetAttribute(WitnessGauge.FillAttribute, gauge.fill)
	model:SetAttribute(WitnessGauge.RateAttribute, gauge.rate)
	model:SetAttribute(WitnessGauge.AtAttribute, gauge.at)
	setLamp(gauge, gauge.state ~= "Stroll")
end

function DayAlert.New(model: Model): Gauge
	local gauge: Gauge = {
		model = model,
		state = "Stroll",
		fill = 0,
		rate = 0,
		at = DayAlert.ServerNow(),
		nextScanAt = 0,
		retryAt = 0,
		lampOn = false,
		lamps = nil,
		codeLight = nil,
	}
	pcall(function()
		CollectionService:AddTag(model, WitnessGauge.GuardTag)
	end)
	publish(gauge)
	return gauge
end

-- Remplissage à l'instant t.
local function valueAt(gauge: Gauge, t: number): number
	return math.clamp(gauge.fill + gauge.rate * math.max(t - gauge.at, 0), 0, 1)
end

-- inside : un joueur visé est dans le magasin ; seen : l'un d'eux est dans le cône et vu. true = jauge pleine.
function DayAlert.Step(gauge: Gauge, inside: boolean, seen: boolean, t: number): boolean
	local c = cfg()
	local fill = valueAt(gauge, t)
	local rate: number
	if seen then
		rate = if fill >= 1 then 0 else 1 / math.max(c.FillTime, 1e-3)
	else
		rate = if fill <= 0 then 0 else -1 / math.max(c.EmptyTime, 1e-3)
	end
	local state: State = if inside or fill > 0 or seen then "Watch" else "Stroll"
	if state ~= gauge.state or rate ~= gauge.rate then
		gauge.state = state
		gauge.fill = fill
		gauge.rate = rate
		gauge.at = t
		publish(gauge)
	end
	return fill >= 1
end

function DayAlert.Set(gauge: Gauge, state: "Stroll" | "Call", t: number)
	if gauge.state == state then
		return
	end
	gauge.state = state
	gauge.fill = if state == "Call" then 1 else 0
	gauge.rate = 0
	gauge.at = t
	publish(gauge)
end

function DayAlert.Clear(gauge: Gauge)
	setLamp(gauge, false)
	local light = gauge.codeLight
	if light then
		gauge.codeLight = nil
		light:Destroy()
	end
	gauge.lamps = nil
	local model = gauge.model
	pcall(function()
		CollectionService:RemoveTag(model, WitnessGauge.GuardTag)
	end)
	for _, name in { WitnessGauge.StateAttribute, WitnessGauge.FillAttribute, WitnessGauge.RateAttribute, WitnessGauge.AtAttribute } do
		model:SetAttribute(name, nil)
	end
end

return DayAlert
