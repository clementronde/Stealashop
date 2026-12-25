-- ADAPT L-1050 : l'analyse stricte refuse des types de ce module (tables sans annotation, Plans avec ou sans At) ; aucun effet en jeu
--!nocheck
-- FIN ADAPT
-- CoffreArrivee : la Fortune Vault tombe du ciel, s'écrase, la porte s'ouvre, l'or déborde, la porte claque (Clément, 25/12, point 16).
-- Joué chez CHAQUE client qui a le coffre chargé, avec ou sans prise de caméra. Visuel seul : aucun argent, aucun PV, aucun remote.
-- Temps t : secondes depuis SpawnedAt (heure du serveur). Tout est calculé d'après t : rien ne dépend du nombre d'images par seconde.
-- Le coffre bougé est celui du serveur, en local, puis remis EXACTEMENT à sa place (à la fin, à l'arrêt, à la casse).
--
--   local arrivee = CoffreArrivee.New(modele, { Telephone = bool, Parent = dossier? })
--   arrivee.Step(t)      chaque image, jusqu'à FIN ; ensuite plus rien à appeler (l'or au sol et la poussière dorée restent)
--   arrivee.Fermer()     coffre cassé, refermé ou parti : l'or s'efface, tout est retiré
local C = {
	-- la chute
	CHUTE = 0.60, IMPACT = 1.25, HAUT = 90, LANCE = 0.45, PENCHE = 7, -- s, s, studs, part de vitesse avant CHUTE, degrés (il se redresse en tombant)
	REBOND = 1.1, REBOND_T = 0.17, BASCULE = 2.2, -- studs, s, degrés
	-- la porte (après l'impact)
	OUVRE = 0.12, OUVRE_T = 0.22, CLAQUE = 0.78, CLAQUE_T = 0.12, ANGLE = 112,
	-- l'or
	PIECES = 40, LINGOTS = 10, JAILLIT = 0.17, ETALE = 0.34, GRAVITE = 95, TAILLE_PIECE = 2.5,
	FIN = 2.95,
}
-- Caméra : même forme que TruckEvent.Cutscene, lue par Truck/Shots sans rien y changer. X le long de la rue, Y haut, Z côté.
local CUT = {
	Recoil = { Time = 0.22, Back = 2.5, Up = 0.7, LookUp = 1 }, Depth = 79.16,
	Plans = {
		{ At = 0.90, Eye = { X = -60, Y = 6.5, Z = -15 }, Look = { X = 0, Y = 19, Z = 0 }, Fov = 66 },
		{ After = -0.06, Eye = { X = -55, Y = 5.5, Z = -16 }, Look = { X = -4, Y = 14.5, Z = 0 }, Fov = 60 },
		{ After = 0.30, Eye = { X = -48, Y = 5, Z = -14 }, Look = { X = -9, Y = 11.5, Z = -0.5 }, Fov = 54 },
		{ After = 1.25, Eye = { X = -44, Y = 5.5, Z = -12 }, Look = { X = -10, Y = 11, Z = -0.5 }, Fov = 52 },
	},
	ReturnTime = 0.45, Course = 400, ReturnRise = 6, Turn = { Time = 0.4, Rise = 6 }, Shake = { Size = 0.8, Decay = 0.12, Rate = 60 },
}
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function sat(x: number): number return math.clamp(x, 0, 1) end
local function doux(x: number): number x = sat(x) return x * x * (3 - 2 * x) end

-- Calculs purs (les mêmes pour le jeu, le LAB et le rendu de la planche) ------------------------------------------------------
-- place du coffre par rapport à son point : au-dessus, penché, puis un petit rebond amorti
local function chute(t: number): CFrame
	local a = t - C.IMPACT
	if a < 0 then
		-- il tombe déjà quand la scène commence (vitesse constante), puis il accélère : jamais un coffre arrêté en l'air
		local duree = C.IMPACT - C.CHUTE
		local u = (t - C.CHUTE) / duree
		local h = if u < 0 then 1 - C.LANCE * u else (1 - u) * (1 + (1 - C.LANCE) * u)
		local reste = (1 - sat(u)) ^ 1.5
		return CF(0, C.HAUT * h, 0) * CFrame.Angles(rad(C.PENCHE * reste), 0, rad(-C.PENCHE * 0.6 * reste))
	end
	local r = if a < C.REBOND_T then math.sin(math.pi * a / C.REBOND_T) else 0
	local s = if a >= C.REBOND_T and a < C.REBOND_T * 1.7 then math.sin(math.pi * (a - C.REBOND_T) / (C.REBOND_T * 0.7)) * 0.22 else 0
	return CF(0, C.REBOND * (r + s), 0) * CFrame.Angles(0, 0, rad(C.BASCULE * (r - s)))
end
-- angle de la porte, en degrés ; elle dépasse un peu en s'ouvrant, elle accélère en claquant
local function porte(t: number): number
	local a = t - C.IMPACT
	local o, f = sat((a - C.OUVRE) / C.OUVRE_T) - 1, sat((a - C.CLAQUE) / C.CLAQUE_T)
	if a < C.OUVRE then return 0 end
	return C.ANGLE * (1 + 1.9 * o * o * o + 0.9 * o * o) * (1 - f * f)
end
-- or : chaque pièce a sa place d'arrivée (un tas devant la porte, quelques-unes plus loin), son départ et un arc ; repère du coffre, face avant -Z
type Or = { depart: number, duree: number, de: Vector3, a: Vector3, tour: number, axe: number, lingot: boolean, rebond: number }
local function semer(n: number, lingots: number): { Or }
	local rng, liste = Random.new(6), {}
	for i = 1, n + lingots do
		local k = (i - 0.5) / (n + lingots)
		local r, g = math.sqrt(k), i * 2.39996
		local x, z = math.cos(g) * r * 11.5, -19 + math.sin(g) * r * 6.2
		local tas = math.max(0, 1 - r * 1.35)
		local a = V3(x, 0.28 + tas * 2.3 * rng:NextNumber(0.55, 1), z)
		local de = V3(rng:NextNumber(-5, 5), rng:NextNumber(2, 8), -9)
		local lingot = i % 5 == 0 and i / 5 <= lingots
		local loin = i % 5 == 2 -- une sur cinq part la première, vers la caméra
		if loin then a, de = V3(rng:NextNumber(-9, 10), 0.28, rng:NextNumber(-29, -25)), V3(rng:NextNumber(-4, 4), rng:NextNumber(6, 10), -9) end
		table.insert(liste, { depart = C.JAILLIT + C.ETALE * ((i * 0.618) % 1) * (if loin then 0.3 else 1), duree = (if loin then 0.46 else 0.36) + 0.13 * rng:NextNumber(), de = de, a = if lingot then a + V3(0, 0.3, 0) else a,
			tour = math.pi * 2 * rng:NextInteger(1, 2), axe = rng:NextNumber(0, math.pi * 2), lingot = lingot, rebond = rng:NextNumber(0.5, 1.3) })
	end
	return liste
end
local function piece(p: Or, t: number): CFrame? -- nil : encore dans le coffre
	local a = t - C.IMPACT - p.depart
	if a < 0 then return nil end
	local u = sat(a / p.duree)
	local y = p.de.Y + (p.a.Y - p.de.Y) * u + C.GRAVITE / 2 * p.duree * p.duree * u * (1 - u)
	local b = sat((a - p.duree) / 0.2)
	if b > 0 then y += p.rebond * math.sin(math.pi * b) end
	local v = 1 - sat(a / (p.duree + 0.2))
	return CF(p.de.X + (p.a.X - p.de.X) * u, y, p.de.Z + (p.a.Z - p.de.Z) * u) * CFrame.Angles(0, p.axe, 0) * CFrame.Angles(p.tour * v * v, 0, 0)
end
local M = { C = C, CUT = CUT, chute = chute, porte = porte, semer = semer, piece = piece }

local function creer(classe: string, parent: Instance?, props: { [string]: any }): any
	local o = Instance.new(classe)
	for k, v in props do (o :: any)[k] = v end
	o.Parent = parent
	return o
end
local FANTOME = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }

function M.New(model: Model, options: any)
	local opt = options or {}
	local base = model:GetPivot()
	local pieces: { BasePart }, local_: { CFrame } = {}, {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then table.insert(pieces, d) table.insert(local_, base:ToObjectSpace(d.CFrame)) end
	end
	local win = model:FindFirstChild("Window")
	local vantail: { [BasePart]: boolean } = {}
	if win and win:IsA("BasePart") then
		vantail[win] = true
		for _, d in win:GetDescendants() do if d:IsA("BasePart") then vantail[d] = true end end
	end
	local gond = CF(0, 0, 0)
	if win and win:IsA("BasePart") then -- gonds du côté +X, sur la face avant de la porte (Hinge_0 à _5)
		gond = base:ToObjectSpace(win.CFrame) * CF(win.Size.X / 2, 0, -win.Size.Z / 2)
	end
	local dossier = creer("Folder", opt.Parent or workspace, { Name = "FortuneVaultArrivee" })
	-- personne ne se retrouve dans le coffre : sa place est pleine tant qu'il n'est pas posé
	local bloc = creer("Part", dossier, { Name = "Place", Anchored = true, Transparency = 1, CanQuery = false, CanTouch = false, Size = V3(36, 20, 22), CFrame = base * CF(0, 10, 0) })

	local plan = semer(if opt.Telephone then 24 else C.PIECES, if opt.Telephone then 6 else C.LINGOTS)
	local ors: { BasePart } = {}
	local cache = base * CF(0, -60, 0)
	for _, p in plan do
		local o = creer("Part", nil, FANTOME)
		o.Name, o.Material, o.CFrame = "Or", Enum.Material.SmoothPlastic, cache
		if p.lingot then
			o.Size, o.Color = V3(3, 1.1, 1.5), Color3.fromRGB(255, 190, 40)
		else
			o.Shape, o.Size, o.Color = Enum.PartType.Cylinder, V3(0.5, C.TAILLE_PIECE, C.TAILLE_PIECE), Color3.fromRGB(255, 208, 52)
		end
		o.TopSurface, o.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		o.Parent = dossier
		table.insert(ors, o)
	end
	local COUCHE = CFrame.Angles(0, 0, rad(90)) -- un cylindre Roblox a son axe sur X : pièce à plat

	-- poussière du choc, au ras du sol, puis la poussière dorée qui reste : deux émetteurs, rien d'autre
	local socle = creer("Part", dossier, { Name = "Socle", Transparency = 1, Size = V3(40, 1, 26), CFrame = base * CF(0, 1, 0) })
	for k, v in FANTOME do socle[k] = v end
	local FUMEE = "rbxasset://textures/particles/smoke_main.dds"
	local choc = creer("ParticleEmitter", socle, { Name = "Choc", Texture = FUMEE, Rate = 0, Lifetime = NumberRange.new(0.6, 0.95), Speed = NumberRange.new(16, 30), Drag = 3.2,
		SpreadAngle = Vector2.new(82, 82), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), LightInfluence = 0.6, Color = ColorSequence.new(Color3.fromRGB(255, 240, 214)),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 15) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0.5), NumberSequenceKeypoint.new(1, 1) }) })
	local mat = creer("Part", dossier, { Name = "PoussiereDoree", Transparency = 1, Size = V3(8, 1, 8), CFrame = base * CF(0, 21, 0) })
	for k, v in FANTOME do mat[k] = v end
	local doree = creer("ParticleEmitter", mat, { Name = "Repere", Texture = FUMEE, Rate = if opt.Telephone then 3 else 5, Enabled = false, Lifetime = NumberRange.new(7, 8), Speed = NumberRange.new(12, 15),
		SpreadAngle = Vector2.new(7, 7), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-15, 15), LightInfluence = 0.35, EmissionDirection = Enum.NormalId.Top,
		Color = ColorSequence.new(Color3.fromRGB(255, 190, 20), Color3.fromRGB(255, 226, 110)),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 24) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) }) })
	local lampe = creer("Part", dossier, { Name = "Lueur", Transparency = 1, Size = V3(1, 1, 1), CFrame = base * CF(0, 6, -7) })
	for k, v in FANTOME do lampe[k] = v end
	local feu = creer("PointLight", lampe, { Name = "Feu", Color = Color3.fromRGB(255, 200, 70), Range = 26, Brightness = 0, Shadows = false })

	local fini, frappe, ferme = false, false, false
	local lot, buts = table.clone(pieces), table.create(#pieces)
	local function poser(k: CFrame, angle: number)
		local pivote = gond * CFrame.Angles(0, rad(-angle), 0) * gond:Inverse()
		for i, r in local_ do
			buts[i] = base * k * (if angle ~= 0 and vantail[pieces[i]] then pivote * r else r)
		end
		workspace:BulkMoveTo(lot, buts, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local function alaPlace()
		for i, r in local_ do buts[i] = base * r end
		workspace:BulkMoveTo(lot, buts, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local cibles = table.create(#ors)
	local api = { Dossier = dossier }
	function api.Step(t: number)
		if fini or ferme then return end
		if t >= C.FIN then -- à sa place exacte ; l'or reste au sol, la poussière dorée continue
			fini = true
			alaPlace()
			feu.Brightness = 0
			for i, p in plan do cibles[i] = base * (piece(p, 1e3) :: CFrame) * (if p.lingot then CFrame.identity else COUCHE) end
			workspace:BulkMoveTo(ors, cibles, Enum.BulkMoveMode.FireCFrameChanged)
			bloc:Destroy()
			doree.Enabled = true
			return
		end
		local angle = porte(t)
		poser(chute(t), angle)
		if t >= C.IMPACT and not frappe then
			frappe = true
			bloc.CanCollide = false
			doree.Enabled = true
			if t < C.IMPACT + 0.4 then choc:Emit(if opt.Telephone then 16 else 28) end
		end
		feu.Brightness = 3 * angle / C.ANGLE
		for i, p in plan do
			local k = piece(p, t)
			cibles[i] = if k then base * k * (if p.lingot then CFrame.identity else COUCHE) else cache
		end
		workspace:BulkMoveTo(ors, cibles, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function api.Fermer()
		if ferme then return end
		ferme = true
		if not fini and model.Parent then alaPlace() end
		doree.Enabled = false
		for _, o in ors do o:Destroy() end
		feu:Destroy()
		if bloc.Parent then bloc:Destroy() end
		task.delay(8, function() dossier:Destroy() end) -- les dernières volutes s'effacent
	end
	api.Step(0)
	return api
end

return M
