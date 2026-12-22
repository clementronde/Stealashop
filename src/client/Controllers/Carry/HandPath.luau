--!strict
-- HandPath (L-989, Clément 22/12, accepté par Cantin le 22/12 ; Features.CarryInHands) : l'objet reste dans les mains quand
-- le joueur local le prend (Grab) ou le pose (Place). Visuel seulement, chez lui seulement : rien n'est envoyé, le serveur et
-- les autres joueurs ne changent pas. Référence : docs/claude/notes/2026-12-22_prendre_poser.md.
--
-- Prise (Grab), sur le vrai CarryVisual, par le C0 local de sa soudure (rendu au serveur à la fin) :
--   avant Lift       l'objet est à sa place ; il glisse vers les mains dans les Approach s d'avant ;
--   Lift -> Grab     le dessous de l'objet suit le milieu de LeftHand et RightHand, droit, sans tourner ;
--   après Grab       glissé court (SettleTime) jusqu'à la pose du serveur, sur la tête ;
--   Carrying en retard : l'objet part de sa place et rejoint les mains (JoinTime), ou la tête si Grab est déjà passé.
-- Pose (Place) : même trajet à l'envers sur une copie locale de l'objet posé, le vrai restant caché jusqu'à Release. La copie
-- part de la place de l'objet tenu en main ; elle est détruite à Release, à la fin de Place, ou au plus tard à LateWait.
-- Cas gardés comme avant : première personne, personnage sans LeftHand ni RightHand, place de départ inconnue, trop loin, ou
-- marqueur Lift absent (ancienne animation) : l'objet est caché jusqu'au marqueur Grab (CarryController).
--
-- Mesuré le 22/12 dans la place DEV (Grab 136776053617645, Rig_Player) : à Grab, le milieu des mains est à 0,84 stud
-- au-dessus du centre de la tête, soit le C0 du serveur (demi-tête 0,59 + Balance.Carry.HeadGap 0,25). Le trajet est donc lu
-- sur les mains, jamais recopié en chiffres. `TRAJET` et `objet` (tools/clement/gestes_scene_lab_2026-12-22.luau, cités par
-- la note) ne sont pas dans le dépôt : à comparer quand Clément les aura poussés.
--
--   HandPath.Lift(session)                 marqueur Lift passé
--   HandPath.Grabbed(session)              marqueur Grab passé (ou fin de Grab)
--   HandPath.StartGrab(env) -> Session?    nil : comme avant
--   HandPath.StartPlace(env) -> Session?   nil : l'objet posé se montre tout de suite, comme avant
--   HandPath.Step(session, dt) -> boolean  une image ; false : session finie, tout est rendu
--   HandPath.Stop(session)                 fin immédiate, tout est rendu

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local HandPath = {}

HandPath.Values = {
	-- Note de Clément. Les instants servent seulement à anticiper : le marqueur fait foi dès qu'il arrive.
	LiftAt = 0.1, -- s : marqueur Lift dans Grab
	ReleaseAt = 0.2, -- s : marqueur Release dans Place
	Approach = 0.05, -- s : glissé entre la place de l'objet et les mains
	-- V0, absents de la note.
	JoinTime = 0.08, -- s : glissé vers les mains quand l'objet arrive en retard, ou depuis la main avant Lower
	SettleTime = 0.1, -- s : « glissé court jusqu'à la tête »
	LateWait = 0.05, -- s : retard toléré d'un marqueur ; au-delà, il est tenu pour absent
	MaxReach = 40, -- studs : place de l'objet plus loin des mains, comme avant
	FirstPerson = 1.5, -- studs entre la caméra et la tête : en dessous, première personne
	PushMax = 4, -- studs : avancée au plus d'un objet profond pour ne pas traverser la tête
	MaxTime = 2, -- s : durée au plus d'une session
}

export type Source = { frame: CFrame, scale: number } -- pivot et échelle de l'objet à sa place

