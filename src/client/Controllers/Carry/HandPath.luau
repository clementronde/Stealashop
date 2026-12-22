--!strict
-- HandPath (L-989, Clément 22/12, accepté par Cantin le 22/12 ; Features.CarryInHands) : l'objet reste dans les mains quand
-- le joueur local le prend (Grab) ou le pose (Place). Visuel seulement, chez lui seulement : rien n'est envoyé, le serveur et
-- les autres joueurs ne changent pas. Référence : docs/claude/notes/2026-12-22_prendre_poser.md.
--
-- Trajet de Clément : sa réponse chiffrée du 22/12 (liaison, L-989), puis `TRAJET.Haut` et `objet` de
-- tools/clement/gestes_scene_lab_2026-12-22.luau pour ce qu'elle ne dit pas. Elle remplace `TRAJET.Fond` : l'avance est la
-- même du début à la fin de la montée, et le recul part d'une hauteur, pas d'un instant.
-- Prise (Grab), sur le vrai CarryVisual, par le C0 local de sa soudure (rendu au serveur à la fin) :
--   avant Lift       l'objet est à sa place ; il glisse vers les mains dans les Approach s d'avant ;
--   Lift -> Grab     il suit le milieu de LeftHand et RightHand, droit, sans tourner, avancé de profondeur / 2 + 0,18 ; à Lift les
--                    mains le tiennent à la hauteur où il est posé, à Grab par le dessous (Rise) ;
--   bas > ClearAt    (au-dessus des pieds) il recule sur la tête, à BackSpeed ; au plus tard à Grab ;
--   Carrying en retard : l'objet part de sa place et rejoint ce trajet (JoinTime).
-- Pose (Place) : l'inverse, sur une copie locale de l'objet posé, le vrai restant caché jusqu'à Release : il avance dès le début
-- de Place, puis descend. La copie part de la place de l'objet tenu en main ; elle est détruite à Release, à la fin de Place,
-- ou au plus tard à LateWait.
-- Plus de MaxDepth studs de profondeur : pas de trajet dans les mains, tout droit en DirectTime s (prise : dès Lift ; pose : dès
-- que l'objet posé arrive, donc un peu après Release).
-- Cas gardés comme avant : première personne, personnage sans LeftHand ni RightHand, place de départ inconnue, trop loin, ou
-- marqueur Lift absent (ancienne animation) : l'objet est caché jusqu'au marqueur Grab (CarryController).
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
	GrabAt = 0.233, -- s : marqueur Grab dans Grab
	LowerAt = 0.067, -- s : marqueur Lower dans Place
	ReleaseAt = 0.2, -- s : marqueur Release dans Place
	Approach = 0.05, -- s : glissé entre la place de l'objet et les mains
	-- Réponse chiffrée de Clément (22/12).
	Ahead = 0.18, -- studs : avance devant les mains = profondeur / 2 + Ahead, sans plafond
	ClearAt = 5.45, -- studs au-dessus des pieds : le bas de l'objet doit les dépasser avant de reculer
	BackSpeed = 60, -- studs/s : durée du recul = avance / BackSpeed…
	BackMin = 0.03, -- s : … au moins
	BackMax = 0.25, -- s : … au plus
	MaxDepth = 20, -- studs : au-delà, tout droit
	DirectTime = 0.25, -- s
	-- TRAJET.U et TRAJET.Haut : part de l'écart de hauteur entre l'objet et les mains déjà rattrapée, de Lift (0) à Grab (1).
	RiseU = { 0, 0.25, 0.5, 0.625, 0.75, 0.875, 1 },
	Rise = { 0, 0.17, 0.33, 0.51, 0.78, 0.94, 1 },
	-- Milieu des mains au-dessus des pieds, mesuré dans les animations publiées (X.ecarts : contact et depot).
	LiftHands = 2.64, -- studs, à Lift
	ReleaseHands = 2.52, -- studs, à Release
	RootHeight = 3, -- studs : HumanoidRootPart au-dessus des pieds de l'avatar mesuré ; les hauteurs suivent la taille du joueur
	-- V0, absents de la note.
	HeadReach = 1.62, -- studs : devant du visage au plus loin pendant Grab et Place (tête penchée de 1,04, demi-tête 0,58)
	JoinTime = 0.08, -- s : glissé vers le trajet quand l'objet arrive en retard, ou depuis la main à la pose
	LateWait = 0.05, -- s : retard toléré d'un marqueur ; au-delà, il est tenu pour absent
	MaxReach = 40, -- studs : place de l'objet plus loin des mains, comme avant
	FirstPerson = 1.5, -- studs entre la caméra et la tête : en dessous, première personne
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
	back: number, -- 0 : devant les mains, 1 : sur la tête
	direct: boolean, -- plus de MaxDepth : tout droit
	ahead: number, -- avance devant les mains, studs
	backTime: number, -- durée du recul (ou de l'avancée à la pose), s
	reach: number, -- distance (devant le joueur) où l'objet est tout entier devant le visage, studs
	under: boolean, -- posé, l'objet avance jusque sous la tête du joueur
	contact: number, -- hauteur de l'objet par rapport aux mains quand elles le touchent (Lift, Release), studs, <= 0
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

-- Pieds du joueur (Y, monde) et taille par rapport à l'avatar mesuré.
local function feetOf(character: Model): (number, number)
	local root = partOf(character, "HumanoidRootPart") :: BasePart
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local above = root.Size.Y / 2 + (if humanoid then humanoid.HipHeight else 2)
	return root.Position.Y - above, above / V.RootHeight
end

local function riseAt(u: number): number
	for i = 2, #V.RiseU do
		if u <= V.RiseU[i] then
			local a, b = V.RiseU[i - 1], V.RiseU[i]
			return V.Rise[i - 1] + (V.Rise[i] - V.Rise[i - 1]) * (math.max(u, 0) - a) / (b - a)
		end
	end
	return 1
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

-- Place de l'objet dans les mains, sans le recul ; `u` : 0 au contact (Lift, Release), 1 sur la tête (Grab, Lower).
local function carried(session: Session, hands: CFrame, u: number): CFrame
	local up = Vector3.new(0, session.contact * (1 - riseAt(u)), 0)
	return hands + hands.LookVector * session.ahead + up
end

-- De `spot` (là où l'objet est posé ou tenu) à `path` (le trajet de Clément), `k` de 0 à 1. Droit ; si l'objet passe sous la tête du
-- joueur (`look` donné : son regard), il s'avance d'abord et monte ensuite, sinon il la traverserait (V0).
local function join(spot: CFrame, path: CFrame, k: number, look: Vector3?): CFrame
	local straight = spot:Lerp(path, k)
	if look == nil then
		return straight
	end
	local way = path.Position - spot.Position
	local out, up = 1 - (1 - k) ^ 4, k ^ 4
	return straight.Rotation + spot.Position + way * up + look * way:Dot(look) * (out - up)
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

-- Mesures de l'objet pour le trajet ; `spot` : place où il est posé (monde), `handsAt` : hauteur des mains au contact. Les mains
-- touchent toujours l'objet : son bas n'est ni au-dessus d'elles, ni plus bas que sa propre hauteur.
local function prepare(session: Session, depth: number, height: number, spot: Vector3, handsAt: number)
	local root = (partOf(session.character, "HumanoidRootPart") :: BasePart).CFrame
	local feet, size = feetOf(session.character)
	session.ahead = depth / 2 + V.Ahead
	session.backTime = math.clamp(session.ahead / V.BackSpeed, V.BackMin, V.BackMax)
	session.direct = depth > V.MaxDepth + 0.001 -- mesure en virgule flottante
	session.reach = V.HeadReach * size + depth / 2
	session.under = (spot - root.Position):Dot(root.LookVector) < session.reach
	session.contact = math.clamp(spot.Y - (feet + handsAt * size), -height, 0)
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
		back = 0,
		direct = false,
		ahead = 0,
		backTime = 0,
		reach = 0,
		under = false,
		contact = 0,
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
			local start = source.frame * (rel.Rotation + rel.Position * (if scale > 0 then source.scale / scale else 1))
			session.start = start
			local depth, height = measure(visual, grip)
			prepare(session, depth, height, start.Position, V.LiftHands)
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
	local home = head.CFrame * session.home
	local lifted = session.lifted or session.grabbed
	if not lifted and t > V.LiftAt + V.LateWait then
		local onOld = session.onOld
		HandPath.Stop(session)
		if onOld then
			onOld()
		end
		return false
	end
	if session.direct then
		if lifted then
			session.back += dt / V.DirectTime
		end
		weld.C0 = head.CFrame:ToObjectSpace(start:Lerp(home, clamp01(session.back)))
		return session.back < 1
	end
	if session.back > 0 then
		session.back += dt / session.backTime
		if session.back >= 1 then
			return false -- sur la tête : la soudure du serveur est rendue
		end
	elseif lifted then
		session.blend = clamp01(session.blend + dt / (if session.late then V.JoinTime else V.Approach))
	else
		session.blend = math.max(session.blend, clamp01((t - (V.LiftAt - V.Approach)) / V.Approach))
	end
	-- Objet arrivé après Grab : la tête se penche déjà plus loin que les mains, il passe devant elle.
	local late = if session.late and session.grabbed then session.reach else 0
	local target = carried(session, hands, if session.grabbed then 1 else (t - V.LiftAt) / (V.GrabAt - V.LiftAt))
	local root = (partOf(session.character, "HumanoidRootPart") :: BasePart).CFrame
	target += root.LookVector * math.max(late - (target.Position - root.Position):Dot(root.LookVector), 0)
	if session.back == 0 and session.blend >= 1 then
		local feet, size = feetOf(session.character)
		if session.grabbed or target.Position.Y - feet > V.ClearAt * size then
			session.back = 1e-6 -- le recul part de cette image
		end
	end
	local look = if session.late and session.under then root.LookVector else nil
	weld.C0 = head.CFrame:ToObjectSpace(join(start, target:Lerp(home, session.back), session.blend, look))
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
	local hands, head = handsFrame(env.character), partOf(env.character, "Head")
	if hands == nil or head == nil or HandPath.FirstPerson(env.character) then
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
	local spot = env.real:GetPivot()
	-- Profondeur et hauteur vues par le joueur : l'objet est déjà tourné comme il sera posé.
	local depth, height = measure(env.real, hands.Rotation + spot.Position)
	prepare(session, depth, height, spot.Position, V.ReleaseHands)
	session.home = CFrame.new(0, head.Size.Y / 2 + 0.25, 0) -- dessus de la tête (Balance.Carry.HeadGap)
	if session.direct and session.start == nil then
		session.start = spot.Rotation + (head.CFrame * session.home).Position
	end
	ghost:PivotTo(session.start or hands)
	ghost.Parent = Workspace
	return session
end

local function stepPlace(session: Session, dt: number): boolean
	local ghost, real = session.ghost, session.real
	local hands, head = handsFrame(session.character), partOf(session.character, "Head")
	if ghost == nil or real == nil or hands == nil or head == nil or not real:IsDescendantOf(Workspace) then
		return false
	end
	local goal, start = real:GetPivot(), session.start
	if session.direct and start then
		session.back += dt / V.DirectTime
		ghost:PivotTo(start:Lerp(goal, clamp01(session.back)))
		return session.back < 1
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
	-- Il avance dès le début de Place, puis descend avec les mains.
	local out = session.backTime
	local position = carried(session, hands, 1 - (t - V.LowerAt) / (V.ReleaseAt - V.LowerAt)).Position
	if out > V.LowerAt and t > V.LowerAt then
		-- Objet profond (plus de 7,7 studs) : les mains descendent avant la fin de l'avancée. Il attend au-dessus de la tête, puis
		-- les rattrape en Approach (V0, non chiffré par Clément).
		local feet, size = feetOf(session.character)
		local wait = math.max(feet + V.ClearAt * size - position.Y, 0) * (1 - clamp01((t - out) / V.Approach))
		position += Vector3.new(0, wait, 0)
	end
	position = (head.CFrame * session.home).Position:Lerp(position, clamp01(t / out))
	local target = goal.Rotation + position -- déjà dans le sens où il sera posé
	local look = if session.under then hands.LookVector else nil
	if start then
		target = join(start, target, session.blend, hands.LookVector)
	end
	local from = math.max(V.ReleaseAt - V.Approach, out)
	ghost:PivotTo(join(goal, target, 1 - clamp01((t - from) / (V.ReleaseAt - from)), look))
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
