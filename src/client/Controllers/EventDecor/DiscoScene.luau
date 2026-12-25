--!strict
-- DiscoScene (L-1023, Clément 24/12, disco v7) : la soirée disco chez ce client, autour de la boule de SA rue. Portage de
-- tools/clement/evt_disco_lab_2026-12-24.luau : mêmes valeurs, mêmes courbes, même ordre de calcul ; les calculs communs sont dans
-- Shared/EventDecor (lus par le banc). Rien n'est créé au require ; une scène par lecture ; ni réseau, ni tirage de jeu.
-- N'écrit ni Color, ni Material, ni SurfaceAppearance d'un objet du jeu : seulement ses propres pièces (Beams, lampes, supports).
--
--   NAPPES   deux grandes nappes d'éclats (un Beam chacune) au sol, accrochées à l'axe qui tourne.
--   ÉCLATS   une centaine d'éclats nets (téléphone 60), un sur deux relié à la boule par un rayon.
--   LAMPES   de vraies SpotLight : une sur le joueur, trois sur les éclats de couleur les plus proches (téléphone : aucune de plus).
--   FAÇADES  trajets calculés une fois, par tranches de 1,5 ms (rien ne se fige), puis lus.
-- Pas de ZOffset (il fait passer les taches sous le sol).
--
-- Écarts avec son script, signalés dans le rapport : le sol est celui du milieu de la rue (relevé par le serveur), pas le plus
-- fréquent autour du joueur ; l'axe de la rue est X, son milieu en Z est celui de la zone (0 dans le LAB) ; l'émissif du soir de
-- la boule est celui du modèle livré.
--
-- L-1050 (Clément 25/12 : « la boule se promène d'une zone à l'autre ») : `shift` = écart de la boule avec Base. Boule, ballons, nappes,
-- éclats et rayons le suivent ; les quatre projecteurs de toit s'éteignent pendant le trajet et se reposent à l'arrivée ; les façades,
-- qui dépendent de la rue du joueur et non de la boule, ne sont pas recalculées. Sans shift : exactement comme avant.
--
-- API : DiscoScene.new(options) -> scene ; scene:Step(t, dt, opening, shift?) ; scene:Destroy()
--   options : Assets (dossier Evenements), Base (milieu de la rue, au sol), Phone, Effects (taches, rayons, lampes, façades),
--   Evening (ciel du soir), Position (() -> Vector3? : le joueur)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EventDecor = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EventDecor"))
local Disco = EventDecor.Disco
local lisse = EventDecor.lisse

local V3, RGB, rad = Vector3.new, Color3.fromRGB, math.rad
local TAU = 2 * math.pi
local HAUT = 0.18 -- hauteur réelle des taches au-dessus du sol
local COTE = V3(-0.45, 0.72, 0.53) * 24 -- d'où vient la lampe du joueur
local SHELLS: { [string]: boolean } = { Coque_D = true, Coque_G = true }
local TURNING: { [string]: boolean } = { Calotte = true }
local CHARNIERE = { Coque_D = V3(-9, 73.4, 0), Coque_G = V3(9, 73.4, 0) } -- repli sans attribut

export type Options = { Assets: Instance, Base: Vector3, Phone: boolean, Effects: boolean, Evening: boolean, Position: () -> Vector3? }

local DiscoScene = {}
DiscoScene.__index = DiscoScene

