--!strict
-- Reveal/HideShelves (client ; Cantin 10/12, Supérette, rayons serrés : « l'écran recule comme il était à la base,
-- mais tu caches l'étagère qui bloque le visuel de l'animation » ; Features.UnboxHideShelves / UnboxHideShelvesDev ;
-- valeurs : Config/Reveal.HideShelves). Module d'aide (sous-dossier : le Loader ne le démarre pas), appelé par
-- Reveal/Unbox.Clear chez l'ouvreur seulement : la caméra de l'ouverture (et de la révélation hors rig CAM_Reveal)
-- garde sa place d'avant, et les meubles du magasin qui coupent la vue entre elle et la scène sont cachés en entier,
-- en local (LocalTransparencyModifier), avec un fondu court, puis rendus exactement à la fin. Rien n'est envoyé au
-- serveur, la map n'est pas modifiée (ni Transparency, ni CanCollide, ni parent).
--
-- Sens de l'animation : la caméra se place côté allée (Unbox.CameraTarget : le pied du colis + l'allée × Distance, du
-- côté de la première place du perso). Le balayage part de cette caméra vers chaque point à voir (point visé, milieu
-- du colis, torse du perso) : seuls les meubles de ce côté-là, entre la caméra et la scène, sont pris. Le rayon d'où
-- vient le colis est derrière lui : jamais sur ces lignes.
--
-- Balayage : une boîte de Radius × 2 de côté le long de chaque ligne caméra → point (Workspace:GetPartBoundsInBox),
-- arrêtée StopShort studs avant le point (le rayon d'où vient le colis, juste derrière, n'est pas touché).
--
-- Qu'est-ce qu'une étagère (un « meuble ») ? Une pièce touchée par le balayage ne compte que si :
--   - elle est dans le modèle du magasin (le NPCStore de l'ouverture) : rien hors du magasin ;
--   - ni elle ni un de ses parents (jusqu'au magasin) n'est : exclu par la scène (copie locale du colis, colis du
--     rayon, personnages), un modèle avec un Humanoid (vigile, PNJ), tagué ShelfBox, ShelfItem ou EventShelf (colis et
--     objets des rayons), ou nommé comme une pièce du contrat du magasin (Window, WindowFractured, Shutter, Door, Bounds,
--     SignPart) ;
--   - elle est visible (Transparency < 0,95) et de taille de meuble : hauteur ≤ MaxHeight, plus grand côté au sol ≤
--     MaxLength, son haut à plus de FloorSkin au-dessus du sol (le sol et les tapis jamais), son bas sous MaxHeight
--     (le plafond, les spots et les bandeaux hauts jamais).
-- Le meuble caché est alors, dans cet ordre :
--   1. le plus haut Model parent de la pièce (sous le magasin) qui a une taille de meuble debout : boîte de toutes ses
--      pièces de hauteur ≤ MaxHeight, plus grand côté au sol ≤ MaxLength, posée au sol (bas ≤ sol + StandReach), au plus
--      MaxParts pièces, sans Humanoid ni pièce du contrat, et qui ne contient ni le pied du colis ni le perso. Exemples
--      (Supérette de Clément) : Interior et Gondoles (toute la salle) sont trop grands, Gondole_4 est pris en entier ;
--      de même RayonMural_N, GondoleFond_N, Ilot_NN ;
--   2. sinon (pièces en vrac dans un grand modèle, comme un mobilier fait d'un seul Model), les pièces sœurs (même
--      parent direct) de taille de meuble qui se touchent (à Touch près), de proche en proche, si leur boîte a une
--      taille de meuble debout (même règle) ;
--   3. sinon rien (la caméra fait comme avant devant cette pièce : rapprochée, ou pièce cachée une à une).
-- Avec le meuble : ses décalques, textures, SurfaceGui, BillboardGui, effets (ParticleEmitter, Beam, Trail, Fire,
-- Smoke, Sparkles) et contours (Highlight), et le décor posé dessus (toute pièce du magasin entièrement dans sa boîte
-- élargie de DecorMargin et de taille de pièce de meuble : produits, étiquettes ; jamais une dalle du sol), avec les
-- mêmes exclusions (les colis tagués restent visibles).
-- Au plus MaxUnits meubles par ouverture. Un meuble pris le reste jusqu'à la fin de la scène (pas de clignotement).
--
-- Remise : chaque propriété touchée est notée avec sa valeur d'avant, une seule fois pour tous les masquages en cours
-- (deux ouvertures qui se suivent se partagent la même valeur d'avant : jamais une valeur à moitié fondue remise) ; la
-- valeur montrée est celle du masquage le plus avancé. Si un autre code change la propriété pendant le masquage, la
-- nouvelle valeur devient celle à remettre (comme HideOthersController). Fin de la scène (normale ou interrompue : mort,
-- personnage retiré, départ, crochetage suivi de la cinématique, nouvelle ouverture) : fondu de sortie (FadeOut),
-- puis la valeur d'avant exactement ; Release(session, true) : tout de suite.
--
-- API : New(spec) → session ou nil ; Look(session, from, targets, behind?) → instances que la caméra doit traverser
-- (meubles cachés ou à cacher, et meuble juste derrière elle) ; Claim(session, cam, targets) : cache ce qui coupe la vue depuis la caméra retenue ;
-- Release(session, instant?) ; Step(dt) (branché sur RunService.Heartbeat tant que quelque chose est caché ; un banc
-- l'appelle lui-même) ; Resolve(session, part) (la règle, pour un banc) ; GetState(session?).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService: any = (function(): any
	local ok, service = pcall(function(): any
		return game:GetService("RunService")
	end)
	return if ok then service else nil
end)()

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local RevealConfig = require(Config:WaitForChild("Reveal")) :: any
local S: any = RevealConfig.HideShelves

local HideShelves = {}

type Box = { x0: number, y0: number, z0: number, x1: number, y1: number, z1: number }

-- Un meuble trouvé (Resolve) : sa clé (le Model, ou la première pièce du groupe), ses pièces, sa boîte, ce que la
-- caméra doit traverser (le Model, ou les pièces du groupe).
type Found = { key: Instance, root: Instance?, parts: { BasePart }, box: Box, skip: { Instance } }

type Entry = { inst: Instance, prop: string, base: any, written: any, holders: { [any]: boolean } }

type Unit = {
	key: Instance,
	session: any,
	members: { Instance },
	skip: { Instance },
	alpha: number,
	target: number,
}

export type Session = {
	store: Instance,
	floorY: number,
	keep: { Vector3 },
	exclude: { Instance },
	excludeSet: { [Instance]: boolean },
	verdict: { [Instance]: any }, -- pièce → Found ou false
	models: { [Instance]: any }, -- Model → Found ou false
	pools: { [Instance]: any }, -- parent → Pool ou false (règle 2)
	units: { [Instance]: Unit },
	count: number,
	released: boolean,
}

local entries: { [Instance]: Entry } = {}
local live: { Unit } = {}
local loop: RBXScriptConnection? = nil

local GUARD_NAMES: { [string]: boolean } = {}
local TAGS: { string } = {}
local ENABLED_CLASSES = { "LayerCollector", "Highlight", "ParticleEmitter", "Beam", "Trail", "Fire", "Smoke", "Sparkles" }
if type(S) == "table" then
	for _, name in S.Protected or {} do
		GUARD_NAMES[name] = true
	end
	for _, tag in S.Tags or {} do
		table.insert(TAGS, tag)
	end
end

-- Boîtes alignées sur les axes du monde ------------------------------------------------------------------------------

local function boxOf(part: BasePart): Box
	local cf = part.CFrame
	local size = part.Size
	local p, r, u, l = cf.Position, cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z) / 2
	local hy = (math.abs(r.Y) * size.X + math.abs(u.Y) * size.Y + math.abs(l.Y) * size.Z) / 2
	local hz = (math.abs(r.Z) * size.X + math.abs(u.Z) * size.Y + math.abs(l.Z) * size.Z) / 2
	return { x0 = p.X - hx, y0 = p.Y - hy, z0 = p.Z - hz, x1 = p.X + hx, y1 = p.Y + hy, z1 = p.Z + hz }
end

local function union(a: Box?, b: Box): Box
	if a == nil then
		return { x0 = b.x0, y0 = b.y0, z0 = b.z0, x1 = b.x1, y1 = b.y1, z1 = b.z1 }
	end
	return {
		x0 = math.min(a.x0, b.x0),
		y0 = math.min(a.y0, b.y0),
		z0 = math.min(a.z0, b.z0),
		x1 = math.max(a.x1, b.x1),
		y1 = math.max(a.y1, b.y1),
		z1 = math.max(a.z1, b.z1),
	}
end

local function grow(a: Box, d: number): Box
	return { x0 = a.x0 - d, y0 = a.y0 - d, z0 = a.z0 - d, x1 = a.x1 + d, y1 = a.y1 + d, z1 = a.z1 + d }
end

local function touches(a: Box, b: Box, gap: number): boolean
	return a.x0 <= b.x1 + gap and b.x0 <= a.x1 + gap and a.y0 <= b.y1 + gap and b.y0 <= a.y1 + gap and a.z0 <= b.z1 + gap and b.z0 <= a.z1 + gap
end

local function within(inner: Box, outer: Box): boolean
	return inner.x0 >= outer.x0 and inner.y0 >= outer.y0 and inner.z0 >= outer.z0 and inner.x1 <= outer.x1 and inner.y1 <= outer.y1 and inner.z1 <= outer.z1
end

local function holds(a: Box, p: Vector3): boolean
	return p.X >= a.x0 and p.X <= a.x1 and p.Y >= a.y0 and p.Y <= a.y1 and p.Z >= a.z0 and p.Z <= a.z1
end

-- Règle « taille de meuble » -----------------------------------------------------------------------------------------

-- Une pièce de meuble : ni sol, ni plafond, ni mur (voir l'en-tête).
local function pieceSized(box: Box, floorY: number): boolean
	return box.y1 - box.y0 <= S.MaxHeight
		and math.max(box.x1 - box.x0, box.z1 - box.z0) <= S.MaxLength
		and box.y1 > floorY + S.FloorSkin
		and box.y0 < floorY + S.MaxHeight
end

-- Un meuble entier, debout sur le sol, qui ne contient ni le colis ni le perso.
local function unitSized(session: Session, box: Box): boolean
	if not pieceSized(box, session.floorY) or box.y0 > session.floorY + S.StandReach then
		return false
	end
	local around = grow(box, 0.25)
	for _, point in session.keep do
		if holds(around, point) then
			return false
		end
	end
	return true
end

local function tagged(inst: Instance): boolean
	for _, tag in TAGS do
		local ok, has = pcall(CollectionService.HasTag, CollectionService, inst, tag)
		if ok and has then
			return true
		end
	end
	return false
end

-- `inst` ou un de ses parents, jusqu'à `stop` (non compris), est à laisser tel quel (voir l'en-tête).
local function guardedUpTo(session: Session, inst: Instance, stop: Instance?): boolean
	local at: Instance? = inst
	while at ~= nil and at ~= stop do
		if session.excludeSet[at] or GUARD_NAMES[at.Name] or tagged(at) then
			return true
		end
		if at:IsA("Model") and at:FindFirstChildOfClass("Humanoid") ~= nil then
			return true
		end
		at = at.Parent
	end
	return false
end

-- Dans le magasin et rien à laisser sur le chemin.
local function inStore(session: Session, inst: Instance): boolean
	local ok, inside = pcall(function(): boolean
		return inst:IsDescendantOf(session.store)
	end)
	return ok and inside and not guardedUpTo(session, inst, session.store)
end

local function visible(part: BasePart): boolean
	return part.Transparency < 0.95
end

-- Meuble = un Model (règle 1) ; false si ce Model n'en est pas un.
local function modelFound(session: Session, model: Instance): any
	local cached = session.models[model]
	if cached ~= nil then
		return cached
	end
	local result: any = false
	local parts: { BasePart } = {}
	local box: Box? = nil
	local okScan = pcall(function()
		for _, d in model:GetDescendants() do
			if GUARD_NAMES[d.Name] or d:IsA("Humanoid") then
				box = nil
				parts = {}
				error("garde")
			end
			if d:IsA("BasePart") and not guardedUpTo(session, d, model) then
				table.insert(parts, d)
				if #parts > S.MaxParts then
					error("trop de pièces")
				end
				local b = union(box, boxOf(d))
				box = b
				if b.y1 - b.y0 > S.MaxHeight or math.max(b.x1 - b.x0, b.z1 - b.z0) > S.MaxLength then
					error("trop grand") -- la boîte ne fait que grandir : inutile d'aller plus loin (Interior, Gondoles)
				end
			end
		end
	end)
	if okScan and box ~= nil and #parts > 0 and unitSized(session, box :: Box) then
		result = { key = model, root = model, parts = parts, box = box, skip = { model } } :: Found
	end
	session.models[model] = result
	return result
end

-- Pièces d'un parent candidates à la règle 2 (visibles, taille de pièce de meuble, rien à laisser), et leurs boîtes ;
-- une fois par parent et par ouverture. nil : trop d'enfants.
type Pool = { parts: { BasePart }, boxes: { [BasePart]: Box } }
local function poolOf(session: Session, parent: Instance): Pool?
	local cached = session.pools[parent]
	if cached ~= nil then
		return if cached then cached else nil
	end
	local children = parent:GetChildren()
	local result: any = false
	if #children <= S.MaxSiblings then
		local pool: Pool = { parts = {}, boxes = {} }
		for _, child in children do
			if child:IsA("BasePart") and visible(child) and not guardedUpTo(session, child, parent) then
				local b = boxOf(child)
				if pieceSized(b, session.floorY) then
					table.insert(pool.parts, child)
					pool.boxes[child] = b
				end
			end
		end
		result = pool
	end
	session.pools[parent] = result
	return if result then result else nil
end

-- Meuble = pièces sœurs qui se touchent (règle 2) : le meuble ou nil, et les pièces du groupe (même verdict pour toutes).
local function clusterFound(session: Session, part: BasePart): (Found?, { BasePart })
	local parent = part.Parent
	local pool = if parent then poolOf(session, parent) else nil
	if pool == nil or pool.boxes[part] == nil then
		return nil, { part }
	end
	local boxes = pool.boxes
	local taken: { [BasePart]: boolean } = { [part] = true }
	local queue: { BasePart } = { part }
	local parts: { BasePart } = {}
	local box: Box? = nil
	while #queue > 0 do
		local current = table.remove(queue) :: BasePart
		table.insert(parts, current)
		box = union(box, boxes[current])
		if #parts > S.MaxParts then
			return nil, parts
		end
		for _, other in pool.parts do
			if not taken[other] and touches(boxes[current], boxes[other], S.Touch) then
				taken[other] = true
				table.insert(queue, other)
			end
		end
	end
	if box == nil or not unitSized(session, box :: Box) then
		return nil, parts
	end
	local skip: { Instance } = {}
	for _, p in parts do
		table.insert(skip, p)
	end
	local found: Found = { key = parts[1], root = nil, parts = parts, box = box :: Box, skip = skip }
	return found, parts
end

-- La règle « qu'est-ce qu'une étagère » pour une pièce touchée par le balayage : le meuble à cacher, ou nil.
function HideShelves.Resolve(session: Session, part: Instance): Found?
	local cached = session.verdict[part]
	if cached ~= nil then
		return if cached then cached else nil
	end
	local result: any = false
	if part:IsA("BasePart") and visible(part) and inStore(session, part) and pieceSized(boxOf(part), session.floorY) then
		-- Règle 1 : le plus haut Model parent (sous le magasin) qui est un meuble.
		local chain: { Instance } = {}
		local at = part.Parent
		while at ~= nil and at ~= session.store do
			table.insert(chain, at)
			at = at.Parent
		end
		for i = #chain, 1, -1 do
			local model = chain[i]
			if model:IsA("Model") then
				local found = modelFound(session, model)
				if found then
					result = found
					break
				end
			end
		end
		-- Règle 2 : les pièces sœurs qui se touchent.
		if not result then
			local found, group = clusterFound(session, part)
			result = found or false
			for _, p in group do
				if session.verdict[p] == nil then
					session.verdict[p] = result
				end
			end
		end
	end
	session.verdict[part] = result
	return if result then result else nil
end

-- Balayage -----------------------------------------------------------------------------------------------------------

local function sweep(session: Session, from: Vector3, targets: { Vector3 }, behind: number): { Found }
	local list: { Found } = {}
	local seen: { [any]: boolean } = {}
	for _, target in targets do
		local offset = target - from
		local length = offset.Magnitude - S.StopShort + behind
		if length > 0.05 then
			local direction = offset.Unit
			local mid = from + direction * (length / 2 - behind)
			local ok, parts = pcall(function(): any
				local params = OverlapParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = session.exclude
				return Workspace:GetPartBoundsInBox(
					CFrame.lookAt(mid, mid + direction),
					Vector3.new(S.Radius * 2, S.Radius * 2, length),
					params
				)
			end)
			if ok and type(parts) == "table" then
				for _, part in parts do
					local found = HideShelves.Resolve(session, part)
					if found and not seen[found.key] then
						seen[found.key] = true
						table.insert(list, found)
					end
				end
			end
		end
	end
	return list
end

-- Valeurs locales (une seule valeur d'avant pour tous les masquages) ------------------------------------------------

local function smooth(a: number): number
	return a * a * (3 - 2 * a)
end

local function apply(entry: Entry)
	local a = 0
	for unit in entry.holders do
		a = math.max(a, (unit :: Unit).alpha)
	end
	local inst: any = entry.inst
	local okRead, current = pcall(function(): any
		return inst[entry.prop]
	end)
	if not okRead then
		return
	end
	local written = entry.written
	if written ~= nil and current ~= written and not (type(current) == "number" and type(written) == "number" and math.abs(current - written) < 1e-4) then
		entry.base = current -- un autre code l'a changée pendant le masquage : la nouvelle valeur est celle à remettre
	end
	local value: any
	if entry.prop == "Enabled" then
		value = if a > 0 then false else entry.base
	else
		local base = tonumber(entry.base) or 0
		value = if a > 0 then base + (1 - base) * smooth(a) else entry.base
	end
	if value ~= current then
		pcall(function()
			inst[entry.prop] = value
		end)
	end
	entry.written = value
end

local function propOf(inst: Instance): string?
	if inst:IsA("BasePart") or inst:IsA("Decal") then -- Decal : Texture comprise
		return "LocalTransparencyModifier"
	end
	for _, class in ENABLED_CLASSES do
		if inst:IsA(class) then
			return "Enabled"
		end
	end
	return nil
end

-- Pièces, décalques, interfaces et effets d'un meuble, puis le décor posé dessus.
local function membersOf(session: Session, found: Found): ({ Instance }, { Instance })
	local members: { Instance } = {}
	local seen: { [Instance]: boolean } = {}
	local skip = table.clone(found.skip)
	local function add(inst: Instance, stop: Instance?)
		if seen[inst] or propOf(inst) == nil then
			return
		end
		if stop ~= nil and guardedUpTo(session, inst, stop) then
			return
		end
		seen[inst] = true
		table.insert(members, inst)
	end
	local root = found.root
	if root ~= nil then
		for _, d in root:GetDescendants() do
			add(d, root)
		end
	else
		for _, part in found.parts do
			add(part, nil)
			for _, d in part:GetDescendants() do
				add(d, part)
			end
		end
	end
	-- Décor posé dessus : entièrement dans la boîte du meuble élargie de DecorMargin.
	local outer = grow(found.box, S.DecorMargin)
	local ok, parts = pcall(function(): any
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = session.exclude
		local center = Vector3.new((outer.x0 + outer.x1) / 2, (outer.y0 + outer.y1) / 2, (outer.z0 + outer.z1) / 2)
		local size = Vector3.new(outer.x1 - outer.x0, outer.y1 - outer.y0, outer.z1 - outer.z0)
		return Workspace:GetPartBoundsInBox(CFrame.new(center), size, params)
	end)
	if ok and type(parts) == "table" then
		for _, part in parts do
			-- (pieceSized : jamais une dalle du sol sous le meuble)
			local box = if not seen[part] and part:IsA("BasePart") then boxOf(part) else nil
			if box and within(box, outer) and pieceSized(box, session.floorY) and inStore(session, part) then
				add(part, nil)
				table.insert(skip, part)
				for _, d in part:GetDescendants() do
					add(d, part)
				end
			end
		end
	end
	return members, skip
end

-- Boucle des fondus ----------------------------------------------------------------------------------------------------

local function stopLoop()
	local connection = loop
	if connection then
		loop = nil
		connection:Disconnect()
	end
end

local function startLoop()
	if loop ~= nil or RunService == nil then
		return
	end
	pcall(function()
		loop = RunService.Heartbeat:Connect(function(dt: number)
			HideShelves.Step(dt)
		end)
	end)
end

function HideShelves.Step(dt: number)
	if type(S) ~= "table" then
		return
	end
	for _, unit in live do
		if unit.target > unit.alpha then
			unit.alpha = if S.FadeIn > 0 then math.min(unit.target, unit.alpha + dt / S.FadeIn) else unit.target
		elseif unit.target < unit.alpha then
			unit.alpha = if S.FadeOut > 0 then math.max(unit.target, unit.alpha - dt / S.FadeOut) else unit.target
		end
	end
	for _, entry in entries do
		apply(entry)
	end
	for i = #live, 1, -1 do
		local unit = live[i]
		if unit.target <= 0 and unit.alpha <= 0 then
			table.remove(live, i)
			local session = unit.session :: Session
			if session.units[unit.key] == unit then
				session.units[unit.key] = nil
			end
			for _, inst in unit.members do
				local entry = entries[inst]
				if entry then
					entry.holders[unit] = nil
					if next(entry.holders) == nil then
						apply(entry) -- la valeur d'avant (ou celle qu'un autre code a posée entre-temps)
						entries[inst] = nil
					end
				end
			end
		end
	end
	if #live == 0 then
		stopLoop()
	end
end

-- API ------------------------------------------------------------------------------------------------------------------

-- spec : store (le NPCStore de l'ouverture), floorY (sol de l'allée, pied du colis), keep (points jamais dans un
-- meuble caché : le colis, le perso), exclude (copie locale du colis, colis du rayon, personnages). nil : rien à faire
-- (pas de magasin, Config sans HideShelves).
function HideShelves.New(spec: { store: Instance?, floorY: number, keep: { Vector3 }?, exclude: { Instance }? }): Session?
	local store = spec.store
	if store == nil or type(S) ~= "table" then
		return nil
	end
	local exclude: { Instance } = {}
	local excludeSet: { [Instance]: boolean } = {}
	local given: { Instance } = spec.exclude or {}
	for _, inst in given do
		table.insert(exclude, inst)
		excludeSet[inst] = true
	end
	return {
		store = store,
		floorY = spec.floorY,
		keep = spec.keep or {},
		exclude = exclude,
		excludeSet = excludeSet,
		verdict = {},
		models = {},
		pools = {},
		units = {},
		count = 0,
		released = false,
	}
end

-- Ce que la caméra doit traverser pour garder sa place : les meubles cachés en ce moment (toutes les ouvertures), et
-- ceux qui couperaient la vue depuis `from` (place prévue de la caméra), dans la limite de MaxUnits ; le balayage part
-- `behind` studs derrière `from` (la sphère de Unbox.roomy) : un meuble juste derrière la caméra est traversé (pas
-- caché : hors de la vue), pour qu'il ne la fasse pas avancer.
function HideShelves.Look(session: Session, from: Vector3, targets: { Vector3 }, behind: number?): { Instance }
	local out: { Instance } = {}
	for _, unit in live do
		if unit.target > 0 or unit.alpha > 0 then
			table.move(unit.skip, 1, #unit.skip, #out + 1, out)
		end
	end
	if session.released then
		return out
	end
	local room = S.MaxUnits - session.count
	for _, found in sweep(session, from, targets, math.max(behind or 0, 0)) do
		if session.units[found.key] == nil then
			if room <= 0 then
				break
			end
			room -= 1
			table.move(found.skip, 1, #found.skip, #out + 1, out)
		end
	end
	return out
end

-- Cache (fondu d'entrée) les meubles qui coupent la vue depuis `cam` (place retenue de la caméra) vers `targets`.
function HideShelves.Claim(session: Session, cam: Vector3, targets: { Vector3 })
	if session.released then
		return
	end
	local added = false
	for _, found in sweep(session, cam, targets, 0) do
		if session.units[found.key] == nil and session.count < S.MaxUnits then
			local members, skip = membersOf(session, found)
			-- Départ du fondu : où en est déjà ce meuble (une ouverture d'avant qui le rend) : jamais de clignotement.
			local start = 0
			for _, inst in members do
				local entry = entries[inst]
				if entry then
					for other in entry.holders do
						start = math.max(start, (other :: Unit).alpha)
					end
				end
			end
			local unit: Unit = { key = found.key, session = session, members = members, skip = skip, alpha = start, target = 1 }
			session.units[found.key] = unit
			session.count += 1
			table.insert(live, unit)
			for _, inst in members do
				local entry = entries[inst]
				if entry == nil then
					local prop = propOf(inst) :: string
					local ok, value = pcall(function(): any
						return (inst :: any)[prop]
					end)
					if ok then
						entry = { inst = inst, prop = prop, base = value, written = nil, holders = {} }
						entries[inst] = entry
					end
				end
				if entry then
					entry.holders[unit] = true
				end
			end
			added = true
		end
	end
	if added then
		HideShelves.Step(0)
		startLoop()
	end
end

-- Fin du masquage de cette ouverture : fondu de sortie (FadeOut), puis tout est remis ; instant : tout de suite.
function HideShelves.Release(session: Session, instant: boolean?)
	session.released = true
	for _, unit in session.units do
		unit.target = 0
		if instant == true then
			unit.alpha = 0
		end
	end
	HideShelves.Step(0)
	if #live > 0 then
		startLoop()
	end
end

-- État pour un banc ou la barre de commande.
function HideShelves.GetState(session: Session?): { [string]: any }
	local count, keys = 0, {}
	if session then
		for key in session.units do
			count += 1
			table.insert(keys, key)
		end
	end
	local held = 0
	for _ in entries do
		held += 1
	end
	return { Units = count, Keys = keys, Held = held, Live = #live, Looping = loop ~= nil }
end

return HideShelves
