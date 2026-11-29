-- Prototype : l'ouverture du colis comme la casse de la vitre (29/11, chef VFX et son, demande de Clément :
-- « je veux exactement la même chose, mais pour l'ouverture des boîtes »). Référence pour Cantin, pas du code du jeu.
-- Modèle suivi : tools/clement/vitre_creuse_prototype.luau (creux validé le 08/11) et la casse de ShatterController.
--   Chaque coup : GeometryService:FragmentAsync creuse pour de vrai la face frappée du colis (un creux en cuvette, plus
--   large et plus profond à chaque coup, avec ses propres points) ; les morceaux arrachés sont des éclats de la matière
--   du colis qui volent, rebondissent sur le sol et s'effacent. Les pièces de décor du colis (bandes, coins) touchées
--   sautent entières. En plus, un petit nuage de poussière (smoke_main), rien d'autre.
--   Dernier coup : le colis pré-fracturé (BOX_<Rareté>_Fractured, Shard_01..NN) remplace la caisse creusée, flash à la
--   couleur de rareté (les éclats en Neon 0,07 s, une PointLight, une ColorCorrection sur la caméra), arrêt sur image
--   de 0,08 s, puis les vrais morceaux partent, rebondissent et s'effacent ; paillettes de rareté ; l'objet jaillit.
-- Tout est simulé à la main (pièces ancrées, gravité, rebond sur le sol par rayon), comme les éclats de la vitre du jeu :
-- ça marche en Edit comme en Play. Rien n'est laissé : tout va dans _PROTO_FX_OUVERTURE/Live, la caisse est remise.
-- Usage (barre de commande ou execute_luau, en Edit, après fx_unbox_v2_proto.luau qui pose le décor et Caisse_Test) :
--   local run = <ce fichier>; run("Rare"); run("Legendary")
-- Colis pré-fracturé : celui du chef 3D (BOX_Rare_Fractured, 16 Parts simples, Assets/Boxes/Fractured ou
-- Workspace/_PROTO_STUDS/Colis/PROTO_Rare_Fractured ; décision du Chef de projet, 29/11) s'il est posé : il remplace la caisse dès le premier
-- coup et ses deux rabats (Kind = Rabat) sont creusés ; sinon une version temporaire générée par FragmentAsync dans
-- ServerStorage/_PROTO_FX_OUVERTURE. Version légère (LIGHT) : seulement Shard_01 à Shard_08.
local GS = game:GetService("GeometryService")
local TweenService = game:GetService("TweenService")
local ServerStorage = game:GetService("ServerStorage")

local LIGHT = false -- version légère (téléphone)
local CFG = {
	-- creux (en studs : le colis fait environ 1,8 × 1,0 × 1,3)
	R0 = 0.24, RGrow = 0.42, PerHit = 0.05, RMax = 0.68,
	DepthMin = 0.1, DepthGrow = 0.32, DepthPerHit = 0.03, DepthMax = 0.45,
	Bowl = 0.6,
	SitesPerArea = 30, MinSites = if LIGHT then 4 else 6, MaxSites = if LIGHT then 9 else 16,
	Ring = if LIGHT then { 8, 10 } else { 10, 16 },
	MinChip = 0.06, -- éclat plus petit : jeté (illisible)
	-- éclats des coups
	Gravity = 140, Out = { 4, 9 }, Side = { 2, 5 }, Up = { 9, 17 }, Spin = { 8, 22 },
	Bounce = 0.35, Friction = 0.55, Settle = 2.5,
	ChipLife = 1.2, ChipFade = 0.4, MaxDebris = if LIGHT then 40 else 120,
	Puff = if LIGHT then 2 else 5,
	-- casse
	Shards = if LIGHT then 8 else 14,
	Freeze = 0.08, FlashNeon = 0.07, FlashLight = 10, FlashRange = 16, FlashTime = 0.35,
	ShardSpeed = { 7, 12 }, ShardUp = { 14, 22 }, ShardSpin = { 4, 12 },
	ShardLife = 1.5, ShardFade = 0.8,
	Sparkles = if LIGHT then 10 else 28, Dust = if LIGHT then 3 else 8,
	HitInterval = 0.55,
}
local RARITY = { -- Config/Rarities
	Common = Color3.fromHex("#B0B7C3"), Uncommon = Color3.fromHex("#2FE08F"), Rare = Color3.fromHex("#2F9BFF"),
	Epic = Color3.fromHex("#A855F7"), Legendary = Color3.fromHex("#FFC21A"), Mythic = Color3.fromHex("#FF3B5C"),
	Secret = Color3.fromHex("#FF3B3B"), Divine = Color3.fromHex("#FFE9A8"),
}
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local rng = Random.new()

