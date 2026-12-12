--!strict
-- Guard/CatchRagdoll (serveur, a518, 27/11 ; liaison L-426) : module d'aide de GuardService (sous-dossier : le Loader ne
-- le démarre pas). Interrupteur Features.GuardCatchRagdoll (PROD) / GuardCatchRagdollDev (DEV et TEST) ; valeurs :
-- Config/Guards.CatchRagdoll ; articulations : celles de Config/GlassThrow (RagdollUpperAngle, RagdollTwist), comme la
-- batte (BatService, a503), avec le ragdoll commun Shared/Ragdoll.
--
-- Clément (25/11) : « quand on se fait attraper par un garde, qu'on se fasse un peu ragdoll assez loin pour qu'un autre
-- joueur puisse récupérer l'objet et que le garde parte de l'objet ; il retourne à sa base et si jamais on le récupère, il
-- revient ». À la capture par un vigile de magasin (pas la nuit, ni le policier, ni le conducteur), juste après que
-- l'objet est tombé là où le voleur était (CarryService.Fail « Caught ») : le serveur prend le personnage, coupe ses
-- Motor6D (Shared/Ragdoll), lui donne une vitesse à l'opposé du vigile (CatchRagdoll.Speed) et vers le haut (AirTime s
-- en l'air sur sol plat, Workspace.Gravity), chacune réduite pour s'arrêter à WallMargin studs du premier mur ou plafond ;
-- relevé debout, face au vigile, Time s plus tard (Motor6D, CanCollide, PlatformStand et propriétaire réseau rendus).
-- L'étourdissement (Balance.Guard.CatchStunDuration) et la mise en scène (CatchScene) ne changent pas. L'Attachment
-- GuardKnockback est posé comme avant (sans poussée) : son client joue Knockback puis Stunned (ChaseController).
-- Le retour du vigile (CatchRagdoll.GuardReturns) est décidé par GuardService à la fin de Catch.
-- a537 (L-501, Clément 28/11 « Ragdoll seul », Features.GuardCatchRagdollOnly / …Dev) : l'Attachment porte l'attribut
-- RagdollOnly (posé avant d'entrer dans le personnage, il arrive avec lui chez le client) ; ChaseController ne joue alors
-- pas Knockdown, et joue GetUp quand l'Attachment s'en va, retiré au relevé APRÈS que les Motor6D sont remis.
-- GuardService n'envoie pas non plus la mise en scène (CatchScene).
-- a600 (02/12, Features.CatchThrowV2 / …Dev, premier aperçu ; valeurs Config/Guards.CatchRagdoll.V2) : `impact` donne la
-- vitesse horizontale réelle du vigile au choc et sa vitesse de zone ; la vitesse de projection (ThrowSpeed) en suit le
-- rapport, interpolée entre les points V2.Points et bornée, avec V2.AirTime s en l'air ; la réduction devant un mur ou
-- sous un plafond (Velocity) ne change pas. Le torse bascule dès le choc (V2.TipSpeed, autour de l'horizontale
-- perpendiculaire à la projection : racine et UpperTorso tournent, les membres reçoivent la vitesse qui va avec sans
-- tourner sur eux-mêmes) ; seules les 15 pièces du corps R15 heurtent le décor (Shared/Ragdoll, BodyOnly), rendues au
-- relevé. Interrupteur coupé : `impact` est ignoré, tout se fait comme avant.
--
-- API :
--   CatchRagdoll.On() -> boolean
--   CatchRagdoll.GuardReturns() -> boolean          à la fin de Catch, il rentre au lieu de garder l'objet tombé
--   CatchRagdoll.RagdollOnly() -> boolean           a537 : à la capture en ragdoll, ni Knockdown ni CatchScene
--   CatchRagdoll.V2On() -> boolean                  a600 : Features.CatchThrowV2 (…Dev)
--   CatchRagdoll.ThrowSpeed(speed, reference?) -> number   a600 : vitesse horizontale de projection (avant les murs)
--   CatchRagdoll.ThrowDirection(impact?, away) -> (Vector3, string)   V2 (03/12) : élan du porteur, sinon arrivée du vigile
--   CatchRagdoll.Forward(direction, away, source) -> (Vector3, string)   10/12 (CatchThrowForward) : jamais vers le vigile
--   CatchRagdoll.Velocity(root, direction, params, speed?, air?) -> Vector3
--   CatchRagdoll.Throw(player, from, antiCheat, cue, impact?) -> boolean   false : rien fait (module, personnage, déjà au sol ; RagdollStateFix : dans un autre ragdoll)
--   CatchRagdoll.IsDown(player) -> boolean

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local GlassThrow = require(Shared.Config.GlassThrow) :: any
local Ragdoll = require(Shared.Ragdoll) :: any
local Switch = require(script.Parent.Switch) :: any
-- Cantin 09/12 (Features.RagdollCap) : plafond commun des projections ; absent (faux arbres des bancs) : comme avant.
local RagdollCap: any = (function(): any
	local module = Shared:FindFirstChild("RagdollCap")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local SWITCH = "GuardCatchRagdoll"
local ONLY_SWITCH = "GuardCatchRagdollOnly" -- a537 (L-501)
local ONLY_ATTRIBUTE = "RagdollOnly" -- a537 : même nom dans ChaseController (client)
local V2_SWITCH = "CatchThrowV2" -- a600
local FORWARD_SWITCH = "CatchThrowForward" -- Cantin 10/12 (bug 4) : projection jamais vers le vigile
local STATE_FIX_SWITCH = "RagdollStateFix" -- audit 13/12 n° 8 : pas de ragdoll par-dessus celui de la batte ou de la vitre
local RAGDOLL_NAME = "GuardRagdoll" -- pièces posées par Shared/Ragdoll pour ce module
local ACTIVE_GUARDS = "ActiveGuards" -- vigiles en jeu (GuardService), ignorés par les rayons
local GROUND_NEAR = 2.5 -- a600 : racine à moins de tant de studs du sol en descendant = premier contact (mesure)
local DEFAULT_GRAVITY = 196.2 -- Workspace.Gravity illisible (faux Roblox)
local LAND_LIFT = 0.2 -- relevé posé LAND_LIFT studs au-dessus du sol (comme BatService)
local LAND_RAY_DOWN = 30

type Down = {
	Player: Player,
	Character: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Joints: { any },
	Collide: { [BasePart]: boolean },
	PlatformStand: boolean,
	Look: Vector3,
	Cue: Instance?, -- a537 : signal du client, retiré au relevé (après les Motor6D)
	Start: Vector3?, -- a600 : place de la racine au départ du vol V2 (mesures [CatchThrowV2] dans la sortie)
}

-- a600 : vitesse horizontale du vigile au choc (studs/s) et sa vitesse de poursuite de zone (studs/s).
-- V2 (03/12) : Runner = vitesse de la racine du porteur juste avant la capture, Guard = celle du vigile (directions).
export type Impact = { Speed: number, Reference: number?, Runner: Vector3?, Guard: Vector3? }

local down: { [Player]: Down } = {}

local CatchRagdoll = {}

local function cfg(): any
	return Guards.CatchRagdoll
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function gravity(): number
	local ok, g = pcall(function(): number
		return Workspace.Gravity
	end)
	return if ok and type(g) == "number" and g > 0 then g else DEFAULT_GRAVITY
end

local function rayParams(character: Model): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list: { Instance } = { character }
	local guards = Workspace:FindFirstChild(ACTIVE_GUARDS)
	if guards then
		table.insert(list, guards)
	end
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	params.IgnoreWater = true
	return params
end

local function obstacle(origin: Vector3, ray: Vector3, params: RaycastParams): number?
	local hit = Workspace:Raycast(origin, ray, params)
	return if hit then (hit.Position - origin).Magnitude else nil
end

-- Vitesse de la projection : Speed à l'horizontale, et vers le haut de quoi rester AirTime s en l'air sur sol plat ;
-- chacune réduite pour s'arrêter à WallMargin du premier mur ou plafond (même calcul que la batte, a503).
-- a600 : `speedOverride` et `airOverride` (V2) remplacent Speed et AirTime ; absents : comme avant.
function CatchRagdoll.Velocity(root: BasePart, direction: Vector3, params: RaycastParams, speedOverride: number?, airOverride: number?): Vector3
	local c = cfg()
	local g = gravity()
	local air = math.max(airOverride or c.AirTime, 1e-3)
	local margin = c.WallMargin
	local speed = speedOverride or c.Speed
	local wall = if speed > 0 then obstacle(root.Position, direction * (speed * air + margin), params) else nil
	if wall then
		speed = math.max(wall - margin, 0) / air
	end
	local up = g * air / 2
	local peak = up * up / (2 * g)
	local ceiling = if peak > 0 then obstacle(root.Position, Vector3.new(0, peak + margin, 0), params) else nil
	if ceiling then
		up = math.sqrt(2 * g * math.max(ceiling - margin, 0))
	end
	return direction * speed + Vector3.new(0, up, 0)
end

function CatchRagdoll.On(): boolean
	return Switch.On(SWITCH)
end

function CatchRagdoll.GuardReturns(): boolean
	return CatchRagdoll.On() and cfg().GuardReturns == true
end

function CatchRagdoll.RagdollOnly(): boolean
	return CatchRagdoll.On() and Switch.On(ONLY_SWITCH)
end

function CatchRagdoll.V2On(): boolean
	return Switch.On(V2_SWITCH)
end

-- a600 : vitesse horizontale de projection pour un vigile à `speed` studs/s au choc, de vitesse de zone `reference`
-- (V2.DefaultReference si absente) : ratio = speed ÷ reference, interpolé entre les points de V2.Points (par ratio
-- croissant), borné au premier et au dernier point.
-- V2 (03/12) : les points donnent une portée (Distance, studs) ; la vitesse rendue vaut Distance ÷ V2.AirTime.
function CatchRagdoll.ThrowSpeed(speed: number, reference: number?): number
	local v2 = cfg().V2
	local points = v2.Points
	local air = math.max(v2.AirTime, 1e-3)
	local ref = if type(reference) == "number" and reference > 0 then reference else v2.DefaultReference
	local ratio = if type(speed) == "number" and speed == speed and speed > 0 then speed / ref else 0
	local first, last = points[1], points[#points]
	if ratio <= first.Ratio then
		return first.Distance / air
	end
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if ratio <= b.Ratio then
			return (a.Distance + (b.Distance - a.Distance) * (ratio - a.Ratio) / (b.Ratio - a.Ratio)) / air
		end
	end
	return last.Distance / air
end

-- V2 (03/12, Cantin : garder l'élan du joueur) : direction horizontale de la projection et sa source. Le déplacement du
-- porteur (impact.Runner) s'il va à V2.RunnerMinSpeed au moins ; sinon l'arrivée du vigile (impact.Guard) s'il va à
-- V2.GuardMinSpeed au moins ; sinon `away` (du vigile vers le joueur, comme avant).
function CatchRagdoll.ThrowDirection(impact: Impact?, away: Vector3): (Vector3, string)
	local v2 = cfg().V2
	local function usable(v: Vector3?, min: number): Vector3?
		if v == nil then
			return nil
		end
		local h = flat(v :: Vector3)
		local m = h.Magnitude
		return if m == m and m >= math.max(min, 1e-3) then h.Unit else nil
	end
	local runner = if impact then usable(impact.Runner, v2.RunnerMinSpeed) else nil
	if runner then
		return CatchRagdoll.Forward(runner, away, "élan du porteur")
	end
	local guard = if impact then usable(impact.Guard, v2.GuardMinSpeed) else nil
	if guard then
		return CatchRagdoll.Forward(guard, away, "arrivée du vigile")
	end
	return away, "du vigile vers le joueur"
end

-- Cantin 10/12 (Features.CatchThrowForward / …Dev ; bug 4 de docs/claude/notes/2026-12-10_poursuite-bugs.md : « direction =
-- élan du porteur, écart de 162° avec du vigile vers le joueur ») : un porteur attrapé en revenant vers le vigile (demi-tour,
-- croisement) a un élan tourné vers lui ; la V2 le projetait dans cet élan, donc vers le vigile ou derrière lui. Allumé :
-- la part de `direction` qui va vers le vigile (contre `away`, unitaire, du vigile vers le joueur) est retournée, la part de
-- côté gardée (rebond sur le vigile) : 162° devient 18°, 100° devient 80°, jamais plus de 90°. Direction déjà vers
-- l'avant, ou interrupteur coupé : `direction` et `source`, exactement.
function CatchRagdoll.Forward(direction: Vector3, away: Vector3, source: string): (Vector3, string)
	if not Switch.On(FORWARD_SWITCH) then
		return direction, source
	end
	local along = direction:Dot(away)
	if along == along and along < 0 then
		local mirrored = direction - away * (2 * along)
		if mirrored.Magnitude > 1e-3 then
			return mirrored.Unit, `{source}, retournée vers l'avant`
		end
		return away, `{source}, retournée vers l'avant`
	end
	return direction, source
end

-- a600 : vitesses posées au départ du vol V2. Chaque membre reçoit la vitesse du corps plus celle de la bascule à sa
-- place (spin × écart à la racine), sans tourner sur lui-même ; puis UpperTorso (avec la tête, soudée par le Neck) et
-- enfin la racine (soudée au LowerTorso par Root) reçoivent en plus la rotation `spin` (posés en dernier : ils
-- remplacent ce que la tête et le LowerTorso ont donné à leur assemblage). Les autres pièces (accessoires, aura, outil)
-- sont soudées à une pièce du corps et suivent son assemblage.
local function launchV2(character: Model, root: BasePart, velocity: Vector3, spin: Vector3)
	local center = root.Position
	local upper: BasePart? = nil
	for _, part in Ragdoll.BodyParts(character) do
		if part.Anchored then
			continue
		end
		if part.Name == "UpperTorso" then
			upper = part
		else
			part.AssemblyLinearVelocity = velocity + spin:Cross(part.Position - center)
		end
	end
	if upper then
		upper.AssemblyLinearVelocity = velocity + spin:Cross(upper.Position - center)
		upper.AssemblyAngularVelocity = spin
	end
	if not root.Anchored then
		root.AssemblyLinearVelocity = velocity
		root.AssemblyAngularVelocity = spin
	end
end

function CatchRagdoll.IsDown(player: Player): boolean
	return down[player] ~= nil
end

-- Relevé (`landed`) ou fin interrompue (mort, départ, personnage changé) : tout est rendu comme avant.
local function standUp(state: Down, landed: boolean, antiCheat: any)
	if down[state.Player] ~= state then
		return
	end
	down[state.Player] = nil
	local player, character, root, humanoid = state.Player, state.Character, state.Root, state.Humanoid
	Ragdoll.Restore(state)
	local alive = character.Parent ~= nil and humanoid.Health > 0
	if alive then
		humanoid.PlatformStand = state.PlatformStand
	end
	local start = state.Start
	if start and landed then
		-- a600 : mesure pour le jugement en jeu (T-457), avant que le relevé ne repose le personnage.
		print(string.format("[CatchThrowV2] %s : distance finale %.1f studs", player.Name, flat(root.Position - start).Magnitude))
	end
	if landed and alive and player.Parent == Players and player.Character == character then
		local ground = Workspace:Raycast(root.Position + Vector3.new(0, 2, 0), Vector3.new(0, -LAND_RAY_DOWN, 0), rayParams(character))
		local hip = if humanoid.RigType == Enum.HumanoidRigType.R15 then humanoid.HipHeight else 2
		local position = if ground then ground.Position + Vector3.new(0, hip + root.Size.Y / 2 + LAND_LIFT, 0) else root.Position
		if antiCheat then
			pcall(antiCheat.Allow, player, 0, "GuardService (relevé du ragdoll de la capture)")
		end
		local look = if state.Look.Magnitude > 1e-3 then state.Look else Vector3.new(0, 0, -1)
		character:PivotTo(CFrame.lookAt(position, position + look) * root.CFrame:ToObjectSpace(character:GetPivot()))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
	end
	if character.Parent ~= nil then
		Ragdoll.SetOwner(character, if player.Parent == Players then player else nil)
	end
	local cue = state.Cue
	if cue then
		state.Cue = nil
		cue:Destroy() -- a537 : le client joue GetUp à ce moment (RagdollOnly), Motor6D déjà remis
	end
end

-- Le voleur attrapé part en ragdoll à l'opposé de `from` (la place du vigile). `cue` : nom de l'Attachment posé dans
-- son HumanoidRootPart pour son client (GuardKnockback), retiré au relevé. `impact` (a600) : lu seulement sous
-- Features.CatchThrowV2 ; absent avec l'interrupteur allumé, la poursuite ordinaire (ratio 1).
function CatchRagdoll.Throw(player: Player, from: Vector3, antiCheat: any, cue: string?, impact: Impact?): boolean
	local character = player.Character
	if character == nil or down[player] ~= nil or player.Parent ~= Players then
		return false
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return false
	end
	-- Audit 13/12 n° 8 (Features.RagdollStateFix / …Dev) : déjà au sol dans le ragdoll de la batte ou de la vitre
	-- (PlatformStand posé par le serveur) ; un second ragdoll garderait cet état et le rendrait à son relevé, après celui
	-- de l'autre : figé jusqu'au Reset. Rien ici : la capture garde étourdissement, objet, scène et poussée de secours.
	if Switch.On(STATE_FIX_SWITCH) and humanoid.PlatformStand then
		return false
	end
	local body = root :: BasePart
	local away = flat(body.Position - from)
	if away.Magnitude < 1e-3 then
		away = flat(body.CFrame.LookVector)
	end
	local direction = if away.Magnitude > 1e-3 then away.Unit else Vector3.new(0, 0, 1)
	local source = "du vigile vers le joueur"
	if CatchRagdoll.V2On() then -- V2 (03/12) : élan du porteur, repli sur l'arrivée du vigile
		direction, source = CatchRagdoll.ThrowDirection(impact, direction)
	end
	local c = cfg()
	local state: Down = {
		Player = player,
		Character = character,
		Root = body,
		Humanoid = humanoid,
		Joints = {},
		Collide = {},
		PlatformStand = humanoid.PlatformStand,
		Look = -direction,
	}
	down[player] = state
	if antiCheat then
		pcall(antiCheat.Allow, player, (if CatchRagdoll.V2On() then c.V2.MaxTime else c.Time) + 0.5, "GuardService (ragdoll de la capture)") -- déplacement du code (DEV-060)
	end
	local v2 = CatchRagdoll.V2On() -- a600
	Ragdoll.Apply(character, body, {
		Name = RAGDOLL_NAME,
		UpperAngle = GlassThrow.RagdollUpperAngle,
		Twist = GlassThrow.RagdollTwist,
		BodyOnly = v2,
	}, state)
	humanoid.PlatformStand = true
	pcall(function()
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end)
	Ragdoll.SetOwner(character, nil) -- le serveur simule le vol
	if v2 then
		local throwSpeed = if impact then CatchRagdoll.ThrowSpeed(impact.Speed, impact.Reference) else CatchRagdoll.ThrowSpeed(1, 1)
		local velocity = CatchRagdoll.Velocity(body, direction, rayParams(character), throwSpeed, c.V2.AirTime)
		if RagdollCap then
			velocity = RagdollCap.Clamp(velocity)
		end
		launchV2(character, body, velocity, Vector3.yAxis:Cross(direction) * c.V2.TipSpeed)
		-- a600 : mesures dans la sortie du serveur, pour le jugement en jeu (T-457) : vitesse du vigile au choc, projection
		-- prévue et gardée après les murs, puis distance au premier contact avec le sol (racine à moins de GROUND_NEAR
		-- studs au-dessus du sol en descendant, à ±1 stud près) et distance finale (au relevé, standUp).
		local start = body.Position
		state.Start = start
		local reference = if impact and impact.Reference then impact.Reference else c.V2.DefaultReference
		print(string.format("[CatchThrowV2] %s : vigile à %.1f studs/s au choc (vitesse de zone %.1f, rapport %.2f), projection %.1f studs/s, %.1f après les murs",
			player.Name, if impact then impact.Speed else 0, reference, if impact then impact.Speed / reference else 0, throwSpeed, flat(velocity).Magnitude))
		local runner = if impact and impact.Runner then flat(impact.Runner).Magnitude else 0
		print(string.format("[CatchThrowV2] %s : direction = %s (porteur à %.1f studs/s), écart de %.0f° avec « du vigile vers le joueur », sommet ≈ %.1f studs",
			player.Name, source, runner, math.deg(math.acos(math.clamp(direction:Dot(if away.Magnitude > 1e-3 then away.Unit else direction), -1, 1))),
			velocity.Y * velocity.Y / (2 * gravity())))
		local params = rayParams(character)
		task.spawn(function()
			local t0 = os.clock()
			while down[player] == state and os.clock() - t0 < c.Time do
				task.wait()
				if os.clock() - t0 > 0.1 and body.AssemblyLinearVelocity.Y <= 0
					and Workspace:Raycast(body.Position, Vector3.new(0, -GROUND_NEAR, 0), params) then
					print(string.format("[CatchThrowV2] %s : premier contact avec le sol à %.1f studs, %.2f s après le choc",
						player.Name, flat(body.Position - start).Magnitude, os.clock() - t0))
					return
				end
			end
		end)
	else
		local velocity = CatchRagdoll.Velocity(body, direction, rayParams(character))
		if RagdollCap then
			velocity = RagdollCap.Clamp(velocity)
		end
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") and not (part :: BasePart).Anchored then
				(part :: BasePart).AssemblyLinearVelocity = velocity
			end
		end
	end
	if RagdollCap then
		-- Cantin 09/12 : vitesses bornées et corps arrêté à MaxDistance studs du départ, tant qu'il est au sol.
		RagdollCap.Watch(character, body, function(): boolean
			return down[player] == state
		end, player.Name)
	end
	if cue then
		local signal = Instance.new("Attachment")
		signal.Name = cue
		if CatchRagdoll.RagdollOnly() then
			signal:SetAttribute(ONLY_ATTRIBUTE, true)
		end
		signal.Parent = body
		state.Cue = signal -- retiré par standUp (relevé, mort, départ), après les Motor6D
	end
	if v2 then
		-- Cantin (05/12, T-457) : relevé une fois la glissade finie (Config/Guards.CatchRagdoll.V2.StillSpeed et MaxTime).
		task.spawn(function()
			local t0 = os.clock()
			task.wait(c.Time)
			while down[player] == state and os.clock() - t0 < c.V2.MaxTime and flat(body.AssemblyLinearVelocity).Magnitude > c.V2.StillSpeed do
				task.wait(0.1)
			end
			standUp(state, true, antiCheat)
		end)
	else
		task.delay(c.Time, function()
			standUp(state, true, antiCheat)
		end)
	end
	return true
end

Players.PlayerRemoving:Connect(function(player: Player)
	local state = down[player]
	if state then
		standUp(state, false, nil)
	end
end)

return CatchRagdoll
