--!strict
-- GearService (Cantin, 21/12 : équipements « à la Brainrot » ; Features.Gear / GearDev ; valeurs et textes : Config/Gear).
-- Coupé : Init et Start ne font rien (aucun outil, attribut, écouteur ni boucle ; les deux remotes n'ont pas d'écouteur).
--
-- Le client ne donne qu'un Id. Le serveur décide de tout :
--   BuyGear(gearId)   allumé, hors tuto, Id connu, pas déjà possédé, assez d'argent (DataService.SpendCash) ; l'Id s'ajoute au
--                     champ facultatif Gear du profil (gardé à la renaissance ; un Id inconnu, d'une version plus récente, y reste)
--                     et l'outil est donné tout de suite ; dépense envoyée à la télémétrie (genre Tool, SKU = Id) ;
--   UseGear(gearId)   possédé, rechargé, vivant, hors tuto, ni étourdi, ni au sol, ni projeté, ni immobilisé, ni en ouverture
--                     de colis, déplacement validé par l'anti-triche ; équipement tenu en main (Hand) : le bon outil en main et
--                     rien de porté. Un usage réussi lance Cooldown, un coup dans le vide MissCooldown.
--
-- Cibles : la plus proche de celles que la batte accepterait (BatService._Gear.Candidate : zone safe, ouverture d'un colis, au
-- sol, attrapée, défense de sa boutique…), à la portée et dans l'angle de l'équipement, sans mur entre eux ; en plus, jamais
-- un débutant protégé ni un joueur en tuto, ni personne en zone safe (Cantin 22/12), quel que soit le cas. Main qui gifle et taser : l'effet entier de la batte
-- (BatService._Gear.Apply, puis ses écouteurs OnHit) : l'objet tombe ou revient comme sur un coup de batte, rien de plus.
-- Piège, menottes et lasso : rien ne tombe ; permis sur un joueur que le vigile poursuit (Cantin 22/12). Après n'importe lequel des cinq, Gear.HoldImmunity s sans
-- qu'aucun des cinq puisse retoucher la cible. La batte, elle, ne donne ni ne lit cette immunité. Retenu (piège, menottes, lasso),
-- un joueur ne donne pas de coup de batte et ne ramasse rien au sol (BatService.IsHeld).
--
-- Attributs du Player : Config/Gear (OwnedAttribute, ReadyAttribute, EffectAttribute), pour l'affichage seulement.
-- Effets retirés à la réapparition et au départ. Les recharges restent : quitter et revenir sur ce serveur ne les efface pas.
--
-- API (serveur) : GearService.Buy(player, id) -> boolean ; GearService.Use(player, id) -> (boolean, string)  (raison, pour les
-- bancs et la sortie) ; GearService.Owns(player, id) -> boolean

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Bat = require(Shared.Config.Bat)
local CatchReach = require(Shared.CatchReach)
local Format = require(Shared.Format)
local CashShort = require(Shared.CashShort) -- Cantin 24/12 (Features.CashShortOffer)
local Gear = require(Shared.Config.Gear)
local HeldItem = require(Shared.Config.HeldItem)
local Net = require(Shared.Net.Net)

local AntiCheatService = require(script.Parent.AntiCheatService)
local BatService = require(script.Parent.BatService)
local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local GlassThrowService = require(script.Parent.GlassThrowService)
local GuardService = require(script.Parent.GuardService)
local InvisibleService = require(script.Parent.InvisibleService)
local NightCycleService = require(script.Parent.NightCycleService)
local StatsService = require(script.Parent.StatsService)
local TelemetryService = require(script.Parent.TelemetryService)
local TutorialService = require(script.Parent.TutorialService)

type GearDef = Gear.Gear
-- Un usage : true (Cooldown), ou false et la raison ; « miss » : MissCooldown.
type Handler = (player: Player, root: BasePart, humanoid: Humanoid, gear: GearDef) -> (boolean, string)

local SPEED_KEY = "GearSpeed" -- StatsService.SetSpeedModifier
local MISS = "miss"
local KNOCKBACK_NAME = "BatKnockback" -- BatService : recul de la batte, retiré quand la gifle projette déjà
local HOLD_KEY = "GearHold" -- StatsService.SetSpeedModifier
local TRAPS_FOLDER = "GearTraps" -- Workspace, posé au premier piège
local TRAP_SIZE = Vector3.new(3, 0.4, 3) -- bloc de repli, V0
local GROUND_RAY = 12 -- studs sous le HumanoidRootPart : au-delà, pas de piège en l'air
local HANDLE_SIZE = Vector3.new(0.8, 0.8, 1.6) -- bloc de repli, V0

local GearService = {}

local readyAt: { [number]: { [string]: number } } = {} -- [UserId], os.clock() ; gardé au départ, le temps des recharges
local speedTokens: { [Player]: number } = {}
-- Ressorts en cours (le saut d'avant est gardé par StatsService.SetJumpFactor).
type Jump = { Humanoid: Humanoid }
local JUMP_KEY = "GearSprings"
local jumps: { [Player]: Jump } = {}
-- Invisibilité lancée par l'équipement : sa fin (heure serveur), et celle du boost Robux qu'elle a prolongé.
type Cloak = { EndsAt: number?, Before: number? }
local cloaks: { [Player]: Cloak } = {}
local holdTokens: { [Player]: number } = {}
local holdImmuneUntil: { [Player]: number } = {} -- os.clock()
type Trap = { Model: Instance, Position: Vector3, ArmedAt: number, EndsAt: number }
local traps: { [Player]: Trap } = {} -- un par poseur
local lastSeen: { [Player]: Vector3 } = {} -- place au contrôle d'avant, tant qu'un piège est posé
local HANDLERS: { [string]: Handler } = {}

local function log(message: string)
	if RunService:IsStudio() then
		print(`[GearService] {message}`)
	end
end

local function notify(player: Player, message: string, kind: string)
	Net.Server.Notify:Fire(player, message, kind)
end

local function bodyOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if character == nil or not character:IsDescendantOf(Workspace) then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	return root :: BasePart, humanoid
end

-- Possession et outils ------------------------------------------------------------------------------

-- Les Id possédés et encore connus (champ du profil absent ou abîmé : aucun). nil : profil pas chargé.
local function ownedOf(player: Player): { string }?
	local data = DataService.Get(player)
	if data == nil then
		return nil
	end
	local out: { string } = {}
	local stored: any = data.Gear
	if type(stored) == "table" then
		for _, id in stored do
			if type(id) == "string" and Gear.ById[id] ~= nil and table.find(out, id) == nil then
				table.insert(out, id)
			end
		end
	end
	return out
end

function GearService.Owns(player: Player, id: string): boolean
	local owned = ownedOf(player)
	return owned ~= nil and table.find(owned, id) ~= nil
end

-- Le Tool d'un équipement tenu en main : modèle de Clément (Assets/Tools/<Model>, vidé de tout script), sinon un bloc gris.
local function buildTool(gear: GearDef): Tool
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Tools") else nil
	local asset = if folder then folder:FindFirstChild(gear.Model) else nil
	local tool = Instance.new("Tool")
	local handle: BasePart? = nil
	if asset ~= nil then
		for _, child in asset:Clone():GetChildren() do
			child.Parent = tool
		end
		for _, item in tool:GetDescendants() do
			if item:IsA("LuaSourceContainer") then
				item:Destroy()
			elseif item:IsA("BasePart") then
				local part = item :: BasePart
				part.Anchored = false
				part.CanCollide = false
				part.Massless = true
			end
		end
		local found = tool:FindFirstChild("Handle")
		handle = if found and found:IsA("BasePart") then found else nil
	end
	if handle == nil then
		local part = Instance.new("Part")
		part.Name = "Handle"
		part.Size = HANDLE_SIZE
		part.Color = gear.Color
		part.Material = Enum.Material.SmoothPlastic
		part.CanCollide = false
		part.Massless = true
		part.Parent = tool
	end
	tool.Name = gear.Model
	tool.ToolTip = gear.DisplayName
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute(Gear.ToolAttribute, gear.Id)
	return tool
end

local function holds(container: Instance?, id: string): boolean
	if container ~= nil then
		for _, child in container:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute(Gear.ToolAttribute) == id then
				return true
			end
		end
	end
	return false
end

-- Publie ce qu'il possède et lui donne les outils qui manquent (achat, profil chargé, nouveau Backpack).
local function sync(player: Player)
	local owned = ownedOf(player)
	if owned == nil or player.Parent ~= Players then
		return
	end
	player:SetAttribute(Gear.OwnedAttribute, table.concat(owned, ","))
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack == nil then
		return
	end
	for _, id in owned do
		local gear = Gear.ById[id]
		if gear.Hand and not holds(backpack, id) and not holds(player.Character, id) then
			buildTool(gear).Parent = backpack
		end
	end
end

function GearService.Buy(player: Player, id: string): boolean
	local gear = Gear.ById[id]
	local owned = ownedOf(player)
	if not Gear.On() or gear == nil or owned == nil or table.find(owned, id) ~= nil or TutorialService.IsActive(player) then
		return false
	end
	if not DataService.SpendCash(player, gear.Price) then
		notify(player, string.format(Gear.Messages.NotEnoughCash, Format.money(gear.Price), gear.DisplayName), "Warning")
		CashShort.Refuse(player, gear.Price, gear.DisplayName, nil, gear.Model)
		return false
	end
	local data: any = DataService.Get(player) -- chargé : SpendCash vient de réussir, sans yield
	if type(data.Gear) ~= "table" then
		data.Gear = {}
	end
	table.insert(data.Gear, id) -- ajouté à la liste telle quelle : les Id inconnus ici ne se perdent pas
	pcall(TelemetryService.LogEconomy, player, "Tool", gear.Price, id, { "Shop - Gear" })
	sync(player)
	notify(player, string.format(Gear.Messages.Bought, gear.DisplayName), "Info")
	log(`{player.Name} : {id} acheté {Format.money(gear.Price)}`)
	return true
end

-- Équipements sur soi ----------------------------------------------------------------------------------

local function clearSpeed(player: Player)
	speedTokens[player] = nil
	StatsService.SetSpeedModifier(player, SPEED_KEY, nil)
end

function HANDLERS.Speed(player: Player, _root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local payload = CarryService.GetPayload(player)
	if payload ~= nil then -- Cantin 22/12 : objet volé à un joueur ou à un magasin
		notify(player, Gear.Messages.NoSpeedStolen, "Warning")
		return false, "porte un objet volé"
	end
	local token = (speedTokens[player] or 0) + 1
	speedTokens[player] = token
	StatsService.SetSpeedModifier(player, SPEED_KEY, gear.Multiplier)
	task.delay(gear.Duration, function()
		if speedTokens[player] == token then
			clearSpeed(player)
		end
	end)
	return true, "vitesse"
end

local function clearJump(player: Player)
	local jump = jumps[player]
	if jump ~= nil then
		jumps[player] = nil
		StatsService.SetJumpFactor(player, jump.Humanoid, JUMP_KEY, nil)
	end
end

function HANDLERS.Springs(player: Player, _root: BasePart, humanoid: Humanoid, gear: GearDef): (boolean, string)
	clearJump(player)
	local jump: Jump = { Humanoid = humanoid }
	jumps[player] = jump
	StatsService.SetJumpFactor(player, humanoid, JUMP_KEY, gear.Multiplier or 1)
	task.delay(gear.Duration, function()
		if jumps[player] == jump then
			clearJump(player)
		end
	end)
	return true, "ressorts"
end

-- Retire l'invisibilité de l'équipement ; un boost Robux acheté après elle n'est pas touché, un boost prolongé reprend sa fin.
local function clearInvisible(player: Player)
	local cloak = cloaks[player]
	cloaks[player] = nil
	local endsAt = InvisibleService.EndsAt(player)
	if cloak ~= nil and endsAt ~= nil and endsAt == cloak.EndsAt then
		local before = cloak.Before
		player:SetAttribute(InvisibleService.Config.EndsAtAttribute, if before ~= nil and before > Workspace:GetServerTimeNow() then before else nil)
	end
end

-- Se termine tout seul (attribut d'InvisibleService) et ne raccourcit jamais une invisibilité achetée plus longue.
function HANDLERS.Invisible(player: Player, _root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	if CarryService.IsCarrying(player) or player:GetAttribute(HeldItem.PlayerAttribute) ~= nil then
		notify(player, Gear.Messages.HandsFull, "Warning") -- porté ou en main, il resterait visible (InvisibleService.Hidden)
		return false, "porte ou tient quelque chose"
	end
	local before = InvisibleService.EndsAt(player)
	local granted, detail = InvisibleService.Grant(player, gear.Duration)
	if granted then
		cloaks[player] = { EndsAt = InvisibleService.EndsAt(player), Before = before }
	end
	return granted, detail
end

-- Équipements sur un autre joueur --------------------------------------------------------------------------

-- Une cible acceptée par BatService (type Candidate là-bas).
type Target = { player: Player, root: BasePart, humanoid: Humanoid, payload: any, usage: string, distance: number }

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function shielded(player: Player): boolean
	local ok, value = pcall(NightCycleService.IsShielded, player)
	return not ok or value == true
end

-- `other` peut-il subir un équipement de `user` à cet endroit ? Les règles sont celles de la batte : on lui demande son avis
-- depuis la place de la cible elle-même (portée, angle et mur toujours bons) ; ceux de l'équipement sont vus par l'appelant.
local function eligible(user: Player, userSafe: boolean, other: Player): Target?
	local root = bodyOf(other)
	if other == user or root == nil or shielded(other) or TutorialService.IsActive(other) then
		return nil
	end
	-- Cantin 22/12 : en zone safe, aucun équipement ne touche personne, même pour défendre sa boutique (la batte, si).
	if userSafe or BatService._Gear.InSafeZone(root.Position) then
		return nil
	end
	return BatService._Gear.Candidate(user, root, userSafe, other, os.clock()) :: any
end

-- Pas immobilisée par un équipement (n'importe lequel des cinq) il y a moins de Gear.HoldImmunity s.
local function notImmune(target: Target): boolean
	return os.clock() >= (holdImmuneUntil[target.player] or -math.huge)
end

-- Pareil pour une prise (piège, menottes, lasso) : pas un intrus de sa boutique (affaire de la batte), pas
-- immunisée.
local HOLD_USAGES: { [string]: boolean } = { Free = true, Box = true, Thief = true, Defend = true }
local function holdable(target: Target): boolean
	return HOLD_USAGES[target.usage] == true
		and notImmune(target)
end

-- Immobile `seconds` s (marche à 0, attribut EffectAttribute) ; rien ne tombe.
local function clearHold(player: Player)
	holdTokens[player] = nil
	StatsService.SetSpeedModifier(player, HOLD_KEY, nil)
	player:SetAttribute(Gear.EffectAttribute, nil)
end

local function hold(target: Target, gear: GearDef)
	local player = target.player
	local token = (holdTokens[player] or 0) + 1
	holdTokens[player] = token
	holdImmuneUntil[player] = os.clock() + Gear.HoldImmunity
	StatsService.SetSpeedModifier(player, HOLD_KEY, 0)
	player:SetAttribute(Gear.EffectAttribute, gear.Id)
	notify(player, string.format(Gear.Messages.Caught, gear.DisplayName), "Alert")
	task.delay(gear.Duration, function()
		if holdTokens[player] == token then
			clearHold(player)
		end
	end)
end

-- La cible la plus proche dans la portée et l'angle de `gear`, sans mur, que `accept` (facultatif) garde ; nil : personne.
local function pickTarget(user: Player, root: BasePart, gear: GearDef, accept: ((Target) -> boolean)?): Target?
	local range = gear.Range or 0
	local minDot = math.cos(math.rad(gear.HalfAngle or 0))
	local look = flat(root.CFrame.LookVector)
	local safe = BatService._Gear.InSafeZone(root.Position)
	local best: Target? = nil
	local bestDistance = math.huge
	for _, other in Players:GetPlayers() do
		local otherRoot = bodyOf(other)
		if other == user or otherRoot == nil or not CatchReach.InRange(root.Position, otherRoot.Position, range) then
			continue
		end
		local offset = flat(otherRoot.Position - root.Position)
		local distance = offset.Magnitude
		if distance >= bestDistance then
			continue
		elseif distance >= Bat.PointBlankRange and look.Magnitude > 1e-3 and offset.Unit:Dot(look.Unit) < minDot then
			continue -- pas devant lui
		elseif distance > 1e-3 and not CatchReach.CanTouch(root.Position, otherRoot, BatService._Gear.RayParams()) then
			continue -- un mur entre eux
		end
		local target = eligible(user, safe, other)
		if target ~= nil and (accept == nil or accept(target)) then
			best, bestDistance = target, distance
		end
	end
	return best
end

-- L'effet entier d'un coup de batte sur `target`, écouteurs prévenus (défense réussie, faux passant démasqué…), et l'immunité.
local function batHit(user: Player, root: BasePart, target: Target)
	holdImmuneUntil[target.player] = os.clock() + Gear.HoldImmunity
	BatService._Gear.Apply(user.Name, root, target :: any, os.clock())
	for _, listener in table.clone(BatService._Gear.Listeners) do
		task.spawn(listener, user, target.player, target.usage :: any, target.payload)
	end
end

function HANDLERS.Slap(player: Player, root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local target = pickTarget(player, root, gear, notImmune)
	if target == nil then
		return false, MISS
	end
	-- Projeté d'abord (BatService.Fling s'arrête devant un mur) ; le coup de batte ne le projette alors plus,
	-- et son recul de secours est retiré. Intrus et faux passant : sortis ou démasqués par la batte, sans projection.
	local flung = false
	if target.usage ~= "Intruder" and target.usage ~= "Unmask" then
		local away = flat(target.root.Position - root.Position)
		flung = BatService.Fling(target.player, if away.Magnitude > 1e-3 then away else flat(root.CFrame.LookVector), gear.Throw or 0, gear.AirTime or 0)
	end
	batHit(player, root, target)
	local knock = if flung then target.root:FindFirstChild(KNOCKBACK_NAME) else nil
	if knock ~= nil then
		knock:Destroy()
	end
	return true, `{target.player.Name} giflé ({target.usage})`
end

function HANDLERS.Taser(player: Player, root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local target = pickTarget(player, root, gear, notImmune)
	if target == nil then
		return false, MISS
	end
	batHit(player, root, target)
	return true, `{target.player.Name} électrocuté ({target.usage})`
end

function HANDLERS.Handcuffs(player: Player, root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local target = if BatService._Gear.InSafeZone(root.Position) then nil else pickTarget(player, root, gear, holdable)
	if target == nil then
		return false, MISS
	end
	hold(target, gear)
	return true, `{target.player.Name} menotté`
end

function HANDLERS.Lasso(player: Player, root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local target = if BatService._Gear.InSafeZone(root.Position) then nil else pickTarget(player, root, gear, holdable)
	if target == nil then
		return false, MISS
	end
	local pull = flat(root.Position - target.root.Position)
	local distance = pull.Magnitude - (gear.StopAt or 0)
	if distance <= 0 or not BatService.Fling(target.player, pull, distance, gear.AirTime or 0) then
		return false, MISS -- déjà à côté de lui
	end
	holdImmuneUntil[target.player] = os.clock() + Gear.HoldImmunity
	notify(target.player, string.format(Gear.Messages.Caught, gear.DisplayName), "Alert")
	return true, `{target.player.Name} attrapé au lasso`
end

-- Piège --------------------------------------------------------------------------------------------------

local function removeTrap(owner: Player)
	local trap = traps[owner]
	if trap ~= nil then
		traps[owner] = nil
		trap.Model:Destroy()
	end
	if next(traps) == nil then
		table.clear(lastSeen)
	end
end

function HANDLERS.Trap(player: Player, root: BasePart, _humanoid: Humanoid, gear: GearDef): (boolean, string)
	local ground = Workspace:Raycast(root.Position, Vector3.new(0, -GROUND_RAY, 0), BatService._Gear.RayParams())
	if ground == nil or BatService._Gear.InSafeZone(root.Position) then
		notify(player, Gear.Messages.NotHere, "Warning")
		return false, "zone safe ou pas de sol"
	end
	removeTrap(player)
	local folder = Workspace:FindFirstChild(TRAPS_FOLDER)
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = TRAPS_FOLDER
		folder.Parent = Workspace
	end
	local part = Instance.new("Part")
	part.Name = gear.Model
	part.Size = TRAP_SIZE
	part.Color = gear.Color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CFrame = CFrame.new(ground.Position + Vector3.new(0, TRAP_SIZE.Y / 2, 0))
	part.Parent = folder
	local now = os.clock()
	traps[player] = { Model = part, Position = ground.Position, ArmedAt = now + (gear.ArmTime or 0), EndsAt = now + (gear.Lifetime or 0) }
	return true, "piège posé"
end

-- Le trajet à plat de `from` à `to` passe-t-il à `radius` studs au plus de `center`, assez bas pour le toucher ?
local function crosses(center: Vector3, from: Vector3?, to: Vector3, radius: number): boolean
	local height = to.Y - center.Y
	if height < 0 or height > Gear.TrapHeight then
		return false
	end
	local finish = flat(to - center)
	local start = if from ~= nil and flat(to - from).Magnitude <= Gear.TrapSweepMax then flat(from - center) else finish
	local path = finish - start
	local length = path:Dot(path)
	local t = if length > 1e-6 then math.clamp(-start:Dot(path) / length, 0, 1) else 1
	return (start + path * t).Magnitude <= radius
end

local function stepTraps()
	local now = os.clock()
	local gear = Gear.ById.Trap
	for owner, trap in table.clone(traps) do
		if now >= trap.EndsAt then
			removeTrap(owner)
		elseif now >= trap.ArmedAt then
			for _, other in Players:GetPlayers() do
				local root = bodyOf(other)
				if other ~= owner and root ~= nil and crosses(trap.Position, lastSeen[other], root.Position, gear.Radius or 0) then
					local target = eligible(owner, false, other)
					if target ~= nil and holdable(target) then
						removeTrap(owner)
						hold(target, gear)
						log(`{other.Name} pris dans le piège de {owner.Name}`)
						break
					end
				end
			end
		end
	end
	if next(traps) ~= nil then
		for _, other in Players:GetPlayers() do
			local root = bodyOf(other)
			lastSeen[other] = (if root then root.Position else nil) :: any
		end
	end
end

-- Usage ----------------------------------------------------------------------------------------------

-- Pourquoi `player` ne peut rien utiliser maintenant (nil : il peut).
local function blocked(player: Player): string?
	if TutorialService.IsActive(player) then
		return "tuto"
	elseif player:GetAttribute("RevealProtected") == true then
		return "ouverture d'un colis"
	elseif BatService.IsStunned(player) or BatService.IsRagdolled(player) then
		return "étourdi par la batte"
	elseif GuardService.IsStunned(player) then
		return "attrapé"
	elseif GlassThrowService.IsThrown(player) then
		return "projeté"
	elseif player:GetAttribute(Gear.EffectAttribute) ~= nil then
		return "immobilisé"
	end
	return nil
end

function GearService.Use(player: Player, id: string): (boolean, string)
	local gear = Gear.ById[id]
	if not Gear.On() or gear == nil or not GearService.Owns(player, id) then
		return false, "coupé, inconnu ou pas possédé"
	end
	local ready = readyAt[player.UserId]
	if ready == nil then
		ready = {}
		readyAt[player.UserId] = ready
	end
	local now = os.clock()
	if now < (ready[id] or -math.huge) then
		return false, "recharge"
	end
	local root, humanoid = bodyOf(player)
	if root == nil or humanoid == nil then
		return false, "pas de personnage vivant"
	end
	local reason = blocked(player)
	if reason ~= nil then
		return false, reason
	end
	if gear.Hand then
		if CarryService.IsCarrying(player) then
			notify(player, Gear.Messages.HandsFull, "Warning")
			return false, "porte quelque chose"
		elseif not holds(player.Character, id) then
			return false, "pas en main"
		end
	end
	if not AntiCheatService.Verify(player) then
		return false, "déplacement sanctionné"
	end
	local used, detail = HANDLERS[id](player, root, humanoid, gear)
	local wait = if used then gear.Cooldown elseif detail == MISS then Gear.MissCooldown else nil
	if wait ~= nil then
		ready[id] = now + wait
		player:SetAttribute(string.format(Gear.ReadyAttribute, id), Workspace:GetServerTimeNow() + wait)
	end
	log(`{player.Name} : {id} {if used then "utilisé" else "sans effet"} ({detail})`)
	return used, detail
end

-- Démarrage ---------------------------------------------------------------------------------------------

local function clearEffects(player: Player)
	clearSpeed(player)
	clearJump(player)
	clearInvisible(player)
	clearHold(player)
end

-- Joueur parti : ses recharges sont oubliées à la fin de la plus longue, sauf s'il est revenu entre-temps.
local function forgetReady(userId: number)
	local ready = readyAt[userId]
	if ready == nil then
		return
	end
	local last = 0
	for _, at in ready do
		last = math.max(last, at)
	end
	task.delay(math.max(last - os.clock(), 0), function()
		if Players:GetPlayerByUserId(userId) == nil then
			readyAt[userId] = nil
		end
	end)
end

local function onPlayerAdded(player: Player)
	local ready = readyAt[player.UserId]
	if ready ~= nil then -- revenu avant la fin d'une recharge
		for id, at in ready do
			player:SetAttribute(string.format(Gear.ReadyAttribute, id), Workspace:GetServerTimeNow() + at - os.clock())
		end
	end
	player.CharacterAdded:Connect(function()
		clearEffects(player)
	end)
	-- Le Backpack est refait à chaque apparition : outils redonnés après elle (defer, comme ToolService).
	player.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Backpack") then
			task.defer(sync, player)
		end
	end)
	sync(player)
end

function GearService.Init()
	if not Gear.On() then
		return
	end
	Net.Server.UseGear:Connect(function(player: Player, id: string)
		GearService.Use(player, id)
	end)
	Net.Server.BuyGear:Connect(function(player: Player, id: string)
		GearService.Buy(player, id)
	end)
	BatService.IsHeld = function(player: Player): boolean
		return player:GetAttribute(Gear.EffectAttribute) ~= nil or BatService.IsRagdolled(player)
	end
	CarryService.OnCarryStarted(function(player: Player)
		if speedTokens[player] ~= nil then
			clearSpeed(player) -- soda bu juste avant de prendre l'objet : il s'arrête là
		end
	end)
	DataService.OnProfileLoaded(sync)
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player: Player)
		clearEffects(player)
		removeTrap(player)
		forgetReady(player.UserId)
		holdImmuneUntil[player] = nil
		lastSeen[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

function GearService.Start()
	if not Gear.On() then
		return
	end
	while true do
		task.wait(Gear.TrapTick)
		xpcall(stepTraps, function(err: any)
			warn(`[GearService] pièges : {err}\n{debug.traceback()}`)
		end)
	end
end

return GearService