local P = workspace:WaitForChild("_PROTO_FX_OUVERTURE")
local box: Model = P.Decor.Caisse_Test
local log: { string } = {}

-- La pièce principale du colis (la plus grosse) : c'est elle qu'on creuse, remplacée par une Part simple
-- (FragmentAsync coûte bien plus cher sur un MeshPart). Les autres pièces sont du décor qui saute entier.
local function partsOf(m: Instance): { BasePart }
	local t = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then table.insert(t, d) end
	end
	return t
end
local function volume(p: BasePart): number return p.Size.X * p.Size.Y * p.Size.Z end
local function bodyOf(m: Model): BasePart
	local best, bv = nil, -1
	for _, p in partsOf(m) do
		if volume(p) > bv then best, bv = p, volume(p) end
	end
	return best
end
local function copyLook(dst: BasePart, src: BasePart)
	dst.Anchored = true
	dst.CanCollide = false
	dst.CanQuery = false
	dst.CanTouch = false
	dst.CastShadow = false
	dst.Material = src.Material
	dst.MaterialVariant = src.MaterialVariant
	dst.Color = src.Color
	dst.Reflectance = src.Reflectance
	dst.Transparency = src.Transparency
end
local function proxyOf(body: BasePart, parent: Instance?): Part
	local p = Instance.new("Part")
	p.Name = "Corps"
	p.Size = body.Size
	p.CFrame = body.CFrame
	copyLook(p, body)
	p.Parent = parent
	return p
end

-- Colis pré-fracturé temporaire (en attendant le chef 3D) : la Part simple découpée en N morceaux de Voronoi,
-- Shard_01 au centre du dessus (là où on frappe). Rangé dans ServerStorage/_PROTO_FX_OUVERTURE, posé à la place
-- exacte de la caisse de test.
local function fractured(body: BasePart): Model
	local store = ServerStorage:FindFirstChild("_PROTO_FX_OUVERTURE")
	if not store then
		store = Instance.new("Folder")
		store.Name = "_PROTO_FX_OUVERTURE"
		store.Parent = ServerStorage
	end
	local name = box.Name .. "_Fractured"
	local old = store:FindFirstChild(name)
	if old and old:GetAttribute("Shards") == CFG.Shards and old:GetAttribute("At") == body.CFrame then
		return old
	end
	if old then old:Destroy() end
	local src = proxyOf(body, workspace)
	local cf, h = body.CFrame, body.Size / 2
	local sites = { cf:PointToWorldSpace(Vector3.new(0, h.Y * 0.55, 0)) }
	for _ = 2, CFG.Shards do
		table.insert(sites, cf:PointToWorldSpace(Vector3.new(
			rng:NextNumber(-0.9, 0.9) * h.X, rng:NextNumber(-0.9, 0.9) * h.Y, rng:NextNumber(-0.9, 0.9) * h.Z)))
	end
	local t0 = os.clock()
	local res = GS:FragmentAsync(src, sites, { CollisionFidelity = Enum.CollisionFidelity.Box })
	local m = Instance.new("Model")
	m.Name = name
	for _, item in res do
		local inst = item.Instance
		inst.Name = string.format("Shard_%02d", item.Index)
		copyLook(inst, body)
		inst.Parent = m
	end
	src:Destroy()
	m:SetAttribute("Shards", CFG.Shards)
	m:SetAttribute("At", body.CFrame)
	m.Parent = store
	table.insert(log, string.format("pré-fracture : %d morceaux, %.0f ms", #m:GetChildren(), (os.clock() - t0) * 1000))
	return m
end

-- Les morceaux rendus par FragmentAsync gardent le CFrame de la pièce d'origine : leur vrai centre est ExtentsCFrame
-- (vu le 29/11). Tout ce qui parle de position (bord, direction, rotation) passe par geom().
local function geom(p: BasePart): CFrame
	local ok, e = pcall(function() return p.ExtentsCFrame end)
	return if ok and e then e else p.CFrame
end

-- Simulation des morceaux : pièces ancrées, gravité, rebond sur le sol (rayon vers le bas au lancement), effacement.
type Piece = { part: BasePart, off: CFrame, pos: Vector3, rot: CFrame, v: Vector3, spin: Vector3, ground: number, t0: number,
	life: number, fade: number, base: number, rest: boolean }
local S = { pieces = {} :: { Piece }, frozenUntil = 0, running = false }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { P.Decor.Sol }
local function groundAt(p: Vector3): number
	local hit = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -40, 0), rayParams)
	return if hit then hit.Position.Y else p.Y - 40