export type Session = {
	kind: "Grab" | "Place",
	character: Model,
	track: AnimationTrack?,
	age: number,
	blend: number, -- 0 : à la place de départ, 1 : dans les mains
	lifted: boolean,
	grabbed: boolean,
	late: boolean, -- commencée après Lift
	-- prise
	visual: Instance?,
	source: Source?,
	weld: Weld?,
	home: CFrame, -- C0 du serveur
	start: CFrame?, -- place de départ (point d'accroche de l'objet, monde)
	settle: number,
	settleFrom: CFrame?,
	last: CFrame?, -- dernière place voulue, sans l'avancée
	depth: number,
	height: number,
	onOld: (() -> ())?, -- marqueur Lift absent : reprendre le comportement d'avant
	-- pose
	real: Model?,
	ghost: Model?,
	released: boolean,
	onDone: (() -> ())?,
	over: boolean,
}

local V = HandPath.Values
local HALO_PART = "RarityHalo"

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

local function partOf(character: Instance, name: string): BasePart?
	local found = character:FindFirstChild(name)
	return if found and found:IsA("BasePart") then found :: BasePart else nil
end

-- Avancée (studs) qui garde un objet devant la tête : `y` et `ahead` = dessous de l'objet par rapport au centre de la tête (haut,
-- devant), `head` = taille de la tête. Nulle quand l'objet est sous la tête ou posé dessus.
function HandPath.Push(y: number, ahead: number, depth: number, height: number, head: Vector3, top: number): number
	local half = head.Y / 2
	local over = if top > half then clamp01((top - y) / (top - half)) else (if y < half then 1 else 0)
	local under = clamp01((y + height + half) / half)
	local need = head.Z / 2 + depth / 2 - ahead
	return math.clamp(need, 0, V.PushMax) * over * under
end

-- Milieu des mains, droit, dans le sens du personnage. nil : personnage sans mains R15.
local function handsFrame(character: Model): CFrame?
	local left, right = partOf(character, "LeftHand"), partOf(character, "RightHand")
	local root = partOf(character, "HumanoidRootPart")
	if left == nil or right == nil or root == nil then
		return nil
	end
	return root.CFrame.Rotation + (left.Position + right.Position) / 2
end

local function pushed(session: Session, target: CFrame): CFrame
	local head, root = partOf(session.character, "Head"), partOf(session.character, "HumanoidRootPart")
	if head == nil or root == nil then
		return target
	end
	local look = root.CFrame.LookVector
	local rel = target.Position - head.Position
	local top = head.Size.Y / 2 + math.max(session.home.Position.Y - head.Size.Y / 2, 0)
	return target + look * HandPath.Push(rel.Y, rel:Dot(look), session.depth, session.height, head.Size, top)
end

function HandPath.FirstPerson(character: Model): boolean
	local camera, head = Workspace.CurrentCamera, partOf(character, "Head")
	return camera ~= nil and head ~= nil and (camera.CFrame.Position - head.Position).Magnitude < V.FirstPerson
end

-- Profondeur et hauteur de l'objet dans le repère `frame` (sans le halo).
local function measure(model: Instance, frame: CFrame): (number, number)
	local depth, height = 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= HALO_PART and d.Transparency < 1 then
			local rel = frame:ToObjectSpace(d.CFrame)
			local h = d.Size / 2
			local z = math.abs(rel.XVector.Z) * h.X + math.abs(rel.YVector.Z) * h.Y + math.abs(rel.ZVector.Z) * h.Z
			local y = math.abs(rel.XVector.Y) * h.X + math.abs(rel.YVector.Y) * h.Y + math.abs(rel.ZVector.Y) * h.Z
			depth = math.max(depth, 2 * (math.abs(rel.Position.Z) + z))
			height = math.max(height, rel.Position.Y + y)
		end
	end
	return depth, height
end

local function newSession(kind: "Grab" | "Place", character: Model, track: AnimationTrack?): Session
	return {
		kind = kind,
		character = character,
		track = track,
		age = 0,
		blend = 0,
		lifted = false,
		grabbed = false,
		late = false,
		visual = nil,
		source = nil,
		weld = nil,
		home = CFrame.identity,
		start = nil,
		settle = 0,
		settleFrom = nil,
		last = nil,
		depth = 0,
		height = 0,
		onOld = nil,
		real = nil,
		ghost = nil,
		released = false,
		onDone = nil,
		over = false,
	}
