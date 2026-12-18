--!strict
-- StoreSmashService (L-953, demande de Clément du 17/12, chantier F27 ; décisions de Cantin du 17/12 soir) : casse des
-- magasins PNJ par l'objet ouvert puis porté, décidée par le serveur et montrée à tous (StoreSmashController, modules de
-- rendu de Clément). Visuel seulement : vitre jouable, collisions, butin, tirage, argent et profils ne changent pas, et
-- aucune pièce de la map n'est modifiée par le serveur.
--
-- Interrupteur : Features.StoreSmash (PROD) / StoreSmashDev (DEV, TEST, LAB), lu une fois à l'Init (LiveFeatures.On).
-- Coupé : rien n'est branché (ni accroche dans StoreHeistService, ni écoute, ni boucle, ni remote envoyé).
--
-- Une session par ouverture d'un colis de rayon de magasin PNJ (accroche StoreHeistService.Smash.Begin, appelée après
-- RevealStarted ; jamais un rayon d'événement : camions, fourgons, Fortune Vault ; jamais un contenu imposé par le tuto) :
--   - début : heure du serveur (GetServerTimeNow), ouvreur, magasin, repère de la façade (Shared/StoreSmash/Frame), objet,
--     poids, mutation, pied de l'objet (au sol, à l'aplomb du rayon), durée, avance et variante (Shared/StoreSmash/Volume,
--     la courbe de Clément ; film V29 allumé, Features.UnboxV29 : la chronologie du film, Shared/StoreSmash/Film, pour que
--     la façade casse quand le film montre l'objet), graine de la cadence des ouvriers ; StoreSmashStarted à tous ;
--   - croissance : toutes les Config/StoreSmash.SweepInterval s, le volume orienté de l'objet (Volume.pose) est comparé au
--     magasin (Shared/StoreSmash/Contacts) ; chaque contact donne un impact (StoreSmashImpact à tous, dans l'ordre) ; rien
--     n'est balayé avant la révélation (Lead : celle du film V29, Rendu.timeline(result).reveal, sinon celle de la courbe
--     F27 ; F27-R2 de Clément : « en Grow V29, attendre que le temps du film ait atteint session.Lead avant le premier
--     sweep », la taille minimale n'est jamais nulle ; V29-QTE : « ne pas avancer la casse au moment de la chute du colis ») ;
--   - portage (CarryService.OnCarryStarted, après la fin de la cinématique) : le volume est la boîte du modèle porté
--     (CarryVisual, sa vraie taille) ; entre deux poses, des poses intermédiaires (jamais une téléportation : au-delà de
--     TeleportDistance, rien entre les deux) ;
--   - sortie : le porteur, entré dans Bounds, en sort (ou son portage finit autrement que par sa mort) : une seule fois,
--     s'il y a eu des dégâts, StoreSmashExit à tous, puis StoreSmashEnded RepairSeconds s plus tard ; sans dégât, la
--     session finit tout de suite ;
--   - fin immédiate (StoreSmashEnded, les clients restaurent) : mort, départ, cinématique finie sans portage, erreur,
--     nouvelle ouverture du même joueur.
-- Un joueur qui arrive reçoit chaque session en cours : StoreSmashStarted, ses impacts dans l'ordre, StoreSmashExit.
-- Colis du rayon et étagères (Cantin 18/12, Features.SmashKeepShelves) : jamais touchés, ni ici ni chez les clients
-- (Shared/StoreSmash/Shelves enveloppe Contacts des deux côtés).
--
-- API (StoreHeistService, bancs) :
--   StoreSmashService.On() -> boolean
--   StoreSmashService.Begin(player, shop, info) -> boolean      info = { Id, ItemId, Weight, Mutation?, Slot: Vector3 }
--   StoreSmashService.Ended(player, id)                         fin de la cinématique `id`
--   StoreSmashService.Sessions() -> { [string]: Session }       lecture seule (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Config = require(Shared.Config.StoreSmash) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any
local Net = require(Shared.Net.Net) :: any
local Frame = require(Shared.StoreSmash.Frame) :: any
local Shelves = require(Shared.StoreSmash.Shelves) :: any -- Cantin 18/12 (SmashKeepShelves) : colis et étagères jamais cassés
local CarryService = require(script.Parent.CarryService) :: any
local StoreHeistService = require(script.Parent.StoreHeistService) :: any

local SWITCH = "StoreSmash"
local CARRY_VISUAL = "CarryVisual" -- modèle porté sur la tête (CarryService)
local FLAG_FULL, FLAG_SIGN, FLAG_GLASS, FLAG_CARRIED = 1, 2, 4, 8

export type Impact = { At: number, CFrame: CFrame, Size: Vector3, Count: number, Flags: number }
export type Session = {
	Id: string,
	Player: Player,
	Shop: Model,
	StoreId: string,
	Bounds: BasePart,
	Frame: CFrame,
	Start: number, -- heure du serveur
	ItemId: string,
	Weight: number,
	Effect: string,
	Anchor: CFrame,
	Seed: number,
	Length: number,
	Lead: number,
	Variant: string,
	Shape: any,
	Scan: any,
	Impacts: { Impact },
	Damaged: boolean,
	Phase: string, -- "Grow", "Carry" ou "Repair"
	Entered: boolean,
	ExitAt: number?, -- heure du serveur de la sortie
	LastCFrame: CFrame?,
	LastSize: Vector3?,
	NextSweep: number,
	Over: boolean,
}

local StoreSmashService = {}

local enabled = false
local sessions: { [string]: Session } = {}
local byPlayer: { [Player]: Session } = {}
local heartbeat: RBXScriptConnection? = nil
local random = Random.new()

function StoreSmashService.On(): boolean
	return enabled
end

function StoreSmashService.Sessions(): { [string]: Session }
	return sessions
end

local function fireAll(name: string, ...: any)
	local ok, err = pcall(function(...: any)
		Net.Server[name]:FireAll(...)
	end, ...)
	if not ok then
		warn(`[StoreSmashService] Net.Server.{name}:FireAll : {err}`)
	end
end

local function rotationOf(cf: CFrame): Vector3
	local axis, angle = cf:ToAxisAngle()
	return axis * angle
end

local function stopLoop()
	if next(sessions) == nil and heartbeat ~= nil then
		heartbeat:Disconnect()
		heartbeat = nil
	end
end

-- Fin de la session, une seule fois : les clients restaurent le magasin.
local function finish(session: Session, why: string)
	if session.Over then
		return
	end
	session.Over = true
	sessions[session.Id] = nil
	if byPlayer[session.Player] == session then
		byPlayer[session.Player] = nil
	end
	fireAll("StoreSmashEnded", session.Id)
	if RunService:IsStudio() then
		print(`[StoreSmashService] session {session.Id} de {session.Player.Name} finie ({why}) : {#session.Impacts} impact(s)`)
	end
	stopLoop()
end

-- Sortie, une seule fois : avec des dégâts, les ouvriers réparent RepairSeconds s (la boucle finit la session) ; sans
-- dégât, la session finit tout de suite.
local function leave(session: Session, why: string)
	if session.Over or session.Phase == "Repair" then
		return
	end
	if not session.Damaged then
		finish(session, `{why}, aucun dégât`)
		return
	end
	session.Phase = "Repair"
	session.ExitAt = Workspace:GetServerTimeNow()
	fireAll("StoreSmashExit", session.Id, session.ExitAt)
end

local function flagsOf(session: Session, hit: any, carried: boolean): number
	local shop = session.Shop :: any
	local sign = shop:FindFirstChild("SignPart")
	local window = shop:FindFirstChild("Window")
	local fractured = shop:FindFirstChild("WindowFractured")
	local flags = if carried then FLAG_CARRIED else 0
	if hit.full then
		flags += FLAG_FULL
	end
	local signHit, glassHit = false, false
	for _, part in hit.hits do
		if part == sign then
			signHit = true
		elseif part == window or (window ~= nil and part:IsDescendantOf(window)) or (fractured ~= nil and part:IsDescendantOf(fractured)) or part.Material == Enum.Material.Glass then
			glassHit = true
		end
	end
	return flags + (if signHit then FLAG_SIGN else 0) + (if glassHit then FLAG_GLASS else 0)
end

-- Compare le volume orienté (cf, size) au magasin ; un contact = un impact, envoyé à tous.
local function scanAt(session: Session, cf: CFrame, size: Vector3, carried: boolean)
	local hit = session.Scan(cf, size)
	if hit == nil then
		return
	end
	local impact: Impact = {
		At = math.max(Workspace:GetServerTimeNow() - session.Start, 0),
		CFrame = cf,
		Size = size,
		Count = #hit.hits,
		Flags = flagsOf(session, hit, carried),
	}
	table.insert(session.Impacts, impact)
	session.Damaged = true
	fireAll("StoreSmashImpact", session.Id, impact.At, cf.Position, rotationOf(cf), size, impact.Count, impact.Flags)
end

-- Balaie de la dernière pose à (cf, size) : poses intermédiaires espacées d'au plus la moitié du plus petit côté, sauf
-- après une téléportation (rien entre les deux). Volume immobile : rien.
local function sweep(session: Session, cf: CFrame, size: Vector3, carried: boolean)
	local last, lastSize = session.LastCFrame, session.LastSize
	session.LastCFrame, session.LastSize = cf, size
	if last == nil or lastSize == nil then
		scanAt(session, cf, size, carried)
		return
	end
	if last == cf and lastSize == size then
		return
	end
	local distance = (cf.Position - last.Position).Magnitude
	local steps = 1
	if distance <= Config.TeleportDistance then
		local stride = math.max(math.min(size.X, size.Y, size.Z) * 0.5, 0.5)
		steps = math.clamp(math.ceil(distance / stride), 1, Config.SweepMaxSteps)
	end
	for i = 1, steps do
		if session.Over then
			return
		end
		local u = i / steps
		scanAt(session, if i == steps then cf else last:Lerp(cf, u), if i == steps then size else lastSize:Lerp(size, u), carried)
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function step(session: Session, now: number)
	local player = session.Player
	if player.Parent ~= Players then
		finish(session, "ouvreur parti")
		return
	end
	if session.Phase == "Repair" then
		if now >= (session.ExitAt :: number) + Config.RepairSeconds then
			finish(session, "réparation finie")
		end
		return
	end
	local root = rootOf(player)
	local inside = root ~= nil and Frame.Inside(session.Bounds, root.Position)
	if inside then
		session.Entered = true
	end
	if now >= session.NextSweep then
		session.NextSweep = now + Config.SweepInterval
		if session.Phase == "Grow" then
			if now - session.Start >= session.Lead then
				local cf, size = session.Shape.pose(now - session.Start)
				sweep(session, cf, size, false)
			end
		else
			local character = player.Character
			local visual = if character then character:FindFirstChild(CARRY_VISUAL) else nil
			if visual ~= nil and visual:IsA("Model") then
				local cf, size = visual:GetBoundingBox()
				sweep(session, cf, size, true)
			end
		end
	end
	if session.Phase == "Carry" and session.Entered and root ~= nil and not inside then
		leave(session, "sortie du magasin")
	end
end

local function onHeartbeat()
	local now = Workspace:GetServerTimeNow()
	for _, session in table.clone(sessions) do
		if not session.Over then
			local ok, err = pcall(step :: any, session, now) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
			if not ok then
				warn(`[StoreSmashService] session {session.Id} : {err}`)
				finish(session, "erreur")
			end
		end
	end
end

function StoreSmashService.Begin(player: Player, shop: Model, info: any): boolean
	if not enabled or type(info) ~= "table" or type(info.Id) ~= "string" or sessions[info.Id] ~= nil then
		return false
	end
	local bounds = shop:FindFirstChild("Bounds")
	local frame = Frame.Of(shop)
	if bounds == nil or not bounds:IsA("BasePart") or frame == nil or typeof(info.Slot) ~= "Vector3" then
		return false -- sans Bounds ni repère : aucun dégât
	end
	local previous = byPlayer[player]
	if previous ~= nil then
		finish(previous, "nouvelle ouverture")
	end
	local mutation: any = info.Mutation
	local effect = if type(mutation) == "table" and type(mutation.Effect) == "string" then mutation.Effect else ""
	-- Pied de l'objet : au sol du repère, à l'aplomb du rayon, tourné comme la façade.
	local foot = frame:PointToObjectSpace(info.Slot)
	local anchor = frame * CFrame.new(foot.X, 0, foot.Z)
	local ok, built = pcall(function(): any
		local volume = require(Shared.StoreSmash.Volume) :: any
		local contacts = require(Shared.StoreSmash.Contacts) :: any
		local film = (require(Shared.StoreSmash.Film) :: any).For(info.ItemId, info.Weight) -- nil : courbe F27
		return {
			Shape = volume(info.ItemId, info.Weight, frame, if effect ~= "" then effect else nil, { Anchor = anchor, Mutation = mutation, Film = film }),
			Scan = (Shelves.Wrap(shop, contacts(shop))),
		}
	end)
	if not ok or type(built) ~= "table" or type(built.Shape) ~= "table" or type(built.Scan) ~= "function" then
		warn(`[StoreSmashService] session {info.Id} impossible ({built}) : aucune casse`)
		return false
	end
	local shape, scan = built.Shape, built.Scan
	local session: Session = {
		Id = info.Id,
		Player = player,
		Shop = shop,
		StoreId = shop.Name,
		Bounds = bounds,
		Frame = frame,
		Start = Workspace:GetServerTimeNow(),
		ItemId = info.ItemId,
		Weight = info.Weight,
		Effect = effect,
		Anchor = anchor,
		Seed = random:NextInteger(0, 2147483647),
		Length = shape.length,
		Lead = shape.lead,
		Variant = shape.variant,
		Shape = shape,
		Scan = scan,
		Impacts = {},
		Damaged = false,
		Phase = "Grow",
		Entered = false,
		ExitAt = nil,
		LastCFrame = nil,
		LastSize = nil,
		NextSweep = 0,
		Over = false,
	}
	sessions[session.Id] = session
	byPlayer[player] = session
	fireAll("StoreSmashStarted", player, session.StoreId, session.Id, session.ItemId, session.Weight, effect, session.Start, anchor.Position, session.Seed)
	if heartbeat == nil then
		heartbeat = RunService.Heartbeat:Connect(onHeartbeat)
	end
	return true
end

-- Fin de la cinématique `id` : l'objet part sur la tête de l'ouvreur dans la même image (CarryService.StartCarry, écouté
-- plus bas) ; sinon (mort, parti, posé sur le rayon) la session finit.
function StoreSmashService.Ended(player: Player, id: string)
	local session = sessions[id]
	if session == nil or session.Player ~= player then
		return
	end
	task.defer(function()
		if not session.Over and session.Phase == "Grow" then
			finish(session, "cinématique finie sans portage")
		end
	end)
end

local function onCarryStarted(player: Player, payload: any)
	local session = byPlayer[player]
	if session == nil or session.Over or session.Phase ~= "Grow" then
		return
	end
	if type(payload) ~= "table" or payload.ItemId ~= session.ItemId then
		return
	end
	session.Phase = "Carry"
	session.LastCFrame, session.LastSize = nil, nil -- du sol à la tête : rien à balayer entre les deux
	session.NextSweep = 0
end

local function onCarryEnded(player: Player, _payload: any, _result: any, reason: any)
	local session = byPlayer[player]
	if session == nil or session.Over or session.Phase ~= "Carry" then
		return
	end
	if reason == "Died" or reason == "Left" or reason == "CharacterRemoved" then
		finish(session, `portage fini ({reason})`)
	else
		leave(session, `portage fini ({reason})`)
	end
end

-- Reprise : un joueur qui arrive reçoit chaque session en cours, ses impacts dans l'ordre, puis sa sortie.
local function resume(player: Player)
	for _, session in sessions do
		pcall(function()
			Net.Server.StoreSmashStarted:Fire(player, session.Player, session.StoreId, session.Id, session.ItemId, session.Weight, session.Effect, session.Start, session.Anchor.Position, session.Seed)
			for _, impact in session.Impacts do
				Net.Server.StoreSmashImpact:Fire(player, session.Id, impact.At, impact.CFrame.Position, rotationOf(impact.CFrame), impact.Size, impact.Count, impact.Flags)
			end
			if session.ExitAt ~= nil then
				Net.Server.StoreSmashExit:Fire(player, session.Id, session.ExitAt)
			end
		end)
	end
end

function StoreSmashService.Init()
	enabled = LiveFeatures.On(SWITCH) == true
	if not enabled then
		return
	end
	StoreHeistService.Smash = { Begin = StoreSmashService.Begin, Ended = StoreSmashService.Ended }
	CarryService.OnCarryStarted(onCarryStarted)
	CarryService.OnCarryEnded(onCarryEnded)
	Players.PlayerAdded:Connect(resume)
	Players.PlayerRemoving:Connect(function(player: Player)
		local session = byPlayer[player]
		if session ~= nil then
			finish(session, "ouvreur parti")
		end
	end)
end

return StoreSmashService