end
local function halfHeight(rot: CFrame, size: Vector3): number
	return (math.abs(rot.XVector.Y) * size.X + math.abs(rot.YVector.Y) * size.Y + math.abs(rot.ZVector.Y) * size.Z) / 2
end
local function step()
	local last = os.clock()
	while #S.pieces > 0 do
		task.wait()
		local now = os.clock()
		local dt = math.min(now - last, 1 / 20)
		last = now
		local frozen = now < S.frozenUntil
		for i = #S.pieces, 1, -1 do
			local p = S.pieces[i]
			if frozen then p.t0 += dt; continue end
			local age = now - p.t0
			if age > p.life + p.fade or not p.part.Parent then
				p.part:Destroy()
				table.remove(S.pieces, i)
				continue
			end
			if not p.rest then
				p.v += Vector3.new(0, -CFG.Gravity * dt, 0)
				local pos = p.pos + p.v * dt
				p.rot = CFrame.fromAxisAngle(if p.spin.Magnitude > 1e-4 then p.spin.Unit else Vector3.yAxis, p.spin.Magnitude * dt) * p.rot
				local hh = halfHeight(p.rot, p.part.Size)
				if pos.Y - hh < p.ground and p.v.Y < 0 then
					pos = Vector3.new(pos.X, p.ground + hh, pos.Z)
					p.v = Vector3.new(p.v.X * CFG.Friction, -p.v.Y * CFG.Bounce, p.v.Z * CFG.Friction)
					p.spin *= 0.5
					if p.v.Magnitude < CFG.Settle then p.rest = true end
				end
				p.pos = pos
			end
			p.part.CFrame = CFrame.new(p.pos) * p.rot * p.off
			if age > p.life then
				p.part.Transparency = p.base + (1 - p.base) * math.clamp((age - p.life) / p.fade, 0, 1)
			end
		end
	end
	S.running = false
end
local function launch(part: BasePart, v: Vector3, spin: Vector3, life: number, fade: number, ground: number?)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	local g = geom(part)
	table.insert(S.pieces, { part = part, off = g:ToObjectSpace(part.CFrame), pos = g.Position, rot = g.Rotation, v = v, spin = spin,
		ground = ground or groundAt(g.Position), t0 = os.clock(), life = life, fade = fade, base = part.Transparency, rest = false })
	while #S.pieces > CFG.MaxDebris do
		local oldest = table.remove(S.pieces, 1)
		if oldest then oldest.part:Destroy() end
	end
	if not S.running then
		S.running = true
		task.spawn(step)
	end
end

local function emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	for k, v in props do (e :: any)[k] = v end
	e.Parent = parent
	return e
end
local function holderAt(cf: CFrame, parent: Instance, life: number): Part
	local h = Instance.new("Part")
	h.Name = "Emetteur"
	h.Anchored = true
	h.CanCollide = false
	h.CanQuery = false
	h.CanTouch = false
	h.Transparency = 1
	h.Size = Vector3.new(0.2, 0.2, 0.2)
	h.CFrame = cf
	h.Parent = parent
	task.delay(life, function() h:Destroy() end)
	return h