end

local function timeOf(session: Session): number
	local track = session.track
	return if track and track.IsPlaying then track.TimePosition else session.age
end

-- Prise ---------------------------------------------------------------------------------

export type GrabEnv = {
	character: Model,
	track: AnimationTrack?,
	source: Source,
	lifted: boolean, -- Lift déjà passé
	grabbed: boolean, -- Grab déjà passé (réseau lent)
	onOld: () -> (),
}

function HandPath.StartGrab(env: GrabEnv): Session?
	local hands = handsFrame(env.character)
	if hands == nil or partOf(env.character, "Head") == nil or HandPath.FirstPerson(env.character) then
		return nil
	end
	if (env.source.frame.Position - hands.Position).Magnitude > V.MaxReach then
		return nil
	end
	local session = newSession("Grab", env.character, env.track)
	session.source = env.source
	session.lifted = env.lifted
	session.late = env.lifted
	session.grabbed = env.grabbed
	session.onOld = env.onOld
	return session
end

function HandPath.Lift(session: Session)
	session.lifted = true
end

function HandPath.Grabbed(session: Session)
	session.grabbed = true
end

-- Soudure de CarryService à la tête du porteur, et place de départ de son point d'accroche. false : visuel pas encore là.
local function bind(session: Session): boolean
	local visual, source = session.visual, session.source
	if visual == nil or source == nil then
		return false
	end
	local head = partOf(session.character, "Head")
	for _, d in visual:GetDescendants() do
		if d:IsA("Weld") and d.Part0 ~= nil and d.Part0 == head and d.Part1 ~= nil then
			local weld = d :: Weld
			local grip = (weld.Part1 :: BasePart).CFrame * weld.C1
			local model = visual :: Model
			local scale = model:GetScale()
			-- Point d'accroche par rapport au pivot, ramené à l'échelle que l'objet avait à sa place.
			local rel = model:GetPivot():ToObjectSpace(grip)
			session.weld = weld
			session.home = weld.C0
			session.start = source.frame * (rel.Rotation + rel.Position * (if scale > 0 then source.scale / scale else 1))
			session.depth, session.height = measure(visual, grip)
			return true
		end
	end
	return false
end

local function stepGrab(session: Session, dt: number): boolean
	if session.weld == nil and not bind(session) then
		return true -- le visuel arrive
	end
	local weld, head = session.weld :: Weld, partOf(session.character, "Head")
	local hands = handsFrame(session.character)
	local start = session.start
	if weld.Parent == nil or head == nil or hands == nil or start == nil then
		return false
	end
	local t = timeOf(session)
	if session.grabbed then
		local from = session.settleFrom
		if from == nil then
			from = head.CFrame:ToObjectSpace(session.last or start)
			session.settleFrom = from
		end
		session.settle = clamp01(session.settle + dt / V.SettleTime)
		local s = session.settle
		if s >= 1 then
			return false
		end
		-- Il monte avant d'avancer : il passe devant le visage, puis au-dessus.
		local a, b, home = (from :: CFrame).Position, session.home.Position, session.home
		local rise, slide = 1 - (1 - s) * (1 - s), s * s
		local position = Vector3.new(a.X + (b.X - a.X) * slide, a.Y + (b.Y - a.Y) * rise, a.Z + (b.Z - a.Z) * slide)
		local target = head.CFrame * ((from :: CFrame).Rotation:Lerp(home.Rotation, s) + position)
		weld.C0 = head.CFrame:ToObjectSpace(pushed(session, target))
		return true
	end
	if session.lifted then
		session.blend = clamp01(session.blend + dt / (if session.late then V.JoinTime else V.Approach))
	elseif t > V.LiftAt + V.LateWait then
		local onOld = session.onOld
		HandPath.Stop(session)
		if onOld then
			onOld()
		end
		return false
	else
		session.blend = math.max(session.blend, clamp01((t - (V.LiftAt - V.Approach)) / V.Approach))
	end
	local target = start:Lerp(hands, session.blend)
	session.last = target
	weld.C0 = head.CFrame:ToObjectSpace(if session.blend > 0 then start:Lerp(pushed(session, hands), session.blend) else target)
	return true
