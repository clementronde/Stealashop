--!strict
-- StoreLockController (client) : le magasin PNJ fermé pour le voleur seulement (Cantin, 2026-11-11).
--
-- Dès qu'un joueur prend un colis sur un rayon, le serveur (StoreHeistService) ferme ce magasin pour lui
-- seul, jusqu'au retour du vigile apparu pour ce vol (ou, au plus tard, jusqu'à la réouverture du
-- magasin). Le serveur décide de tout : plus de prise pour lui, et il est sorti devant la vitrine s'il
-- entre. Ici, on le montre, chez lui seul : le rideau `Shutter` du magasin (contrat 10.4) apparaît
-- baissé et solide, puis remonte à la fin. Les autres joueurs voient le magasin normal.
-- Vague 24 (a70) : le serveur ne met le magasin dans ClosedStores que si aucun vigile n'y est ni n'est
-- sur le point d'y entrer (il l'en retire le temps qu'un vigile passe) : le rideau tombe après la
-- sortie du vigile et remonte avant son retour, jamais à travers lui. Rien ne change ici.
--
-- Lu ici, posé par StoreHeistService (mêmes noms là-bas) :
--   - l'attribut ClosedStores du joueur local : les StoreId fermés pour lui, séparés par des virgules ;
--   - sur chaque magasin taggé NPCStore : StoreId, et ShutterClosedPivot (CFrame du rideau baissé).
--
-- Comment : une copie locale du rideau (jamais répliquée, jamais touchée par le serveur), rangée dans
-- Workspace/LocalShutters sous le nom « <StoreId>_LocalShutter » (jamais « Shutter » : aucune recherche
-- du contrat ne la trouve), tombe en FALL_TIME s jusqu'à ShutterClosedPivot puis devient solide. Le vrai
-- rideau est caché chez ce joueur (LocalTransparencyModifier, comme CarryController) : le serveur peut
-- le monter ou le descendre pour tout le monde sans gêner la copie. À la fin, la copie perd sa
-- collision, remonte en RISE_TIME s vers la place du vrai rideau, disparaît, et le vrai réapparaît.
-- Rien n'est ajouté aux modèles de Clément ; rien n'est envoyé au serveur.
-- Streaming : un magasin (ou son rideau) qui arrive plus tard reçoit sa copie à son arrivée ; un vrai
-- rideau qui revient du streaming est recaché.
--
-- API (client) :
--   StoreLockController.GetLocks() -> { { StoreId: string, Shown: boolean } }
--       Magasins fermés pour le joueur local, triés, et si leur rideau local est posé (test en Studio).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local ProductIds = require(Config:WaitForChild("ProductIds"))

local STORE_TAG = "NPCStore" -- contrat 2.1
local SHUTTER_NAME = "Shutter" -- contrat 10.4
local STORE_ID_ATTRIBUTE = "StoreId"
local CLOSED_ATTRIBUTE = "ClosedStores"
local CLOSED_SEPARATOR = ","
local SHUTTER_PIVOT_ATTRIBUTE = "ShutterClosedPivot"
local FOLDER_NAME = "LocalShutters"
local CLONE_NAME = "%s_LocalShutter"
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons pas encore posées : ignorées

-- V0 proposé, absent du doc : les temps du rideau du serveur (StoreHeistService).
local FALL_TIME = 0.4
local RISE_TIME = 0.8
-- 02/12 (L-588) : comme le serveur, vitesse constante (34 studs/s), jamais en moins de FALL_TIME.
local FALL_SPEED = 34

-- Cantin, 09/12 : rideau transparent (zones 2 et 3 : Part Transparency = 1) = mur invisible. Seule la copie locale
-- reçoit alors un rideau métallique V0 (corps, lattes en relief, barre basse), construit ici ; V0 à juger par Clément.
local INVISIBLE = 0.99 -- Transparency à partir de laquelle une pièce compte pour invisible
local STEEL_COLOR = Color3.fromRGB(120, 124, 130)
local STEEL_MATERIAL = Enum.Material.DiamondPlate
local SLAT_COLOR = Color3.fromRGB(104, 108, 114)
local BAR_COLOR = Color3.fromRGB(58, 60, 66)
local SLAT_SPACING = 2 -- studs entre deux lattes
local SLAT_MAX = 38 -- avec la barre basse : 40 pièces au plus
local SLAT_HEIGHT = 0.3
local SLAT_RELIEF = 0.15 -- dépassement de chaque côté
local BAR_HEIGHT = 1.2