end
-- poussière de bois au point frappé, vers l'extérieur de la face
local function puff(point: Vector3, outward: Vector3, color: Color3, live: Instance)
	local h = holderAt(CFrame.lookAt(point + outward * 0.1, point + outward * 2), live, 1.2)
	local light = color:Lerp(Color3.new(1, 1, 1), 0.55)
	emitter(h, {
		Texture = SMOKE, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(55, 55),
		Speed = NumberRange.new(1.5, 4), Drag = 4, Lifetime = NumberRange.new(0.35, 0.6),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1.3) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(light), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
	}):Emit(CFG.Puff)
end

-- Repère de la face frappée : Z sort de la face, X et Y dans son plan ; taille de la Part vue dans ce repère.
local AXES = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
local function faceFrame(cf: CFrame, size: Vector3, point: Vector3): (CFrame, Vector3)
	local lp = cf:PointToObjectSpace(point)
	local best, bk = Vector3.yAxis, -math.huge
	for _, a in AXES do
		local half = size:Dot(a) / 2
		local k = math.abs(lp:Dot(a)) / half
		if k > bk then bk, best = k, a * (if lp:Dot(a) >= 0 then 1 else -1) end
	end
	local up = if math.abs(best.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
	local rot = CFrame.lookAt(Vector3.zero, -best, up) -- ZVector = best
	local function along(v: Vector3): number
		return math.abs(v.X) * size.X + math.abs(v.Y) * size.Y + math.abs(v.Z) * size.Z
	end
	return cf * rot, Vector3.new(along(rot.XVector), along(rot.YVector), along(rot.ZVector))
end

-- Points de découpe (comme la vitre) : chaque éclat a un point à mi-profondeur et un « plancher » plus bas dans le
-- groupe 1 (le reste du colis) ; un anneau autour borde le creux ; des points loin dehors ferment le reste.
local function carveSites(fcf: CFrame, fsize: Vector3, lx: number, ly: number, r: number, D: number, pierce: boolean)
	local z0 = fsize.Z / 2
	local sites = { {} }
	local outer = sites[1]
	local n = math.clamp(math.floor(r * r * CFG.SitesPerArea + 0.5), CFG.MinSites, CFG.MaxSites)
	for _ = 1, n do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = r * math.sqrt(rng:NextNumber())
		local Di = if pierce then D else math.min(D * (1 - CFG.Bowl * (d / r) ^ 2) * rng:NextNumber(0.85, 1.1), fsize.Z * 0.6)
		local x, y = lx + d * math.cos(a), ly + d * math.sin(a)
		table.insert(sites, fcf:PointToWorldSpace(Vector3.new(x, y, z0 - Di * 0.45)))
		table.insert(outer, fcf:PointToWorldSpace(Vector3.new(x + rng:NextNumber(-0.02, 0.02), y + rng:NextNumber(-0.02, 0.02), z0 - Di * 1.55)))
	end
	local ring = math.clamp(math.floor(r * 20 + 0.5), CFG.Ring[1], CFG.Ring[2])
	local rot = rng:NextNumber(0, math.pi * 2)
	local zr = z0 - D * (1 - CFG.Bowl) * 0.45
	for i = 1, ring do
		local a = rot + (i + rng:NextNumber(-0.35, 0.35)) / ring * math.pi * 2
		local d = r * rng:NextNumber(1.3, 1.6)
		table.insert(outer, fcf:PointToWorldSpace(Vector3.new(lx + d * math.cos(a), ly + d * math.sin(a), zr)))
	end
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		table.insert(outer, fcf:PointToWorldSpace(Vector3.new(c[1] * fsize.X, c[2] * fsize.Y, 0)))
	end
	table.insert(outer, fcf:PointToWorldSpace(Vector3.new(0, 0, -fsize.Z)))
	return sites
end

local function boxDistance(p: BasePart, point: Vector3): number
	local l = geom(p):PointToObjectSpace(point)
	local h = p.Size / 2
	local c = Vector3.new(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z))
	return (l - c).Magnitude
