--!strict
-- VolcanoScene (L-1023, Clément 24/12, volcan v5) : l'éruption chez ce client. Portage de tools/clement/evt_volcan_lab_2026-12-24.luau :
-- mêmes valeurs, mêmes courbes ; les calculs communs sont dans Shared/EventDecor (lus par le banc). Le volcan lui-même est posé par
-- le serveur (EventActionsService : attribut Place, Persistent, sans collision) ; ici, tout ce qui bouge :
--   le cratère rougit (0,2 à 1,7 s), la colonne monte (1,4 s), les coulées descendent (jusqu'à 5,6 s), les gouttes retombent ;
--   les fumées livrées éteintes s'allument au tout début (15 s pour être pleines) ;
--   chaque roche publiée par le serveur (enfant « Rock » de la scène) vole du cratère à son point de chute, grosse puis à sa taille,
--   avec sa traînée de feu et de fumée, et son ombre au sol 1 s avant ; posée, elle se fend sous les coups puis s'ouvre.
-- Aucun dégât, aucune collision. N'écrit ni Color ni Material d'un objet du jeu ; l'émissif du volcan et la place des éclats du
-- météore sont ceux que ses scripts animent.
--
-- Écarts avec son script, signalés dans le rapport : pas de tremblement (aucune valeur dans le script) ; gouttes tirées une à une
-- (Shared/EventDecor.Volcano.Drop) ; ses six roches de décor en vol ne sont pas reprises (seules les roches du serveur volent) ;
-- les caisses qui sortent sont celles du serveur, à leur taille.
--
-- L-1057 (Clément 25/12, Features.MomentSounds) : le volcan gronde (Volcano_Rumble) puis explose (Volcano_Erupt), pour ce joueur ; un météore
-- touche le sol (Meteor_Impact, IMPACTS à la fois au plus) ou s'ouvre (Meteor_Break), là où il est. Son absent : rien.
--
-- API : VolcanoScene.new(options) -> scene ; scene:Step(t, dt, now) ; scene:Destroy()
--   options : Assets, Scene (dossier publié), Place (CFrame du volcan), Phone, Effects (fumée, lampes), Position, Decor (Config),
--             Wakes (vrai : le joueur était là au réveil)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EventDecor = require(Shared:WaitForChild("EventDecor"))
local SafeZone = require(Shared:WaitForChild("SafeZone"))
local Volcano = EventDecor.Volcano
local lisse, mel = EventDecor.lisse, EventDecor.mel
-- L-1057 : absent (bancs), comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local V3, RGB, rad = Vector3.new, Color3.fromRGB, math.rad
local TRAILS = { { "Fumee", 0.2, 9, 17, RGB(58, 44, 48), 0 }, { "Feu", 0.1, 8.5, 1, RGB(255, 140, 40), 0.75 } } :: { { any } }
local STATE_TIME = 0.35 -- s pour qu'un éclat rejoigne sa place (fendu, pret, eclats)
local WATCH = 0.25 -- s entre deux relevés des météores posés
local RUMBLE_AT = 0.2 -- s : le cratère commence à rougir (EventDecor.Volcano.Glow)
local IMPACTS = 4 -- sons d'impact à la fois, au plus

export type Options = { Assets: Instance, Scene: Instance, Place: CFrame, Phone: boolean, Effects: boolean, Position: () -> Vector3?, Decor: any, Wakes: boolean? }

local VolcanoScene = {}
VolcanoScene.__index = VolcanoScene

function VolcanoScene.new(options: Options): any
	local self: any = setmetatable({}, VolcanoScene)
	local phone = options.Phone
	local F = Instance.new("Folder")
	F.Name = "EventDecorVolcano"
	F.Parent = Workspace
	self.folder, self.dead = F, false
	-- L-1057
	local sounds: { Sound } = {} -- coupés avec la scène
	local impacts: { Sound } = {}
	local heardRocks: { [Instance]: boolean } = {}
	local rumbled, erupted = options.Wakes ~= true, options.Wakes ~= true
	local function say(name: string, at: Vector3?): Sound?
		if moments == nil then
			return nil
		end
		local sound: Sound? = if at then moments.PlayAt(name, at) else moments.Play(name)
		if sound then
			table.insert(sounds, sound)
		end
		return sound
	end
	local function impact(rock: Instance)
		local to = rock:GetAttribute("To")
		if heardRocks[rock] or typeof(to) ~= "Vector3" then
			return
		end
		heardRocks[rock] = true
		for index = #impacts, 1, -1 do
			if impacts[index].Parent == nil then -- fini
				table.remove(impacts, index)
			end
		end
		local sound = if #impacts < IMPACTS then say("Meteor_Impact", to) else nil
		if sound then
			table.insert(impacts, sound)
		end
	end
	local function wake(t: number)
		if not rumbled and t >= RUMBLE_AT then
			rumbled = true
			if t < Volcano.TD then -- vu plus tard : l'explosion seule
				say("Volcano_Rumble")
			end
		end
		if not erupted and t >= Volcano.TD then
			erupted = true
			say("Volcano_Erupt")
		end
	end
	local cv = options.Place
	local frame = Volcano.Frame(cv)
	local crater = Volcano.Crater(cv)
	local K = Volcano.K
	local function tex(name: string): string
		local value = options.Assets:GetAttribute("Tex_" .. name)
		return if type(value) == "string" then value else ""
	end
	local pieces: { BasePart } = {}
	local folder = options.Assets:FindFirstChild(EventDecor.Models.Pieces)
	local shapes: { Instance } = if folder then folder:GetChildren() else {}
	for _, child in shapes do
		if child:IsA("BasePart") then
			table.insert(pieces, child)
		end
	end
	table.sort(pieces, function(a: BasePart, b: BasePart): boolean
		return a.Name < b.Name
	end)
	local materials = options.Assets:FindFirstChild(EventDecor.Models.Materials)
	local looks: { Instance } = if materials then materials:GetChildren() else {}
	local function dress(part: BasePart, hot: boolean)
		local old = part:FindFirstChildOfClass("SurfaceAppearance")
		if old then
			old:Destroy()
		end
		for _, child in looks do
			if child:IsA("SurfaceAppearance") and string.find(string.lower(child.Name), if hot then "vif" else "moyen") ~= nil then
				child:Clone().Parent = part
				return
			end
		end
	end
	local function piece(index: number, name: string): BasePart?
		local source: any = pieces[(index % math.max(#pieces, 1)) + 1]
		if source == nil then
			return nil
		end
		local m = source:Clone()
		m.Name = name
		m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch, m.CastShadow = true, false, false, false, false
		m.Parent = F
		return m
	end
	local porte = Instance.new("Part")
	porte.Name, porte.Size, porte.Transparency = "Porteur", V3(0.1, 0.1, 0.1), 1
	porte.Anchored, porte.CanCollide, porte.CanQuery, porte.CanTouch = true, false, false, false
	porte.Parent = F
	local function attache(cf: CFrame?): Attachment
		local a = Instance.new("Attachment")
		a.Parent = porte
		if cf then
			a.WorldCFrame = cf
		end
		return a
	end
	local function ruban(nom: string, a: Attachment, b: Attachment, texture: string, couleur: Color3, transp: NumberSequence, props: { [string]: any }): Beam
		local k = Instance.new("Beam")
		k.Name, k.Attachment0, k.Attachment1, k.Segments = nom, a, b, 1
		k.Texture, k.TextureMode, k.TextureLength, k.TextureSpeed = tex(texture), Enum.TextureMode.Stretch, 1, 0
		k.LightInfluence, k.Brightness, k.Color, k.Transparency = 0, 1, ColorSequence.new(couleur), transp
		for p, v in props do
			(k :: any)[p] = v
		end
		k.Parent = porte
		return k
	end

	-- ==== le volcan du serveur : émissif et fumées
	local glows: { { sa: SurfaceAppearance, from: number, to: number } } = {}
	local smokes: { { emitter: ParticleEmitter, rate: number } } = {}
	local function adopt(volcano: Instance)
		for _, d in volcano:GetDescendants() do
			if d:IsA("SurfaceAppearance") and d.Parent ~= nil then
				if d.Parent.Name == "Volcan_Roche" then
					table.insert(glows, { sa = d, from = 1.5, to = 5 })
				elseif d.Parent.Name == "Volcan_Lave" then
					table.insert(glows, { sa = d, from = 1, to = 7 })
				end
			elseif d:IsA("ParticleEmitter") and table.find(EventDecor.Smokes, d.Name) ~= nil and options.Effects then
				table.insert(smokes, { emitter = d, rate = d.Rate })
				d.Rate = d.Rate * (if phone then 0.5 else 1)
				d.Enabled = true -- au tout début : 15 s pour être pleines
			end
		end
	end
	local adopted = false
	local lastGlow = -1

	-- ==== la coulée : des rubans bout à bout, révélés du haut vers le bas
	local COULEE = Volcano.COULEE
	local function pt(i: number): Vector3
		local c = COULEE[math.clamp(i, 1, #COULEE)]
		return (cv * CFrame.new(V3(c[1], c[2] + 2, c[3] - 7) * K)).Position
	end
	local function tangente(i: number): Vector3
		return (pt(i - 1) - pt(i + 1)).Unit
	end
	local flows: { { beam: Beam, height: number } } = {}
	local long = 0
	for i = #COULEE, 2, -1 do
		local pas = (pt(i - 1) - pt(i)).Magnitude
		local k = ruban("Coulee", attache(Volcano.Along(pt(i), tangente(i) * 9)), attache(Volcano.Along(pt(i - 1), tangente(i - 1) * 9)), "coulee", RGB(255, 255, 255), NumberSequence.new(0), { Width0 = COULEE[i][4] * K, Width1 = COULEE[i - 1][4] * K, FaceCamera = true, Segments = 6, CurveSize0 = pas / 3, CurveSize1 = pas / 3, LightEmission = 0.25, Brightness = 1.5, TextureSpeed = 0.5, TextureMode = Enum.TextureMode.Wrap, TextureLength = 220, Enabled = false })
		k:SetTextureOffset(-(long / 220) % 1)
		long += pas
		table.insert(flows, { beam = k, height = COULEE[i][2] })
	end

	-- ==== la colonne : chaque nappe est la parabole du magma, tracée par deux Beams
	local sheets = Volcano.Sheets(if phone then 20 else 43)
	local jets: { { any } } = {}
	for q in sheets do
		local pair = {}
		for _, s in { { 0, 0.5, "jet_corps" }, { 0.36, 1, "jet_langues" } } :: { { any } } do
			local bout = s[3] == "jet_langues"
			local k = ruban("Jet", attache(nil), attache(nil), s[3], RGB(255, 255, 255), if bout then NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 1) }) else NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }), { FaceCamera = true, Segments = 14, LightEmission = 0.25, Brightness = 1.5, TextureMode = Enum.TextureMode.Wrap, TextureLength = 260, TextureSpeed = 1.1, Enabled = false })
			k.Color = if bout then ColorSequence.new(RGB(255, 225, 190), RGB(255, 130, 60)) else ColorSequence.new(RGB(255, 255, 255), RGB(255, 225, 190))
			k:SetTextureOffset(q * 0.37 % 1)
			table.insert(pair, { beam = k, a = s[1], b = s[2] })
		end
		jets[q] = pair
	end

	-- ==== gouttes, roches, météores posés
	local dropsMax = if phone then 12 else 40
	local drops: { [number]: any } = {}
	local dropCount = 0
	local rocks: { [Instance]: any } = {}
	local landed: { [Instance]: any } = {}
	local watch = WATCH
	local glowLamp: any = nil

	local function rockVisual(rock: Instance): any?
		local template = options.Assets:FindFirstChild(EventDecor.Models.Meteor)
		local to, at, flight = rock:GetAttribute("To"), rock:GetAttribute("At"), rock:GetAttribute("Flight")
		if template == nil or not template:IsA("Model") or typeof(to) ~= "Vector3" or type(at) ~= "number" or type(flight) ~= "number" then
			return nil
		end
		local model = template:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d.Name == "Coeur" then -- le coffre du modèle laisse la place à la vraie caisse
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		model.Parent = F
		local visual: any = { model = model, to = to, at = at, flight = math.max(flight, 0.1), side = rock:GetAttribute("Side") or 0, spin = rock:GetAttribute("Spin") or 0, base = model:GetScale(), scale = -1, trails = {}, shadow = nil }
		for _, r in TRAILS do
			local points: { Attachment } = {}
			for j = 0, 6 do
				points[j] = attache(nil)
			end
			local beams: { Beam } = {}
			for j = 0, 5 do
				beams[j] = ruban("Traine" .. r[1], points[j], points[j + 1], "traine", r[5], NumberSequence.new(0.12 + 0.88 * j / 6, 0.12 + 0.88 * (j + 1) / 6), { FaceCamera = true, LightEmission = r[6], ZOffset = r[6], Enabled = false })
			end
			table.insert(visual.trails, { def = r, points = points, beams = beams })
		end
		return visual
	end
	local function dropRock(rock: Instance)
		local visual = rocks[rock]
		rocks[rock] = nil
		if visual then
			visual.model:Destroy()
			if visual.shadow then
				visual.shadow:Destroy()
			end
			for _, trail in visual.trails do
				for j = 0, 6 do
					trail.points[j]:Destroy()
				end
			end
		end
	end

	-- Météore posé par le serveur : ses éclats vont à la place de son état (attributs fendu, pret, eclats : pivot * attribut).
	local function watchLanded()
		for _, child in Workspace:GetChildren() do
			if child.Name == "EventMeteor" and child:IsA("Model") and landed[child] == nil then
				local parts: { { part: BasePart, rest: CFrame, from: CFrame, to: CFrame } } = {}
				for _, d in child:GetDescendants() do
					if d:IsA("BasePart") then
						table.insert(parts, { part = d, rest = d.CFrame, from = d.CFrame, to = d.CFrame })
					end
				end
				landed[child] = { pivot = child:GetPivot(), parts = parts, state = nil, since = math.huge, core = nil, lamps = {}, seen = false }
			end
		end
		for model, entry in landed do
			if model.Parent == nil then
				if entry.core then
					entry.core:Destroy()
				end
				for _, lamp in entry.lamps do
					lamp:Destroy()
				end
				landed[model] = nil
				continue
			end
			local left, max = model:GetAttribute("MeteorHits"), model:GetAttribute("MeteorMaxHits")
			local state = Volcano.RockState(if type(left) == "number" then left else 1, if type(max) == "number" then max else 1, model:GetAttribute("MeteorOpen") == true, options.Decor.CrackShare, options.Decor.ReadyShare)
			local opens = state == "eclats" and entry.seen -- L-1057 : pas celui déjà ouvert quand la scène arrive
			entry.seen = true
			if state ~= entry.state then
				if opens and #entry.parts > 0 then -- sans pièce : trop loin, pas chargé, sa place n'est pas sûre
					say("Meteor_Break", entry.pivot.Position)
				end
				entry.state, entry.since = state, 0
				for _, p in entry.parts do
					local offset = if state then p.part:GetAttribute(state) else nil
					p.from = p.part.CFrame
					p.to = if typeof(offset) == "CFrame" then entry.pivot * offset else p.rest
					if p.part.Name == "Coeur" and state == "eclats" then
						p.part.LocalTransparencyModifier = 1
					end
				end
				local ground = entry.pivot.Position
				if (state == "fendu" or state == "pret") and entry.core == nil then -- le cœur de magma qui luit dans la fente
					local core: any = piece(1, "CoeurMagma")
					if core then
						core.Size *= 2.75
						core.CFrame = CFrame.new(ground + V3(0, 4.2, 0))
						dress(core, true)
						entry.core = core
					end
				elseif state == "eclats" then
					if entry.core then
						entry.core:Destroy()
						entry.core = nil
					end
					if options.Effects then -- deux lampes chaudes posées bas, tournées vers le haut : les caisses, jamais le sol
						for _, q in { { V3(15, 1.3, 9), 2 }, { V3(13, 1.3, -11), 1.1 } } :: { { any } } do
							local s = Instance.new("Part")
							s.Name, s.Size, s.Transparency, s.CFrame = "LumiereCaisse", V3(2, 2, 0.2), 1, CFrame.lookAt(ground + q[1], ground + V3(0, 8, 0))
							s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch = true, false, false, false
							local l = Instance.new("SurfaceLight")
							l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = Enum.NormalId.Front, 38, 24, q[2], RGB(255, 226, 190), false, s
							s.Parent = F
							table.insert(entry.lamps, s)
						end
					end
				end
			end
		end
	end

	self.step = function(t: number, dt: number, now: number)
		wake(t)
		-- le volcan (arrivé plus tard par le réseau : adopté dès qu'il est là)
		if not adopted then
			local volcano = Workspace:FindFirstChild("EventVolcano")
			if volcano ~= nil then
				adopted = true
				adopt(volcano)
			end
		end
		local a = Volcano.Glow(t)
		if math.abs(a - lastGlow) > 0.01 then
			lastGlow = a
			for _, g in glows do
				g.sa.EmissiveStrength = mel(g.from, g.to, a)
			end
		end
		local front = Volcano.Front(t)
		for _, flow in flows do
			local shown = flow.height >= front
			if flow.beam.Enabled ~= shown then
				flow.beam.Enabled = shown
			end
		end
		for q, sheet in sheets do
			local v0, T = Volcano.SheetAt(sheet, q, t)
			local shown = T > 0.05
			for _, jet in jets[q] do
				local k: Beam = jet.beam
				if k.Enabled ~= shown then
					k.Enabled = shown
				end
				if shown then
					local d0, d1 = jet.a * T, jet.b * T
					local p0, s0 = Volcano.SheetPoint(sheet, v0, d0)
					local p1, s1 = Volcano.SheetPoint(sheet, v0, d1);
					(k.Attachment0 :: Attachment).WorldCFrame = frame * Volcano.Along(p0, s0);
					(k.Attachment1 :: Attachment).WorldCFrame = frame * Volcano.Along(p1, s1)
					k.Width0, k.Width1 = sheet.la * (0.6 + 1.05 * jet.a), sheet.la * (0.6 + 1.05 * jet.b)
					k.CurveSize0, k.CurveSize1 = s0.Magnitude * (d1 - d0) / 3, s1.Magnitude * (d1 - d0) / 3
				end
			end
		end
		-- petites gouttes étirées, couchées sur leur vitesse
		local last = math.floor((t - Volcano.TD) * Volcano.CAD)
		for k = math.max(0, last - 7 * Volcano.CAD), last do
			local drop = Volcano.Drop(k, t)
			local held = drops[k]
			if drop == nil then
				if held then
					held.part:Destroy()
					drops[k] = nil
					dropCount -= 1
				end
				continue
			end
			if held == nil then
				local part: any = if dropCount < dropsMax then piece(k, "Goutte") else nil
				if part == nil then
					continue
				end
				held = { part = part, size = part.Size, hot = drop.hot }
				dress(part, drop.hot)
				drops[k] = held
				dropCount += 1
			elseif held.hot ~= drop.hot then
				held.hot = drop.hot
				dress(held.part, drop.hot)
			end
			held.part.Size = held.size * drop.size * V3(1, drop.stretch, 1)
			held.part.CFrame = frame * Volcano.Along(drop.pose, drop.speed) * CFrame.Angles(0, 0, rad(-90)) -- l'axe Y suit la vitesse
		end
		for k, held in drops do
			if k < last - 7 * Volcano.CAD then
				held.part:Destroy()
				drops[k] = nil
				dropCount -= 1
			end
		end
		-- roches en vol
		for _, rock in options.Scene:GetChildren() do
			if rock.Name == "Rock" and rocks[rock] == nil and rock:GetAttribute("Landed") ~= true then
				rocks[rock] = rockVisual(rock) or false
			end
		end
		for rock, visual in rocks do
			if rock.Parent == nil or rock:GetAttribute("Landed") == true then
				if rock:GetAttribute("Landed") == true then
					impact(rock)
				end
				dropRock(rock)
				continue
			elseif visual == false then
				continue
			end
			local k = (now - visual.at) / visual.flight
			if k >= 1 then
				impact(rock)
				dropRock(rock)
				continue
			end
			k = math.max(k, 0)
			local s = Volcano.RockScale(k)
			if math.abs(s - visual.scale) > 0.02 then
				visual.scale = s
				visual.model:ScaleTo(visual.base * s)
			end
			visual.model:PivotTo(Volcano.RockPose(crater, visual.to, k, visual.side, visual.spin))
			for _, trail in visual.trails do
				local r = trail.def
				for j = 0, 6 do
					local kj = k - r[2] * j / 6
					trail.points[j].WorldCFrame = CFrame.new(Volcano.Traj(crater, visual.to, math.max(kj, 0), visual.side))
					if j < 6 then
						local k0, k1 = kj, k - r[2] * (j + 1) / 6
						local beam: Beam = trail.beams[j]
						local shown = k1 >= 0
						if beam.Enabled ~= shown then
							beam.Enabled = shown
						end
						if shown then
							beam.Width0, beam.Width1 = mel(r[3], r[4], j / 6) * mel(4.5, 1, k0), mel(r[3], r[4], (j + 1) / 6) * mel(4.5, 1, k1)
						end
					end
				end
			end
			if visual.shadow == nil and (1 - k) * visual.flight <= options.Decor.RockShadowLead then -- ombre au bord irrégulier, 1 s avant
				local shadow: any = piece(1, "Ombre")
				if shadow then
					shadow.Size, shadow.CFrame, shadow.Color, shadow.Material, shadow.Transparency = V3(11, 0.12, 9), CFrame.new(visual.to + V3(0, 0.1, 0)), RGB(20, 12, 14), Enum.Material.SmoothPlastic, 0.3
					visual.shadow = shadow
				end
			end
		end
		-- météores posés : état relevé quatre fois par seconde, éclats menés à leur place en douceur
		watch += dt
		if watch >= WATCH then
			watch = 0
			watchLanded()
		end
		for _, entry in landed do
			if entry.since < STATE_TIME then
				entry.since += dt
				local u = lisse(0, STATE_TIME, entry.since)
				for _, p in entry.parts do
					p.part.CFrame = p.from:Lerp(p.to, u)
				end
			end
		end
		-- lueur rouge du volcan : une seule lampe, basse, dans le dos du joueur et tournée vers le haut (jamais la chaussée)
		if options.Effects then
			local here = options.Position()
			if here ~= nil and SafeZone.Contains(here) then -- son script : dans la rue seulement, pas au lobby
				if glowLamp ~= nil then
					glowLamp.CFrame = CFrame.new(here.X, here.Y - 500, here.Z)
				end
			elseif here ~= nil then
				local lamp = glowLamp
				if lamp == nil then
					local s = Instance.new("Part")
					s.Name, s.Size, s.Transparency = "Lueur", V3(2, 2, 0.2), 1
					s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch = true, false, false, false
					local l = Instance.new("SurfaceLight")
					l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = Enum.NormalId.Front, 36, 22, 2, RGB(255, 84, 30), false, s
					s.Parent = F
					glowLamp = s
					lamp = s
				end
				local back = V3(crater.X - here.X, 0, crater.Z - here.Z)
				local feet = here - V3(0, 3, 0)
				if back.Magnitude > 1 then
					lamp.CFrame = CFrame.lookAt(feet + back.Unit * 12 + V3(0, 1.5, 0), feet + V3(0, 6.5, 0))
				end
			end
		end
	end
	self.restore = function()
		for _, sound in sounds do
			sound:Destroy()
		end
		for _, smoke in smokes do
			if smoke.emitter.Parent ~= nil then
				smoke.emitter.Enabled = false
				smoke.emitter.Rate = smoke.rate
			end
		end
		for _, entry in landed do
			for _, p in entry.parts do
				if p.part.Parent ~= nil then
					p.part.CFrame = p.rest
					p.part.LocalTransparencyModifier = 0
				end
			end
		end
	end
	return self
end

function VolcanoScene:Step(t: number, dt: number, now: number)
	if not self.dead then
		self.step(t, dt, now)
	end
end

function VolcanoScene:Destroy()
	if not self.dead then
		self.dead = true
		self.restore()
		self.folder:Destroy()
	end
end

return VolcanoScene
