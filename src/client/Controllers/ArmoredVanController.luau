--!strict
-- ArmoredVanController (client ; a425, 24/11, L-324) : ce que le joueur voit du fourgon blindé de la casse du siècle
-- (serveur : ArmoredVanService ; valeurs : Config/ArmoredVan). Effets seulement : PV, coups, récompenses et colis sont au
-- serveur. Le fourgon en jeu : copie de ENV_Event_ArmoredVan de Clément, tag ArmoredVan (posé par le serveur).
--
--   - Gyrophares (L-324 Q2) : les pièces nommées dans Beacons.Left (Beacon_L, LightBar_L) et Beacons.Right (Beacon_R,
--     LightBar_R) clignotent en alternance, Period s par côté, tant que le fourgon roule (LocalTransparencyModifier du
--     côté éteint = Dim). Absents : rien.
--   - Casse (attribut ExplodedAt du fourgon, heure serveur ; L-324 Q1) : l'explosion du camion (TruckController)
--     reprise : chaque Pieces/Piece_xx (dont la porte ronde du coffre) part à l'horizontale à l'opposé de BlastPoint,
--     avec une montée (vitesses, rotation, chute et rebond : Config/TruckEvent Debris*, les mêmes que le camion),
--     retombe, reste DebrisLifetime s, puis s'efface en DebrisFadeTime s. Cargo (le trésor), hors de Pieces, reste
--     visible jusqu'au retrait du fourgon par le serveur (ArmoredVan.RemoveDelay). Explosion native locale (sans force
--     ni dégât) et son ExplosionSound (MarkerSounds.find ; absent : muet) à BlastPoint, si la casse est vue dans la
--     demi-seconde. Jet de billets (facultatif) : CashJet.Count copies de FX_Collect_Bill (Assets, l'effet du
--     ramassage) lancées de CashPoint vers l'arrière, qui retombent et s'effacent avec les pièces. Casse reçue trop
--     tard (streaming) : pièces cachées tout de suite. Sans BlastPoint : centre de la boîte englobante du modèle.
--   - Roues : pas tournées ici. Le serveur déplace tout le fourgon à chaque image (PivotTo répliqué) : une rotation
--     locale des roues serait écrasée. a595 (Features.VanClientMotion / …Dev) : c'est ClientMotionController qui le
--     déplace chez ce joueur, et il s'arrête à PathStop (posé avant ExplodedAt) avant que la casse ne parte d'ici.
--   - Billboard (Cantin 06/12, Features.VanBillboardDistance / …Dev, lu en direct ; Shared/VanBillboard, valeurs
--     Config/ArmoredVan.BillboardDistance) : la barre de vie ou la jauge « VanHP » posée par le serveur (copie de
--     BB_ArmoredVanHP ou de BB_VanGauge de Clément, taille studs + pixels, MaxDistance 400) est réglée ici, chez ce
--     joueur seulement : taille en studs (ce qu'elle mesure aujourd'hui à ReferenceDistance studs sur cet écran) et
--     MaxDistance ; plafond et plancher en pixels tenus à chaque image (taille en studs corrigée selon la distance de la
--     caméra, VanBillboard.Factor). AlwaysOnTop n'est pas touché. Plan relu chaque RefreshSeconds s (interrupteur,
--     taille de l'écran, champ de la caméra). Coupé : valeurs du serveur remises.
--
--   - Décompte (Cantin 14/12, Features.VanCountdown / …Dev ; Shared/VanCountdown) : le Timer de la jauge « NEXT ZONE IN 14s »
--     descend chaque seconde d'après EndsAt ; coupé : le texte fixe de Clément.
--   - Coup trop faible (Cantin 14/12, Features.VanTooWeak / …Dev, lu à chaque coup ; Config/ArmoredVan.V2.TooWeak) : chez
--     le frappeur seulement, un coup validé par le serveur (WindowHit, déjà reçu : aucun remote de plus) qui ajoute moins
--     de MaxShare de la progression du palier (dégâts / attribut StepThreshold du fourgon, posé par le serveur) montre
--     au-dessus de la jauge, en rouge, « TOO WEAK FOR ZONE 6! EASIER IN 14s » (zone = attribut StepZone ; secondes =
--     Shared/VanCountdown, réécrites chaque seconde) pendant ShowSeconds s, au plus une fois toutes les EverySeconds s.
--     Billboard créé ici (PlayerGui, taille en studs, UIAspectRatioConstraint), jamais dans le modèle ni la jauge de
--     Clément. Coupé (ou attributs absents) : rien.
--
-- Coupé par Config/Features.ArmoredVan = false. API : aucune.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local ArmoredVan = require(Config:WaitForChild("ArmoredVan"))
local Features = require(Config:WaitForChild("Features"))
local TruckEvent = require(Config:WaitForChild("TruckEvent"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local VanBillboard = require(Shared:WaitForChild("VanBillboard"))
local VanCountdown = require(Shared:WaitForChild("VanCountdown"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

-- Une pièce qui vole (pièce du fourgon, ou copie locale d'un billet).
type Flyer = {
	Piece: PVInstance,
	Parts: { BasePart },
	Offset: CFrame, -- pivot de la pièce dans l'espace de son centre
	Position: Vector3, -- centre
	Rotation: CFrame,
	Velocity: Vector3,
	Axis: Vector3,
	Spin: number, -- rad/s
	HalfHeight: number,
	Resting: boolean,
	Copy: boolean, -- copie locale (billet) : détruite à la fin
}

type Blast = {
	StartedAt: number, -- os.clock() local de la casse
	GroundY: number,
	Flyers: { Flyer },
}

-- Billboard du fourgon et ses valeurs d'origine (celles du serveur), remises quand l'interrupteur est coupé.
type Bar = {
	Gui: BillboardGui,
	Size: UDim2,
	MaxDistance: number,
	Applied: boolean,
	Width: number, -- studs, sans plancher ni plafond (0 tant que rien n'est appliqué)
	Height: number,
	LowerLimit: number,
	UpperLimit: number,
	Factor: number, -- multiplicateur posé en dernier (plancher ou plafond en pixels)
	TimerText: string?, -- dernier texte écrit dans le Timer de la jauge (VanCountdown), nil : rien d'écrit
}

type Watch = {
	Model: Model,
	Bars: { [BillboardGui]: Bar },
	BarConnection: RBXScriptConnection?,
	Left: { BasePart },
	Right: { BasePart },
	Blinking: boolean,
	Exploded: boolean,
	TextEndsAt: number?, -- VanBarsLite : EndsAt du dernier texte du Timer ; nil : à recalculer
	TextFrom: number, -- heures serveur entre lesquelles ce texte ne change pas
	TextUntil: number,
	Connection: RBXScriptConnection?,
}

-- Noms posés par ArmoredVanService et noms du modèle de Clément (L-324, Contract/Models).
local TAG = "ArmoredVan"
local EXPLODED_AT_ATTRIBUTE = "ExplodedAt"
local ENDS_AT_ATTRIBUTE = "EndsAt" -- heure serveur de la fin du trajet (ArmoredVanService)
local PIECES_NAME = "Pieces"
local BLAST_POINT = "BlastPoint"
local CASH_POINT = "CashPoint"
local ASSETS_NAME = "Assets"
local SOUND_HOLDER = "ArmoredVanExplosionSound" -- Attachment local du Terrain qui porte le son
-- Comme TruckController : effets seulement si la casse est vue dans la demi-seconde ; une pièce qui retombe à moins de
-- 4 studs/s s'arrête ; un son joué disparaît au plus tard 10 s après.
local FX_MAX_AGE = 0.5
local REST_SPEED = 4
local SOUND_MAX_LIFETIME = 10
-- Billboard (Cantin 06/12) : la taille tenue au plancher ou au plafond n'est réécrite que si elle bouge de plus de 1 %.
local BAR_FACTOR_STEP = 0.01
-- N3 (Cantin 21/12, Features.VanBarsLite / …Dev) : au-delà de MaxDistance + LITE_MARGIN studs, la jauge n'est pas dessinée,
-- sa taille n'est plus réécrite (elle l'est à l'image où elle revient dans cette marge) ; le texte du Timer n'est
-- recalculé que quand il doit changer. Coupé : comme avant, à chaque image.
local LITE_MARGIN = 30 -- V0
-- Coup trop faible (Cantin 14/12) : attributs posés par ArmoredVanService (StepZone, StepThreshold) et WindowService
-- (WindowId) ; le billboard du message ; sa hauteur n'est réécrite que si elle bouge de plus de LIFT_STEP studs.
local TOO_WEAK_SWITCH = "VanTooWeak"
local STEP_ZONE_ATTRIBUTE = "StepZone"
local STEP_THRESHOLD_ATTRIBUTE = "StepThreshold"
local WINDOW_ID_ATTRIBUTE = "WindowId"
local HEALTH_BAR_POINT = "HealthBarPoint"
local TOO_WEAK_NAME = "VanTooWeak"
local LIFT_STEP = 0.05

-- Message « TOO WEAK » affiché (un seul à la fois).
type Weak = {
	Gui: BillboardGui,
	Label: TextLabel,
	Watch: Watch,
	Zone: number,
	Until: number, -- os.clock() local de sa fin
	Lift: number,
}

local ArmoredVanController = {}

local barsLite: () -> boolean = function(): boolean
	return false
end

local watches: { [Model]: Watch } = {}
local weak: Weak? = nil
local weakShownAt = -math.huge
local blasts: { Blast } = {}
local random = Random.new()
local blinkSide = -1
local barsCheckedAt = 0

-- Outils -----------------------------------------------------------------------------------------------------------

local function partsOf(root: Instance): { BasePart }
	local list: { BasePart } = {}
	if root:IsA("BasePart") then
		table.insert(list, root :: BasePart)
	end
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(list, descendant :: BasePart)
		end
	end
	return list
end

local function boxOf(piece: PVInstance): (CFrame, Vector3)
	if piece:IsA("BasePart") then
		local part = piece :: BasePart
		return part.CFrame, part.Size
	end
	return (piece :: Model):GetBoundingBox()
end

local function setFade(parts: { BasePart }, fade: number)
	for _, part in parts do
		part.LocalTransparencyModifier = fade
	end
end

local function between(low: number, high: number): number
	return low + random:NextNumber() * math.max(high - low, 0)
end

-- Demi-hauteur, dans le monde, d'une boîte `size` orientée par `frame`.
local function verticalHalf(frame: CFrame, size: Vector3): number
	return (math.abs(frame.XVector.Y) * size.X + math.abs(frame.YVector.Y) * size.Y + math.abs(frame.ZVector.Y) * size.Z) / 2
end

-- Direction horizontale de `from` vers `to` (au hasard si elles se confondent).
local function outward(from: Vector3, to: Vector3): Vector3
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if flat.Magnitude > 1e-3 then
		return flat.Unit
	end
	local angle = random:NextNumber() * 2 * math.pi
	return Vector3.new(math.cos(angle), 0, math.sin(angle))
end

local function flyer(piece: PVInstance, velocity: Vector3, copy: boolean): Flyer
	local cf, size = boxOf(piece)
	return {
		Piece = piece,
		Parts = partsOf(piece),
		Offset = cf:ToObjectSpace(piece:GetPivot()),
		Position = cf.Position,
		Rotation = cf.Rotation,
		Velocity = velocity,
		Axis = random:NextUnitVector(),
		Spin = between(-TruckEvent.DebrisSpinMax, TruckEvent.DebrisSpinMax),
		HalfHeight = verticalHalf(cf, size),
		Resting = false,
		Copy = copy,
	}
end

-- Gyrophares -------------------------------------------------------------------------------------------------------

local function beaconParts(model: Model, names: { string }): { BasePart }
	local list: { BasePart } = {}
	for _, name in names do
		local found = Find.path(model, name)
		if found then
			for _, part in partsOf(found) do
				table.insert(list, part)
			end
		end
	end
	return list
end

local function setBlink(watch: Watch, side: number)
	local dim = ArmoredVan.Beacons.Dim
	setFade(watch.Left, if side == 0 then 0 else dim)
	setFade(watch.Right, if side == 1 then 0 else dim)
end

local function stopBlink(watch: Watch)
	watch.Blinking = false
	setFade(watch.Left, 0)
	setFade(watch.Right, 0)
end

-- Billboard (Cantin 06/12) -------------------------------------------------------------------------------------------

local function restoreBar(bar: Bar)
	if not bar.Applied then
		return
	end
	bar.Applied = false
	bar.Gui.Size = bar.Size
	bar.Gui.MaxDistance = bar.MaxDistance
end

-- Point du monde où le billboard est accroché (son Adornee, sinon son parent).
local function barPosition(gui: BillboardGui): Vector3?
	local anchor: Instance? = gui.Adornee or gui.Parent
	if anchor == nil then
		return nil
	elseif anchor:IsA("Attachment") then
		return anchor.WorldPosition
	elseif anchor:IsA("PVInstance") then
		return anchor:GetPivot().Position
	end
	return nil
end

-- Plancher et plafond en pixels : la taille en studs suit la distance de la caméra hors des deux limites. `force` :
-- toujours écrite (plan changé) ; sinon seulement quand le multiplicateur a bougé de plus de BAR_FACTOR_STEP.
local function sizeBar(bar: Bar, force: boolean)
	local camera = Workspace.CurrentCamera
	local position = barPosition(bar.Gui)
	local factor = 1
	if camera and position then
		local distance = (camera.CFrame.Position - position).Magnitude
		if not force and barsLite() and distance > bar.Gui.MaxDistance + LITE_MARGIN then
			return -- pas dessinée à cette distance
		end
		factor = VanBillboard.Factor(bar.LowerLimit, bar.UpperLimit, distance)
	end
	if not force and math.abs(factor - bar.Factor) <= BAR_FACTOR_STEP * bar.Factor then
		return
	end
	bar.Factor = factor
	bar.Gui.Size = UDim2.fromScale(bar.Width * factor, bar.Height * factor)
end

-- Taille en studs, distance maximale et limites (plancher, plafond) d'un billboard, d'après ses valeurs d'origine.
local function refreshBar(bar: Bar, on: boolean)
	local camera = Workspace.CurrentCamera
	local settings = if on then VanBillboard.Config() else nil
	local plan = if settings and camera
		then VanBillboard.Plan(
			bar.Size.X.Scale,
			bar.Size.X.Offset,
			bar.Size.Y.Scale,
			bar.Size.Y.Offset,
			camera.ViewportSize.X,
			camera.ViewportSize.Y,
			camera.FieldOfView,
			settings
		)
		else nil
	if plan == nil then
		restoreBar(bar)
		return
	end
	local changed = not bar.Applied or bar.Width ~= plan.Width or bar.Height ~= plan.Height
	bar.Applied = true
	bar.Width = plan.Width
	bar.Height = plan.Height
	bar.LowerLimit = plan.LowerLimit
	bar.UpperLimit = plan.UpperLimit
	bar.Gui.MaxDistance = plan.MaxDistance
	sizeBar(bar, changed)
end

local function refreshBars()
	local on = VanBillboard.On()
	for _, watch in watches do
		for _, bar in watch.Bars do
			refreshBar(bar, on)
		end
	end
end

local function addBar(watch: Watch, instance: Instance)
	if not instance:IsA("BillboardGui") or instance.Name ~= VanBillboard.BarName or watch.Bars[instance] ~= nil then
		return
	end
	local bar: Bar = {
		Gui = instance,
		Size = instance.Size,
		MaxDistance = instance.MaxDistance,
		Applied = false,
		Width = 0,
		Height = 0,
		LowerLimit = 0,
		UpperLimit = 0,
		Factor = 1,
		TimerText = nil,
	}
	watch.Bars[instance] = bar
	watch.TextEndsAt = nil
	refreshBar(bar, VanBillboard.On())
end

-- Décompte (Cantin 14/12, Features.VanCountdown / …Dev) : le Timer de la jauge (« NEXT ZONE IN 14s », de Clément) est écrit
-- chaque seconde d'après EndsAt (fin du trajet, heure serveur), jusqu'à la casse. Texte seulement, une écriture par seconde.
local function updateCountdown(watch: Watch)
	local endsAt = watch.Model:GetAttribute(ENDS_AT_ATTRIBUTE)
	if watch.Exploded or type(endsAt) ~= "number" then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local lite = barsLite()
	if lite and watch.TextEndsAt == endsAt and now >= watch.TextFrom and now < watch.TextUntil then
		return
	end
	local v2 = (ArmoredVan :: any).V2
	local text = VanCountdown.Text(endsAt - now, ArmoredVan.TravelTime, v2.StepTime, #v2.StepZones, v2.Countdown)
	local written = true
	for _, bar in watch.Bars do
		if bar.TimerText ~= text then
			local timer = bar.Gui:FindFirstChild("Timer", true)
			if timer and timer:IsA("TextLabel") then
				(timer :: TextLabel).Text = text
				bar.TimerText = text
			else
				written = false -- Timer pas encore arrivé (streaming) : cherché de nouveau à l'image suivante
			end
		end
	end
	if lite and written then
		watch.TextEndsAt = endsAt
		watch.TextFrom = now
		watch.TextUntil = now + VanCountdown.NextChange(endsAt - now, ArmoredVan.TravelTime, v2.StepTime, #v2.StepZones)
	else
		watch.TextEndsAt = nil
	end
end

-- Coup trop faible (Cantin 14/12, Features.VanTooWeak / …Dev) ---------------------------------------------------------

-- Texte du message : zone du palier, secondes du décompte de la jauge (Shared/VanCountdown, même calcul) ; nil sans EndsAt.
local function weakText(watch: Watch, zone: number): string?
	local endsAt = watch.Model:GetAttribute(ENDS_AT_ATTRIBUTE)
	if type(endsAt) ~= "number" then
		return nil
	end
	local v2 = (ArmoredVan :: any).V2
	local spec = v2.TooWeak
	local texts = { Next = string.format(spec.Text, zone), Last = string.format(spec.LastText, zone) }
	return VanCountdown.Text(endsAt - Workspace:GetServerTimeNow(), ArmoredVan.TravelTime, v2.StepTime, #v2.StepZones, texts)
end

-- Hauteur du message au-dessus de son point : juste au-dessus de la jauge (son décalage et sa hauteur en studs, réglée
-- par VanBillboard), sinon au-dessus du point.
local function weakLift(watch: Watch): number
	local spec = (ArmoredVan :: any).V2.TooWeak
	local top = 0
	for _, bar in watch.Bars do
		local gui = bar.Gui
		top = math.max(top, gui.StudsOffset.Y + gui.StudsOffsetWorldSpace.Y + gui.Size.Y.Scale / 2)
	end
	return top + spec.Gap + spec.Size.Y / 2
end

local function hideWeak()
	local current = weak
	weak = nil
	if current then
		current.Gui:Destroy()
	end
end

local function showWeak(watch: Watch, zone: number, untilAt: number)
	local spec = (ArmoredVan :: any).V2.TooWeak
	local text = weakText(watch, zone)
	local player = Players.LocalPlayer
	local playerGui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	local point = watch.Model:FindFirstChild(HEALTH_BAR_POINT, true)
	local adornee: Instance? = if point and point:IsA("Attachment") then point else watch.Model.PrimaryPart
	if text == nil or playerGui == nil or adornee == nil then
		return
	end
	local lift = weakLift(watch)
	local gui = Instance.new("BillboardGui")
	gui.Name = TOO_WEAK_NAME
	gui.Size = UDim2.fromScale(spec.Size.X, spec.Size.Y)
	gui.AlwaysOnTop = true -- TOO WEAK : billboard du code (PlayerGui), jamais celui de Clément
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.Adornee = adornee
	gui.StudsOffsetWorldSpace = Vector3.new(0, lift, 0)
	local label = Instance.new("TextLabel")
	label.Name = "Message"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(spec.Color[1], spec.Color[2], spec.Color[3])
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.TextStrokeTransparency = 0
	label.Text = text
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = spec.Size.X / spec.Size.Y
	ratio.Parent = label
	label.Parent = gui
	gui.Parent = playerGui
	weak = { Gui = gui, Label = label, Watch = watch, Zone = zone, Until = untilAt, Lift = lift }
end

-- Coup validé par le serveur (WindowHit) : rien si ce n'est pas le coup de ce joueur sur un fourgon suivi.
local function onWindowHit(windowId: string, hitter: Player?, damage: number?)
	if hitter == nil or hitter ~= Players.LocalPlayer or type(damage) ~= "number" or damage ~= damage or damage <= 0 then
		return
	end
	if not LiveFeatures.On(TOO_WEAK_SWITCH) then
		return
	end
	local spec = (ArmoredVan :: any).V2.TooWeak
	for model, watch in watches do
		if watch.Exploded or model:GetAttribute(WINDOW_ID_ATTRIBUTE) ~= windowId then
			continue
		end
		local threshold = model:GetAttribute(STEP_THRESHOLD_ATTRIBUTE)
		local zone = model:GetAttribute(STEP_ZONE_ATTRIBUTE)
		if type(threshold) ~= "number" or threshold <= 0 or type(zone) ~= "number" then
			return
		end
		if damage / threshold >= spec.MaxShare then
			return
		end
		local now = os.clock()
		if weak ~= nil or now - weakShownAt < spec.EverySeconds then
			return
		end
		weakShownAt = now
		showWeak(watch, zone, now + spec.ShowSeconds)
		return
	end
end

-- Chaque image, tant que le message est là : retiré à la fin, à la casse ou au départ du fourgon ; texte réécrit quand
-- la seconde change ; hauteur suivie (la jauge change de taille avec la distance).
local function updateWeak()
	local current = weak
	if current == nil then
		return
	end
	local watch = current.Watch
	if os.clock() >= current.Until or watch.Exploded or watches[watch.Model] ~= watch or not LiveFeatures.On(TOO_WEAK_SWITCH) then
		hideWeak()
		return
	end
	local text = weakText(watch, current.Zone)
	if text and current.Label.Text ~= text then
		current.Label.Text = text
	end
	local lift = weakLift(watch)
	if math.abs(lift - current.Lift) > LIFT_STEP then
		current.Lift = lift
		current.Gui.StudsOffsetWorldSpace = Vector3.new(0, lift, 0)
	end
end

-- Casse ------------------------------------------------------------------------------------------------------------

-- Billets de FX_Collect_Bill lancés de CashPoint vers l'arrière du fourgon (facultatif).
local function cashJet(model: Model, blast: Blast)
	local spec = ArmoredVan.CashJet
	local point = Find.path(model, CASH_POINT)
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_NAME)
	local template = if assets then assets:FindFirstChild(spec.Asset, true) else nil
	if point == nil or not point:IsA("Attachment") or template == nil or not template:IsA("PVInstance") then
		return
	end
	local origin = (point :: Attachment).WorldPosition
	local back = outward(model:GetPivot().Position, origin)
	for _ = 1, spec.Count do
		local copy = (template :: PVInstance):Clone() :: PVInstance?
		if copy == nil then
			return -- pas Archivable
		end
		for _, descendant in copy:GetDescendants() do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			end
		end
		for _, part in partsOf(copy) do
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CastShadow = false
		end
		copy:PivotTo(CFrame.new(origin) * CFrame.Angles(0, random:NextNumber() * 2 * math.pi, 0))
		copy.Parent = Workspace
		local yaw = between(-spec.Spread, spec.Spread)
		local direction = CFrame.fromAxisAngle(Vector3.yAxis, yaw):VectorToWorldSpace(back)
		local velocity = direction * between(spec.Speed[1], spec.Speed[2]) + Vector3.new(0, between(spec.Up[1], spec.Up[2]), 0)
		table.insert(blast.Flyers, flyer(copy, velocity, true))
	end
end

-- Lot H (F-084, Features.TruckExplosionFx / …Dev) : FX_TruckExplosion de Clément (VfxController.Explosion) ; true = l'effet
-- est parti, l'Explosion native n'est plus créée. Interrupteur coupé, effet absent ou erreur : false, native comme avant.
local function explosionFxPlayed(origin: Vector3): boolean
	local module = script.Parent:FindFirstChild("VfxController")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, played = pcall(function(): boolean
		return (require(module :: ModuleScript) :: any).Explosion(origin) == true
	end)
	return ok and played == true
end

local function startBlast(watch: Watch, age: number)
	stopBlink(watch)
	local model = watch.Model
	local pivot = model:GetPivot()
	local blastPoint = Find.path(model, BLAST_POINT)
	local origin: Vector3 = if blastPoint and blastPoint:IsA("Attachment")
		then (blastPoint :: Attachment).WorldPosition
		else (model:GetBoundingBox()).Position
	local blast: Blast = { StartedAt = os.clock() - age, GroundY = pivot.Position.Y, Flyers = {} }
	local folder = Find.path(model, PIECES_NAME)
	if folder then
		for _, child in folder:GetChildren() do
			if child:IsA("PVInstance") then
				local cf = boxOf(child :: PVInstance)
				local velocity = outward(origin, cf.Position) * between(TruckEvent.DebrisSpeedMin, TruckEvent.DebrisSpeedMax)
					+ Vector3.new(0, between(TruckEvent.DebrisUpMin, TruckEvent.DebrisUpMax), 0)
				table.insert(blast.Flyers, flyer(child :: PVInstance, velocity, false))
			end
		end
	end
	if age <= TruckEvent.DebrisLifetime then
		cashJet(model, blast)
	end
	table.insert(blasts, blast)
	if age > FX_MAX_AGE then
		return
	end
	local template = MarkerSounds.find(ArmoredVan.ExplosionSound)
	if template then
		local holder = Instance.new("Attachment")
		holder.Name = SOUND_HOLDER
		holder.Position = origin
		holder.Parent = Workspace.Terrain
		MarkerSounds.playSound(template, holder)
		task.delay(SOUND_MAX_LIFETIME, function()
			holder:Destroy()
		end)
	end
	if explosionFxPlayed(origin) then
		return
	end
	local fx = Instance.new("Explosion")
	fx.Position = origin
	fx.BlastRadius = ArmoredVan.ExplosionRadius
	fx.BlastPressure = 0 -- effet seulement : aucune force…
	fx.DestroyJointRadiusPercent = 0 -- … et aucun dégât
	fx.ExplosionType = Enum.ExplosionType.NoCraters
	fx.Parent = Workspace
end

-- Une image de la casse. Renvoie false quand elle est finie (pièces effacées, billets retirés).
local function stepBlast(blast: Blast, dt: number): boolean
	local age = os.clock() - blast.StartedAt
	local gravity = TruckEvent.DebrisGravity
	for _, debris in blast.Flyers do
		if debris.Resting or debris.Piece.Parent == nil then
			continue
		end
		debris.Velocity -= Vector3.new(0, gravity * dt, 0)
		local position = debris.Position + debris.Velocity * dt
		local floor = blast.GroundY + debris.HalfHeight
		if position.Y < floor then
			position = Vector3.new(position.X, floor, position.Z)
			local fall = -debris.Velocity.Y
			if fall < REST_SPEED then
				debris.Resting = true
				debris.Velocity = Vector3.zero
			else
				debris.Velocity = Vector3.new(debris.Velocity.X * 0.6, fall * TruckEvent.DebrisBounce, debris.Velocity.Z * 0.6)
				debris.Spin *= 0.5
			end
		end
		debris.Position = position
		debris.Rotation = CFrame.fromAxisAngle(debris.Axis, debris.Spin * dt) * debris.Rotation
		debris.Piece:PivotTo(CFrame.new(position) * debris.Rotation * debris.Offset)
	end
	if age > TruckEvent.DebrisLifetime then
		local fade = math.clamp((age - TruckEvent.DebrisLifetime) / math.max(TruckEvent.DebrisFadeTime, 1e-3), 0, 1)
		for _, debris in blast.Flyers do
			setFade(debris.Parts, fade)
		end
		if fade >= 1 then
			for _, debris in blast.Flyers do
				if debris.Copy then
					debris.Piece:Destroy()
				end
			end
			return false
		end
	end
	return true
end

-- Suivi des fourgons -----------------------------------------------------------------------------------------------

local function maybeExplode(watch: Watch)
	if watch.Exploded then
		return
	end
	local at = watch.Model:GetAttribute(EXPLODED_AT_ATTRIBUTE)
	if type(at) ~= "number" then
		return
	end
	watch.Exploded = true
	startBlast(watch, math.max(0, Workspace:GetServerTimeNow() - at))
end

local function track(instance: Instance)
	if not instance:IsA("Model") or watches[instance :: Model] ~= nil then
		return
	end
	local model = instance :: Model
	local watch: Watch = {
		Model = model,
		Bars = {},
		BarConnection = nil,
		Left = beaconParts(model, ArmoredVan.Beacons.Left),
		Right = beaconParts(model, ArmoredVan.Beacons.Right),
		Blinking = true,
		Exploded = false,
		TextEndsAt = nil,
		TextFrom = 0,
		TextUntil = 0,
		Connection = nil,
	}
	watches[model] = watch
	watch.Connection = model:GetAttributeChangedSignal(EXPLODED_AT_ATTRIBUTE):Connect(function()
		maybeExplode(watch)
	end)
	if blinkSide >= 0 then
		setBlink(watch, blinkSide)
	end
	for _, descendant in model:GetDescendants() do
		addBar(watch, descendant)
	end
	watch.BarConnection = model.DescendantAdded:Connect(function(descendant)
		addBar(watch, descendant)
	end)
	maybeExplode(watch)
end

local function untrack(instance: Instance)
	local watch = if instance:IsA("Model") then watches[instance :: Model] else nil
	if watch == nil then
		return
	end
	watches[watch.Model] = nil
	if watch.Connection then
		watch.Connection:Disconnect()
	end
	if watch.BarConnection then
		watch.BarConnection:Disconnect()
	end
end

local function onFrame(dt: number)
	local side = math.floor(os.clock() / math.max(ArmoredVan.Beacons.Period, 0.05)) % 2
	if side ~= blinkSide then
		blinkSide = side
		for _, watch in watches do
			if watch.Blinking then
				setBlink(watch, side)
			end
		end
	end
	local now = os.clock()
	if next(watches) ~= nil and now - barsCheckedAt >= ArmoredVan.BillboardDistance.RefreshSeconds then
		barsCheckedAt = now
		refreshBars()
	end
	for _, watch in watches do
		for _, bar in watch.Bars do
			if bar.Applied then
				sizeBar(bar, false)
			end
		end
	end
	if next(watches) ~= nil and LiveFeatures.On(VanCountdown.Switch) then
		for _, watch in watches do
			updateCountdown(watch)
		end
	end
	if weak ~= nil then
		updateWeak() -- Cantin 14/12 (VanTooWeak)
	end
	for index = #blasts, 1, -1 do
		if not stepBlast(blasts[index], dt) then
			table.remove(blasts, index)
		end
	end
end

function ArmoredVanController.Start()
	if (Features :: any).ArmoredVan ~= true then
		return
	end
	pcall(function() -- facultatif (faux arbres des bancs) : absent, comme avant
		barsLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("VanBarsLite")
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		track(instance)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(untrack)
	RunService.RenderStepped:Connect(onFrame)
	-- Cantin 14/12 (VanTooWeak) : écho des coups validés (WindowHit, déjà envoyé au frappeur), protégé (absent : rien).
	local okNet, Net = pcall(function(): any
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	local client = if okNet and type(Net) == "table" then (Net :: any).Client else nil
	if type(client) == "table" and client.WindowHit ~= nil then
		client.WindowHit:Connect(function(windowId: string, _point: Vector3, hitter: Player?, damage: number?)
			xpcall(onWindowHit, function(err: any)
				warn(`[ArmoredVanController] coup trop faible : {err}`)
			end, windowId, hitter, damage)
		end)
	end
end

return ArmoredVanController
