--!strict
-- LockTrapService (Cantin, 17/12 ; Features.LockTrapGame partout, LockTrapGameDev dans le jeu DEV, relus à chaque passage ;
-- réglages et textes : Config/LockTrap). Mini-jeu du verrou : le propriétaire qui verrouille sa boutique avec des joueurs
-- dedans a Duration (15) s pour les frapper ; ensuite ils s'échappent en fonçant dans une vitre. Dedans, ils gardent leurs
-- actions (vol au présentoir ou au sol, portage, sortie avec l'objet : PvPService garde leur fenêtre de vol, Cantin 17/12).
--
-- Le serveur décide tout, à chaque image (rien ne vient du client, aucun remote neuf) :
--   - Déclencheur : la boutique d'un vrai joueur passe de « pas verrouillée » à « verrouillée » (Shared/ShopGlassExit.Locked :
--     attribut LockedUntil de la parcelle, donc tout verrou : invite, bouton au sol, Lock 10 min, Long Lock, méga lock).
--     Chaque autre joueur vivant qui est dedans à ce moment (Shared/ShopInside) est enfermé jusqu'à maintenant + Duration,
--     quelle que soit la durée du verrou. Personne dedans : rien (le verrou d'avant).
--   - Enfermé (« Trapped ») : PvPService ne le sort plus devant la porte (accroche PvPService.KeepsInside) ; les murs, la
--     porte et les vitres restent solides pour lui comme pour ceux de dehors ; le propriétaire circule (sa porte) et le
--     frappe comme avant (défense de boutique : projeté par une vitre et interdit, PvPService.kickOut, inchangé).
--   - Fin du décompte (« Escape ») : son personnage traverse les murs invisibles de CETTE boutique (GlassThrowService
--     .WalkPass : groupes de collision, posés par le serveur, pour lui seul) ; la vitre vers laquelle il fonce éclate
--     (GlassThrowService.Burst : même trou et même réparation qu'une projection). De dehors, les murs restent solides
--     pour tous : le passage ne va que de l'intérieur vers l'extérieur, et il se referme derrière lui dès qu'il est à
--     ExitMargin studs hors de la boutique (ensuite il est un joueur de dehors comme les autres).
--     Cantin 18/12 (Features.LockExitNoReentry / …Dev) : sans retour. Passé hors des murs (Bounds, mur du fond posé), il
--     perd son passage dès qu'il revient de plus de Shared/ShopGlassExit.ReturnSlack studs vers la boutique ; revenu
--     dedans entre deux relevés, il n'est plus retenu (le serveur le sort devant la porte). Coupé : passage gardé tant
--     qu'il est à moins de ExitMargin studs de Bounds, retour compris (il rentrait par le trou et restait retenu).
--   - Pas de blocage sans fin : le décompte d'un joueur ne repart jamais tant qu'il n'est pas ressorti de la boutique. Un
--     verrou relancé (ou prolongé) ne l'enferme pas de nouveau : décompte fini, il garde sa sortie par les vitres.
--   - Fin de la situation : sorti, mort, nouveau personnage, départ (lui ou le propriétaire), boutique rendue : tout est
--     retiré (attributs, groupes de collision). Verrou fini avec lui encore dedans : attributs et passage retirés (les
--     règles d'avant reprennent : il sort par la porte), son décompte est gardé tant qu'il reste dedans.
--   - Groupes de collision impossibles ou boutique sans mur à traverser : il n'est plus retenu, PvPService le sort devant
--     la porte comme avant (jamais de joueur coincé).
--
-- Compteur (LockTrapController) : attributs du Player, Config/LockTrap.StateAttribute et EndsAtAttribute :
--   enfermé « Trapped » + fin ; puis « Escape » ; propriétaire « Hunt » + fin la plus tardive de ses enfermés, puis
--   « Escaping » tant qu'un joueur a sa sortie ouverte dans sa boutique verrouillée. Un joueur enfermé ailleurs voit son
--   propre état, pas celui de sa boutique.
-- Coupé : rien n'est posé, l'accroche répond toujours non, tout ce qui était en cours est retiré au passage suivant.
--
-- API (serveur ; bancs) :
--   LockTrapService.IsOn() -> boolean
--   LockTrapService.Step()                                  un passage (appelé à chaque image)
--   LockTrapService.Holds(player, plot) -> boolean          retenu dans cette boutique verrouillée (pas de sortie par le serveur)
--   LockTrapService.GetState(player) -> { Plot: Model, EndsAt: number, Escaping: boolean }?

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local LockTrap = require(Shared.Config.LockTrap)
local LiveFeatures = require(Shared.LiveFeatures)
local ShopGlassExit = require(Shared.ShopGlassExit)
local ShopInside = require(Shared.ShopInside)

local GlassThrowService = require(script.Parent.GlassThrowService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)

local STATES = LockTrap.States
local BOUNDS_NAME = "Bounds" -- contrat 10.4
local BURST_GAP = 1 -- s entre deux vitres éclatées par un même joueur (une vitre éclate une fois, pas à chaque image)

type Record = {
	Player: Player,
	Character: Model,
	Plot: Model,
	Owner: Player,
	EndsAt: number, -- heure serveur ; ne change plus jamais
	Pass: GlassThrowService.WalkPass?,
	Free: boolean, -- passage impossible : plus retenu (PvPService le sort)
	Last: Vector3?, -- position au passage d'avant
	LastAt: number,
	BurstAt: number,
	Peak: number, -- LockExitNoReentry : plus grande distance hors des murs depuis que son passage est ouvert (0 dedans)
}

type Wanted = { State: string, EndsAt: number? }

local LockTrapService = {}
LockTrapService.Priority = 125 -- après GlassThrowService (115) et PvPService (120)

local records: { [Player]: Record } = {}
local lockedBefore: { [Model]: boolean? } = {}
local marked: { [Player]: boolean } = {} -- joueurs qui portent nos attributs
local boundsOf: { [Model]: BasePart? } = setmetatable({}, { __mode = "k" }) :: any

local function log(message: string)
	print(`[LockTrapService] {message}`)
end

function LockTrapService.IsOn(): boolean
	return LiveFeatures.On("LockTrapGame")
end

local function bounds(plot: Model): BasePart?
	local known = boundsOf[plot]
	if known ~= nil and known:IsDescendantOf(plot) then
		return known
	end
	local found = plot:FindFirstChild(BOUNDS_NAME, true)
	if found ~= nil and found:IsA("BasePart") then
		boundsOf[plot] = found
		return found
	end
	return nil
end

-- Personnage vivant de `player` et son HumanoidRootPart.
local function body(player: Player): (Model?, BasePart?)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if character == nil or humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil, nil
	end
	return character, root
end

local function thrown(player: Player): boolean
	return GlassThrowService.IsThrown(player)
end

local function closePass(record: Record)
	local pass = record.Pass
	if pass ~= nil then
		record.Pass = nil
		GlassThrowService.EndWalkPass(pass)
	end
end

local function drop(record: Record, why: string)
	if records[record.Player] == record then
		records[record.Player] = nil
	end
	closePass(record)
	log(`{record.Player.Name} : fin dans {record.Plot.Name} ({why})`)
end

-- Verrou de `plot` vu maintenant ; au passage de « pas verrouillée » à « verrouillée », ceux qui sont dedans sont enfermés.
local function sync(plot: Model, now: number): boolean
	local owner = PlotService.GetOwner(plot)
	local locked = owner ~= nil and ShopGlassExit.Locked(plot, now)
	if locked and owner ~= nil and lockedBefore[plot] ~= true then
		local box = bounds(plot)
		for _, player in Players:GetPlayers() do
			if player == owner or box == nil then
				continue
			end
			local character, root = body(player)
			if character == nil or root == nil or not ShopInside.Contains(plot, box, root.Position) then
				continue
			end
			local record = records[player]
			if record ~= nil and record.Plot == plot and record.Owner == owner and record.Character == character then
				continue -- déjà enfermé ici et pas ressorti : son décompte ne repart pas
			end
			if record ~= nil then
				drop(record, "enfermé ailleurs")
			end
			records[player] = {
				Player = player,
				Character = character,
				Plot = plot,
				Owner = owner,
				EndsAt = now + LockTrap.Duration,
				Pass = nil,
				Free = false,
				Last = nil,
				LastAt = 0,
				BurstAt = -math.huge,
				Peak = 0,
			}
			log(`{player.Name} enfermé {LockTrap.Duration} s dans {plot.Name} (verrou de {owner.Name})`)
		end
	end
	lockedBefore[plot] = if locked then true else nil
	return locked
end

function LockTrapService.Holds(player: Player, plot: Model): boolean
	if not LockTrapService.IsOn() then
		return false
	end
	-- Appelé par PvPService au moment même du verrou (porte refaite) : le verrou est lu ici, pas au passage suivant.
	local locked = sync(plot, Workspace:GetServerTimeNow())
	local record = records[player]
	return locked and record ~= nil and record.Plot == plot and not record.Free
end

function LockTrapService.GetState(player: Player): { Plot: Model, EndsAt: number, Escaping: boolean }?
	local record = records[player]
	if record == nil then
		return nil
	end
	return { Plot = record.Plot, EndsAt = record.EndsAt, Escaping = record.Pass ~= nil }
end

-- La vitre vers laquelle il fonce éclate (une fois par BURST_GAP).
local function burst(record: Record, box: BasePart, position: Vector3)
	local clock = os.clock()
	local last, lastAt = record.Last, record.LastAt
	record.Last, record.LastAt = position, clock
	if last == nil or clock - lastAt <= 0 or clock - record.BurstAt < BURST_GAP then
		return
	end
	local up = box.CFrame.UpVector
	local move = position - last
	move -= up * move:Dot(up)
	if move.Magnitude / (clock - lastAt) < LockTrap.BurstSpeed then
		return
	end
	if GlassThrowService.Burst(record.Plot, box, position, move, LockTrap.BurstDistance, record.Player) ~= nil then
		record.BurstAt = clock
	end
end

-- LockExitNoReentry (Cantin 18/12) : de combien `point` est hors des murs de la boutique, à plat (négatif : dedans) :
-- côtés et façade de Bounds, et le mur du fond posé (Shared/ShopInside.BackWall, repère de la boutique) s'il y en a un.
local function outsideBy(plot: Model, box: BasePart, point: Vector3): number
	local p = box.CFrame:PointToObjectSpace(point)
	local h = box.Size / 2
	local out = math.max(math.abs(p.X) - h.X, math.abs(p.Z) - h.Z)
	local back = ShopInside.BackWall(plot)
	if back ~= nil then
		out = math.max(out, plot:GetPivot():PointToObjectSpace(point).Z - back)
	end
	return out
end

-- LockExitNoReentry : le passage ne va que vers dehors. Renvoie la raison de le fermer (nil : il garde son passage).
-- Passé hors des murs, il le perd en revenant de plus de ReturnSlack studs vers la boutique ; revenu dedans entre deux
-- relevés, aussi (il n'est plus retenu : PvPService le sort devant la porte comme tout joueur de dehors).
local function turnsBack(record: Record, box: BasePart, position: Vector3): string?
	local out = outsideBy(record.Plot, box, position)
	local slack = ShopGlassExit.ReturnSlack
	if out > 0 then
		if out < record.Peak - slack then
			return "revient vers la boutique après en être sorti"
		end
		record.Peak = math.max(record.Peak, out)
	elseif record.Peak >= slack then
		return "rentré par l'ouverture"
	end
	return nil
end

local function apply(wanted: { [Player]: Wanted })
	for player in marked do
		if wanted[player] == nil then
			marked[player] = nil
			if player.Parent ~= nil then
				player:SetAttribute(LockTrap.StateAttribute, nil)
				player:SetAttribute(LockTrap.EndsAtAttribute, nil)
			end
		end
	end
	for player, want in wanted do
		marked[player] = true
		if player:GetAttribute(LockTrap.StateAttribute) ~= want.State then
			player:SetAttribute(LockTrap.StateAttribute, want.State)
		end
		if player:GetAttribute(LockTrap.EndsAtAttribute) ~= want.EndsAt then
			player:SetAttribute(LockTrap.EndsAtAttribute, want.EndsAt)
		end
	end
end

function LockTrapService.Step()
	if not LockTrapService.IsOn() then
		if next(records) ~= nil or next(marked) ~= nil then
			for _, record in table.clone(records) do
				drop(record, "interrupteur coupé")
			end
			apply({})
		end
		table.clear(lockedBefore)
		return
	end
	local now = Workspace:GetServerTimeNow()
	local locked: { [Model]: boolean } = {}
	for _, plot in PlotService.GetPlots() do
		locked[plot] = sync(plot, now)
	end
	if next(records) == nil and next(marked) == nil then
		return
	end
	local wanted: { [Player]: Wanted } = {}
	local owners: { [Player]: Wanted } = {}
	for _, record in table.clone(records) do
		local player, plot = record.Player, record.Plot
		local character, root = body(player)
		local box = bounds(plot)
		if player.Parent ~= Players then
			drop(record, "parti")
			continue
		elseif character ~= record.Character or root == nil then
			drop(record, "mort ou nouveau personnage")
			continue
		elseif PlotService.GetOwner(plot) ~= record.Owner or record.Owner.Parent ~= Players or box == nil then
			drop(record, "boutique rendue")
			continue
		end
		local flying = thrown(player)
		if not flying and not ShopInside.Contains(plot, box, root.Position, LockTrap.ExitMargin) then
			drop(record, "dehors")
			continue
		end
		if locked[plot] ~= true then
			-- Verrou fini : les règles d'avant reprennent ; son décompte reste (un verrou relancé ne le renferme pas).
			if not flying then
				closePass(record)
			end
			record.Last = nil
			continue
		end
		if now < record.EndsAt then
			wanted[player] = { State = STATES.Trapped, EndsAt = record.EndsAt }
			local hunt = owners[record.Owner]
			if hunt == nil or hunt.State ~= STATES.Hunt or (hunt.EndsAt :: number) < record.EndsAt then
				owners[record.Owner] = { State = STATES.Hunt, EndsAt = record.EndsAt }
			end
			continue
		end
		if record.Free then
			continue
		end
		if record.Pass == nil and not flying then
			local pass = GlassThrowService.WalkPass(record.Character, plot)
			if pass == nil then
				record.Free = true
				warn(`[LockTrapService] {plot.Name} : murs impossibles à ouvrir pour {player.Name}, sortie devant la porte comme avant`)
				continue
			end
			record.Pass = pass
			record.Peak = 0
			log(`{player.Name} peut s'échapper de {plot.Name} par les vitres`)
		end
		if record.Pass ~= nil and not flying and LiveFeatures.On("LockExitNoReentry") then
			local why = turnsBack(record, box, root.Position)
			if why ~= nil then
				drop(record, why)
				continue
			end
		end
		wanted[player] = { State = STATES.Escape }
		if owners[record.Owner] == nil then
			owners[record.Owner] = { State = STATES.Escaping }
		end
		if record.Pass ~= nil and not flying then
			burst(record, box, root.Position)
		end
	end
	for owner, want in owners do
		if wanted[owner] == nil then
			wanted[owner] = want
		end
	end
	apply(wanted)
end

function LockTrapService.Init()
	-- PvPService : un joueur retenu n'est pas sorti devant la porte d'une boutique verrouillée (accroche, « non » par défaut).
	PvPService.KeepsInside = LockTrapService.Holds
	Players.PlayerRemoving:Connect(function(player: Player)
		marked[player] = nil
		for _, record in table.clone(records) do
			if record.Player == player then
				drop(record, "parti")
			elseif record.Owner == player then
				drop(record, "propriétaire parti")
			end
		end
	end)
	PlotService.OnPlotReleased(function(_owner: Player, plot: Model)
		lockedBefore[plot] = nil
		for _, record in table.clone(records) do
			if record.Plot == plot then
				drop(record, "boutique rendue")
			end
		end
	end)
end

function LockTrapService.Start()
	RunService.Heartbeat:Connect(function()
		xpcall(LockTrapService.Step, function(err: any)
			warn(`[LockTrapService] passage : {err}\n{debug.traceback()}`)
		end)
	end)
end

return LockTrapService
