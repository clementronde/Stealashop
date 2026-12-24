--!strict
-- HitController (client) : coups sur les vitrines avec l'outil de casse (Partie 1, 5.2 et 9.4).
--
-- Quand le joueur active son outil de casse (clic ou tap : Tool.Activated), le contrôleur
-- vise la vitrine cassable la plus proche devant lui, à portée (Balance.Hit.Range, 8 studs),
-- et envoie HitWindow(windowId) au serveur, au plus 5 coups par seconde
-- (Balance.Hit.MaxHitsPerSecond ; 10 avant le rééquilibrage v2 du 2026-11-14). Un clic arrivé trop tôt
-- (moins de 1 / MaxHitsPerSecond s après le coup d'avant) n'est plus perdu : il est gardé (un seul à la fois)
-- et part dès que l'intervalle est écoulé. Sans cela, un joueur qui clique 7 fois par seconde ne donnerait
-- que 3,5 coups par seconde (un clic sur deux), sous les 4,2 qu'il faut pour casser une vitrine à son
-- niveau dans le chrono de police de 8 s (Config/Zones) ; avec, il donne 5 coups par seconde. Le plafond reste celui du serveur (Net). Il joue tout de suite l'animation du coup (5.2), même dans
-- le vide : HitWindow, ou HitWindowHeavy du Marteau à la Disqueuse (2.4, champ HitAnimation
-- de Config.Tools), via AnimationController s'il est là. Coups variés (a538, L-505, Features.HitVariants) : un coup de
-- la série HitAnimations de l'arme, tiré au hasard, jamais le même deux fois de suite (Shared/Anim/HitVariants) ;
-- même marqueur Impact, donc même moment du coup, même son et même arrêt sur image (StrikeFeel) qu'avant. L-562
-- (Features.MovingKickSwap) : perso en mouvement, Hit_Fists_Kick tiré parmi Jab et Hook à sa place (HitVariants.forMotion).
-- La tenue de l'outil (ToolIdle, L-562) est la pose toolnone du script Animate, en priorité Idle : les coups, en Action,
-- passent par-dessus et elle revient seule après. Sur une vitrine, il passe aussi le
-- coup à ShatterController.LocalHit (retour local : mini-éclats, son de verre, léger
-- tremblement, au marqueur Impact de l'animation). Le serveur valide, applique les PV et les
-- renvoie à tous (WindowService).
--
-- Moment du coup (vague 8, 2026-11-07) : la vitrine visée est choisie au clic, mais HitWindow
-- part quand le coup touche, au marqueur Impact de l'animation (2.4 ; 0,133 s pour HitWindow,
-- 0,233 s pour HitWindowHeavy chez Clément), comme le retour local de ShatterController :
--   - animation pas livrée (ou AnimationController absent) : HitWindow part au clic, comme avant ;
--   - marqueur pas arrivé après Config.Shatter.Hit.ImpactMaxWait (0,3 s, le délai du retour
--     local) : le coup part quand même ;
--   - clic suivant avant le marqueur : le coup en attente part tout de suite, avant que
--     l'animation reparte du début (elle repart à chaque clic : son marqueur ne viendrait plus).
-- Un clic donne au plus un coup : un seul coup en attente à la fois, envoyé une seule fois par le
-- premier de ces trois moments. Les envois suivent l'ordre et le rythme des clics (à une image
-- près) : le débit vu par le serveur (5 coups/s au plus, Net) ne change pas. Au moment d'envoyer,
-- l'outil doit être encore en main et le personnage vivant, sinon le coup est abandonné (le
-- serveur l'aurait refusé). WindowService ne change pas : il mesure la portée à la réception,
-- donc au moment où le coup touche.
--
-- Attrapé (29/11, règle de Cantin, Features.NoHitWhenCaught : attribut GuardStunned du Player, posé par GuardService
-- pendant l'étourdissement de capture, seulement règle allumée) : un coup engagé dont le HitWindow n'est pas encore parti
-- est interrompu dès que l'attribut arrive (piste du coup arrêtée, fondu de CAUGHT_FADE s ; ni HitWindow ni retour local :
-- ShatterController ne joue pas son impact non plus) ; un clic pendant l'étourdissement ne lance rien. Un coup déjà parti
-- garde ses effets. Sans l'attribut (règle coupée) : comme avant.
--
-- Cible d'événement (camion de l'événement, liaison L-049) : un modèle taggé HitTarget par
-- WindowService, visé comme une vitrine (même portée, même « devant lui », même coup au marqueur
-- Impact, même HitWindow), la boîte du modèle tenant lieu de vitre. Seule différence : pas de retour
-- de verre (ShatterController.LocalHit), ce n'est pas une vitre. Son retour local est le son du
-- coup sur le camion (TruckController.LocalHit, DEV-053), joué au moment où le coup part : au
-- marqueur Impact, au délai max, au clic suivant, ou au clic sans animation, comme HitWindow.
-- Le chiffre de dégâts de chaque coup, lui, attend la réponse du serveur (DamageNumberController).
--
-- Coup refusé (Cantin 11/12, Features.RefusedHitNoFx / RefusedHitNoFxDev, Shared/RefusedHit) : quand le client sait
-- d'avance que le serveur refusera le coup avec un message (un seul braquage à la fois, une vitrine à la fois, zone safe,
-- interdiction de voler la boutique, boutique verrouillée), l'animation du coup se joue et HitWindow part comme avant (le
-- message vient du serveur), mais sans impact : ni retour de verre (ShatterController.LocalHit), ni son du coup sur le
-- camion, et la lecture est muette à son marqueur Impact (son de MarkerSounds et arrêt sur image, AnimationController).
-- Coupé ou module absent : comme avant.
--
-- Coup vu = coup compté (Cantin 21/12, Features.WindowHitSmooth) : aucune vitrine à portée au clic, mais une au marqueur
-- Impact (joueur qui court vers elle pendant le geste) : elle est frappée à ce moment, avec son retour local. Et la barre
-- de PV baisse dès l'envoi du coup (WindowController.PredictHit), sans attendre le serveur. Coupé : comme avant.
--
-- Coups corps entier et joie sur la casse (L-988, Cantin 22/12, Features.FullBodyHits ; règle complète et réglages :
-- Shared/Anim/BodyHits) : à l'arrêt, la série *_Full de l'arme ; en mouvement, le haut du corps ; un coup qui doit casser la
-- vitre (WindowController.WouldBreak, vraie vitre, coup pas refusé, perso à l'arrêt) est un *_Finish, dont la joie ne continue
-- que si WindowBroken dit que ce joueur a cassé. Pendant ce coup-là puis pendant la joie, un clic ne fait rien (il n'est pas
-- gardé). Module absent, coupé, ou animations pas livrées : comme avant.
--
-- Lu sur les objets (rien n'est cherché par chemin) :
--   Tool de casse : attribut ToolId (ToolService). La batte (slot 2, attribut BatTool, jamais
--   ToolId) est ignorée ici : son coup est à BatController ;
--   vitrine `Window` des modèles taggés NPCStore et PlayerPlot : WindowId, MaxHP, Broken
--   (WindowService) ; parcelle : OwnerUserId (PlotService) ;
--   modèle taggé HitTarget : WindowId, MaxHP, Broken (WindowService).
-- Pas d'API pour l'instant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Balance = require(Config:WaitForChild("Balance"))
local AnimFeel = require(Config:WaitForChild("AnimFeel"))
local Shatter = require(Config:WaitForChild("Shatter"))
local Tools = require(Config:WaitForChild("Tools"))
-- a538 (L-505) : coups variés (Shared/Anim/HitVariants, Features.HitVariants / HitVariantsDev, séries de Config/Tools).
-- Module absent (arbre partiel) : pas de coups variés, HitWindow ou HitWindowHeavy comme avant.
type HitVariantsApi = {
	on: () -> boolean,
	pick: (series: { string }, last: string?, roll: ((number) -> number)?, inOrder: boolean?) -> string?,
	forMotion: ((series: { string }, moveMagnitude: number) -> { string })?, -- L-562 (coup de pied en mouvement)
	forWeapon: ((def: any, has: (string) -> boolean) -> any)?, -- L-998 (coups propres d'une arme, ou ceux d'avant)
	StopFade: number,
}
-- Cantin 11/12 : coup refusé sans impact (Shared/RefusedHit) ; absent : comme avant.
type RefusedHitApi = {
	on: () -> boolean,
	windowRefused: (target: any) -> string?,
	setMuted: (track: AnimationTrack, on: boolean) -> (),
}
local refusedHit: RefusedHitApi? = (function(): RefusedHitApi?
	local module = Shared:FindFirstChild("RefusedHit")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result :: any else nil
end)()
local hitVariants: HitVariantsApi? = (function(): HitVariantsApi?
	local anim = Shared:FindFirstChild("Anim")
	local module = if anim then anim:FindFirstChild("HitVariants") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result :: any else nil
end)()

-- L-988 : Shared/Anim/BodyHits (types ouverts : le module est facultatif) ; absent : comme avant.
type BodySession = {
	Launch: (self: BodySession, name: string, windowId: string?) -> AnimationTrack?,
	Struck: (self: BodySession, windowId: string, tool: Tool, character: Model) -> (),
	Broken: (self: BodySession, windowId: string, mine: boolean) -> (),
	Blocks: (self: BodySession) -> boolean,
	Stop: (self: BodySession, fade: number) -> (),
}
local bodyHits: any = (function(): any
	local anim = Shared:FindFirstChild("Anim")
	local module = if anim then anim:FindFirstChild("BodyHits") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- Cantin 21/12 : Features.WindowHitSmooth ; Shared/LiveFeatures absent (faux arbre d'un banc) : coupé.
local function smooth(): boolean
	local ok, on = pcall(function(): boolean
		return (require(Shared:FindFirstChild("LiveFeatures") :: any) :: any).On("WindowHitSmooth")
	end)
	return ok and on == true
end

-- Ce que ce contrôleur utilise de WindowController (Cantin 21/12).
type WindowApi = {
	PredictHit: (windowId: string) -> (),
	WouldBreak: ((windowId: string) -> boolean)?, -- L-988
	OnBroken: ((listener: (windowId: string, impactPoint: Vector3, breaker: Player?) -> ()) -> () -> ())?,
}

-- Ce que ce contrôleur utilise d'AnimationController (a09).
type AnimationApi = {
	PlayPlayer: (name: string) -> AnimationTrack?,
	StopPlayer: (name: string, fadeTime: number?) -> (),
}

-- Ce que ce contrôleur utilise de ShatterController (a16, DEV-016).
type ShatterApi = {
	LocalHit: (windowId: string, point: Vector3, track: AnimationTrack?) -> (),
}

-- Ce que ce contrôleur utilise de TruckController (a27 ; son du coup, DEV-053).
type TruckApi = {
	LocalHit: (targetId: string, point: Vector3) -> (),
}

local TOOL_ID_ATTRIBUTE = "ToolId" -- posé par ToolService sur le Tool de casse
local BAT_ATTRIBUTE = "BatTool" -- posé par ToolService sur la batte (BatController)
local WINDOW_NAME = "Window" -- enfant obligatoire (10.4)
local WINDOW_ID_ATTRIBUTE = "WindowId" -- posés par WindowService sur la vitrine
local MAX_HP_ATTRIBUTE = "MaxHP"
local BROKEN_ATTRIBUTE = "Broken"
local OWNER_ATTRIBUTE = "OwnerUserId" -- posé par PlotService sur la parcelle
local PLOT_TAG = "PlayerPlot"
local WINDOW_TAGS = { "NPCStore", PLOT_TAG } -- contrat 2.1
local HIT_TARGET_TAG = "HitTarget" -- posé par WindowService sur une cible d'événement (hors contrat 2.1)
local DEFAULT_ANIMATION = "HitWindow"
local IMPACT_MARKER = "Impact" -- marqueur de HitWindow et HitWindowHeavy (2.4)
local CAUGHT_ATTRIBUTE = "GuardStunned" -- posé par GuardService sur le Player (même nom dans ShatterController)
local CAUGHT_FADE = 0.1 -- fondu de la piste du coup interrompu par la capture

local MIN_INTERVAL = 1 / Balance.Hit.MaxHitsPerSecond
-- Attente max du marqueur Impact : la même que le retour local (ShatterController), pour que le
-- coup et ses mini-éclats partent ensemble même sans marqueur.
local IMPACT_MAX_WAIT: number = Shatter.Hit.ImpactMaxWait
-- V0 proposé, absent du doc : « devant lui » = dans le demi-espace devant le joueur
-- (produit scalaire ≥ 0, à plat, entre son regard et la direction de la vitre).
local FRONT_MIN_DOT = 0

local player = Players.LocalPlayer

-- Coup d'un clic qui attend le marqueur Impact de son animation.
type PendingHit = {
	WindowId: string,
	Point: Vector3, -- point visé (celui que le serveur calculera), pour le retour local du camion
	IsWindow: boolean, -- false : cible d'événement
	Quiet: boolean, -- Cantin 11/12 : coup refusé prévu, sans retour local (Shared/RefusedHit)
	Tool: Tool,
	Character: Model,
	Sent: boolean, -- déjà parti (ou abandonné) : plus rien ne le renvoie
	Connection: RBXScriptConnection?, -- marqueur Impact de la piste jouée pour ce clic
	Late: boolean, -- Cantin 21/12 : rien à portée au clic, cible cherchée au moment de l'envoi
	Track: AnimationTrack?, -- piste du coup (arrêtée si la capture l'interrompt)
}

local HitController = {}

local Net: any = nil
local animation: AnimationApi? = nil
local shatter: ShatterApi? = nil
local truck: TruckApi? = nil
local windowApi: WindowApi? = nil
local body: BodySession? = nil -- L-988 ; nil : module absent ou AnimationController trop ancien
local lastHitAt = -math.huge -- heure « de rythme » du dernier coup (voir onActivated)
local queuedClick = false -- un clic trop tôt attend la fin de l'intervalle (voir l'en-tête)
local pending: PendingHit? = nil -- un seul à la fois
local lastVariant: string? = nil -- a538 : dernier coup de la série joué (jamais deux fois de suite)
local hookedTools = setmetatable({} :: { [Tool]: boolean }, { __mode = "k" })

local function windowBox(object: Instance): (CFrame?, Vector3?)
	if object:IsA("BasePart") then
		return object.CFrame, object.Size
	elseif object:IsA("Model") then
		return object:GetBoundingBox()
	end
	return nil, nil
end

-- Point de la boîte (cf, size) le plus proche de `point` (même calcul que le serveur).
local function closestPoint(cf: CFrame, size: Vector3, point: Vector3): Vector3
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	return (cf:PointToWorldSpace(
		Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))
	)) -- parenthèses : une seule valeur (PointToWorldSpace est déclarée variadique)
end

-- Id de la vitrine (ou de la cible d'événement) cassable la plus proche devant le joueur et à
-- portée, le point de sa boîte le plus proche de lui (même calcul que le serveur), et true si c'est
-- une vitre (false : cible d'événement) ; nil si rien n'est à portée. Puis (Cantin 11/12) le modèle
-- taggé (magasin, parcelle ou cible d'événement) et sa sorte (« NPC », « Plot » ou « Event »).
local function findTarget(root: BasePart): (string?, Vector3?, boolean, Instance?, string)
	local origin = root.Position
	local look = root.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	local bestId: string? = nil
	local bestPoint: Vector3? = nil
	local bestDistance = Balance.Hit.Range
	local bestIsWindow = false
	local bestModel: Instance? = nil
	local bestKind = "Event"
	-- `object` porte les attributs de WindowService ; sa boîte est ce qu'on frappe.
	local function consider(object: Instance, isWindow: boolean, model: Instance, kind: string)
		local id = object:GetAttribute(WINDOW_ID_ATTRIBUTE)
		local maxHP = object:GetAttribute(MAX_HP_ATTRIBUTE)
		if type(id) ~= "string" or type(maxHP) ~= "number" or maxHP <= 0 or object:GetAttribute(BROKEN_ATTRIBUTE) == true then
			return -- pas encore prête, incassable ou cassée
		end
		local cf, size = windowBox(object)
		if cf == nil or size == nil then
			return
		end
		local point = closestPoint(cf, size, origin)
		local offset = point - origin
		local distance = offset.Magnitude
		if distance > bestDistance then
			return
		end
		local flat = Vector3.new(offset.X, 0, offset.Z)
		if flat.Magnitude > 0.01 and flatLook.Magnitude > 0.01 and flat.Unit:Dot(flatLook.Unit) < FRONT_MIN_DOT then
			return -- derrière lui
		end
		bestId, bestPoint, bestDistance, bestIsWindow = id, point, distance, isWindow
		bestModel, bestKind = model, kind
	end
	for _, tag in WINDOW_TAGS do
		for _, model in CollectionService:GetTagged(tag) do
			local object = model:FindFirstChild(WINDOW_NAME) or model:FindFirstChild(WINDOW_NAME, true)
			if object == nil then
				continue
			end
			if tag == PLOT_TAG and model:GetAttribute(OWNER_ATTRIBUTE) == player.UserId then
				continue -- sa propre boutique
			end
			consider(object, true, model, if tag == PLOT_TAG then "Plot" else "NPC")
		end
	end
	for _, target in CollectionService:GetTagged(HIT_TARGET_TAG) do
		if target:GetAttribute(OWNER_ATTRIBUTE) == player.UserId then
			continue -- Cantin 21/12 (Features.DisplayGlass) : la vitre d'un présentoir de sa propre boutique
		end
		consider(target, false, target, "Event")
	end
	return bestId, bestPoint, bestIsWindow, bestModel, bestKind
end

-- L-562 : Humanoid.MoveDirection.Magnitude du personnage local (0 sans personnage).
local function moveMagnitude(): number
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return if humanoid then humanoid.MoveDirection.Magnitude else 0
end

-- L-988 : l'animation du joueur `name` est livrée.
local function hasAnimation(name: string): boolean
	local ok, has = pcall((animation :: any).HasPlayer, name)
	return ok and has == true
end

local function isMoving(): boolean
	return moveMagnitude() > AnimFeel.MovingKick.MoveThreshold
end

-- L-988 : coup corps entier ou haut du corps de l'arme `def` ; `breaking` : la vitre que ce coup doit casser. nil : pas de
-- version corps entier (coupé, pas livrée, autre arme), la série d'avant se joue.
local function playBodyHit(def: any, breaking: string?): AnimationTrack?
	local session = body
	local variants = hitVariants
	if session == nil or variants == nil or not variants.on() then
		return nil
	end
	local moving = isMoving()
	local series: { string }? = bodyHits.names(def, moving, hasAnimation)
	if series == nil then
		return nil
	end
	if breaking and not moving then
		local finish = bodyHits.finish(def, hasAnimation)
		if finish then
			local track = session:Launch(finish, breaking)
			if track then
				return track
			end
		end
	end
	local name = variants.pick(series, bodyHits.alike(series, lastVariant), nil, def.HitsInOrder)
	if name == nil then
		return nil
	end
	local previous = lastVariant
	if previous and previous ~= name then
		pcall((animation :: AnimationApi).StopPlayer, previous, variants.StopFade)
	end
	lastVariant = name
	return session:Launch(name)
end

-- Joue l'animation du coup ; renvoie sa piste (nil si l'animation n'est pas encore livrée). `breaking` : voir playBodyHit.
local function playHit(tool: Tool, breaking: string?): AnimationTrack?
	local api = animation
	if api == nil then
		return nil
	end
	local toolId = tool:GetAttribute(TOOL_ID_ATTRIBUTE)
	local def = if type(toolId) == "string" then Tools.ById[toolId] else nil
	if def and hitVariants and hitVariants.forWeapon then
		def = hitVariants.forWeapon(def, hasAnimation)
	end
	local fallback = if def then def.HitAnimation else DEFAULT_ANIMATION
	if def then
		local ok, track = pcall(playBodyHit, def, breaking)
		if ok and track then
			return track
		end
	end
	-- a538 (L-505) : allumé, un coup de la série de l'arme tiré au hasard, jamais le même deux fois de suite ; le coup
	-- d'avant, s'il joue encore, s'arrête (une autre piste ne repart pas du début comme la même). Pas livré : le repli.
	local series = if def then def.HitAnimations else nil
	local variants = hitVariants
	if variants and series and #series > 0 and variants.on() then
		-- L-562 : en mouvement, le coup de pied (il anime les jambes) laisse la place au direct ou au crochet.
		local forMotion = variants.forMotion
		if forMotion then
			series = forMotion(series, moveMagnitude())
		end
		local name = variants.pick(series, lastVariant, nil, def and def.HitsInOrder)
		if name then
			local previous = lastVariant
			if previous and previous ~= name then
				pcall(api.StopPlayer, previous, variants.StopFade)
			end
			lastVariant = name
			local ok, track = pcall(api.PlayPlayer, name)
			if ok and track then
				return track
			end
		end
	end
	local ok, track = pcall(api.PlayPlayer, fallback)
	return if ok then track else nil
end

-- Personnage vivant, outil en main : le coup peut partir (mêmes conditions qu'au clic).
local function canStrike(tool: Tool, character: Model): boolean
	if player.Character ~= character or tool.Parent ~= character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- Envoie le coup au serveur ; sur une cible d'événement, joue au même moment son retour local (son
-- du coup sur le camion), sauf coup refusé prévu (`quiet`). Les vitres ont le leur dans ShatterController.LocalHit.
local function strike(windowId: string, point: Vector3, isWindow: boolean, quiet: boolean)
	Net.Client.HitWindow:Fire(windowId)
	local bars = windowApi
	if bars and isWindow and not quiet and smooth() then
		pcall(bars.PredictHit, windowId) -- Cantin 21/12 : la barre de PV baisse tout de suite
	end
	local api = truck
	if api and not isWindow and not quiet then
		pcall(api.LocalHit, windowId, point)
	end
end

-- L-988 : un coup part sur une vitre ; s'il la casse, la joie de ce joueur (cas 3 de BodyHits).
local function noteStrike(windowId: string, isWindow: boolean, tool: Tool, character: Model)
	local session = body
	if session and isWindow then
		session:Struck(windowId, tool, character)
	end
end

-- 29/11 : le joueur local est attrapé (attribut GuardStunned, règle NoHitWhenCaught allumée).
local function isCaught(): boolean
	return player:GetAttribute(CAUGHT_ATTRIBUTE) ~= nil
end

-- Cantin 11/12 (Shared/RefusedHit) : true si le serveur refusera ce coup avec son message.
local function isRefused(root: BasePart, windowId: string, model: Instance, kind: string): boolean
	local refusal = refusedHit
	if refusal == nil or not refusal.on() then
		return false
	end
	local ok, reason = pcall(function(): string?
		return refusal.windowRefused({
			Player = player,
			Model = model,
			Kind = kind,
			WindowId = windowId,
			Position = root.Position,
			Now = Workspace:GetServerTimeNow(),
		})
	end)
	return ok and reason ~= nil
end

-- Cantin 21/12 (WindowHitSmooth) : coup lancé hors de portée ; à l'impact, la vitrine alors à portée est frappée.
local function strikeLate(hit: PendingHit)
	local root = hit.Character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return
	end
	local windowId, point, isWindow, model, kind = findTarget(root :: BasePart)
	if windowId == nil or point == nil or model == nil then
		return -- vraiment dans le vide
	end
	local quiet = isRefused(root :: BasePart, windowId, model, kind)
	local refusal = refusedHit
	if refusal and hit.Track then
		pcall(refusal.setMuted, hit.Track, quiet)
	end
	noteStrike(windowId, isWindow, hit.Tool, hit.Character)
	strike(windowId, point, isWindow, quiet)
	local api = shatter
	if api and isWindow and not quiet then
		pcall(api.LocalHit, windowId, point, nil) -- l'impact, c'est maintenant
	end
end

-- Envoie le coup en attente `hit`, une seule fois, quel que soit celui qui l'appelle en premier
-- (marqueur, délai max, clic suivant). Attrapé entre-temps : interrompu (piste arrêtée, rien d'envoyé).
local function sendHit(hit: PendingHit)
	if hit.Sent then
		return
	end
	hit.Sent = true
	local connection = hit.Connection
	hit.Connection = nil
	if connection then
		connection:Disconnect()
	end
	if pending == hit then
		pending = nil
	end
	if isCaught() then
		local track = hit.Track
		if track then
			pcall(function()
				track:Stop(CAUGHT_FADE)
			end)
		end
		if body then
			body:Stop(CAUGHT_FADE)
		end
		return
	end
	if not canStrike(hit.Tool, hit.Character) then
		return
	end
	if hit.Late then
		strikeLate(hit)
	else
		noteStrike(hit.WindowId, hit.IsWindow, hit.Tool, hit.Character)
		strike(hit.WindowId, hit.Point, hit.IsWindow, hit.Quiet)
	end
end

-- Le coup du clic précédent part tout de suite (avant que son animation reparte du début).
local function flushPending()
	local hit = pending
	if hit then
		sendHit(hit)
	end
end

-- Coup sur `windowId` qui part au marqueur Impact de `track`, au plus tard après IMPACT_MAX_WAIT.
local function deferHit(
	windowId: string,
	point: Vector3,
	isWindow: boolean,
	quiet: boolean,
	tool: Tool,
	character: Model,
	track: AnimationTrack,
	late: boolean
)
	local hit: PendingHit = {
		WindowId = windowId,
		Point = point,
		IsWindow = isWindow,
		Quiet = quiet,
		Tool = tool,
		Character = character,
		Sent = false,
		Connection = nil,
		Late = late,
		Track = track,
	}
	pending = hit
	-- Branché après le Play de ce clic : un marqueur de la lecture précédente ne peut pas l'atteindre.
	local ok, signal = pcall(function()
		return track:GetMarkerReachedSignal(IMPACT_MARKER)
	end)
	if ok and signal then
		hit.Connection = signal:Connect(function()
			sendHit(hit)
		end)
	end
	task.delay(IMPACT_MAX_WAIT, sendHit, hit)
end

-- L-988 : le coup en attente sur la vitre `windowId` (ou sans cible) est abandonné : elle est déjà cassée et la joie prend sa
-- place, sans son ni arrêt à son marqueur. false : il vise autre chose, il reste.
local function cancelPending(windowId: string): boolean
	local hit = pending
	if hit == nil then
		return true
	end
	if hit.WindowId ~= windowId and not hit.Late then
		return false
	end
	hit.Sent = true
	pending = nil
	local connection = hit.Connection
	hit.Connection = nil
	if connection then
		connection:Disconnect()
	end
	local track = hit.Track
	if track then
		if refusedHit then
			pcall(refusedHit.setMuted, track, true)
		end
		pcall(function()
			track:Stop(AnimFeel.BodyHits.CheerFade)
		end)
	end
	return true
end

-- L-988 : le *_Finish à jouer si la joie est possible maintenant : outil en main, vivant, à l'arrêt, pas attrapé.
local function cheerName(tool: Tool, character: Model): string?
	if not canStrike(tool, character) or isCaught() or isMoving() then
		return nil
	end
	local toolId = tool:GetAttribute(TOOL_ID_ATTRIBUTE)
	local def = if type(toolId) == "string" then Tools.ById[toolId] else nil
	return if def then bodyHits.finish(def, hasAnimation) else nil
end

-- `due` : le clic gardé, qui part à l'heure prévue (son attente est finie : pas de nouveau contrôle).
local function onActivated(tool: Tool, due: boolean?)
	if body and body:Blocks() then
		return -- L-988 : le coup qui casse n'a pas fini, ou la joie se joue
	end
	local now = os.clock()
	local wait = MIN_INTERVAL - (now - lastHitAt)
	if wait > 0 and not due then
		-- Trop tôt : ce clic part à la fin de l'intervalle (un seul en attente ; les suivants sont ignorés).
		if not queuedClick then
			queuedClick = true
			task.delay(wait, function()
				queuedClick = false
				onActivated(tool, true)
			end)
		end
		return
	end
	local character = player.Character
	if character == nil or tool.Parent ~= character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return
	end
	if isCaught() then
		return -- 29/11 : attrapé, aucun coup lancé (le serveur le refuserait)
	end
	-- Rythme tenu sur la durée : un coup parti à peine en retard sur son heure prévue (une image, le délai du
	-- clic gardé : un quart de période au plus) ne retarde pas le suivant, dû MIN_INTERVAL après cette heure
	-- prévue. Un joueur qui clique assez vite donne ainsi 5 coups par seconde, pas 4,6 (13 images sur 60).
	local planned = lastHitAt + MIN_INTERVAL
	lastHitAt = if now - planned <= MIN_INTERVAL / 4 then planned else now
	flushPending()
	local windowId, point, isWindow, model, kind = findTarget(root :: BasePart)
	-- Cantin 11/12 (Shared/RefusedHit) : coup que le serveur refusera avec son message : le geste et HitWindow restent,
	-- l'impact non (lecture muette au marqueur, pas de retour local). Chaque lecture est réglée, refusée ou non.
	local quiet = false
	local refusal = refusedHit
	if refusal then
		if windowId and model and refusal.on() then
			quiet = isRefused(root :: BasePart, windowId, model, kind)
		end
	end
	local bars = windowApi
	local breaks = isWindow and not quiet and body ~= nil and bars ~= nil and bars.WouldBreak ~= nil and bars.WouldBreak(windowId :: string)
	local track = playHit(tool, if breaks then windowId else nil)
	if refusal and track then
		pcall(refusal.setMuted, track, quiet)
	end
	if windowId and point then
		if track then
			deferHit(windowId, point, isWindow, quiet, tool, character, track, false)
		else
			noteStrike(windowId, isWindow, tool, character)
			strike(windowId, point, isWindow, quiet) -- pas d'animation : le coup part au clic
		end
		local api = shatter
		if api and isWindow and not quiet then
			pcall(api.LocalHit, windowId, point, track) -- retour de verre : vitres seulement
		end
	elseif track and smooth() then
		deferHit("", (root :: BasePart).Position, false, false, tool, character, track, true) -- Cantin 21/12 : cible à l'impact
	end
end

local function hookTool(child: Instance)
	if not child:IsA("Tool") or child:GetAttribute(TOOL_ID_ATTRIBUTE) == nil or child:GetAttribute(BAT_ATTRIBUTE) == true then
		return -- pas un outil de casse (la batte est à BatController)
	end
	local tool = child :: Tool
	if hookedTools[tool] then
		return
	end
	hookedTools[tool] = true
	tool.Activated:Connect(function()
		onActivated(tool)
	end)
end

-- Un outil activé est forcément en main, donc enfant du personnage.
local function watchCharacter(character: Model)
	character.ChildAdded:Connect(hookTool)
	for _, child in character:GetChildren() do
		hookTool(child)
	end
end

function HitController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net"))
	local module = script.Parent:FindFirstChild("AnimationController")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" and type((result :: any).PlayPlayer) == "function" then
			animation = result :: any
		end
	end
	local shatterModule = script.Parent:FindFirstChild("ShatterController")
	if shatterModule and shatterModule:IsA("ModuleScript") then
		local ok, result = pcall(require, shatterModule)
		if ok and type(result) == "table" and type((result :: any).LocalHit) == "function" then
			shatter = result :: any
		end
	end
	local truckModule = script.Parent:FindFirstChild("TruckController")
	if truckModule and truckModule:IsA("ModuleScript") then
		local ok, result = pcall(require, truckModule)
		if ok and type(result) == "table" and type((result :: any).LocalHit) == "function" then
			truck = result :: any
		end
	end
	local windowModule = script.Parent:FindFirstChild("WindowController")
	if windowModule and windowModule:IsA("ModuleScript") then
		local ok, result = pcall(require, windowModule)
		if ok and type(result) == "table" and type((result :: any).PredictHit) == "function" then
			windowApi = result :: any
		end
	end
	-- L-988 : la joie de ce joueur, et de lui seul, sur le coup qui casse la vitre.
	local anims: any = animation
	local bars = windowApi
	local onBroken = if bars then bars.OnBroken else nil
	if bodyHits and anims and type(anims.SwapPlayer) == "function" and onBroken then
		local session: BodySession = bodyHits.new({
			Play = anims.PlayPlayer,
			PlayAt = anims.PlayPlayerAt,
			Stop = anims.StopPlayer,
			Swap = anims.SwapPlayer,
			Moving = isMoving,
			CheerName = cheerName,
			CancelPending = cancelPending,
			Step = function(callback: () -> ()): () -> ()
				local connection = RunService.Heartbeat:Connect(function(_dt: number)
					callback()
				end)
				return function()
					connection:Disconnect()
				end
			end,
		})
		body = session
		onBroken(function(windowId: string, _impactPoint: Vector3, breaker: Player?)
			session:Broken(windowId, breaker == player)
		end)
	end
	-- 29/11 : la capture interrompt tout de suite le coup en attente (sans attendre son marqueur Impact).
	player:GetAttributeChangedSignal(CAUGHT_ATTRIBUTE):Connect(function()
		local hit = pending
		if hit and isCaught() then
			sendHit(hit)
		end
		if body and isCaught() then
			body:Stop(CAUGHT_FADE) -- L-988 : la joie aussi
		end
	end)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end
end

return HitController