export type LockInfo = { StoreId: string, Shown: boolean }

type Lock = {
	id: string,
	store: Model?, -- magasin trouvé (streaming : peut manquer)
	real: PVInstance?, -- le vrai rideau, caché ici
	clone: PVInstance?, -- la copie locale baissée
	cloneParts: { BasePart },
	hidden: { [Instance]: number }, -- LocalTransparencyModifier d'avant, pièces et décalques du vrai rideau
	watch: RBXScriptConnection?, -- arrivée du rideau dans un magasin déjà là
	stopMotion: (() -> ())?,
	finish: (() -> ())?, -- pendant la remontée : la termine tout de suite
}

local StoreLockController = {}

local localPlayer = Players.LocalPlayer
local locks: { [string]: Lock } = {}
local releasing: { [string]: Lock } = {} -- copies qui remontent
local folder: Folder? = nil
local warned: { [string]: boolean } = {}

local function warnOnce(key: string, message: string)
	if warned[key] then
		return
	end
	warned[key] = true
	warn(`[StoreLockController] {message}`)
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not instance:IsDescendantOf(inbox)
end

local function getFolder(): Folder
	local current = folder
	if current and current.Parent then
		return current
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	folder = created
	return created
end

-- Les StoreId fermés pour le joueur local.
local function readClosed(): { [string]: boolean }
	local set: { [string]: boolean } = {}
	local value = localPlayer:GetAttribute(CLOSED_ATTRIBUTE)
	if type(value) == "string" then
		for id in string.gmatch(value, `[^{CLOSED_SEPARATOR}]+`) do
			set[id] = true
		end
	end
	return set
end

local function findStore(id: string): Model?
	for _, instance in CollectionService:GetTagged(STORE_TAG) do
		if instance:IsA("Model") and inMap(instance) and instance:GetAttribute(STORE_ID_ATTRIBUTE) == id then
			return instance :: Model
		end
	end
	return nil
end

local function findShutter(store: Model): PVInstance?
	local object = store:FindFirstChild(SHUTTER_NAME, true)
	if object and object:IsA("PVInstance") then
		return object :: PVInstance
	end
	return nil
end

-- Toutes les pièces d'un rideau (lui-même s'il est une pièce, et ses descendants).
local function partsOf(object: Instance): { BasePart }
	local parts: { BasePart } = {}
	if object:IsA("BasePart") then
		table.insert(parts, object)
	end
	for _, descendant in object:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end
	return parts
end

-- Interrupteur (partout, ou jeu DEV seulement), relu à chaque rideau.
local function fallbackLookOn(): boolean
	return Features.ShutterFallbackLook == true or (Features.ShutterFallbackLookDev == true and ProductIds.IsDev == true)
end

-- Vrai si le rideau n'a aucune pièce visible (toutes à Transparency >= INVISIBLE, ou aucune pièce).
local function allInvisible(object: Instance): boolean
	for _, part in partsOf(object) do
		if part.Transparency < INVISIBLE then
			return false
		end
	end
	return true
end

