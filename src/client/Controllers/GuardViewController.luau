--!strict
-- GuardViewController (a433, client ; Cantin, 2026-11-24 : « freiner l'image du vigile côté client ») : chez le joueur
-- poursuivi, son vigile ne le traverse jamais, ne le dépasse plus quand il pile et reste derrière lui. Règle et
-- valeurs : Config/Chase.ClientView.Display (interrupteur Enabled : false = l'état d'a420) ; calcul : Shared/GuardView.
-- a443 : seulement quand la poursuite V3 est allumée (Shared/ChaseV3) ; éteinte : rien n'est suivi, l'état d'a420.
--
-- Ce n'est que de l'affichage. Rien n'est envoyé au serveur, qui reste seul juge de la capture (a416, a420).
--
-- Méthode : le vigile appartient au serveur (SetNetworkOwner(nil)) ; Roblox réplique la place de son HumanoidRootPart
-- (invisible) et ce client y accroche le corps par les joints. Ici, seul le joint entre le HumanoidRootPart et le corps
-- (Motor6D « Root » d'un R15 : C0, ou C1 s'il est monté à l'envers) est décalé, chez ce joueur seulement (un changement
-- fait par un client ne part pas au serveur) : le corps s'affiche à la place freinée, tourné vers le joueur, et le
-- HumanoidRootPart reste à la vraie place (tout ce qui la lit, ici comme ailleurs, lit toujours la vérité). Les
-- animations de Clément, jouées par le serveur, continuent telles quelles sur le corps décalé (Cantin, 24/11 : l'image
-- qui attend garde l'animation du serveur, aucune animation jouée ici). Aucune instance créée, aucun script dans le
-- modèle ; écart nul : le joint retrouve sa valeur d'origine.
-- a450 (Play de fusion101) : les 10 modèles de vigiles de Clément relient le corps au HumanoidRootPart par une
-- AnimationConstraint « Root » (pas un Motor6D) : le corps est alors posé à Attachment0.WorldCFrame × Transform ×
-- Attachment1.CFrame⁻¹ ; l'Animator écrit Transform, donc c'est le CFrame de l'Attachment porté par le HumanoidRootPart
-- qui est décalé (même calcul que C0, ou C1 s'il est monté à l'envers), chez ce joueur seulement. Sans aucun lien (ou
-- corps hors de l'assemblage du HumanoidRootPart : contrainte non cinématique) : image non freinée, un avertissement
-- en Studio, et la retenue au contact (plus bas) se fait sur la vraie place du vigile.
-- Pas d'écriture du CFrame du HumanoidRootPart (la réplication la réécrit, et un vigile immobile ne la réécrit plus :
-- on ne saurait plus lire sa vraie place), pas de copie locale (un second modèle à animer et à nettoyer).
--
-- Suivi : les modèles de Workspace/ActiveGuards dont l'attribut TargetUserId est ce joueur (posé par GuardService).
-- Hors poursuite : aucun calcul par image (RenderStepped débranché). Cible perdue (capture, abandon) : le suivi
-- continue tant qu'un écart reste (même règle : l'image ne rejoint que sans passer devant le joueur), puis s'arrête.
-- Modèle détruit ou sorti du dossier : suivi oublié.
--
-- a443 (Chase.V3.ContactHold ; Cantin, 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé ») : le
-- serveur attrape le joueur qui croise le vigile, mais il ne l'apprend qu'un retard plus tard (0,2 à 0,35 s) : le joueur
-- serait déjà 20 à 30 studs plus loin. Ici, dès que ce joueur touche l'image de son vigile en poursuite V3 (attribut
-- ChaseLaw du modèle, posé par GuardService ; Reach studs à plat, même étage), sa direction de marche est mise à zéro
-- (Humanoid:Move(0) après le pas du ControlModule : BindToRenderStep, priorité Input + 2) pendant Seconds s au plus : la
-- capture du serveur arrive alors au contact. Dès que la capture arrive (sa WalkSpeed passe à 0) ou à la fin du délai,
-- la marche est rendue ; sans capture, pas de nouvelle retenue avant Cooldown s. Rien n'est envoyé au serveur, qui
-- décide seul : un client sans cette retenue est attrapé quand même, il voit seulement la capture arriver plus loin.
--
-- Cantin 07/12 (Features.ChaseIntercept, Config/Chase.Intercept ; calcul : Shared/ChaseIntercept, le même que le serveur,
-- Guard/Intercept) : quand ce joueur revient vers son vigile, le croisement a lieu chez lui 0,25 s après son demi-tour,
-- avant que la réaction du vrai vigile puisse s'afficher (retard compensé). Son image fait donc ici les pas de côté qui
-- ferment le passage (stepIntercept : la place donnée à l'image freinée se décale vers la course du joueur, jamais à
-- travers un mur), et la retenue au contact suit la forme du corps (de face : ContactHold.Reach ; à l'épaule : la portée
-- d'épaule du serveur + HoldSlack). Le serveur juge la même place décalée : la capture arrive au contact.
-- Cantin 07/12 (Features.ChaseStopCatch, Config/Chase.StopCatch) : joueur à l'arrêt, image du vigile qui vient sur lui :
-- sa marche est retenue dès que sa capture est jouée (ChaseIntercept.Committed : le serveur la décide sur son état d'un
-- retard plus tôt), pour qu'elle arrive au contact visible même s'il repart au dernier instant.
-- Interrupteurs coupés ou module absent : l'image et la retenue d'avant.
-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Config/Chase.Close ; calcul : Shared/ChaseClose, le même que le
-- serveur, Guard/Close) : poursuite d'interception à courte distance. Dès que ce joueur tourne, revient ou s'arrête à
-- portée de son vigile, l'image devient un « fantôme » (stepClose) : elle quitte la place répliquée et poursuit le point
-- d'interception de la course du joueur telle qu'elle est ICI, à cette image (pas un retard plus tard), avec la vitesse
-- du duel publiée par le serveur (attribut ChaseCloseSpeed du modèle) et une accélération bornée. Elle passe donc sur
-- le côté puis devant lui : la règle « l'image reste derrière le joueur » (Shared/GuardView) ne s'applique plus tant que
-- le fantôme est engagé (il garde seulement « jamais dans le joueur » et « jamais à travers un mur »). Le serveur rejoue
-- le même fantôme avec la position reçue et juge la capture sur lui ; ici, la marche du joueur est retenue au contact
-- du fantôme (forme du corps, HoldSlack studs avant la portée du serveur) jusqu'à l'arrivée de la capture, et dès que
-- sa capture à l'arrêt est jouée (Shared/ChaseClose.Committed). Allumé, il remplace le pas de côté de ChaseIntercept.
--
-- Cantin 08/12 (Features.ChaseFaceThief ; « quand je commence un crochet par la droite, son corps va être à 90° vers la
-- droite et il court vers moi à 90°. Il faut juste qu'il me regarde tout le temps ») : pendant la poursuite V3 de ce
-- joueur (attribut ChaseLaw), l'avant du corps affiché est tourné vers lui (lacet seulement, Close.TurnRate degrés par
-- seconde au plus), fantôme engagé ou non, écart ou non. Cause : engagé, le corps regardait la course du fantôme (vers le
-- point d'interception, sur le côté du joueur qui tourne) ; sans écart, le corps restait sur l'avant du vrai vigile, que
-- son Humanoid tourne vers sa marche (le point visé devant le joueur). Seuls les liens changent : place affichée, place
-- jugée par le serveur et retenue au contact sont celles d'avant ; fin de la poursuite : l'avant du vrai vigile revient
-- (restore). Relevé temporaire [VigieRegard] dans la sortie de Studio.
--
-- Cantin 11/12 (Features.ChaseCatchHoldFix : « le vigile se téléporte quand il m'attrape ») : à la capture, le joueur est
-- projeté en ragdoll à 45-100 studs ; le fantôme tenu Close.HoldSeconds s le poursuivait (sa place ACTUELLE), puis l'écart
-- de 30 à 75 studs fondait à écart × 6 studs/s : saut visible 1,5 s après la capture. Allumé : pendant le maintien, le
-- fantôme vise la place du joueur au moment de la capture (caughtPlace, figée) ; après la capture, l'image rejoint le vrai
-- vigile à Close.CatchReturnSpeed studs/s au plus (fantôme comme image freinée, qui ne suit plus le joueur projeté), et le
-- corps affiché revient à l'avant du vrai vigile à Close.TurnRate degrés/s (plus de rotation sèche quand ChaseFaceThief
-- s'arrête). Relevé temporaire [VigieTP] (attribut VigieTPLog = true sur Workspace, posé par le serveur ou ce client) :
-- une ligne par image pendant TP_LOG_SECONDS s après une capture (écart image − vrai vigile, de combien il a bougé), puis
-- un bilan.
--
-- API (client) :
--   GuardViewController.GetOffset(model) -> Vector3   écart place affichée − vraie place (0 si aucun)
--   GuardViewController.IsHeld() -> boolean           la marche du joueur est-elle retenue (contact) ?
--   GuardViewController.GetIntercept(model) -> (boolean, number)   interception en cours chez ce joueur, pas de côté (studs)
--   GuardViewController.GetGap(model) -> number?      distance joueur − image au dernier pas de l'image (relevé)
--   GuardViewController.GetClose(model) -> (boolean, number)   fantôme engagé chez ce joueur, écart à la vraie place (studs)
--   GuardViewController.GetImage(model) -> Vector3?   place de l'image au dernier pas (relevé)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GuardView = require(Shared:WaitForChild("GuardView"))
local ChaseV3 = require(Shared:WaitForChild("ChaseV3")) -- a443 : seulement avec la poursuite V3 (Features.ChaseV3, ChaseV3Dev)
-- Cantin 07/12 (Features.ChaseIntercept et ChaseStopCatch, Shared/ChaseIntercept) : le calcul partagé avec le serveur
-- (pas de côté de l'image quand le joueur revient vers son vigile, retenue à la forme du corps, joueur à l'arrêt). Chargé
-- s'il est là (bancs à liste de modules fixe : sans) ; absent ou interrupteurs coupés : l'image et la retenue d'avant.
local ChaseIntercept: any = (function(): any
	local module = Shared:FindFirstChild("ChaseIntercept")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 07/12 soir (Features.ChaseCloseIntercept, Shared/ChaseClose) : le fantôme de la poursuite d'interception à
-- courte distance, calcul partagé avec le serveur (Guard/Close). Chargé s'il est là ; absent ou coupé : comme avant.
local ChaseClose: any = (function(): any
	local module = Shared:FindFirstChild("ChaseClose")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 08/12 (Features.ChaseFaceThief) : interrupteur lu à chaque image. Absent (bancs à liste de modules fixe) : coupé.
local LiveFeatures: any = (function(): any
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- Mêmes noms que dans GuardService (serveur) et ChaseController : les changer dans les trois fichiers.
local ACTIVE_FOLDER = "ActiveGuards"
local TARGET_ATTRIBUTE = "TargetUserId"
local LAW_ATTRIBUTE = "ChaseLaw" -- a443 : poursuivant en poursuite V3, en course (même nom dans GuardService)
local CLOSE_SPEED_ATTRIBUTE = "ChaseCloseSpeed" -- Cantin 07/12 soir : vitesse du duel publiée par le serveur (Guard/Close)
local HOLD_STEP = "GuardContactHold"
local COMMIT_KNEE = 2 -- Cantin 07/12 : second rayon de la retenue d'avance, à cette hauteur sous le HumanoidRootPart (studs)
local FACE_SWITCH = "ChaseFaceThief" -- Cantin 08/12 : le corps affiché regarde toujours le joueur poursuivi
local FACE_TURN_RATE = 540 -- degrés/s, sans Config/Chase.Close.TurnRate
local FACE_LOG_ANGLE = 45 -- relevé [VigieRegard] : écart d'avant au-delà duquel une ligne est écrite (degrés)
local FACE_LOG_EVERY = 0.5 -- au plus une ligne par vigile dans ce temps (s)
local CATCH_FIX_SWITCH = "ChaseCatchHoldFix" -- Cantin 11/12 : plus de « téléportation » de l'image à la capture
local CATCH_RETURN_SPEED = 40 -- studs/s, sans Config/Chase.Close.CatchReturnSpeed
local TP_LOG_ATTRIBUTE = "VigieTPLog" -- relevé [VigieTP] : attribut de Workspace (true = allumé)
local TP_LOG_SECONDS = 3 -- durée du relevé après une capture (s)
local TP_JUMP = 3 -- relevé : l'écart image − vrai vigile qui bouge de plus que ceci en une image est un « SAUT » (studs)

local IS_STUDIO = RunService:IsStudio()

-- Un lien entre le HumanoidRootPart et le corps : Motor6D ou Weld (`joint` : C0 si `first`, sinon C1), ou
-- AnimationConstraint (`attachment` : celui que porte le HumanoidRootPart). `body` : la pièce de l'autre bout.
type Joint = { instance: Instance, joint: JointInstance?, attachment: Attachment?, first: boolean, original: CFrame, body: BasePart }

type Entry = {
	model: Model,
	root: BasePart,
	joints: { Joint },
	state: GuardView.State,
	releasing: boolean, -- cible perdue : suivi arrêté dès que l'écart est nul
	applied: boolean,
	offset: Vector3,
	-- Cantin 07/12 (Shared/ChaseIntercept) :
	intercept: any?, -- état de l'interception (pas de côté de l'image), nil tant qu'il n'y en a pas eu
	side: number, -- pas de côté en cours (studs ; relevé)
	before: Vector3?, -- écart joueur − image à l'image d'avant (retenue balayée sur le corps)
	half: number?, -- demi-largeur du vigile, bras compris
	lastGap: number?, -- distance joueur − image à l'image d'avant
	lastPlace: Vector3?, -- place de l'image à l'image d'avant
	closing: number, -- vitesse à laquelle l'image approche du joueur, lissée (studs/s)
	toward: boolean, -- l'image vient vers le joueur (sa course fait moins de 45° avec la droite vers lui)
	-- Cantin 07/12 soir (Shared/ChaseClose) :
	close: any?, -- état du fantôme (nil tant qu'il n'y en a pas eu)
	caughtAt: number?, -- ce joueur est immobilisé depuis (capture) : le fantôme reste en place
	closeSpeed: number, -- vitesse du duel au dernier pas (studs/s)
	faceX: number?, -- avant du corps affiché pendant que le fantôme est engagé (unitaire, à plat)
	faceZ: number?,
	image: Vector3?, -- place de l'image au dernier pas (relevé)
	-- Cantin 08/12 (Features.ChaseFaceThief) :
	turned: boolean?, -- liens écrits pour tourner le corps seulement (aucun écart de place)
	faceLogAt: number?, -- dernière ligne [VigieRegard]
	-- Cantin 11/12 (Features.ChaseCatchHoldFix) :
	caughtPlace: Vector3?, -- place de ce joueur quand la capture est arrivée (visée du fantôme tenu)
	wasCaught: boolean?, -- capture vue à l'image d'avant
	catchEase: boolean?, -- après une capture : rejointe à vitesse de course, jusqu'à l'écart nul
}

-- Relevé [VigieTP] d'un vigile après une capture (Cantin 11/12).
type TpLog = { since: number, place: Vector3, lastOffset: Vector3?, maxStep: number, maxGap: number, maxFromPlace: number, jumps: number }

local GuardViewController = {}

local localPlayer = Players.LocalPlayer
local display: any = nil -- Config/Chase.ClientView.Display, allumé
local entries: { [Model]: Entry } = {}
local watched: { [Model]: { RBXScriptConnection } } = {}
local stepConnection: RBXScriptConnection? = nil
local warned: { [string]: boolean } = {}
-- a443 (Chase.V3.ContactHold) : retenue de la marche au contact de l'image.
local hold: any = nil -- Config/Chase.V3.ContactHold, allumé
local holdUntil = 0 -- fin de la retenue en cours (os.clock)
local holdAgainAt = 0 -- pas de nouvelle retenue avant
local holdBound = false
-- Cantin 07/12 (Shared/ChaseIntercept) : portée de contact du serveur (Chase.ClientView.ContactReach, sinon la portée du
-- vigile), vitesse sous laquelle le joueur est « à l'arrêt » (Chase.ClientView.StillSpeed), depuis quand il l'est, et
-- les rayons du pas de côté (jamais à travers un mur).
local serverReach = 4
local stillSpeed = 0
local stillSince: number? = nil
local sideParams: RaycastParams? = nil
local displaySeconds = 0 -- Cantin 07/12 soir : Chase.ClientView.DisplaySeconds (retenue d'avance du joueur à l'arrêt, Shared/ChaseClose)
local easedDisplay: any = nil -- Cantin 11/12 : Display à retour constant (CatchReturnSpeed), après une capture
local tpLogs: { [Model]: TpLog } = {} -- Cantin 11/12 : relevés [VigieTP] en cours

local function note(key: string, message: string)
	if IS_STUDIO and not warned[key] then
		warned[key] = true
		warn(`[GuardView] {message}`)
	end
end

local function number(value: any, default: number): number
	return if type(value) == "number" and value == value then value else default
end

local function link(instance: Instance, joint: JointInstance?, attachment: Attachment?, first: boolean, original: CFrame, body: BasePart): Joint
	return { instance = instance, joint = joint, attachment = attachment, first = first, original = original, body = body }
end

-- Les liens qui accrochent le corps au HumanoidRootPart : Motor6D « Root » d'un R15, Weld d'un accessoire porté par
-- lui, ou AnimationConstraint « Root » (a450 : les modèles de vigiles de Clément).
local function jointsOf(model: Model, root: BasePart): { Joint }
	local found: { Joint } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("JointInstance") then
			local joint = descendant :: JointInstance
			local part0, part1 = joint.Part0, joint.Part1
			if part0 == root and part1 ~= nil then
				table.insert(found, link(joint, joint, nil, true, joint.C0, part1))
			elseif part1 == root and part0 ~= nil then
				table.insert(found, link(joint, joint, nil, false, joint.C1, part0))
			end
		elseif descendant:IsA("AnimationConstraint") then
			local constraint = descendant :: AnimationConstraint
			local a0, a1 = constraint.Attachment0, constraint.Attachment1
			local part0 = if a0 then a0.Parent else nil
			local part1 = if a1 then a1.Parent else nil
			if a0 and a1 and part0 and part1 and part0 ~= part1 and part0:IsA("BasePart") and part1:IsA("BasePart") then
				if part0 == root then
					table.insert(found, link(constraint, nil, a0, true, a0.CFrame, part1 :: BasePart))
				elseif part1 == root then
					table.insert(found, link(constraint, nil, a1, false, a1.CFrame, part0 :: BasePart))
				end
			end
		end
	end
	return found
end

-- Écrit un lien : `value` = décalage × valeur d'origine (la valeur d'origine pour le rétablir).
local function write(item: Joint, value: CFrame)
	local attachment, joint = item.attachment, item.joint
	if attachment then
		attachment.CFrame = value
	elseif joint then
		if item.first then
			joint.C0 = value
		else
			joint.C1 = value
		end
	end
end

local function restore(entry: Entry)
	entry.offset = Vector3.zero
	if not entry.applied and not entry.turned then
		return
	end
	entry.applied = false
	entry.turned = false
	for _, item in entry.joints do
		if item.instance.Parent ~= nil then
			write(item, item.original)
		end
	end
end

local function forget(model: Model)
	local entry = entries[model]
	if entry == nil then
		return
	end
	entries[model] = nil
	pcall(restore, entry)
end

local function localRoot(): BasePart?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root :: BasePart
end

-- Rend toujours true (pour pcall : une seule valeur rendue en plus de ok).
local function localHumanoid(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function releaseHold()
	holdUntil = 0
	if holdBound then
		holdBound = false
		pcall(function()
			RunService:UnbindFromRenderStep(HOLD_STEP)
		end)
	end
end

-- Cantin 11/12 (Features.ChaseCatchHoldFix) : lu à chaque image. Absent (bancs à liste de modules fixe) : coupé.
local function catchFixOn(): boolean
	return LiveFeatures ~= nil and LiveFeatures.On(CATCH_FIX_SWITCH) == true
end

-- Ce joueur vient d'être attrapé : immobilisé par le serveur (sa marche à 0), ou poursuite finie (`chasing` faux) pendant
-- que sa marche est retenue au contact (la fin de la poursuite peut arriver une image avant sa marche à 0).
local function caughtNow(chasing: boolean, now: number): boolean
	local humanoid = localHumanoid()
	return (humanoid ~= nil and humanoid.WalkSpeed <= 0) or (not chasing and holdBound and now < holdUntil)
end

-- Cantin 11/12 (ChaseCatchHoldFix) : vitesse de la rejointe après une capture (Close.CatchReturnSpeed, studs/s).
local function catchReturnSpeed(): number
	local cfg: any = if ChaseClose ~= nil then ChaseClose.Config() else nil
	local value = if type(cfg) == "table" then number(cfg.CatchReturnSpeed, CATCH_RETURN_SPEED) else CATCH_RETURN_SPEED
	return if value > 0 then value else CATCH_RETURN_SPEED
end

-- Display de l'image freinée après une capture : l'écart fond à vitesse constante (catchReturnSpeed), jamais plus vite.
local function catchDisplay(): any
	local speed = catchReturnSpeed()
	local cached = easedDisplay
	if cached == nil or cached.ReturnSpeed ~= speed then
		cached = table.clone(display)
		cached.ReturnSpeed = speed
		cached.ReturnRate = 0
		easedDisplay = cached
	end
	return cached
end

-- Cantin 07/12 (Shared/ChaseIntercept) : course du joueur à plat, bornée à sa marche (comme le serveur la lit), et sa marche.
local function localCourse(mine: BasePart): (Vector3, number)
	local humanoid = localHumanoid()
	local walk = if humanoid then humanoid.WalkSpeed else 0
	local velocity = mine.AssemblyLinearVelocity
	local course = Vector3.new(velocity.X, 0, velocity.Z)
	local speed = course.Magnitude
	if speed ~= speed or walk ~= walk or walk <= 0 then
		return Vector3.zero, 0
	end
	return if speed > walk then course * (walk / speed) else course, walk
end

-- Part libre du segment [from, to] avant un mur (nil : libre) : le pas de côté de l'image ne traverse pas le décor. Les
-- personnages et les vigiles ne comptent pas, ni les pièces sans collision (comme les rayons du serveur).
local function sideBlock(from: Vector3, to: Vector3): number?
	local direction = to - from
	local length = direction.Magnitude
	if length < 1e-3 then
		return nil
	end
	local params = sideParams
	if params == nil then
		local fresh = RaycastParams.new()
		fresh.FilterType = Enum.RaycastFilterType.Exclude
		fresh.RespectCanCollide = true
		fresh.IgnoreWater = true
		sideParams = fresh
		params = fresh
	end
	local ignored: { Instance } = {}
	local folder = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if folder then
		table.insert(ignored, folder)
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(ignored, character)
		end
	end
	(params :: RaycastParams).FilterDescendantsInstances = ignored
	local hit = Workspace:Raycast(from, direction, params :: RaycastParams)
	return if hit then math.clamp((hit.Position - from).Magnitude / length, 0, 1) else nil
end

-- Cantin 07/12 (Features.ChaseIntercept) : pas de côté de l'image du vigile quand ce joueur revient vers lui : le calcul
-- de Shared/ChaseIntercept.Step, celui que le serveur fait pour la place qu'il juge (Guard/Intercept), avec la course du
-- joueur et la vraie place du vigile telles qu'elles sont ici. Rend l'écart à ajouter à la vraie place (studs) et si une
-- interception est en cours. Coupé, hors poursuite V3 ou module absent : 0 (l'écart en cours refond d'abord).
local function stepIntercept(entry: Entry, real: Vector3, mine: BasePart?, dt: number, chasing: boolean): (number, number, boolean)
	if ChaseIntercept == nil then
		return 0, 0, false
	end
	local on = chasing and mine ~= nil and ChaseIntercept.On() == true
	local state = entry.intercept
	if state == nil then
		if not on then
			return 0, 0, false
		end
		state = ChaseIntercept.New()
		entry.intercept = state
	end
	local cfg = ChaseIntercept.Config()
	local offset: Vector3
	if on and mine then
		local course, walk = localCourse(mine)
		offset = ChaseIntercept.Step(state, cfg, os.clock(), dt, mine.Position, course, walk, real, sideBlock)
	else
		-- Plus de poursuite, ou interrupteur coupé en route : plus de retour vers lui, le pas de côté refond.
		offset = ChaseIntercept.Step(state, cfg, os.clock(), dt, real, Vector3.zero, 0, real, nil)
		if state.active ~= true and offset.Magnitude < 1e-6 then
			entry.intercept = nil
		end
	end
	entry.side = offset.Magnitude
	return offset.X, offset.Z, state.active == true
end

-- Rien entre l'image du vigile (x, z) et ce joueur, à la hauteur de son HumanoidRootPart et COMMIT_KNEE studs plus bas :
-- un mur, un rayon ou un meuble bas entre eux, et la retenue d'avance du joueur à l'arrêt n'a pas lieu (le serveur
-- n'attrape pas à travers, CatchReach.CanTouch ; le vigile doit d'abord contourner).
local function clearTo(x: number, z: number, at: Vector3): boolean
	local from = Vector3.new(x, at.Y, z)
	local low = Vector3.new(0, COMMIT_KNEE, 0)
	return sideBlock(from, at) == nil and sideBlock(from - low, at - low) == nil
end

-- Portée d'épaule de la retenue : celle du serveur (demi-largeur du vigile, bras compris, + celle du joueur) + HoldSlack.
local function holdSide(entry: Entry): number
	local cfg = ChaseIntercept.Config()
	local half = entry.half
	if half == nil then
		half = ChaseIntercept.HalfWidth(entry.model, cfg)
		entry.half = half
	end
	return ChaseIntercept.SideReach(cfg, half :: number, serverReach) + number(cfg.HoldSlack, 0)
end

-- La marche du joueur est retenue `seconds` s au plus (jusqu'à l'arrivée de la capture : sa WalkSpeed passe à 0), puis
-- rendue ; sans capture, pas de nouvelle retenue avant ContactHold.Cooldown s.
local function beginHold(now: number, seconds: number)
	local humanoid = localHumanoid()
	if humanoid == nil or humanoid.WalkSpeed <= 0 then
		return -- déjà immobilisé (capture en cours)
	end
	if seconds <= 0 then
		return
	end
	holdUntil = now + seconds
	holdAgainAt = holdUntil + math.max(number(hold.Cooldown, 0), 0)
	if not holdBound then
		holdBound = true
		RunService:BindToRenderStep(HOLD_STEP, Enum.RenderPriority.Input.Value + 2, function()
			local current = localHumanoid()
			if current == nil or os.clock() >= holdUntil then
				releaseHold()
			elseif current.WalkSpeed <= 0 then
				-- La capture est arrivée : marche rendue (le serveur l'immobilise), une autre retenue redevient possible.
				holdAgainAt = 0
				releaseHold()
			else
				current:Move(Vector3.zero, false)
			end
		end)
	end
end

-- a443 (Chase.V3.ContactHold) : l'image du vigile (x, z, hauteur y) touche-t-elle ce joueur ? Alors sa marche est retenue.
-- Cantin 07/12 (Shared/ChaseIntercept ; `entry` donné) : pendant une interception (`intercepting`), le contact se mesure
-- sur le corps du vigile, balayé entre deux images (de face : Reach ; à l'épaule : holdSide) ; joueur à l'arrêt
-- (Features.ChaseStopCatch) : retenu dès que sa capture est jouée (ChaseIntercept.Committed), avant le contact, quand
-- rien ne les sépare (clearTo).
local function checkContact(x: number, z: number, y: number, mine: BasePart, entry: Entry?, intercepting: boolean?)
	local now = os.clock()
	local at = mine.Position
	local offset = Vector3.new(at.X - x, 0, at.Z - z)
	local before: Vector3? = nil
	if entry then
		before = entry.before
		entry.before = offset
	end
	if hold == nil or now < holdUntil or now < holdAgainAt then
		return
	end
	local reach = number(hold.Reach, 0)
	if math.abs(y - at.Y) > number(display.HeightMax, math.huge) then
		return
	end
	local seconds = number(hold.Seconds, 0)
	local touch = offset.X ^ 2 + offset.Z ^ 2 <= reach * reach
	if not touch and entry and ChaseIntercept ~= nil then
		if intercepting and before then
			-- À l'épaule, hors du cercle : seulement si rien ne les sépare (le serveur n'attrape pas à travers un rayon).
			touch = ChaseIntercept.Touch(before, offset, reach, holdSide(entry)) == true and clearTo(x, z, at)
		end
		local since = stillSince
		if not touch and since ~= nil and entry.toward and ChaseIntercept.StopOn() == true then
			local okPing, ping = pcall(function(): number
				return localPlayer:GetNetworkPing()
			end)
			local oneWay = if okPing and type(ping) == "number" then ping else 0
			if ChaseIntercept.Committed(now - since, offset.Magnitude, serverReach, entry.closing, oneWay) == true and clearTo(x, z, at) then
				touch = true
				seconds = math.max(seconds, ChaseIntercept.Lag(oneWay) + 0.2) -- jusqu'à l'arrivée de la capture
			end
		end
	end
	if not touch then
		return
	end
	beginHold(now, seconds)
end

-- Cantin 07/12 soir (Shared/ChaseClose) : part libre d'un segment à plat, à la hauteur `y` et COMMIT_KNEE studs plus bas
-- (rayons, meubles bas) ; nil : libre. Les deux mêmes rayons que le serveur (Guard/Close).
local function flatBlock(from: Vector3, to: Vector3, y: number): number?
	local free: number? = nil
	for _, drop in { 0, COMMIT_KNEE } do
		local share = sideBlock(Vector3.new(from.X, y - drop, from.Z), Vector3.new(to.X, y - drop, to.Z))
		if share ~= nil then
			free = if free == nil then share else math.min(free, share)
		end
	end
	return free
end

-- Cantin 07/12 soir (Features.ChaseCloseIntercept) : un pas du fantôme de ce vigile : le calcul de Shared/ChaseClose.Step,
-- celui que le serveur rejoue pour la place qu'il juge (Guard/Close), avec la position et la course du joueur telles
-- qu'elles sont ici et la place répliquée du vrai vigile. Rend l'écart à ajouter à la vraie place (studs) et si le
-- fantôme est engagé. Coupé, hors poursuite V3 ou module absent : 0 (l'écart en cours fond d'abord).
-- Cantin 11/12 (Features.ChaseCatchHoldFix, `easing` : après une capture) : pendant le maintien, le fantôme vise la place
-- du joueur au moment de la capture (entry.caughtPlace), plus sa place actuelle (projeté en ragdoll) ; l'écart qui fond
-- ne va jamais plus vite que Close.CatchReturnSpeed.
local function stepClose(entry: Entry, real: Vector3, mine: BasePart?, dt: number, chasing: boolean, easing: boolean): (number, number, boolean)
	local on = ChaseClose ~= nil and ChaseClose.On() == true
	local state = entry.close
	if state == nil then
		if not (on and chasing and mine ~= nil) then
			return 0, 0, false
		end
		state = ChaseClose.New()
		entry.close = state
	end
	local cfg = ChaseClose.Config()
	local now = os.clock()
	local ghost: Vector3
	local engaged: boolean
	local held = false
	if mine then
		local at = mine.Position
		local course, walk = localCourse(mine)
		local published: any = entry.model:GetAttribute(CLOSE_SPEED_ATTRIBUTE)
		local speed: number
		local runs = type(published) == "number" and published > 0 -- le serveur joue ce fantôme (poursuite avec objet)
		if runs then
			speed = published :: number
		else
			local guardHumanoid = entry.model:FindFirstChildOfClass("Humanoid")
			speed = math.max(if guardHumanoid then guardHumanoid.WalkSpeed else 0, walk)
		end
		entry.closeSpeed = speed
		local pursued = on and chasing and runs
		-- Ce joueur vient d'être attrapé : immobilisé par le serveur (sa marche à 0), ou poursuite finie pendant que sa marche
		-- est retenue au contact (la fin de la poursuite peut arriver une image avant sa marche à 0). Le fantôme finit sa
		-- charge et reste au contact Close.HoldSeconds s au plus ; le vrai vigile le rejoint (Guard/Close.Settle), l'image ne
		-- repart pas vers lui.
		local caught = caughtNow(chasing, now)
		if caught then
			if entry.caughtAt == nil then
				entry.caughtAt = now
				entry.caughtPlace = at -- Cantin 11/12 : où il était quand la capture est arrivée chez lui
			end
		else
			entry.caughtAt = nil
			entry.caughtPlace = nil
		end
		local caughtAt = entry.caughtAt
		held = caughtAt ~= nil and now - caughtAt <= number(cfg.HoldSeconds, 0)
		-- Cantin 11/12 (ChaseCatchHoldFix) : fantôme tenu = il finit sa charge sur la place de la capture, figée.
		local fixed = held and entry.caughtPlace ~= nil and catchFixOn()
		local target = if fixed then entry.caughtPlace :: Vector3 else at
		-- Dès la capture (pas une ou deux images plus tard, à la fin de ChaseLaw) : le fantôme engagé lâche la poursuite et
		-- passe au maintien ; sinon le joueur qui s'envole sort du cercle qui le retenait au contact, et le plafond OffsetMin le
		-- ramenait d'un coup vers le vrai vigile.
		if fixed then
			pursued = false
		end
		-- Rien entre la vraie place du vigile et ce joueur, au même étage (rayons seulement quand il est à portée).
		local clear = pursued
			and math.abs(real.Y - at.Y) <= number(display.HeightMax, math.huge)
			and ChaseClose.Worth(state, cfg, at, real, walk) == true
			and flatBlock(real, at, at.Y) == nil
		ghost, engaged = ChaseClose.Step(state, cfg, now, dt, {
			thief = target,
			velocity = course,
			walk = walk,
			anchor = real,
			speed = speed,
			chasing = pursued,
			clear = clear,
			block = function(from: Vector3, to: Vector3): number?
				return flatBlock(from, to, at.Y)
			end,
			hold = held,
			returnMax = if easing then catchReturnSpeed() else nil,
		})
	else
		-- Plus de personnage : l'écart fond.
		ghost, engaged = ChaseClose.Step(state, cfg, now, dt, { thief = real, velocity = Vector3.zero, walk = 0, anchor = real, speed = 0, chasing = false, clear = false,
			returnMax = if easing then catchReturnSpeed() else nil })
	end
	local ox, oz = ghost.X - real.X, ghost.Z - real.Z
	if not engaged and ox == 0 and oz == 0 and not (on and chasing) then
		entry.close = nil -- plus de poursuite, écart fondu : plus rien à calculer
	end
	-- L'image est le fantôme tant qu'il est engagé, ou tenu au contact pendant la capture.
	return ox, oz, engaged or state.holding == true
end

-- Cantin 07/12 soir (Features.ChaseCloseIntercept) : fantôme engagé à la place (x, z, hauteur y) : touche-t-il ce joueur ?
-- La forme du serveur (Guard/Close : cercle de la portée de contact, et au croisement le corps du vigile, portée d'épaule
-- mesurée), HoldSlack studs plus large, sans rien entre eux : sa marche est retenue jusqu'à l'arrivée de la capture.
-- Joueur à l'arrêt : retenu dès que sa capture est jouée (Shared/ChaseClose.Committed), avant le contact.
local function checkCloseContact(entry: Entry, x: number, z: number, y: number, mine: BasePart)
	local now = os.clock()
	local at = mine.Position
	local offset = Vector3.new(at.X - x, 0, at.Z - z)
	local before = entry.before
	entry.before = offset
	if hold == nil or now < holdUntil or now < holdAgainAt then
		return
	end
	if math.abs(y - at.Y) > number(display.HeightMax, math.huge) then
		return
	end
	local cfg = ChaseClose.Config()
	local slack = number(cfg.HoldSlack, 0)
	local front = serverReach + slack
	local touch = offset.X ^ 2 + offset.Z ^ 2 <= front * front
	if not touch and before then
		local half = entry.half
		if half == nil then
			half = ChaseClose.HalfWidth(entry.model)
			entry.half = half
		end
		touch = ChaseClose.Touch(before, offset, front, ChaseClose.SideReach(half :: number, serverReach) + slack) == true
	end
	local okPing, ping = pcall(function(): number
		return localPlayer:GetNetworkPing()
	end)
	local oneWay = if okPing and type(ping) == "number" then ping else 0
	local lag: number = ChaseClose.Lag(oneWay)
	local since = stillSince
	if not touch and since ~= nil then
		local lead = math.max(lag - number(displaySeconds, 0), 0)
		local eta: number = ChaseClose.Eta(entry.close, cfg, at, serverReach, entry.closeSpeed)
		touch = ChaseClose.Committed(cfg, now - since, eta, lead) == true
	end
	if not touch or not clearTo(x, z, at) then
		return
	end
	beginHold(now, math.max(number(hold.Seconds, 0), lag + 0.2)) -- jusqu'à l'arrivée de la capture
end

-- Cantin 08/12 (Features.ChaseFaceThief : « il faut juste qu'il me regarde tout le temps ») : avant du corps affiché pendant
-- la poursuite de ce joueur : tourné vers lui depuis la place affichée (lacet seulement), d'au plus Close.TurnRate degrés
-- par seconde depuis l'avant affiché à l'image d'avant (sinon l'avant du vrai vigile). Rend le CFrame du corps affiché ;
-- la place n'est jamais touchée. `closeState` : le fantôme engagé (relevé [VigieRegard] seulement).
local function faceThief(entry: Entry, frame: CFrame, place: Vector3, px: number, pz: number, dt: number, closeState: any?): CFrame
	local look = frame.LookVector
	local fx, fz = entry.faceX or look.X, entry.faceZ or look.Z
	local wx, wz = px - place.X, pz - place.Z
	local wanted = math.sqrt(wx * wx + wz * wz)
	local facing = math.sqrt(fx * fx + fz * fz)
	if wanted > 0.1 and facing > 1e-3 then
		wx, wz, fx, fz = wx / wanted, wz / wanted, fx / facing, fz / facing
		local angle = math.atan2(fx * wz - fz * wx, fx * wx + fz * wz)
		local rate = if ChaseClose ~= nil then number(ChaseClose.Config().TurnRate, FACE_TURN_RATE) else FACE_TURN_RATE
		local most = math.rad(rate) * math.max(dt, 0)
		local turn = math.clamp(angle, -most, most)
		local cos, sin = math.cos(turn), math.sin(turn)
		fx, fz = fx * cos - fz * sin, fx * sin + fz * cos
		if IS_STUDIO then
			-- Relevé temporaire [VigieRegard] (Studio seulement) : ce que le corps aurait regardé sans le correctif (la course du
			-- fantôme vers son point d'interception, sinon l'avant du vrai vigile, qui court vers le point visé), quand c'est à
			-- plus de FACE_LOG_ANGLE degrés de ce joueur ; une ligne par FACE_LOG_EVERY s au plus.
			local ox, oz, source = look.X, look.Z, "avant du vrai vigile"
			if closeState ~= nil and closeState.vx * closeState.vx + closeState.vz * closeState.vz >= 4 then
				ox, oz, source = closeState.vx, closeState.vz, "course du fantôme vers le point d'interception"
			end
			local old = math.sqrt(ox * ox + oz * oz)
			if old > 1e-3 then
				local before = math.deg(math.acos(math.clamp((ox * wx + oz * wz) / old, -1, 1)))
				local now = os.clock()
				if before > FACE_LOG_ANGLE and (entry.faceLogAt == nil or now - (entry.faceLogAt :: number) >= FACE_LOG_EVERY) then
					entry.faceLogAt = now
					local after = math.deg(math.acos(math.clamp(fx * wx + fz * wz, -1, 1)))
					print(string.format("[VigieRegard] %s : sans le correctif, son corps regarderait à %.0f° de toi (%s) ; affiché à %.0f° (tourne vers toi à %.0f°/s), à %.1f studs",
						entry.model.Name, before, source, after, rate, wanted))
				end
			end
		end
	end
	entry.faceX, entry.faceZ = fx, fz
	if fx * fx + fz * fz > 1e-6 then
		return CFrame.lookAt(place, place + Vector3.new(fx, 0, fz))
	end
	return frame.Rotation + place
end

-- Relevé temporaire [VigieTP] (Cantin 11/12, à retirer après la preuve) : allumé par l'attribut VigieTPLog = true de
-- Workspace. À la capture (ou à la fin de la poursuite) de ce joueur par ce vigile : une ligne par image pendant
-- TP_LOG_SECONDS s, puis un bilan. `place` : la place de ce joueur à ce moment.
local function startTpLog(model: Model, place: Vector3)
	if tpLogs[model] ~= nil or Workspace:GetAttribute(TP_LOG_ATTRIBUTE) ~= true then
		return
	end
	tpLogs[model] = { since = os.clock(), place = place, maxStep = 0, maxGap = 0, maxFromPlace = 0, jumps = 0 }
	print(string.format("[VigieTP] %s : capture (ou fin de poursuite) chez toi, toi à (%.1f, %.1f) ; correctif ChaseCatchHoldFix %s",
		model.Name, place.X, place.Z, if catchFixOn() then "ALLUMÉ" else "coupé"))
end

local function stepTpLog(model: Model, log: TpLog, mine: BasePart?)
	local t = os.clock() - log.since
	local root = model:FindFirstChild("HumanoidRootPart")
	if t > TP_LOG_SECONDS or model.Parent == nil or root == nil or not root:IsA("BasePart") then
		tpLogs[model] = nil
		print(string.format("[VigieTP] %s : BILAN sur %.1f s : écart image − vrai vigile au plus %.1f studs ; il a bougé au plus de %.2f studs en une image (%d SAUT de plus de %d studs) ; image au plus à %.1f studs du point de capture",
			model.Name, math.min(t, TP_LOG_SECONDS), log.maxGap, log.maxStep, log.jumps, TP_JUMP, log.maxFromPlace))
		return
	end
	local entry = entries[model]
	local offset = if entry then entry.offset else Vector3.zero
	local real = (root :: BasePart).Position
	local shown = real + offset
	local gap = math.sqrt(offset.X * offset.X + offset.Z * offset.Z)
	local last = log.lastOffset
	local moved = if last then math.sqrt((offset.X - last.X) ^ 2 + (offset.Z - last.Z) ^ 2) else 0
	log.lastOffset = offset
	local fromPlace = math.sqrt((shown.X - log.place.X) ^ 2 + (shown.Z - log.place.Z) ^ 2)
	local toMe = if mine then math.sqrt((shown.X - mine.Position.X) ^ 2 + (shown.Z - mine.Position.Z) ^ 2) else 0
	log.maxGap = math.max(log.maxGap, gap)
	log.maxStep = math.max(log.maxStep, moved)
	log.maxFromPlace = math.max(log.maxFromPlace, fromPlace)
	if moved > TP_JUMP then
		log.jumps += 1
	end
	local close = if entry then entry.close else nil
	print(string.format("[VigieTP] %s t=%.2f s | écart image − vrai vigile %.1f studs (a bougé de %.2f)%s | image à %.1f studs du point de capture, %.1f de toi | fantôme tenu=%s",
		model.Name, t, gap, moved, if moved > TP_JUMP then " << SAUT" else "", fromPlace, toMe,
		if close ~= nil and close.holding == true then "oui" else "non"))
end

-- Cantin 11/12 (Features.ChaseCatchHoldFix) : fin de ChaseFaceThief ou du fantôme : l'avant affiché (entry.faceX/Z) revient
-- vers (wx, wz) (l'avant du vrai vigile) d'au plus Close.TurnRate degrés par seconde, au lieu d'y sauter. Rend le CFrame du
-- corps affiché à `place` et si l'avant est rejoint.
local function settleFace(entry: Entry, place: Vector3, wx: number, wz: number, dt: number): (CFrame, boolean)
	local fx, fz = entry.faceX or wx, entry.faceZ or wz
	local wanted = math.sqrt(wx * wx + wz * wz)
	local facing = math.sqrt(fx * fx + fz * fz)
	local aligned = true
	if wanted > 1e-3 and facing > 1e-3 then
		wx, wz, fx, fz = wx / wanted, wz / wanted, fx / facing, fz / facing
		local angle = math.atan2(fx * wz - fz * wx, fx * wx + fz * wz)
		local rate = if ChaseClose ~= nil then number(ChaseClose.Config().TurnRate, FACE_TURN_RATE) else FACE_TURN_RATE
		local most = math.rad(rate) * math.max(dt, 0)
		if math.abs(angle) <= most then
			fx, fz = wx, wz
		else
			aligned = false
			local turn = if angle > 0 then most else -most
			local cos, sin = math.cos(turn), math.sin(turn)
			fx, fz = fx * cos - fz * sin, fx * sin + fz * cos
		end
	end
	entry.faceX, entry.faceZ = fx, fz
	if fx * fx + fz * fz > 1e-6 then
		return CFrame.lookAt(place, place + Vector3.new(fx, 0, fz)), aligned
	end
	return CFrame.new(place), true
end

local function stepEntry(entry: Entry, dt: number, mine: BasePart?): boolean
	local root = entry.root
	local real = root.Position
	local constrained = false
	local px, pz = real.X, real.Z
	if mine then
		local at = mine.Position
		px, pz = at.X, at.Z
		-- Écart en cours : la règle tient jusqu'au retour. Sinon : même étage et assez près seulement.
		if entry.applied then
			constrained = true
		else
			local dx, dz = real.X - px, real.Z - pz
			local range = number(display.ActiveRange, math.huge)
			constrained = math.abs(real.Y - at.Y) <= number(display.HeightMax, math.huge) and dx * dx + dz * dz <= range * range
		end
	end
	local contact = hold ~= nil and not entry.releasing and entry.model:GetAttribute(LAW_ATTRIBUTE) == true
	-- Cantin 11/12 (Features.ChaseCatchHoldFix ; relevé [VigieTP]) : la capture arrive chez ce joueur ; après elle, l'image
	-- rejoint le vrai vigile à vitesse de course (`easing`) jusqu'à l'écart nul, ou jusqu'à une nouvelle poursuite.
	local lawOn = not entry.releasing and entry.model:GetAttribute(LAW_ATTRIBUTE) == true
	local caught = mine ~= nil and caughtNow(lawOn, os.clock())
	if caught and not entry.wasCaught then
		entry.catchEase = true
		startTpLog(entry.model, if mine then mine.Position else real)
	elseif lawOn and not caught then
		entry.catchEase = nil
	end
	entry.wasCaught = caught
	local easing = entry.catchEase == true and catchFixOn()
	-- Le HumanoidRootPart doit porter l'assemblage (sinon décaler son lien le déplacerait, lui, au lieu du corps), et le
	-- corps en faire partie (a450 : une AnimationConstraint non cinématique laisse le corps dans son propre assemblage,
	-- que la réplication replace). Sinon, ou sans aucun lien : image non freinée ; la retenue au contact (a443) reste,
	-- sur la vraie place du vigile (sans elle, le joueur qui fait demi-tour traverse le vigile avant la capture).
	local reason: string? = nil
	if #entry.joints == 0 then
		reason = "aucun lien (Motor6D, Weld ou AnimationConstraint) entre son HumanoidRootPart et son corps"
	elseif root.AssemblyRootPart ~= root then
		reason = "son HumanoidRootPart ne porte pas l'assemblage"
	else
		for _, item in entry.joints do
			if item.body.AssemblyRootPart ~= root then
				reason = `{item.instance.ClassName} {item.instance.Name} : {item.body.Name} n'est pas dans l'assemblage de son HumanoidRootPart`
				break
			end
		end
	end
	if reason then
		note(`root:{entry.model.Name}`, `{entry.model.Name} : {reason}, image non freinée`)
		GuardView.Reset(entry.state)
		restore(entry)
		entry.lastGap, entry.lastPlace = nil, nil -- Cantin 07/12 : plus d'image suivie (GetGap : nil)
		entry.image = nil
		if contact and mine then
			checkContact(real.X, real.Z, real.Y, mine)
		end
		return true
	end
	-- Cantin 07/12 (Features.ChaseIntercept) : quand ce joueur revient vers son vigile, la place donnée à l'image freinée
	-- fait un pas de côté vers sa course (stepIntercept) ; les règles de l'image restent (jamais dans le joueur ; devant
	-- lui tant que le vrai vigile l'a dépassé). Hors interception : 0, rien ne change.
	-- Cantin 07/12 soir (Features.ChaseCloseIntercept) : le fantôme de la poursuite d'interception à courte distance
	-- (stepClose) remplace ce pas de côté quand il est allumé (ou tant que son écart n'a pas fondu). Engagé (`ghosted`),
	-- l'image est le fantôme : les règles « derrière le joueur » de Shared/GuardView ne s'appliquent plus (il passe sur le
	-- côté, puis devant lui) ; lui-même n'entre jamais dans le joueur ni à travers un mur.
	local sx, sz, intercepting = 0, 0, false
	local ghosted = false
	-- Le serveur ne publie la vitesse du duel (ChaseCloseSpeed) que quand il joue ce fantôme : poursuite d'un voleur qui
	-- porte un objet (Guard/Close) ; sans elle (intrus sans objet), le pas de côté d'avant, comme le serveur.
	local published = entry.model:GetAttribute(CLOSE_SPEED_ATTRIBUTE)
	local closeRun = type(published) == "number" and published > 0
	if ChaseClose ~= nil and (entry.close ~= nil or (closeRun and ChaseClose.On() == true)) then
		local chasing = not entry.releasing and entry.model:GetAttribute(LAW_ATTRIBUTE) == true
		sx, sz, ghosted = stepClose(entry, real, mine, dt, chasing, easing)
	else
		sx, sz, intercepting = stepIntercept(entry, real, mine, dt, contact)
	end
	-- Cantin 11/12 (ChaseCatchHoldFix) : après une capture, l'image freinée ne suit plus le joueur projeté (règles 3 et 4 de
	-- Shared/GuardView) ; son écart fond à vitesse constante (catchDisplay).
	local x, z = GuardView.Step(entry.state, if easing then catchDisplay() else display, real.X + sx, real.Z + sz, px, pz, dt,
		constrained and not ghosted and not easing)
	entry.image = Vector3.new(x, real.Y, z)
	if mine and ChaseIntercept ~= nil then
		-- Vitesse à laquelle l'image approche du joueur, et si elle vient vers lui (joueur à l'arrêt : checkContact).
		local gap = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2)
		local place = Vector3.new(x, 0, z)
		local lastGap, lastPlace = entry.lastGap, entry.lastPlace
		if lastGap ~= nil and lastPlace ~= nil and dt > 1e-4 then
			local rate = math.max((lastGap - gap) / dt, 0)
			entry.closing = entry.closing * 0.5 + rate * 0.5
			entry.toward = rate > 1 and rate >= 0.7 * (place - lastPlace).Magnitude / dt
		end
		entry.lastGap, entry.lastPlace = gap, place
	else
		entry.lastGap, entry.lastPlace = nil, nil
	end
	if contact and mine and ghosted then
		checkCloseContact(entry, x, z, real.Y, mine) -- Cantin 07/12 soir : forme du serveur sur le fantôme
	elseif contact and mine then
		checkContact(x, z, real.Y, mine, entry, intercepting) -- a443 (Chase.V3.ContactHold)
	else
		entry.before = nil
	end
	local ox, oz = GuardView.Offset(entry.state)
	ox, oz = ox + sx, oz + sz -- écart de l'image à la vraie place : freinage + pas de côté (ou fantôme)
	-- Cantin 08/12 (Features.ChaseFaceThief) : pendant la poursuite V3 de ce joueur, le corps affiché le regarde toujours
	-- (lacet seulement, Close.TurnRate degrés par seconde au plus), même sans écart : seule l'orientation change, la place
	-- affichée reste celle d'avant au bit près. Coupé : l'orientation d'avant, exactement.
	local faceOn = mine ~= nil and not entry.releasing and LiveFeatures ~= nil and LiveFeatures.On(FACE_SWITCH) == true
		and entry.model:GetAttribute(LAW_ATTRIBUTE) == true
	-- Cantin 11/12 (ChaseCatchHoldFix) : corps encore tourné (ChaseFaceThief ou fantôme fini) : il revient à l'avant du vrai
	-- vigile à Close.TurnRate (settleFace) au lieu d'y sauter.
	local settling = not ghosted and not faceOn and entry.faceX ~= nil and catchFixOn()
	if not ghosted and not faceOn and not settling then
		entry.faceX, entry.faceZ = nil, nil
	end
	if easing and ox == 0 and oz == 0 and not caught and not settling then
		entry.catchEase = nil -- rejoint : fin de la rejointe d'après capture
	end
	if ox == 0 and oz == 0 and not faceOn and not settling then
		restore(entry)
		return true
	end
	-- Corps affiché à la place freinée ; tourné vers le joueur à mesure que l'écart grandit.
	local frame = root.CFrame
	local place = Vector3.new(x, real.Y, z)
	local shown = frame.Rotation + place
	local blend = number(display.FaceBlend, 0)
	local closeState = entry.close
	if faceOn then
		shown = faceThief(entry, frame, place, px, pz, dt, if ghosted then closeState else nil)
	elseif ghosted and closeState ~= nil then
		-- Cantin 07/12 soir : fantôme engagé : le corps regarde où il court (vers le joueur quand il ne court presque plus),
		-- et tourne d'au plus Close.TurnRate degrés par seconde depuis l'avant du vrai vigile.
		local look = frame.LookVector
		local fx, fz = entry.faceX or look.X, entry.faceZ or look.Z
		local wx, wz = closeState.vx, closeState.vz
		if wx * wx + wz * wz < 4 then
			wx, wz = px - x, pz - z
		end
		local wanted = math.sqrt(wx * wx + wz * wz)
		local facing = math.sqrt(fx * fx + fz * fz)
		if wanted > 1e-3 and facing > 1e-3 then
			wx, wz, fx, fz = wx / wanted, wz / wanted, fx / facing, fz / facing
			local angle = math.atan2(fx * wz - fz * wx, fx * wx + fz * wz)
			local most = math.rad(number(ChaseClose.Config().TurnRate, 360)) * math.max(dt, 0)
			local turn = math.clamp(angle, -most, most)
			local cos, sin = math.cos(turn), math.sin(turn)
			fx, fz = fx * cos - fz * sin, fx * sin + fz * cos
		end
		entry.faceX, entry.faceZ = fx, fz
		if fx * fx + fz * fz > 1e-6 then
			shown = CFrame.lookAt(place, place + Vector3.new(fx, 0, fz))
		end
	elseif settling then
		local look = frame.LookVector
		local aligned: boolean
		shown, aligned = settleFace(entry, place, look.X, look.Z, dt)
		if aligned and ox == 0 and oz == 0 then
			-- Avant rejoint, aucun écart : les liens d'origine (même orientation, même place).
			entry.faceX, entry.faceZ = nil, nil
			restore(entry)
			return true
		end
	elseif mine and (px - x) ^ 2 + (pz - z) ^ 2 > 0.01 then
		local gap = math.sqrt(ox * ox + oz * oz)
		local weight = if blend > 0 then math.min(gap / blend, 1) else 1
		shown = shown:Lerp(CFrame.lookAt(place, Vector3.new(px, real.Y, pz)), weight)
	end
	local shift = frame:ToObjectSpace(shown)
	for _, item in entry.joints do
		write(item, shift * item.original)
	end
	if ox == 0 and oz == 0 then
		-- Cantin 08/12 (ChaseFaceThief) : sans écart, seul le corps tourne ; la place est la vraie (comme après restore).
		entry.applied = false
		entry.turned = true
		entry.offset = Vector3.zero
		return true
	end
	entry.applied = true
	entry.offset = Vector3.new(ox, 0, oz)
	return true
end

local function step(dt: number)
	local mine = localRoot()
	if ChaseIntercept ~= nil then
		-- Cantin 07/12 (Features.ChaseStopCatch) : depuis quand ce joueur est à l'arrêt (vitesse à plat sous StillSpeed).
		local still = false
		if mine then
			local velocity = mine.AssemblyLinearVelocity
			still = velocity.X * velocity.X + velocity.Z * velocity.Z < stillSpeed * stillSpeed
		end
		if not still then
			stillSince = nil
		elseif stillSince == nil then
			stillSince = os.clock()
		end
	end
	for model, entry in entries do
		if model.Parent == nil or entry.root.Parent == nil then
			forget(model)
			continue
		end
		local ok, err = pcall(stepEntry, entry, dt, mine)
		if not ok then
			note("step", `image du vigile non freinée ({err})`)
			forget(model)
		elseif entry.releasing and not entry.applied and not (entry.turned and catchFixOn()) then
			-- (Cantin 11/12, ChaseCatchHoldFix : corps encore tourné, il revient d'abord à l'avant du vrai vigile.)
			forget(model)
		end
	end
	for model, log in tpLogs do
		pcall(stepTpLog, model, log, mine) -- Cantin 11/12 : relevé [VigieTP]
	end
	if next(entries) == nil and next(tpLogs) == nil and stepConnection then
		stepConnection:Disconnect()
		stepConnection = nil
	end
end

local function follow(model: Model)
	local entry = entries[model]
	if entry then
		entry.releasing = false
		return
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return
	end
	-- a450 : sans aucun lien, le vigile est suivi quand même (stepEntry : avertissement, retenue au contact seule).
	local joints = jointsOf(model, root :: BasePart)
	entries[model] = {
		model = model,
		root = root :: BasePart,
		joints = joints,
		state = GuardView.new(),
		releasing = false,
		applied = false,
		offset = Vector3.zero,
		side = 0,
		closing = 0,
		toward = false,
		closeSpeed = 0,
	}
	if stepConnection == nil then
		stillSince = nil -- Cantin 07/12 : le suivi reprend, l'arrêt du joueur se compte à partir de maintenant
		stepConnection = RunService.RenderStepped:Connect(step)
	end
end

-- Cible perdue (capture, abandon) : oubli tout de suite sans écart, sinon dès que l'image a rejoint la vraie place.
local function release(model: Model)
	local entry = entries[model]
	if entry == nil then
		return
	end
	local mine = localRoot()
	startTpLog(model, if mine then mine.Position else entry.root.Position) -- Cantin 11/12 : relevé [VigieTP]
	-- Cantin 11/12 (ChaseCatchHoldFix) : corps encore tourné vers le joueur (ChaseFaceThief) : il revient d'abord à l'avant du
	-- vrai vigile (settleFace), sans saut.
	if not entry.applied and not (entry.turned and catchFixOn()) then
		forget(model)
		return
	end
	entry.releasing = true
end

local function refresh(model: Model)
	if model.Parent ~= nil and model:GetAttribute(TARGET_ATTRIBUTE) == localPlayer.UserId and ChaseV3.Enabled() then
		follow(model)
	else
		release(model)
	end
end

local function watch(child: Instance)
	if not child:IsA("Model") or watched[child :: Model] ~= nil then
		return
	end
	local model = child :: Model
	watched[model] = {
		model:GetAttributeChangedSignal(TARGET_ATTRIBUTE):Connect(function()
			refresh(model)
		end),
	}
	refresh(model)
end

local function unwatch(child: Instance)
	if not child:IsA("Model") then
		return
	end
	local model = child :: Model
	local connections = watched[model]
	if connections then
		watched[model] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
	forget(model)
end

local function watchFolder(folder: Instance)
	folder.ChildAdded:Connect(watch)
	folder.ChildRemoved:Connect(unwatch)
	for _, child in folder:GetChildren() do
		watch(child)
	end
end

function GuardViewController.GetOffset(model: Model?): Vector3
	local entry = if model then entries[model] else nil
	return if entry then entry.offset else Vector3.zero
end

function GuardViewController.IsHeld(): boolean
	return holdBound and os.clock() < holdUntil
end

-- Cantin 07/12 (relevé [ChaseLogClient], ChaseLogController) : interception en cours pour ce vigile chez ce joueur, et
-- pas de côté de son image (studs).
function GuardViewController.GetIntercept(model: Model?): (boolean, number)
	local entry = if model then entries[model] else nil
	local state = if entry then entry.intercept else nil
	return state ~= nil and state.active == true, if entry then entry.side else 0
end

-- Cantin 07/12 (relevé [ChaseLogClient]) : distance à plat entre ce joueur et l'image de ce vigile, telle qu'elle a été
-- calculée au dernier pas de l'image (les deux places lues au même instant) ; nil si elle n'est pas suivie.
function GuardViewController.GetGap(model: Model?): number?
	local entry = if model then entries[model] else nil
	return if entry then entry.lastGap else nil
end

-- Cantin 07/12 soir (Features.ChaseCloseIntercept ; relevé [ChaseLogClient], bancs) : fantôme engagé pour ce vigile chez
-- ce joueur, et écart de son image à la vraie place (studs).
function GuardViewController.GetClose(model: Model?): (boolean, number)
	local entry = if model then entries[model] else nil
	local state = if entry then entry.close else nil
	return state ~= nil and state.engaged == true, if entry then entry.offset.Magnitude else 0
end

-- Place de l'image de ce vigile au dernier pas (nil si elle n'est pas suivie).
function GuardViewController.GetImage(model: Model?): Vector3?
	local entry = if model then entries[model] else nil
	return if entry then entry.image else nil
end

function GuardViewController.Start()
	local chase = require(Shared:WaitForChild("Config"):WaitForChild("Chase") :: ModuleScript) :: any
	local view = chase.ClientView
	local cfg = if type(view) == "table" then view.Display else nil
	if type(view) ~= "table" or view.Enabled ~= true or type(cfg) ~= "table" or cfg.Enabled ~= true then
		return -- interrupteur coupé : l'état d'a420, rien n'est branché
	end
	display = cfg
	local v3 = chase.V3
	local contact = if type(v3) == "table" then v3.ContactHold else nil
	hold = if type(contact) == "table" and contact.Enabled == true then contact else nil -- a443
	-- Cantin 07/12 (Shared/ChaseIntercept) : portée de contact du serveur (ContactReach, sinon Balance.Guard.CatchDistance)
	-- et seuil du joueur « à l'arrêt ».
	local balanceModule = Shared:WaitForChild("Config"):FindFirstChild("Balance")
	local okBalance: boolean, balance: any = false, nil
	if balanceModule then
		okBalance, balance = pcall(require, balanceModule :: any)
	end
	local catchDistance: any = if okBalance and type(balance) == "table" and type(balance.Guard) == "table" then balance.Guard.CatchDistance else nil
	serverReach = number(view.ContactReach, number(catchDistance, 4))
	stillSpeed = number(view.StillSpeed, 0)
	displaySeconds = number(view.DisplaySeconds, 0)
	local ok, err = pcall(function(): boolean
		local folder = Workspace:FindFirstChild(ACTIVE_FOLDER)
		if folder then
			watchFolder(folder)
			return true
		end
		local connection: RBXScriptConnection? = nil
		connection = Workspace.ChildAdded:Connect(function(child: Instance)
			if child.Name == ACTIVE_FOLDER then
				if connection then
					connection:Disconnect()
					connection = nil
				end
				watchFolder(child)
			end
		end)
		return true
	end)
	if not ok then
		note("start", `suivi des vigiles impossible, image non freinée ({err})`)
	end
end

return GuardViewController
