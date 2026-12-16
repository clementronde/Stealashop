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
--   - personne dans le magasin et jauge vide : bulle retirée (Stroll), lampe éteinte (lampe en main, Cantin 05/12,
--     Features.GuardFlashlight : allumée pendant toute la ronde, voir Sync) ; hors ronde et hors poursuite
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
--   DayAlert.Sync(gauge, patrolling)              à chaque pas (GuardService._AlertTick) : lampe en main (Guard/Flashlight,
--                                                 Features.GuardFlashlight) posée ou retirée ; posée, la lampe reste
--                                                 allumée pendant toute la ronde (patrolling), plus seulement en alerte
--   DayAlert.FillOf(gauge, player, t) -> number    L-616 : la jauge de ce joueur (Guard/Inspect)
--   DayAlert.Eye(root) -> Vector3                origine de la détection : la lentille (Attachment du faisceau où est la
--                                                 SpotLight du code), sinon le HumanoidRootPart, comme avant
--   DayAlert.AtSill(store, box, position) -> boolean   Cantin 07/12 (Features.GuardConeEdgeFix) : sur le seuil du magasin
--                                                 (hors de Bounds, devant sa face côté rue, magasin ouvert au braquage)
-- L-941 (Cantin 16/12, Features.GuardZoneLight / GuardZoneLightDev, lu à chaque pas ; Config/Guards.ZoneLight) : la lampe
-- selon la zone du magasin. Sync(gauge, patrolling, zone) retient la portée de la zone sur la jauge et la pose sur le
-- vigile (attribut ZoneLight.RangeAttribute, lu par le cône dessiné) ; portée 0 (zone 1) : sans lampe (ni lampe en main,
-- ni lumière, même en alerte ou en poursuite) et GuardService ne repère personne. Coupé : nil, Alert.Range, comme avant.
--   DayAlert.ZoneRange(zone) -> number?            portée de la lampe en zone `zone` ; nil : coupé ou zone inconnue
--   DayAlert.Range(gauge) -> number                portée de ce vigile (Alert.Range sans portée de zone)
--   DayAlert.Dark(gauge) -> boolean                portée de zone nulle : pas de lampe
--   DayAlert.InCone(look, offset, range?)          range : portée de ce vigile (DayAlert.Range) ; nil : Alert.Range

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local WitnessGauge = require(Shared.WitnessGauge) :: any
local Switch = require(script.Parent.Switch) :: any
-- Cantin (05/12) : lampe torche en main (Features.GuardFlashlight) ; absente (arbre plus ancien) : comme avant.
local Flashlight = (function(): any
	local module = script.Parent:FindFirstChild("Flashlight")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin (07/12, Features.GuardStateReadable ; Guard/Readable) : états par joueur posés sur le vigile ; retirés ici quand
-- l'alerte ou le braquage sous surveillance est coupé. Absent (arbre plus ancien) : rien.
local Readable = (function(): any
	local module = script.Parent:FindFirstChild("Readable")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local SWITCH = "GuardAlert"
local STEALTH_SWITCH = "StoreStealth" -- L-616 : lampe qui dit vrai (cône en 3D, lampe dans le HumanoidRootPart, ombres)
local CODE_LIGHT_SUFFIX = "_Code" -- la SpotLight de remplacement : <LampName>_Code
local CONE_SWITCH = "GuardLightCone" -- Cantin 05/12 : cône de lumière dessiné chez les clients (GuardLightConeController)
local EDGE_SWITCH = "GuardConeEdgeFix" -- Cantin 07/12 : seuil du magasin (AtSill)
local ZONE_SWITCH = "GuardZoneLight" -- L-941 (Cantin 16/12) : portée de la lampe selon la zone
local OPEN_ATTRIBUTE = "HeistOpen" -- posé par StoreHeistService sur le magasin ouvert au braquage
local WINDOW = "Window" -- la vitrine (Contract/Models)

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
	patrolling: boolean, -- en ronde (Sync) : lampe en main allumée même sans alerte
	torch: boolean, -- lampe en main posée par Sync (Features.GuardFlashlight)
	players: { [Player]: Slope }, -- L-616 : jauge propre à chaque joueur (StepPlayers)
	range: number?, -- L-941 : portée de la lampe de sa zone (Sync) ; nil : Alert.Range (interrupteur coupé, zone inconnue)
}

-- L-616 : jauge d'un joueur pour ce vigile : remplissage `fill` à l'instant `at` (heure du serveur), pente `rate`.
export type Slope = { fill: number, rate: number, at: number }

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

-- Cantin 07/12 (Features.GuardConeEdgeFix / GuardConeEdgeFixDev, lu à chaque appel ; relevé joué : « hors magasin dans le
-- cône 8 », aucune réaction) : le seuil du magasin compte pour la surveillance. `position` est hors du pavé Bounds, devant
-- sa face côté rue (dans la largeur et la hauteur de cette face), à Guards.ConeMatch.ThresholdDepth studs au plus, et le
-- magasin est ouvert au braquage (attribut HeistOpen posé par StoreHeistService : vitrine cassée, chrono ou intrus ;
-- vitrine intacte ou rideau baissé : jamais). Le côté rue : du centre de Bounds vers la vitrine `Window`, comme la sortie
-- des joueurs (StoreHeistService) et la porte du vigile (GuardService) ; sans vitrine, l'avant du pivot (10.1).
-- GuardService._AlertTick s'en sert pour la jauge, le repérage, le trot et le porteur vu ; rien d'autre ne lit ce seuil
-- (chrono, StealthStore, sortie, musique, tutoriel, colis : le volume Bounds seul, comme avant).
local streets: { [Instance]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any -- magasin → direction de la rue (à plat)

function DayAlert.AtSill(store: Model, box: BasePart, position: Vector3): boolean
	local match = (Guards :: any).ConeMatch
	local depth = if match ~= nil then match.ThresholdDepth else nil
	if type(depth) ~= "number" or depth <= 0 or not Switch.On(EDGE_SWITCH) or store:GetAttribute(OPEN_ATTRIBUTE) ~= true then
		return false
	end
	local known: Vector3? = streets[store]
	local out: Vector3
	if known ~= nil then
		out = known
	else
		local window = store:FindFirstChild(WINDOW, true)
		local toward = Vector3.zero
		if window and window:IsA("BasePart") then
			toward = flat(window.Position - box.Position)
		elseif window and window:IsA("Model") then
			toward = flat(window:GetPivot().Position - box.Position)
		end
		if toward.Magnitude < 1e-3 then
			toward = flat(store:GetPivot().LookVector)
		end
		if toward.Magnitude < 1e-3 then
			return false
		end
		out = toward.Unit
		streets[store] = out
	end
	-- La face du pavé la plus tournée vers la rue (son axe X ou Z).
	local p = box.CFrame:PointToObjectSpace(position)
	local half = box.Size / 2
	local o = box.CFrame:VectorToObjectSpace(out)
	local ahead: number
	local aside: number
	local width: number
	if math.abs(o.X) >= math.abs(o.Z) then
		ahead, aside, width = p.X * math.sign(o.X) - half.X, p.Z, half.Z
	else
		ahead, aside, width = p.Z * math.sign(o.Z) - half.Z, p.X, half.X
	end
	return ahead > 0 and ahead <= depth and math.abs(aside) <= width and math.abs(p.Y) <= half.Y
end

-- L-941 : portée de la lampe d'un vigile de jour de la zone `zone` (Config/Guards.ZoneLight) ; nil : interrupteur coupé
-- ou zone inconnue (la portée commune, Alert.Range).
function DayAlert.ZoneRange(zone: any): number?
	local z = (Guards :: any).ZoneLight
	if z == nil or type(zone) ~= "number" or not Switch.On(ZONE_SWITCH) then
		return nil
	end
	local last = z.LastZone
	if type(last) ~= "number" or last <= 1 or zone ~= math.floor(zone) or zone < 1 or zone > last then
		return nil
	end
	local boost = if type(z.Boost) == "table" and type(z.Boost[zone]) == "number" then z.Boost[zone] else 1
	return cfg().Range * (zone - 1) / (last - 1) * boost
end

function DayAlert.Range(gauge: Gauge): number
	local range = gauge.range
	return if range ~= nil then range else cfg().Range
end

function DayAlert.Dark(gauge: Gauge): boolean
	local range = gauge.range
	return range ~= nil and range <= 0
end

function DayAlert.InCone(look: Vector3, offset: Vector3, range: number?): boolean
	local c = cfg()
	if offset.Magnitude > (if range ~= nil then range else c.Range) then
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
			light.Range = math.clamp(DayAlert.Range(gauge), 0, 60) -- L-941 : portée de sa zone (coupé : Alert.Range)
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
	local range = DayAlert.Range(gauge) -- L-941 : portée de sa zone (coupé : Alert.Range, comme avant)
	for _, inst in list do
		if inst.Parent ~= nil and inst:IsA("SpotLight") and stealth then
			inst.Range = math.clamp(range, 0, 60)
			inst.Angle = math.clamp(c.ConeAngle * 2, 0, 180)
		end
	end
	local light = gauge.codeLight
	if light == nil or light.Parent == nil then
		return
	end
	local spot = light :: SpotLight
	spot.Range = math.clamp(range, 0, 60)
	local root = gauge.model:FindFirstChild("HumanoidRootPart")
	local head = gauge.model:FindFirstChild("Head") or root
	-- Lampe en main (Features.GuardFlashlight) : dans l'Attachment du faisceau, à la lentille, vers l'avant du vigile.
	local beam = if gauge.torch and Flashlight ~= nil then Flashlight.Beam(gauge.model) else nil
	local holder: Instance? = if beam then beam elseif stealth then root else head
	if holder and (holder:IsA("BasePart") or holder:IsA("Attachment")) and spot.Parent ~= (holder :: any) then
		spot.Parent = holder
	end
	spot.Face = Enum.NormalId.Front
	spot.Shadows = if stealth and s ~= nil then s.LampShadows == true else false
	spot.Brightness = if stealth and s ~= nil then s.LampBrightness else c.FallbackBrightness
	-- Cantin (05/12, cône de lumière : Features.GuardLightCone) : lampe du code plus forte (Config/Guards.LightCone).
	local cone = (Guards :: any).LightCone
	if cone ~= nil and type(cone.LampBrightness) == "number" and Switch.On(CONE_SWITCH) then
		spot.Brightness = cone.LampBrightness
	end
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

-- Lampe allumée : en alerte et en poursuite (Watch, Call) ; lampe en main : aussi pendant toute la ronde. L-941 : jamais
-- sans lampe (zone 1).
local function lampWanted(gauge: Gauge): boolean
	return not DayAlert.Dark(gauge) and (gauge.state ~= "Stroll" or (gauge.patrolling and gauge.torch))
end

-- L-941 : `zone` (zone du magasin du vigile ; nil : la portée commune) donne la portée de sa lampe (ZoneRange), retenue sur
-- la jauge et posée sur le vigile ; sans lampe (portée 0), la lampe en main n'est pas posée (V0 : rangée, pas éteinte en main).
function DayAlert.Sync(gauge: Gauge, patrolling: boolean, zone: any?)
	local range = DayAlert.ZoneRange(zone)
	local retune = false
	if range ~= gauge.range then
		gauge.range = range
		local z = (Guards :: any).ZoneLight
		if z ~= nil and type(z.RangeAttribute) == "string" then
			gauge.model:SetAttribute(z.RangeAttribute, range)
		end
		retune = gauge.lamps ~= nil
	end
	local torch = Flashlight ~= nil and Flashlight.On() == true and not DayAlert.Dark(gauge)
	if torch ~= gauge.torch then
		retune = false
		gauge.torch = torch
		if torch then
			Flashlight.Equip(gauge.model)
		end
		-- La lampe du code dans l'Attachment du faisceau, ou ressortie (Head ou HumanoidRootPart) avant son retrait.
		tuneLamps(gauge, findLamps(gauge))
		if not torch and Flashlight ~= nil then
			Flashlight.Unequip(gauge.model)
		end
	end
	if retune then
		tuneLamps(gauge, findLamps(gauge)) -- L-941 : portée de zone changée (interrupteur allumé ou coupé en route)
	end
	gauge.patrolling = patrolling
	setLamp(gauge, lampWanted(gauge))
end

-- L'origine de la détection : l'Attachment du faisceau quand la lumière du code y est (la lampe dit vrai), sinon le
-- HumanoidRootPart (comme avant).
function DayAlert.Eye(root: BasePart): Vector3
	local beam = if Flashlight ~= nil then root:FindFirstChild(Flashlight.BeamName) else nil
	if beam and beam:IsA("Attachment") and beam:FindFirstChildOfClass("SpotLight") ~= nil then
		return beam.WorldPosition
	end
	return root.Position
end

-- Jauge ----------------------------------------------------------------------------------------------------------

local function publish(gauge: Gauge)
	local model = gauge.model
	model:SetAttribute(WitnessGauge.StateAttribute, gauge.state)
	model:SetAttribute(WitnessGauge.FillAttribute, gauge.fill)
	model:SetAttribute(WitnessGauge.RateAttribute, gauge.rate)
	model:SetAttribute(WitnessGauge.AtAttribute, gauge.at)
	setLamp(gauge, lampWanted(gauge))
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
		patrolling = false,
		torch = false,
		players = {},
		range = nil,
	}
	pcall(function()
		CollectionService:AddTag(model, WitnessGauge.GuardTag)
	end)
	publish(gauge)
	return gauge
end

-- L-616 : attributs de la jauge d'un joueur sur le vigile (Shared/WitnessGauge.PlayerAttributes), retirés avec nil.
local function publishPlayer(gauge: Gauge, player: Player, slope: Slope?)
	local fillName, rateName, atName = WitnessGauge.PlayerAttributes(player.UserId)
	local model = gauge.model
	model:SetAttribute(fillName, if slope then slope.fill else nil)
	model:SetAttribute(rateName, if slope then slope.rate else nil)
	model:SetAttribute(atName, if slope then slope.at else nil)
end

local function clearPlayers(gauge: Gauge)
	for player in gauge.players do
		publishPlayer(gauge, player, nil)
	end
	table.clear(gauge.players)
end

-- Remplissage à l'instant t.
local function valueAt(gauge: Gauge, t: number): number
	return math.clamp(gauge.fill + gauge.rate * math.max(t - gauge.at, 0), 0, 1)
end

-- inside : un joueur visé est dans le magasin ; seen : l'un d'eux est dans le cône et vu. true = jauge pleine.
function DayAlert.Step(gauge: Gauge, inside: boolean, seen: boolean, t: number): boolean
	local c = cfg()
	if next(gauge.players) ~= nil then
		clearPlayers(gauge) -- L-616 coupé en cours de route : plus de jauge par joueur
	end
	if Readable ~= nil and Readable.Has(gauge.model) then
		Readable.Clear(gauge.model) -- Cantin 07/12 (Guard/Readable) : plus d'état par joueur non plus
	end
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

-- L-616 (braquage sous surveillance) : une jauge par joueur. `present` : joueurs visés dans le magasin ; `seen` : ceux
-- d'entre eux dans le cône et vus. Chaque jauge monte pendant que SON joueur est vu (de vide à plein en FillTime s) et
-- redescend sinon (EmptyTime s) : personne n'hérite du « ? » d'un autre. La bulle partagée reste « ? » vide (Watch)
-- tant que quelqu'un est dedans ou qu'une jauge n'est pas vide ; chaque client lit la sienne (WitnessController).
-- Renvoie les joueurs vus dont la jauge est pleine.
function DayAlert.StepPlayers(gauge: Gauge, present: { [Player]: boolean }, seen: { [Player]: boolean }, t: number): { Player }
	local c = cfg()
	local full: { Player } = {}
	local any = next(present) ~= nil
	local candidates: { [Player]: boolean } = table.clone(present)
	for player in gauge.players do
		candidates[player] = true
	end
	for player in candidates do
		local slope = gauge.players[player]
		local fill = if slope then math.clamp(slope.fill + slope.rate * math.max(t - slope.at, 0), 0, 1) else 0
		local isSeen = seen[player] == true
		local rate: number
		if isSeen then
			rate = if fill >= 1 then 0 else 1 / math.max(c.FillTime, 1e-3)
		else
			rate = if fill <= 0 then 0 else -1 / math.max(c.EmptyTime, 1e-3)
		end
		if fill <= 0 and rate == 0 then
			if slope then
				gauge.players[player] = nil
				publishPlayer(gauge, player, nil)
			end
		else
			any = true
			if slope == nil or slope.rate ~= rate then
				local written: Slope = { fill = fill, rate = rate, at = t }
				gauge.players[player] = written
				publishPlayer(gauge, player, written)
			end
		end
		if isSeen and fill >= 1 then
			table.insert(full, player)
		end
	end
	local state: State = if any then "Watch" else "Stroll"
	if state ~= gauge.state or gauge.fill ~= 0 or gauge.rate ~= 0 then
		gauge.state = state
		gauge.fill = 0
		gauge.rate = 0
		gauge.at = t
		publish(gauge)
	end
	return full
end

-- L-616 : la jauge de `player` pour ce vigile à l'instant t (0 sans jauge) ; Guard/Inspect (Cantin, 05/12).
function DayAlert.FillOf(gauge: Gauge, player: Player, t: number): number
	local slope = gauge.players[player]
	if slope == nil then
		return 0
	end
	return math.clamp(slope.fill + slope.rate * math.max(t - slope.at, 0), 0, 1)
end

function DayAlert.Set(gauge: Gauge, state: "Stroll" | "Call", t: number)
	if next(gauge.players) ~= nil then
		clearPlayers(gauge) -- L-616 : poursuite ou repos, les jauges des joueurs repartent de zéro
	end
	if gauge.patrolling then
		gauge.patrolling = false -- hors ronde (poursuite, retour, capture…)
		setLamp(gauge, lampWanted(gauge))
	end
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
	if gauge.torch and Flashlight ~= nil then
		gauge.torch = false
		Flashlight.Unequip(gauge.model) -- la lampe en main du code
	end
	gauge.patrolling = false
	gauge.lamps = nil
	if gauge.range ~= nil then
		gauge.range = nil -- L-941 : portée de zone retirée avec l'alerte
		local z = (Guards :: any).ZoneLight
		if z ~= nil and type(z.RangeAttribute) == "string" then
			gauge.model:SetAttribute(z.RangeAttribute, nil)
		end
	end
	clearPlayers(gauge)
	if Readable ~= nil then
		Readable.Clear(gauge.model) -- Cantin 07/12 (Guard/Readable) : états par joueur retirés avec l'alerte
	end
	local model = gauge.model
	pcall(function()
		CollectionService:RemoveTag(model, WitnessGauge.GuardTag)
	end)
	for _, name in { WitnessGauge.StateAttribute, WitnessGauge.FillAttribute, WitnessGauge.RateAttribute, WitnessGauge.AtAttribute } do
		model:SetAttribute(name, nil)
	end
end

return DayAlert