local function steelPart(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = STEEL_MATERIAL
	part.Reflectance = 0.05
	part.Transparency = 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
end

-- Habille la copie (sur elle seule) : renvoie la copie à poser, un Model dont le corps est la Part du rideau.
-- Hauteur = axe Y du rideau ; l'axe mince est le plus petit des axes X et Z ; sans panneau debout, la copie reste telle quelle.
local function dressInvisible(clone: PVInstance): PVInstance
	if not clone:IsA("BasePart") then
		return clone -- rideau en Model tout transparent : pas de repli (aucun cas relevé)
	end
	local body = clone :: BasePart
	local size = body.Size
	local thin = math.min(size.X, size.Z)
	local width = math.max(size.X, size.Z)
	if size.Y <= thin or thin <= 0 then
		return clone
	end
	local model = Instance.new("Model")
	model.Name = clone.Name
	body.Transparency = 0
	body.Color = STEEL_COLOR
	body.Material = STEEL_MATERIAL
	body.Reflectance = 0.05
	body.Parent = model
	model.PrimaryPart = body
	local cf = body.CFrame
	local alongX = size.X >= size.Z
	local height = size.Y
	local function box(w: number, h: number, depth: number): Vector3
		return if alongX then Vector3.new(w, h, depth) else Vector3.new(depth, h, w)
	end
	local count = math.min(SLAT_MAX, math.max(0, math.floor(height / SLAT_SPACING) - 1))
	for i = 1, count do
		local y = -height / 2 + BAR_HEIGHT + (height - BAR_HEIGHT) * i / (count + 1)
		steelPart(model, `Slat_{i}`, box(width, SLAT_HEIGHT, thin + SLAT_RELIEF * 2), cf * CFrame.new(0, y, 0), SLAT_COLOR)
	end
	steelPart(model, "BottomBar", box(width, BAR_HEIGHT, thin + SLAT_RELIEF * 4), cf * CFrame.new(0, -height / 2 + BAR_HEIGHT / 2, 0), BAR_COLOR)
	return model
end

-- Déplace `target` sur path(alpha), alpha de 0 à 1 en `duration` s ; renvoie de quoi l'arrêter.
local function animate(target: PVInstance, path: (alpha: number) -> CFrame, duration: number, done: () -> ()): () -> ()
	local started = os.clock()
	local connection: RBXScriptConnection? = nil
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	connection = RunService.Heartbeat:Connect(function()
		if target.Parent == nil then
			stop()
			return
		end
		local alpha = if duration > 0 then math.min((os.clock() - started) / duration, 1) else 1
		target:PivotTo(path(alpha))
		if alpha >= 1 then
			stop()
			done()
		end
	end)
	return stop
end

local function stopMotion(lock: Lock)
	local stop = lock.stopMotion
	if stop then
		lock.stopMotion = nil
		stop()
	end
end

local function setSolid(lock: Lock, solid: boolean)
	for _, part in lock.cloneParts do
		part.CanCollide = solid
	end
end

-- Cache le vrai rideau chez ce joueur (sa valeur d'avant est gardée pour la fin).
local function hideReal(lock: Lock, real: PVInstance)
	lock.real = real
	local function hide(instance: Instance)
		if instance:IsA("BasePart") then
			local part = instance :: BasePart
			if lock.hidden[part] == nil then
				lock.hidden[part] = part.LocalTransparencyModifier
			end
			part.LocalTransparencyModifier = 1
		elseif instance:IsA("Decal") then -- Texture compris
			local decal = instance :: Decal
			if lock.hidden[decal] == nil then
				lock.hidden[decal] = decal.LocalTransparencyModifier
			end
			decal.LocalTransparencyModifier = 1
		end
	end
	hide(real)
	for _, descendant in real:GetDescendants() do
		hide(descendant)
	end
end

local function showReal(lock: Lock)
	for instance, value in lock.hidden do
		if instance:IsA("BasePart") then
			(instance :: BasePart).LocalTransparencyModifier = value
		elseif instance:IsA("Decal") then
			(instance :: Decal).LocalTransparencyModifier = value
		end
	end
	table.clear(lock.hidden)
end

-- La copie locale du vrai rideau : sans script, ancrée, sans collision tant qu'elle tombe.
local function makeClone(lock: Lock, real: PVInstance): PVInstance?
	local ok, copy = pcall(function(): Instance?
		return real:Clone()
	end)
	if not ok or copy == nil or not copy:IsA("PVInstance") then
		warnOnce(`clone:{lock.id}`, `{lock.id} : rideau impossible à copier (Archivable ?), pas de rideau local (le serveur garde la fermeture)`)
		return nil
	end
	local clone = copy :: PVInstance
	local invisible = fallbackLookOn() and allInvisible(clone)
	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		elseif descendant:IsA("Decal") then
			(descendant :: Decal).LocalTransparencyModifier = 0
		end
	end
	if invisible then
		clone = dressInvisible(clone)
	end
	local parts = partsOf(clone)
	for _, part in parts do
		part.Anchored = true
		part.CanCollide = false
		part.LocalTransparencyModifier = 0
	end
	clone.Name = string.format(CLONE_NAME, lock.id)
	lock.cloneParts = parts
	return clone
end

-- Pose le rideau local du magasin `lock.id` s'il est là (sinon à son arrivée).
local function attach(lock: Lock)
	local store = lock.store
	if store == nil or store.Parent == nil then
		store = findStore(lock.id)
		lock.store = store
		local old = lock.watch
		if old then
			old:Disconnect()
			lock.watch = nil
		end
	end
	if store == nil then
		return -- pas encore arrivé (streaming) : GetInstanceAddedSignal
	end
	-- a504 : écoute posée même quand le rideau est là, gardée jusqu'à la fin : un rideau qui sort seul du streaming
	-- (le magasin reste) revient en nouvel objet, à recacher (avant, seul un rideau absent au départ était écouté).
	if lock.watch == nil then
		local watched: Model = store
		lock.watch = watched.DescendantAdded:Connect(function(descendant: Instance)
			if descendant.Name == SHUTTER_NAME and locks[lock.id] == lock then
				task.defer(attach, lock)
			end
		end)
	end
	local real = findShutter(store)
	if real == nil then
		return
	end
	if lock.clone then
		-- Revenu du streaming : recaché, que ce soit un nouvel objet ou le même (a318, L-300 : un objet qui revient
		-- peut avoir perdu le LocalTransparencyModifier posé ici). hideReal garde la valeur d'avant la première fois.
		hideReal(lock, real)
		return
	end
	local closed = store:GetAttribute(SHUTTER_PIVOT_ATTRIBUTE)
	if typeof(closed) ~= "CFrame" then
		warnOnce(`pivot:{lock.id}`, `{lock.id} : attribut {SHUTTER_PIVOT_ATTRIBUTE} absent, pas de rideau local`)
		return
	end
	local clone = makeClone(lock, real)
	if clone == nil then
		return
	end
	local from = real:GetPivot()
	local to: CFrame = closed
	clone:PivotTo(from)
	clone.Parent = getFolder()
	lock.clone = clone
	hideReal(lock, real)
	lock.stopMotion = animate(clone, function(alpha: number): CFrame
		return from:Lerp(to, TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
	end, math.max(FALL_TIME, (from.Position - to.Position).Magnitude / FALL_SPEED), function()
		lock.stopMotion = nil
		if locks[lock.id] == lock then
			setSolid(lock, true) -- solide une fois en bas, comme le rideau du serveur
		end
	end)
end

-- Fin de la fermeture : la copie remonte vers la place du vrai rideau, puis disparaît.
local function release(lock: Lock)
	local watch = lock.watch
	if watch then
		watch:Disconnect()
		lock.watch = nil
	end
	stopMotion(lock)
	local clone = lock.clone
	lock.clone = nil
	if clone == nil then
		showReal(lock)
		return
	end
	setSolid(lock, false)
	local real = lock.real
	local from = clone:GetPivot()
	local to = if real and real.Parent then real:GetPivot() else from
	local finished = false
	local function finish()
		if finished then
			return
		end
		finished = true
		stopMotion(lock)
		lock.finish = nil
		if releasing[lock.id] == lock then
			releasing[lock.id] = nil
		end
		clone:Destroy()
		showReal(lock)
	end
	lock.finish = finish
	releasing[lock.id] = lock
	lock.stopMotion = animate(clone, function(alpha: number): CFrame
		return from:Lerp(to, TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	end, RISE_TIME, finish)
end

local function refresh()
	local closed = readClosed()
	for id, lock in locks do
		if not closed[id] then
			locks[id] = nil
			release(lock)
		end
	end
	for id in closed do
		if locks[id] == nil then
			-- Refermé pendant que l'ancienne copie remonte : elle finit tout de suite (vrai rideau
			-- rendu visible), avant que la nouvelle le recache.
			local old = releasing[id]
			local finishOld = if old then old.finish else nil
			if finishOld then
				finishOld()
			end
			local lock: Lock = {
				id = id,
				store = nil,
				real = nil,
				clone = nil,
				cloneParts = {},
				hidden = {},
				watch = nil,
				stopMotion = nil,
				finish = nil,
			}
			locks[id] = lock
			attach(lock)
		end
	end
end

function StoreLockController.GetLocks(): { LockInfo }
	local list: { LockInfo } = {}
	for id, lock in locks do
		table.insert(list, { StoreId = id, Shown = lock.clone ~= nil })
	end
	table.sort(list, function(a: LockInfo, b: LockInfo): boolean
		return a.StoreId < b.StoreId
	end)
	return list
end

function StoreLockController.Start()
	localPlayer:GetAttributeChangedSignal(CLOSED_ATTRIBUTE):Connect(refresh)
	CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(function(instance: Instance)
		task.defer(function()
			local id = instance:GetAttribute(STORE_ID_ATTRIBUTE)
			local lock = if type(id) == "string" then locks[id] else nil
			if lock then
				lock.store = nil -- revenu du streaming : on le recherche
				attach(lock)
			end
		end)
	end)
	refresh()
end

return StoreLockController