end

local function run(rarity: string, opts: { cameraFlash: boolean? }?)
	local o = opts or {}
	local color = RARITY[rarity] or RARITY.Rare
	local live = P:FindFirstChild("Live") or Instance.new("Folder")
	live.Name = "Live"
	live.Parent = P
	local saved: { [BasePart]: number } = {}
	for _, p in partsOf(box) do saved[p] = p.Transparency end
	local body = box:FindFirstChild("Body", true) or bodyOf(box)
	-- Le colis pré-fracturé du chef 3D (BOX_<Rareté>_Fractured, 16 Parts simples Shard_NN avec l'attribut Kind) s'il est
	-- posé ; sinon la version temporaire générée ici. Avec celui du chef 3D, il remplace la caisse dès le premier coup
	-- (même taille, même pivot, mêmes couleurs : le changement ne se voit pas) et ce sont ses rabats qu'on creuse ;
	-- au dernier coup, ses morceaux partent tels quels.
	local pilotSrc = (function()
		local f = game.ReplicatedStorage.Assets:FindFirstChild("Boxes")
		f = f and f:FindFirstChild("Fractured")
		local m = f and f:FindFirstChild("BOX_Rare_Fractured")
		if m then return m end
		local st = workspace:FindFirstChild("_PROTO_STUDS")
		local c = st and st:FindFirstChild("Colis")
		return c and (c:FindFirstChild("BOX_Rare_Fractured") or c:FindFirstChild("PROTO_Rare_Fractured"))
	end)()
	local cut = if pilotSrc then nil else fractured(body)
	-- Ce qu'on creuse : les deux battants du couvercle (Slab, fins comme une vitre : les coups les percent). Les morceaux
	-- gardés restent dans le colis (dossier _Creux) pour garder son contour (Highlight). Sous le couvercle, une plaque
	-- sombre fait lire les trous comme l'intérieur de la caisse.
	local creux = Instance.new("Folder")
	creux.Name = "_Creux"
	creux.Parent = box
	local states = {}
	local rest: { BasePart } = {} -- les morceaux du pilote qu'on ne creuse pas : ils partent au dernier coup
	local pilot: Model? = nil
	if pilotSrc then
		pilot = pilotSrc:Clone()
		pilot:PivotTo(box:GetPivot())
		pilot.Parent = creux
		for p in saved do p.Transparency = 1 end
		for _, sh in pilot:GetChildren() do
			if not sh:IsA("BasePart") then continue end
			local idx = tonumber(sh.Name:match("%d+")) or 99
			if LIGHT and idx > 8 then sh:Destroy(); continue end -- version légère : les 8 premiers
			if sh:GetAttribute("Kind") == "Cerclage" then sh.Color = color end -- le cerclage à la couleur de la rareté
			if sh:GetAttribute("Kind") == "Rabat" then
				states[sh] = { name = sh.Name, ref = proxyOf(sh, nil), cf = sh.CFrame, size = sh.Size,
					pieces = { sh } :: { BasePart }, radius = 0, depth = 0 }
			else
				table.insert(rest, sh)
			end
		end
	else
		local targets = {}
		for _, d in box:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Slab" then table.insert(targets, d) end
		end
		if #targets == 0 then targets = { body } end
		for _, src in targets do
			states[src] = { name = src.Parent.Name, ref = proxyOf(src, nil), cf = src.CFrame, size = src.Size,
				pieces = { proxyOf(src, creux) } :: { BasePart }, radius = 0, depth = 0 }
			src.Transparency = 1
		end
	end
	local inside = Instance.new("Part")
	inside.Name = "Interieur"
	inside.Size = Vector3.new(body.Size.X - 0.12, 0.02, body.Size.Z - 0.12)
	inside.CFrame = if pilot then box:GetPivot() * CFrame.new(0, 0.87, 0) else body.CFrame * CFrame.new(0, body.Size.Y / 2 + 0.012, 0)
	inside.Color = Color3.fromRGB(46, 28, 16)
	inside.Material = Enum.Material.SmoothPlastic
	copyLook(inside, inside)
	inside.Parent = creux
	local trims: { BasePart } = {} -- les baguettes des battants : elles sautent entières si un coup tombe dessus
	for _, d in box:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Battens" and d.Transparency < 1 then table.insert(trims, d) end
	end
	local center = body.Position

	local function popTrim(p: BasePart, from: Vector3, k: number)
		if p.Transparency >= 1 then return end
		local c = p:Clone()
		for _, d in c:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
		c.Parent = live
		p.Transparency = 1
		local out = p.Position - from
		out = if out.Magnitude > 1e-3 then out.Unit else Vector3.yAxis
		launch(c, out * rng:NextNumber(5, 9) * k + Vector3.new(0, rng:NextNumber(10, 16) * k, 0),
			rng:NextUnitVector() * rng:NextNumber(6, 14), CFG.ChipLife, CFG.ChipFade)
	end

	local function touchesEdge(st, piece: BasePart): boolean
		local hx, hz = st.size.X / 2 - 0.04, st.size.Z / 2 - 0.04
		local half = piece.Size / 2
		for i = 0, 7 do
			local corner = geom(piece):PointToWorldSpace(Vector3.new(
				if i % 2 == 0 then -half.X else half.X,
				if (i // 2) % 2 == 0 then -half.Y else half.Y,
				if i // 4 == 0 then -half.Z else half.Z))
			local l = st.cf:PointToObjectSpace(corner)
			if math.abs(l.X) >= hx or math.abs(l.Z) >= hz then return true end
		end
		return false
	end

	local function targetAt(point: Vector3)
		local best, bd = nil, math.huge
		for _, st in states do
			local l = st.cf:PointToObjectSpace(point)
			local h = st.size / 2
			local d = Vector3.new(math.max(0, math.abs(l.X) - h.X), 0, math.max(0, math.abs(l.Z) - h.Z)).Magnitude
			if d < bd then best, bd = st, d end
		end
		return best
	end

	local function hit(point: Vector3, dmg: number)
		local st = targetAt(point)
		local fcf, fsize = faceFrame(st.cf, st.size, point)
		local pierce = fsize.Z < 0.3 -- pièce fine : le creux la traverse (un trou dans le couvercle)
		local outward = fcf.ZVector
		local lp = fcf:PointToObjectSpace(point)
		local lx = math.clamp(lp.X, -fsize.X / 2 + 0.12, fsize.X / 2 - 0.12)
		local ly = math.clamp(lp.Y, -fsize.Y / 2 + 0.12, fsize.Y / 2 - 0.12)
		local r = math.min(math.max(CFG.R0 + CFG.RGrow * dmg ^ 0.8, st.radius + CFG.PerHit), CFG.RMax)
		local D = if pierce then fsize.Z * 1.35
			else math.min(math.max(math.clamp(CFG.DepthMin + CFG.DepthGrow * dmg ^ 0.9, CFG.DepthMin, CFG.DepthMax), st.depth + CFG.DepthPerHit), CFG.DepthMax)
		st.radius, st.depth = r, D
		local at = fcf:PointToWorldSpace(Vector3.new(lx, ly, fsize.Z / 2))
		puff(at, outward, st.ref.Color, live)
		local sites = carveSites(fcf, fsize, lx, ly, r, D, pierce)
		local kept, chips = {}, {}
		local t0 = os.clock()
		for _, piece in st.pieces do
			if boxDistance(piece, at) > 1.7 * r then table.insert(kept, piece); continue end
			local ok, res = pcall(function()
				return GS:FragmentAsync(piece, sites, { CollisionFidelity = Enum.CollisionFidelity.Box })
			end)
			if not ok or not res then
				table.insert(kept, piece)
				table.insert(log, "FragmentAsync : " .. tostring(res))
				continue
			end
			for _, item in res do
				local inst = item.Instance
				copyLook(inst, st.ref)
				if item.Index == 1 then
					inst.Parent = creux
					table.insert(kept, inst)
				else
					inst.Parent = live
					table.insert(chips, inst)
				end
			end
			piece:Destroy()
		end
		-- comme la vitre : un morceau du battant qui ne touche plus son bord tombe dans la caisse
		local attached = {}
		for _, k in kept do
			if not pierce or touchesEdge(st, k) then
				table.insert(attached, k)
			else
				k.Parent = live
				launch(k, Vector3.new(0, -2, 0), rng:NextUnitVector() * 3, CFG.ChipLife, CFG.ChipFade, inside.Position.Y + 0.01)
			end
		end
		st.pieces = attached
		local thrown = 0
		for _, c in chips do
			if math.min(c.Size.X, c.Size.Y, c.Size.Z) < CFG.MinChip * 0.5 or c.Size.Magnitude < CFG.MinChip * 2 then
				c:Destroy()
				continue
			end
			thrown += 1
			local radial = geom(c).Position - at
			radial -= outward * radial:Dot(outward)
			radial = if radial.Magnitude > 1e-3 then radial.Unit else Vector3.zero
			launch(c, outward * rng:NextNumber(CFG.Out[1], CFG.Out[2]) + radial * rng:NextNumber(CFG.Side[1], CFG.Side[2])
				+ Vector3.new(0, rng:NextNumber(CFG.Up[1], CFG.Up[2]), 0),
				rng:NextUnitVector() * rng:NextNumber(CFG.Spin[1], CFG.Spin[2]), CFG.ChipLife, CFG.ChipFade)
		end
		for _, p in trims do
			if boxDistance(p, at) < r * 0.6 then popTrim(p, at, 0.7) end
		end
		table.insert(log, string.format("coup %s r=%.2f prof=%.2f : %d éclats, %d gardés, %d tombés, %.0f ms", st.name, r, D, thrown, #attached, #kept - #attached, (os.clock() - t0) * 1000))
	end

	-- les coups tombent sur le couvercle (on frappe le colis par le dessus), un battant puis l'autre
	local bcf, bsize = box:GetBoundingBox()
	local top = bcf.Position.Y + bsize.Y / 2
	local plan = { { -0.22, 0.12 }, { 0.25, -0.18 }, { -0.28, -0.2 }, { 0.2, 0.22 }, { -0.15, 0.0 }, { 0.3, 0.02 } }
	for i, h in plan do
		hit(Vector3.new(bcf.Position.X + h[1] * bsize.X, top, bcf.Position.Z + h[2] * bsize.Z), i / (#plan + 1))
		task.wait(CFG.HitInterval)
	end

	-- dernier coup : le colis pré-fracturé remplace le corps, flash de rareté, arrêt sur image, tout part
	local impact = Vector3.new(bcf.Position.X, top, bcf.Position.Z)
	puff(impact, Vector3.yAxis, body.Color, live)
	local flying: { BasePart } = {}
	if pilot then
		for _, s in rest do s.Parent = live; table.insert(flying, s) end
	else
		local shards = (cut :: Model):Clone()
		shards.Parent = live
		for _, n in { "Body", "Planks", "Posts", "Tint" } do -- ce que la pré-fracture remplace
			local p = box:FindFirstChild(n, true)
			if p and p:IsA("BasePart") then p.Transparency = 1 end
		end
		for _, s in shards:GetChildren() do if s:IsA("BasePart") then table.insert(flying, s) end end
	end
	inside:Destroy()
	for _, st in states do
		for _, piece in st.pieces do piece.Parent = live; table.insert(flying, piece) end
		st.pieces = {}
	end
	local looks = {}
	for _, s in flying do
		looks[s] = { s.Material, s.Color }
		s.Material = Enum.Material.Neon
		s.Color = color
	end
	local fh = holderAt(CFrame.new(center + Vector3.new(0, 0.4, 0)), live, 2)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = CFG.FlashLight
	light.Range = CFG.FlashRange
	light.Parent = fh
	TweenService:Create(light, TweenInfo.new(CFG.FlashTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	if o.cameraFlash then -- seulement pendant une prise avec le jeton (la caméra est à tout le monde)
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "_ColisFlash"
		cc.TintColor = Color3.new(1, 1, 1):Lerp(color, 0.35)
		cc.Brightness = 0.3
		cc.Parent = workspace.CurrentCamera
		TweenService:Create(cc, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
		task.delay(0.3, function() cc:Destroy() end)
	end
	S.frozenUntil = os.clock() + CFG.Freeze -- les éclats des coups s'arrêtent aussi
	task.wait(CFG.FlashNeon)
	for s, l in looks do
		s.Material = l[1]
		TweenService:Create(s, TweenInfo.new(0.2), { Color = l[2] }):Play()
	end
	task.wait(math.max(0, CFG.Freeze - CFG.FlashNeon))
	for _, s in flying do
		local sp = geom(s).Position
		local out = sp - center
		local flat = Vector3.new(out.X, 0, out.Z)
		flat = if flat.Magnitude > 1e-3 then flat.Unit else Vector3.xAxis
		local k = 0.6 + 0.4 * math.clamp((sp.Y - center.Y) / (bsize.Y / 2) + 0.5, 0, 1) -- le haut part plus fort
		launch(s, flat * rng:NextNumber(CFG.ShardSpeed[1], CFG.ShardSpeed[2]) * k
			+ Vector3.new(0, rng:NextNumber(CFG.ShardUp[1], CFG.ShardUp[2]) * k, 0),
			rng:NextUnitVector() * rng:NextNumber(CFG.ShardSpin[1], CFG.ShardSpin[2]), CFG.ShardLife, CFG.ShardFade)
	end
	for _, p in trims do popTrim(p, center, 1) end
	local bh = holderAt(CFrame.lookAt(center, center + Vector3.yAxis), live, 2)
	emitter(bh, {
		Texture = SPARK, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(70, 70),
		Speed = NumberRange.new(10, 20), Drag = 3, Acceleration = Vector3.new(0, -30, 0), Lifetime = NumberRange.new(0.4, 0.8),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) }),
		Color = ColorSequence.new(Color3.new(1, 1, 1), color), LightEmission = 0.8,
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-300, 300),
	}):Emit(CFG.Sparkles)
	emitter(bh, {
		Texture = SMOKE, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(80, 80),
		Speed = NumberRange.new(3, 7), Drag = 4, Lifetime = NumberRange.new(0.5, 0.9),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.6) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(body.Color:Lerp(Color3.new(1, 1, 1), 0.55)), Rotation = NumberRange.new(0, 360),
	}):Emit(CFG.Dust)

	-- l'objet jaillit (Back Out, comme la v3)
	local item: Model? = nil
	for _, d in game.ReplicatedStorage.Assets:GetDescendants() do
		if d:IsA("Model") and d.Name:match("^ITM_") then item = d; break end
	end
	if item then
		local it = item:Clone()
		for _, d in it:GetDescendants() do
			if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end
			if d:IsA("LuaSourceContainer") then d:Destroy() end
		end
		local _, isz = it:GetBoundingBox()
		local base = 1.6 / math.max(isz.X, isz.Y, isz.Z)
		it.Parent = live
		local s0 = os.clock()
		while os.clock() - s0 < 2.2 do
			local t = os.clock() - s0
			local k = math.clamp(t / 0.45, 0, 1)
			local back = 1 + 2.70158 * (k - 1) ^ 3 + 1.70158 * (k - 1) ^ 2
			it:ScaleTo(math.max(0.05, base * (0.6 + 0.4 * back)))
			it:PivotTo(CFrame.new(bcf.Position.X, bcf.Position.Y - bsize.Y / 2 + 0.2 + 1.5 * back, bcf.Position.Z) * CFrame.Angles(0, t * 1.2, 0))
			task.wait()
		end
		it:Destroy()
	else
		task.wait(2.2)
	end
	while S.running do task.wait() end
	-- la caisse est remise exactement
	for p, tr in saved do p.Transparency = tr end
	creux:Destroy()
	live:ClearAllChildren()
	for _, st in states do st.ref:Destroy() end
	local out = table.concat(log, "\n")
	table.clear(log)
	return out
end
return run