function DiscoScene.new(options: Options): any
	local self: any = setmetatable({}, DiscoScene)
	local phone = options.Phone
	local F = Instance.new("Folder")
	F.Name = "EventDecorDisco"
	F.Parent = Workspace
	self.folder, self.dead, self.opening = F, false, 0

	local base = options.Base
	local SOL = base.Y
	local BX, BZ = base.X, base.Z
	local axis = V3(BX, 0, BZ)
	local place = CFrame.new(BX, SOL + Disco.BaseHeight, BZ) * CFrame.Angles(0, rad(90), 0)
	local centre = (place * CFrame.new(0, Disco.CenterHeight, 0)).Position
	local depart = centre
	local HB = centre.Y - SOL
	local FORCE = Disco.Force(options.Evening)
	local COUL = Disco.Colors
	local function tex(name: string): string
		local value = options.Assets:GetAttribute("Tex_" .. name)
		return if type(value) == "string" then value else ""
	end

	-- ==== la boule : le modèle de Clément, son centre posé au-dessus du milieu de la rue
	local TOURNE: { BasePart }, REPOS: { CFrame } = {}, {}
	local FIXES: { BasePart }, PLACES: { CFrame } = {}, {} -- ballons et structure : ne bougent qu'avec la boule
	local hinged: { any } = {}
	local model = (options.Assets:FindFirstChild(EventDecor.Models.Ball) :: Model):Clone()
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		end
	end
	model:PivotTo(place)
	local coqueD, coqueG = model:FindFirstChild("Coque_D", true) :: BasePart, model:FindFirstChild("Coque_G", true) :: BasePart
	model:PivotTo(model:GetPivot() + (centre - (coqueD.Position + coqueG.Position) / 2))
	local pivot = model:GetPivot()
	model.Parent = F
	self.pivot = pivot
	for _, d in model:GetDescendants() do
		if not d:IsA("BasePart") then
			continue
		end
		local name: any = d.Name
		local belt = string.sub(name, 1, 8) == "Ceinture"
		local shell = SHELLS[name] == true
		if shell or belt or TURNING[name] == true then -- les ballons et la structure restent fixes
			table.insert(TOURNE, d)
			table.insert(REPOS, d.CFrame - axis)
			if shell or belt then
				local closed = pivot:ToObjectSpace(d.CFrame)
				local right: boolean = if shell then string.sub(name, -1) == "D" else closed.Position.X < 0
				local key = if right then "Charniere_D" else "Charniere_G"
				local hinge: any = model:GetAttribute(key)
				table.insert(hinged, { index = #TOURNE, closed = closed, hinge = if typeof(hinge) == "Vector3" then hinge else CHARNIERE[if right then "Coque_D" else "Coque_G"], right = right })
			end
		else
			table.insert(FIXES, d)
			table.insert(PLACES, d.CFrame)
		end
	end
	local ecart = Vector3.zero -- L-1050 : écart de la boule avec sa rue de départ
	local function glisser(shift: Vector3): boolean
		if shift == ecart then
			return false
		end
		ecart = shift
		local cibles: { CFrame } = {}
		for i, cf in PLACES do
			cibles[i] = cf + shift
		end
		Workspace:BulkMoveTo(FIXES, cibles, Enum.BulkMoveMode.FireCFrameChanged)
		return true
	end
	self.turning, self.rest, self.hinged, self.axis = TOURNE, REPOS, hinged, axis

	-- ==== outils du script
	local function bloc(nom: string, taille: Vector3, cf: CFrame, couleur: Color3, transp: number?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Transparency = nom, taille, cf, couleur, Enum.Material.SmoothPlastic, transp or 0
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = F
		return p
	end
	local porte = bloc("Porteur", V3(0.1, 0.1, 0.1), CFrame.new(), RGB(0, 0, 0), 1)
	local function attache(cf: CFrame): Attachment
		local a = Instance.new("Attachment")
		a.Parent = porte
		a.WorldCFrame = cf
		return a
	end
	local function ruban(nom: string, a: Attachment, b: Attachment, w0: number, w1: number, texture: string, couleur: Color3, transp: NumberSequence, props: { [string]: any }): Beam
		local k = Instance.new("Beam")
		k.Name, k.Attachment0, k.Attachment1, k.Width0, k.Width1, k.Segments = nom, a, b, w0, w1, 1
		k.Texture, k.TextureMode, k.TextureLength, k.TextureSpeed = tex(texture), Enum.TextureMode.Stretch, 1, 0
		k.LightInfluence, k.Brightness, k.Color, k.Transparency = 0, 1, ColorSequence.new(couleur), transp
		for p, v in props do
			(k :: any)[p] = v
		end
		k.Parent = porte
		return k
	end
	local CREUX = RaycastParams.new()
	CREUX.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { F }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	CREUX.FilterDescendantsInstances = ignore
	local function rayon(o: Vector3, d: Vector3): RaycastResult? -- les pièces invisibles n'arrêtent pas la lumière
		for _ = 1, 16 do
			local h = Workspace:Raycast(o, d, CREUX)
			if not h or h.Instance.Transparency < 0.9 then
				return h
			end
			CREUX:AddToFilter(h.Instance)
		end
		return nil
	end

	if not options.Effects then -- VISUAL EFFECTS OFF, ou téléphone coupé : la boule seule tourne et s'ouvre
		local lot: { BasePart }, cibles: { CFrame }, last = TOURNE, {}, 0
		self.step = function(t: number, _dt: number, opening: number, shift: Vector3?)
			glisser(shift or Vector3.zero)
			if opening ~= last then
				last = opening
				for _, h in hinged do
					REPOS[h.index] = pivot * Disco.Hinged(h.closed, h.hinge, h.right, opening) - axis
				end
			end
			local theta = Disco.Theta(t)
			for i in lot do
				cibles[i] = Disco.Turn(REPOS[i], theta, axis + ecart)
			end
			Workspace:BulkMoveTo(lot, cibles, Enum.BulkMoveMode.FireCFrameChanged)
		end
		return self
	end

	local PROJECTEURS: { Instance } = {}
	local function projecteurs()
		for _, o in { V3(-140, 0, -84), V3(-140, 0, 84), V3(0, 0, -84), V3(0, 0, 84) } do -- quatre projecteurs de toit
			local h = rayon(V3(centre.X + o.X, SOL + 200, BZ + o.Z), V3(0, -220, 0))
			local a = V3(centre.X + o.X, (if h then h.Position.Y else SOL + 30) + 4, BZ + o.Z)
			local boite = bloc("Projecteur", V3(4, 4, 5), CFrame.lookAt(a, centre), RGB(42, 47, 69))
			local pied, tete = attache(CFrame.new(a)), attache(CFrame.new(centre - (centre - a).Unit * 36))
			local lumiere = ruban("Lumiere", pied, tete, 2, 7, "rayon", RGB(255, 246, 224), NumberSequence.new(0.45, 0.6), { FaceCamera = true, LightEmission = 1 })
			for _, object in { boite, pied, tete, lumiere } :: { Instance } do
				table.insert(PROJECTEURS, object)
			end
		end
	end
	projecteurs()
	local moyeu = bloc("Moyeu", V3(0.2, 0.2, 0.2), CFrame.new(axis), RGB(0, 0, 0), 1)
	table.insert(TOURNE, moyeu)
	table.insert(REPOS, moyeu.CFrame - axis)
	local function point(parent: Instance, p: Vector3): Attachment
		local a = Instance.new("Attachment")
		a.Parent, a.Position = parent, p
		return a
	end
	local function couche(p: Vector3, long: Vector3): Attachment -- à plat : le ruban court le long de "long"
		local a = Instance.new("Attachment")
		a.Parent = moyeu
		a.CFrame = CFrame.fromMatrix(p, long, Vector3.yAxis:Cross(long))
		return a
	end
	for _, q in { { "nappe_pres", 118 }, { "nappe_loin", Disco.Reach } } :: { { any } } do
		ruban("Nappe", couche(V3(-q[2], SOL + HAUT, 0), Vector3.xAxis), couche(V3(q[2], SOL + HAUT, 0), Vector3.xAxis), 2 * q[2], 2 * q[2], q[1], RGB(255, 255, 255), NumberSequence.new(0.2), { FaceCamera = false, LightEmission = 1, Brightness = FORCE })
	end
	-- éclats vifs et rayons
	local VIFS_SOL: { any } = {}
	for _, s in Disco.Shards(phone, HB) do
		local dir = V3(math.cos(s.az), 0, math.sin(s.az))
		local c = COUL[s.color]
		local p = dir * s.r + V3(0, SOL + HAUT + 0.03, 0)
		ruban("Eclat", couche(p - dir * s.long, dir), couche(p + dir * s.long, dir), 2 * s.trav, 2 * s.trav, "eclat", c, NumberSequence.new(if s.white then 0.62 else 0.4), { FaceCamera = false, LightEmission = 1, Brightness = FORCE })
		if not s.white then -- les lampes ne suivent que les couleurs
			table.insert(VIFS_SOL, { r = s.r, az = s.az, c = c, trav = s.trav })
		end
		if s.linked then
			local o = V3(0, SOL + HB, 0)
			local d = (p - o).Unit
			ruban("Rayon", point(moyeu, o + d * 36), point(moyeu, p), 1.2, 2 * s.trav, "rayon", c, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.52) }), { FaceCamera = true, LightEmission = 1, Brightness = if options.Evening then 1.2 else 2 })
		end
	end
	-- vraies lampes : une sur le joueur, les autres sur les éclats de couleur les plus proches
	local LAMPES: { any }, NL = {}, if phone then 0 else 3
	local function lampe(portee: number, angle: number): any
		local s = bloc("Lampe", V3(0.4, 0.4, 0.4), CFrame.new(BX, SOL + HB, BZ), RGB(0, 0, 0), 1)
		local l = Instance.new("SpotLight")
		l.Face, l.Range, l.Angle, l.Brightness, l.Shadows, l.Parent = Enum.NormalId.Front, portee, angle, 0, false, s
		return { s = s, l = l, f = 0 }
	end
	local LJ = lampe(34, 17)
	LJ.l.Brightness = FORCE * 4.5
	for i = 1, NL do
		LAMPES[i] = lampe(60, 10)
	end
	local start = options.Position() or base
	local jx, jz = start.X, start.Z
	local tri, teinte, proche: any = 9, COUL[1], nil
	local function eclairer(theta: number, dt: number, LOT: { BasePart }, CIBLES: { CFrame }, n: number): number -- ne crée rien
		tri += dt
		if tri > 0.12 then
			tri = 0
			for _, q in VIFS_SOL do
				q.libre = true
			end
			local function pres(x0: number, z0: number, dmax: number): any
				local m, d0 = nil, dmax * dmax
				for _, q in VIFS_SOL do
					if q.libre then
						local a = q.az + theta
						local d = (BX + q.r * math.cos(a) - x0) ^ 2 + (BZ + q.r * math.sin(a) - z0) ^ 2
						if d < d0 then
							m, d0 = q, d
						end
					end
				end
				return m
			end
			proche = pres(jx, jz, 400) or proche
			for _, L in LAMPES do
				local garde = L.q -- une lampe garde son éclat tant qu'il est près
				if garde then
					local a = garde.az + theta
					if (BX + garde.r * math.cos(a) - jx) ^ 2 + (BZ + garde.r * math.sin(a) - jz) ^ 2 > 78 ^ 2 then
						L.q = nil
					else
						garde.libre = false
					end
				end
			end
			for _, L in LAMPES do
				if not L.q then
					L.q = pres(jx, jz, 70)
					if L.q then
						L.q.libre, L.f = false, 0
						L.l.Color, L.l.Angle = L.q.c, math.deg(2 * math.atan(L.q.trav * 1.5 / 42))
					end
				end
			end
		end
		if proche then
			local c = teinte:Lerp(proche.c, math.min(1, dt * 2.5)) -- la couleur du joueur glisse d'un reflet au suivant
			if c ~= teinte then
				teinte = c
				LJ.l.Color = c
			end
		end
		local pj = V3(jx, SOL + 3, jz)
		n += 1
		LOT[n], CIBLES[n] = LJ.s, CFrame.lookAt(pj + COTE, pj)
		for _, L in LAMPES do
			local force = 0
			if L.q then
				local a = L.q.az + theta
				local p = V3(BX + L.q.r * math.cos(a), SOL, BZ + L.q.r * math.sin(a))
				n += 1
				LOT[n], CIBLES[n] = L.s, CFrame.lookAt(p + (centre - p).Unit * 42, p)
				force = FORCE * 4 * (1 - lisse(50, 76, math.sqrt((p.X - jx) ^ 2 + (p.Z - jz) ^ 2)))
			end
			if math.abs(force - L.f) > 0.1 or (force == 0 and L.f ~= 0) then -- s'allume et s'éteint en douceur
				L.f = L.f + math.clamp(force - L.f, -dt * 8, dt * 8)
				L.l.Brightness = L.f
			end
		end
		return n
	end

	-- ==== FAÇADES
	local RUE = BZ -- L-1050 : les façades partent de la rue, pas de la boule qui s'en va
	local prises = 0
	local R_MUR = if phone then 150 else 200
	local RANGEES: { any }, MIROIRS: { any }, LIBRES: { any } = {}, {}, {}
	local TEINTES: { ColorSequence } = {}
	for i, c in COUL do
		TEINTES[i] = ColorSequence.new(c)
	end
	local function rangee(bx: number, haut: number, el: number, pas: number, rg: number)
		local r = { bx = bx, haut = haut, el = rad(el), N = 480, T = {}, pas = TAU / 480 }
		table.insert(RANGEES, r)
		local nb = math.max(4, math.round(360 * math.cos(r.el) / pas))
		for j = 0, nb - 1 do
			local h = (j * 7 + rg * 5) % 10
			table.insert(MIROIRS, { r = r, az = TAU * (j + 0.5 * (rg % 2) + 0.17 * math.sin(j * 5.3 + rg)) / nb, c = TEINTES[if h < 1 then 5 else (h + j // 10) % 4 + 1], g = 0.75 + 0.45 * ((j * 0.618 + rg * 0.37) % 1), s = 0, but = 0, i = -1 })
		end
	end
	for bx = 30, jx + R_MUR + 38, 75 do
		if math.abs(jx - bx) < R_MUR + 38 then
			for i, q in (if phone then { { 40, 10 }, { 24, 1 } } else { { 40, 20 }, { 40, 11 }, { 40, 1 }, { 24, 4 } }) :: { { number } } do
				rangee(bx, q[1], q[2], if phone then 16 else 11, i)
			end
		end
	end
	table.sort(RANGEES, function(a: any, b: any): boolean
		return math.abs(a.bx - jx) < math.abs(b.bx - jx)
	end)
	local PALIERS: { [number]: NumberSequence } = {}
	for i = 0, 10 do
		PALIERS[i] = NumberSequence.new(1 - 0.08 * i)
	end
	local wallsReady = false
	self.slices, self.longest = 0, 0
	task.spawn(function() -- trajets des façades : une fois, par tranches de 1,5 ms
		local c0 = os.clock()
		local function souffler()
			local d = os.clock() - c0
			if d > 0.0015 then
				self.slices += 1
				self.longest = math.max(self.longest, d)
				task.wait()
				c0 = os.clock()
			end
		end
		local coins = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
		for _, r in RANGEES do
			local N, o = r.N, V3(r.bx, SOL + r.haut, RUE)
			for i = 0, N - 1 do
				if self.dead then
					return
				end
				local az = i * r.pas
				if math.abs(math.sin(az)) < 0.8 then -- hors de son tronçon de rue
					continue
				end
				local d = V3(math.cos(r.el) * math.cos(az), -math.sin(r.el), math.cos(r.el) * math.sin(az))
				local h = rayon(o, d * 240)
				souffler()
				if not h then
					continue
				end
				local n, p = h.Normal, h.Position
				if n:Dot(d) > 0 then
					n = -n
				end
				if math.abs(n.Y) >= 0.75 or math.abs(p.X - r.bx) > 39 or math.abs(n:Dot(d)) < 0.2 then
					continue
				end
				local lat = V3(-math.sin(az), 0, math.cos(az))
				local ver = lat:Cross(d)
				local u, v = lat - d * (lat:Dot(n) / d:Dot(n)), ver - d * (ver:Dot(n) / d:Dot(n))
				local dem = 0.8 + 0.0125 * h.Distance
				u, v = u.Unit * math.min(u.Magnitude, 1.6) * dem, v.Unit * math.min(v.Magnitude, 1.6) * dem
				for _, essai in { 1, 0.7, 0.45 } do -- un coin qui déborde du mur ou change de face : la tache rétrécit
					local bon = true
					for _, e in coins do
						local w = p + (u * e[1] + v * e[2]) * essai - o
						local hq = rayon(o, w.Unit * (w.Magnitude + 6))
						if not hq or math.abs(hq.Distance - w.Magnitude) > 0.9 or math.abs(hq.Normal:Dot(n)) < 0.8 then
							bon = false
							break
						end
					end
					if bon then
						local x = u.Unit
						local y = n:Cross(x)
						r.T[i] = { s = essai * (1 - lisse(33.5, 38.5, math.abs(p.X - r.bx))), p = p, n = n, cf = CFrame.fromMatrix(p + n * 0.35, x, y), l = u.Magnitude, w = math.abs(v:Dot(y)) }
						break
					end
				end
			end
			local function lie(a: any, b: any): any
				return a and b and a.n:Dot(b.n) > 0.9 and math.abs((b.p - a.p):Dot(a.n)) < 1.2
			end
			local seuls = {}
			for i, a in r.T do
				if not (lie(r.T[(i - 1) % N], a) and lie(a, r.T[(i + 1) % N])) then
					table.insert(seuls, a)
				end
			end
			for _, a in seuls do -- au bord d'un mur, taille zéro : une tache ne saute jamais d'une face à l'autre
				a.s = 0
			end
			for sens = 1, -1, -2 do -- et la taille monte ou descend en 0,35 s au moins
				for k = 0, 2 * N - 1 do
					local i = (sens * k) % N
					local a, avant = r.T[i], r.T[(i - sens) % N]
					if a then
						a.s = math.min(a.s, (if avant then avant.s else 0) + 0.34)
					end
				end
			end
		end
		for _ = 1, math.ceil((if phone then 50 else 150) * 1.6) do
			if self.dead then
				return
			end
			local part = bloc("Support", V3(0.2, 0.2, 0.2), CFrame.new(BX, SOL - 50, BZ), RGB(0, 0, 0), 1)
			local b: any = { part = part, a = point(part, Vector3.zero), z = point(part, Vector3.zero) }
			b.k = ruban("EclatMur", b.a, b.z, 1, 1, "eclat", COUL[1], PALIERS[0], { FaceCamera = false, LightEmission = 1, Brightness = FORCE, Enabled = false })
			table.insert(LIBRES, b)
			souffler()
		end
		wallsReady = true
	end)

	local MURS: { any }, VIFS: { any }, LARGE = {}, {}, math.huge
	local abs, sqrt, floor = math.abs, math.sqrt, math.floor
	local function trier()
		table.clear(VIFS)
		LARGE = jx
		for _, q in MIROIRS do
			if q.b or abs(q.r.bx - jx) < R_MUR + 60 then
				table.insert(VIFS, q)
			end
		end
	end
	local function juger(q: any, theta: number) -- quelques fois par seconde : ce miroir est-il à montrer
		local r = q.r
		local i = ((q.az + theta) % TAU) // r.pas
		local A, B = r.T[i], r.T[(i + 1) % r.N]
		q.but = 0
		if A and B and (A.s > 0 or B.s > 0) then
			local D = sqrt((A.p.X - jx) ^ 2 + (A.p.Z - jz) ^ 2)
			if D < (if q.b then R_MUR else R_MUR - 6) then
				q.but = 1
			end
			q.loin = D > 45
		end
		if q.but == 1 and not q.b then
			q.b = table.remove(LIBRES)
			if not q.b then -- réserve vide : on attend qu'une tache soit rendue
				return
			end
			prises += 1
			q.b.k.Color, q.t, q.vu, q.s, q.palier = q.c, 0, false, 0, 0
			table.insert(MURS, q)
		end
	end
	local LOT: { BasePart }, CIBLES: { CFrame }, pair, suivant = {}, {}, 0, 0
	local lastOpening = 0
	self.step = function(t: number, dt: number, opening: number, shift: Vector3?)
		if glisser(shift or Vector3.zero) then
			BX, BZ, centre = base.X + ecart.X, base.Z + ecart.Z, depart + ecart
			for _, object in PROJECTEURS do
				object:Destroy()
			end
			table.clear(PROJECTEURS)
		elseif #PROJECTEURS == 0 then
			projecteurs() -- arrivée
		end
		local theta = Disco.Theta(t)
		local here = options.Position()
		if here then
			jx, jz = here.X, here.Z
		end
		if opening ~= lastOpening then
			lastOpening = opening
			for _, h in hinged do
				REPOS[h.index] = pivot * Disco.Hinged(h.closed, h.hinge, h.right, opening) - axis
			end
		end
		if wallsReady then
			local limite = prises + 4
			if abs(jx - LARGE) > 20 then
				trier()
			end
			for _ = 1, math.min(#VIFS, math.ceil(#VIFS * dt / 0.4)) do
				suivant = suivant % #VIFS + 1
				juger(VIFS[suivant], theta)
				if prises >= limite then
					break
				end
			end
		end
		-- une image du mouvement (avancer)
		pair = 1 - pair
		local pas, n = dt / 0.3, 0
		for i, p in TOURNE do
			n += 1
			LOT[n], CIBLES[n] = p, Disco.Turn(REPOS[i], theta, axis + ecart)
		end
		n = eclairer(theta, dt, LOT, CIBLES, n)
		for i = #MURS, 1, -1 do
			local q = MURS[i]
			local b = q.b
			if q.s ~= q.but then -- s'allume et s'éteint en 0,3 s, par dix paliers
				q.s = if q.but > q.s then math.min(q.but, q.s + pas) else math.max(q.but, q.s - pas)
				local p = floor(q.s * 10 + 0.5)
				if p ~= q.palier then
					b.k.Transparency, q.palier = PALIERS[p], p
				end
				if q.s == 0 then
					b.k.Enabled = false
					table.insert(LIBRES, b)
					q.b = nil
					MURS[i] = MURS[#MURS]
					MURS[#MURS] = nil
					continue
				end
			end
			if q.loin and i % 2 == pair and dt < 0.02 then -- au-delà de 45 studs : une image sur deux
				continue
			end
			local r = q.r
			local k = ((q.az + theta) % TAU) / r.pas
			local j = k // 1
			local A, B, f = r.T[j], r.T[(j + 1) % r.N], k % 1
			local s = if A and B then (A.s + (B.s - A.s) * f) * q.g else 0
			if s < 0.05 then
				if q.vu then
					b.k.Enabled, q.vu, q.t = false, false, 0
				end
				continue
			end
			n += 1
			LOT[n], CIBLES[n] = b.part, A.cf:Lerp(B.cf, f)
			local l = (A.l + (B.l - A.l) * f) * s
			if abs(l - q.t) > 0.05 then
				local w = 2 * (A.w + (B.w - A.w) * f) * s
				b.a.Position, b.z.Position, b.k.Width0, b.k.Width1 = V3(-l, 0, 0), V3(l, 0, 0), w, w
				q.t = l
				if not q.vu then
					b.k.Enabled, q.vu = true, true
				end
			end
		end
		for i = #LOT, n + 1, -1 do
			LOT[i], CIBLES[i] = nil, nil
		end
		Workspace:BulkMoveTo(LOT, CIBLES, Enum.BulkMoveMode.FireCFrameChanged)
	end
	return self
end

function DiscoScene:Step(t: number, dt: number, opening: number, shift: Vector3?)
	if not self.dead then
		self.step(t, dt, opening, shift)
	end
end

function DiscoScene:Destroy()
	self.dead = true
	self.folder:Destroy()
end

return DiscoScene
