--!strict
-- StoreSmashController (client, L-953, chantier F27 de Clément ; Features.StoreSmash / StoreSmashDev) : rendu local de la
-- casse d'un magasin PNJ décidée par StoreSmashService. Ce contrôleur ne décide rien et ne dessine rien : il range les
-- données du serveur dans la table de session `s` des modules de Clément (Controllers/StoreSmash : Navire, Fragments,
-- Decoupe, Nuage, Ouvriers, Son, Cadence, FacadeZ4, SurfaceZ4, importés tels quels ; révisions F27, F27-R2 et F27-Z4) et
-- leur donne l'heure à chaque image.
--   t   = heure du serveur − début de la session ;
--   age = −1 avant la sortie du porteur, puis heure du serveur − sortie.
-- Chaque client anime son propre dossier (Workspace, local) ; la caméra n'est jamais touchée. Son (F27-R2, spatialisé :
-- émetteurs 3D de portée Config/StoreSmash.HearDistance, groupe SFX) : créé pour chaque session, ouvreur et témoins, même
-- loin au départ (Raccord.md de Clément : « la portée est gérée par les émetteurs 3D ») ; aucun son du film.
-- Fin (StoreSmashEnded, ou erreur d'un module) : le nettoyage de Navire restaure le magasin, les sons et le dossier partent.
-- Interrupteur coupé (lu au Start) : aucun abonnement, aucun module de rendu chargé, aucune boucle.
-- Magasin incomplet chez ce client (pas encore reçu : modèle, Bounds ou Window absents) : la session, ses impacts et sa
-- sortie sont gardés et le rendu démarre dès que le magasin est là (RaccordZ4.md de Clément, point 3), à l'heure du serveur.
-- Film V29 allumé (Features.UnboxV29) : la même chronologie que le serveur (Shared/StoreSmash/Film) remplace la courbe F27.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local LiveFeatures = require(Shared.LiveFeatures) :: any
local Net = require(Shared.Net.Net) :: any

local SWITCH = "StoreSmash"
local STORE_TAG = "NPCStore"
local FLAG_FULL, FLAG_SIGN, FLAG_GLASS, FLAG_CARRIED = 1, 2, 4, 8

type Scene = {
	Id: string,
	Start: number,
	Exit: number?,
	State: any, -- la table `s` des modules de Clément
	Folder: Folder,
	Step: (t: number, age: number) -> (),
	Clear: () -> (),
	Tick: ((t: number, age: number) -> ())?,
	Quiet: (() -> ())?,
}

local StoreSmashController = {}

type Pending = { Args: { any }, Impacts: { () -> () }, Exit: number?, Next: number }

local scenes: { [string]: Scene } = {}
local pending: { [string]: Pending } = {} -- sessions dont le magasin n'est pas encore complet chez ce client
local loop: RBXScriptConnection? = nil
local PENDING_RETRY = 0.5 -- s entre deux recherches du magasin d'une session en attente

local function shopOf(shopId: string): Model?
	for _, model in CollectionService:GetTagged(STORE_TAG) do
		if model.Name == shopId and model:IsA("Model") and model:IsDescendantOf(Workspace) then
			return model
		end
	end
	return nil
end

-- Retire la scène : magasin restauré (Navire), sons et dossier retirés. Chaque étape protégée : la suivante passe toujours.
local function close(scene: Scene)
	if scenes[scene.Id] ~= scene then
		return
	end
	scenes[scene.Id] = nil
	pcall(scene.Clear)
	if scene.Quiet ~= nil then
		pcall(scene.Quiet)
	end
	pcall(function()
		scene.Folder:Destroy()
	end)
	if next(scenes) == nil and next(pending) == nil and loop ~= nil then
		loop:Disconnect()
		loop = nil
	end
end

-- Magasin prêt chez ce client : modèle, Bounds et Window (repère de la façade lisible).
local function readyShop(shopId: string): (Model?, CFrame?)
	local shop = shopOf(shopId)
	if shop == nil or shop:FindFirstChild("Bounds") == nil or shop:FindFirstChild("Window") == nil then
		return nil, nil
	end
	local frame = (require(Shared.StoreSmash.Frame) :: any).Of(shop)
	if frame == nil then
		return nil, nil
	end
	return shop, frame
end

local retryPending: () -> () -- plus bas (onStarted)

local function onFrame()
	local now = Workspace:GetServerTimeNow()
	if next(pending) ~= nil then
		retryPending()
	end
	for _, scene in table.clone(scenes) do
		local t = now - scene.Start
		local age = if scene.Exit ~= nil then now - scene.Exit else -1
		local ok, err = pcall(function()
			scene.Step(t, age)
			if scene.Tick ~= nil then
				scene.Tick(t, age)
			end
		end)
		if not ok then
			warn(`[StoreSmash] session {scene.Id} : {err}`)
			close(scene)
		end
	end
end

local function onImpact(id: string, at: number, position: Vector3, rotation: Vector3, size: Vector3, count: number, flags: number)
	local scene = scenes[id]
	if scene == nil then
		local wait = pending[id]
		if wait ~= nil then
			table.insert(wait.Impacts, function()
				onImpact(id, at, position, rotation, size, count, flags)
			end)
		end
		return
	end
	local angle = rotation.Magnitude
	local cf = if angle > 1e-6 then CFrame.fromAxisAngle(rotation / angle, angle) + position else CFrame.new(position)
	local full = bit32.band(flags, FLAG_FULL) ~= 0
	table.insert(scene.State.impacts, {
		at = at,
		cf = cf,
		size = size,
		full = full,
		count = count,
		sign = bit32.band(flags, FLAG_SIGN) ~= 0,
		glass = bit32.band(flags, FLAG_GLASS) ~= 0,
		carried = bit32.band(flags, FLAG_CARRIED) ~= 0,
	})
	if full then
		scene.State.collapse = true -- lu par Son (retombées après l'effondrement)
	end
end

local function ensureLoop()
	if loop == nil then
		loop = RunService.RenderStepped:Connect(onFrame)
	end
end

local function build(shop: Model, frame: CFrame, opener: Player, id: string, itemId: string, weight: number, mutation: string, start: number, anchor: Vector3, seed: number): boolean
	local folder = Instance.new("Folder")
	folder.Name = `StoreSmash_{id}`
	local modules = script.Parent:FindFirstChild("StoreSmash") :: any
	local volume: any = nil -- voisin « Volume » de Navire (pose réelle le temps de créer Navire)
	local ok, err = pcall(function()
		local effect: string? = if mutation ~= "" then mutation else nil
		local film = (require(Shared.StoreSmash.Film) :: any).For(itemId, weight) -- nil : courbe F27
		local real = { Anchor = frame.Rotation + anchor, Mutation = if effect then { Effect = effect } else nil, Film = film }
		local shape = (require(Shared.StoreSmash.Volume) :: any)(itemId, weight, frame, effect, real)
		local state: any = {
			item = itemId,
			mass = weight,
			effect = effect,
			impacts = {},
			beats = (require(modules.Cadence) :: any)(seed),
			length = shape.length,
			lead = shape.lead,
			variant = shape.variant,
			mark = shape.mark,
		}
		local owner = opener == Players.LocalPlayer
		folder.Parent = Workspace
		volume = require(modules.Volume) :: any
		volume.Real = real
		local navire = require(modules.Navire) :: any
		local builders = require(modules.Ouvriers) :: any
		local fragments = require(modules.Fragments) :: any
		local step, clear = navire(folder, shop, builders, owner, frame, fragments, state)
		volume.Real = nil
		local scene: Scene = { Id = id, Start = start, Exit = nil, State = state, Folder = folder, Step = step, Clear = clear, Tick = nil, Quiet = nil }
		scenes[id] = scene
		local sound = require(modules.Son) :: any
		local okSound, tick, quiet = pcall(sound, state, owner)
		if okSound then
			scene.Tick, scene.Quiet = tick, quiet
		else
			warn(`[StoreSmash] son de la session {id} : {tick}`)
		end
	end)
	if not ok then
		warn(`[StoreSmash] session {id} impossible ({err}) : aucun rendu`)
		if volume ~= nil then
			volume.Real = nil
		end
		folder:Destroy()
		return false
	end
	ensureLoop()
	return true
end

local function onStarted(opener: Player, shopId: string, id: string, itemId: string, weight: number, mutation: string, start: number, anchor: Vector3, seed: number)
	local old = scenes[id]
	if old ~= nil then
		close(old)
	end
	pending[id] = nil
	local shop, frame = readyShop(shopId)
	if shop == nil or frame == nil then
		pending[id] = { Args = { opener, shopId, id, itemId, weight, mutation, start, anchor, seed } :: { any }, Impacts = {}, Exit = nil, Next = 0 }
		ensureLoop()
		return
	end
	build(shop, frame, opener, id, itemId, weight, mutation, start, anchor, seed)
end

-- Sessions en attente : dès que leur magasin est complet, le rendu démarre (heure du serveur : Navire rattrape les impacts
-- déjà reçus), puis reçoit les impacts et la sortie gardés.
retryPending = function()
	local now = os.clock()
	for id, wait in table.clone(pending) do
		if now < wait.Next then
			continue
		end
		wait.Next = now + PENDING_RETRY
		local a = wait.Args
		local shop, frame = readyShop(a[2])
		if shop == nil or frame == nil then
			continue
		end
		pending[id] = nil
		if build(shop, frame, a[1], a[3], a[4], a[5], a[6], a[7], a[8], a[9]) then
			for _, replay in wait.Impacts do
				replay()
			end
			local scene = scenes[id]
			if scene ~= nil and wait.Exit ~= nil then
				scene.Exit = wait.Exit
			end
		end
	end
	if next(scenes) == nil and next(pending) == nil and loop ~= nil then
		loop:Disconnect()
		loop = nil
	end
end


function StoreSmashController.Start()
	if LiveFeatures.On(SWITCH) ~= true then
		return
	end
	Net.Client.StoreSmashStarted:Connect(onStarted)
	Net.Client.StoreSmashImpact:Connect(onImpact)
	Net.Client.StoreSmashExit:Connect(function(id: string, at: number)
		local scene = scenes[id]
		if scene ~= nil and scene.Exit == nil then
			scene.Exit = at
		end
		local wait = pending[id]
		if wait ~= nil and wait.Exit == nil then
			wait.Exit = at
		end
	end)
	Net.Client.StoreSmashEnded:Connect(function(id: string)
		pending[id] = nil
		local scene = scenes[id]
		if scene ~= nil then
			close(scene)
		end
	end)
end

return StoreSmashController