end

-- Pose ----------------------------------------------------------------------------------

export type PlaceEnv = {
	character: Model,
	track: AnimationTrack?,
	real: Model, -- objet posé par le serveur, que l'appelant cache jusqu'à onDone
	held: CFrame?, -- dernière place de l'objet tenu en main (pivot)
	age: number, -- s depuis le début de Place
	onDone: () -> (),
}

-- Copie locale de l'objet posé : sans étiquette de code (aucun contrôleur ne la suit), sans script, invite ni billboard.
local function copyOf(real: Model): Model?
	local ok, copy = pcall(function(): Instance?
		return real:Clone()
	end)
	if not ok or copy == nil then
		return nil
	end
	local ghost = copy :: Model
	ghost.Name = "PlaceGhost"
	for _, tag in CollectionService:GetTags(ghost) do
		CollectionService:RemoveTag(ghost, tag)
	end
	for _, d in ghost:GetDescendants() do
		for _, tag in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, tag)
		end
		if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("LayerCollector") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end
	return ghost
end

function HandPath.StartPlace(env: PlaceEnv): Session?
	local hands = handsFrame(env.character)
	if hands == nil or HandPath.FirstPerson(env.character) then
		return nil
	end
	if (env.real:GetPivot().Position - hands.Position).Magnitude > V.MaxReach then
		return nil
	end
	local ghost = copyOf(env.real)
	if ghost == nil then
		return nil
	end
	local session = newSession("Place", env.character, env.track)
	session.age = env.age
	session.real = env.real
	session.ghost = ghost
	session.start = env.held
	session.blend = if env.held then 0 else 1
	session.onDone = env.onDone
	session.depth, session.height = measure(env.real, env.real:GetPivot())
	local head = partOf(env.character, "Head")
	if head then
		session.home = CFrame.new(0, head.Size.Y / 2 + 0.25, 0) -- dessus de la tête (Balance.Carry.HeadGap)
	end
	ghost:PivotTo(env.held or hands)
	ghost.Parent = Workspace
	return session
end

local function stepPlace(session: Session, dt: number): boolean
	local ghost, real, hands = session.ghost, session.real, handsFrame(session.character)
	if ghost == nil or real == nil or hands == nil or not real:IsDescendantOf(Workspace) then
		return false
	end
	local track = session.track
	if session.released or (track ~= nil and not track.IsPlaying) then
		return false
	end
	local t = timeOf(session)
	if t > V.ReleaseAt + V.LateWait then
		return false -- marqueur Release absent
	end
	session.blend = clamp01(session.blend + dt / V.JoinTime)
	local goal = real:GetPivot()
	local carried = goal.Rotation + pushed(session, hands).Position -- déjà dans le sens où il sera posé
	local start = session.start
	local target = if start then start:Lerp(carried, session.blend) else carried
	ghost:PivotTo(target:Lerp(goal, clamp01((t - (V.ReleaseAt - V.Approach)) / V.Approach)))
	return true
end

-- Commun --------------------------------------------------------------------------------

function HandPath.Stop(session: Session)
	if session.over then
		return
	end
	session.over = true
	local weld = session.weld
	if weld and weld.Parent ~= nil then
		weld.C0 = session.home
	end
	local ghost = session.ghost
	if ghost then
		session.ghost = nil
		ghost:Destroy()
	end
	local onDone = session.onDone
	if onDone then
		onDone()
	end
end

function HandPath.Step(session: Session, dt: number): boolean
	if session.over then
		return false
	end
	session.age += dt
	local alive = session.age < V.MaxTime and session.character:IsDescendantOf(Workspace)
	local ok, going = pcall(if session.kind == "Grab" then stepGrab else stepPlace, session, dt)
	if not ok then
		warn(`[HandPath] {session.kind} : {going}`)
	end
	if not alive or not ok or not going then
		HandPath.Stop(session)
		return false
	end
	return true
end

return HandPath
