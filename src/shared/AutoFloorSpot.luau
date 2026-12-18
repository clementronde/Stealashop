--!strict
-- AutoFloorSpot (Cantin, 18/12 : « à partir du moment où on est dans le magasin et qu'on va cliquer quelque part avec un
-- item lock, ça va le poser par terre automatiquement […] à l'étage du bas, et il y aura toujours de la place pour un
-- item » ; Features.AutoFloorPlace / AutoFloorPlaceDev, réglages Config/Unbox.Auto) : le serveur choisit où poser au sol
-- du rez-de-chaussée de SA boutique un objet sous antivol. Le client ne donne qu'une préférence (le point visé).
-- Coupé : UnboxService garde sa pose d'avant (findFloor), ce module n'est pas appelé.
--
-- Règle (toutes les mesures dans le repère de Bounds ; hauteur comptée depuis le bas de Bounds, le sol du rez-de-chaussée) :
--   - le sol de Bounds est découpé en cases carrées de Auto.Cell studs ;
--   - une case est libre de décor si : son centre est sur une pièce de sol (CanQuery, dessus à FloorTolerance studs au plus
--     du bas de Bounds) ; elle est à EdgeMargin studs du bord de Bounds ; aucune pièce solide (CanCollide, pas une vitre)
--     qui monte entre Auto.Lift et Auto.ClearHeight studs ne la touche (mur, meuble, présentoir, porte, échelle) ; aucune
--     vitre ShopGlass visible (celles que l'on traverse quand on est projeté) n'est à moins de Auto.GlassClearance studs ;
--     elle n'est pas dans le passage de la porte (PlotDoor élargie de DoorMargin de chaque côté et prolongée de
--     DoorClearance studs vers l'intérieur) ; aucune place DisplaySlot_xx du rez-de-chaussée (moins de ClearHeight studs
--     au-dessus du sol) n'est à moins de StandClearance studs ;
--   - l'objet couvre un rectangle de cases à la mesure de sa boîte (au moins BoxFootprint) ; il ne se pose que sur des
--     cases libres de décor ;
--   - visée : le point visé ramené au sol (sa hauteur ne compte pas : un clic à l'étage pose au rez-de-chaussée) s'il est
--     dans l'emprise de Bounds ; sinon (vide, autre boutique, point menteur), l'entrée : DoorClearance + EntranceDepth
--     studs devant la porte, vers l'intérieur (sans porte : le centre de Bounds) ;
--   - choix, du plus strict au repli, la place dont le centre est le plus près de la visée :
--       1. à Auto.Gap studs au moins de tout objet déjà posé (aucun ne colle à un autre) ;
--       2. grille plus serrée : bord à bord avec les autres, sans les chevaucher ;
--       3. repli garanti : le moins de cases déjà prises sous lui (empilement léger, décalé au mieux) ;
--       4 à 6. les mêmes avec la taille BoxFootprint (objet trop grand pour la place qui reste).
--     Aucune case libre de décor (boutique sans sol lisible) : nil, et le serveur refuse comme avant.
--
-- API (Grid, Pick, Choose, ToLocal, LocalPoint, ToWorld : purs, sans Roblox ; Params, On, Collect : dans le jeu) :
--   AutoFloorSpot.ToLocal(bounds, box) -> Rect
--       boîte du monde (cf = 12 nombres de CFrame:GetComponents(), size = 3 nombres) en boîte alignée du repère de Bounds :
--       { MinX, MaxX, MinY, MaxY, MinZ, MaxZ }, Y compté depuis le bas de Bounds.
--   AutoFloorSpot.LocalPoint(bounds, point) -> (x, y, z)    point du monde ({x, y, z}) dans ce repère
--   AutoFloorSpot.ToWorld(bounds, x, z) -> { x, y, z }      point du sol du rez-de-chaussée (bas de Bounds) du monde
--   AutoFloorSpot.Grid(params, bounds, parts, door, slots) -> Grid
--       parts : { { cf, size, Collide, Query, Glass } } ; door : boîte ou nil ; slots : { { x, y, z } } (monde).
--   AutoFloorSpot.Pick(params, grid, occupied, sizeX, sizeZ, tx, tz) -> (x?, z?, pass?)
--       occupied : { Rect } des objets déjà posés (repère de Bounds) ; tx, tz : visée locale (nil : l'entrée).
--   AutoFloorSpot.Choose(params, bounds, parts, door, slots, occupied, sizeX, sizeZ, aim) -> ({ x, y, z }?, pass?)
--       tout d'un coup : occupied en boîtes du monde, aim = { x, y, z } du monde ou nil ; rend le point du sol (monde).
--   AutoFloorSpot.Params() -> Params                   réglages lus dans Config/Unbox
--   AutoFloorSpot.On() -> boolean                      Features.AutoFloorPlace, ou AutoFloorPlaceDev dans le jeu DEV
--   AutoFloorSpot.Collect(plot, bounds, glassTag) -> (parts, door)    lecture de la boutique (serveur)
--   AutoFloorSpot.Box(cf, size) -> box                 CFrame et Vector3 en boîte de ce module

export type Box = { cf: { number }, size: { number } }
export type Part = { cf: { number }, size: { number }, Collide: boolean, Query: boolean, Glass: boolean }
export type Rect = { MinX: number, MaxX: number, MinY: number, MaxY: number, MinZ: number, MaxZ: number }
export type Params = {
	Cell: number,
	Gap: number,
	Lift: number,
	ClearHeight: number,
	GlassClearance: number,
	DoorMargin: number,
	DoorClearance: number,
	EntranceDepth: number,
	EdgeMargin: number,
	StandClearance: number,
	FloorTolerance: number,
	MinSizeX: number,
	MinSizeZ: number,
}
export type Grid = {
	cols: number,
	rows: number,
	cell: number,
	halfX: number,
	halfZ: number,
	bad: { number }, -- somme cumulée des cases interdites (cols + 1) × (rows + 1)
	entranceX: number,
	entranceZ: number,
}

local AutoFloorSpot = {}

local EPS = 1e-4

local function finite(x: any): boolean
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

-- Point (monde) dans le repère de Bounds : R^T (p - b), Y compté depuis le bas.
function AutoFloorSpot.LocalPoint(bounds: Box, p: { number }): (number, number, number)
	local c = bounds.cf
	local dx, dy, dz = p[1] - c[1], p[2] - c[2], p[3] - c[3]
	-- colonnes de R : (c4, c7, c10) droite, (c5, c8, c11) haut, (c6, c9, c12) arrière
	local x = c[4] * dx + c[7] * dy + c[10] * dz
	local y = c[5] * dx + c[8] * dy + c[11] * dz
	local z = c[6] * dx + c[9] * dy + c[12] * dz
	return x, y + bounds.size[2] / 2, z
end

function AutoFloorSpot.ToLocal(bounds: Box, box: Box): Rect
	local b, p, s = bounds.cf, box.cf, box.size
	local cx, cy, cz = AutoFloorSpot.LocalPoint(bounds, { p[1], p[2], p[3] })
	-- R' = Rb^T Rp ; demi-étendues : e_i = Σ_j |R'_ij| h_j
	local hx, hy, hz = s[1] / 2, s[2] / 2, s[3] / 2
	local half = { 0, 0, 0 }
	for i = 1, 3 do
		local total = 0
		for j = 1, 3 do
			-- (Rb^T)_ik = Rb_ki ; Rb_ki = b[3 + (k - 1) * 3 + i]
			local r = 0
			for k = 1, 3 do
				r += b[3 + (k - 1) * 3 + i] * p[3 + (k - 1) * 3 + j]
			end
			total += math.abs(r) * (if j == 1 then hx elseif j == 2 then hy else hz)
		end
		half[i] = total
	end
	return { MinX = cx - half[1], MaxX = cx + half[1], MinY = cy - half[2], MaxY = cy + half[2], MinZ = cz - half[3], MaxZ = cz + half[3] }
end

function AutoFloorSpot.ToWorld(bounds: Box, x: number, z: number): { number }
	local c = bounds.cf
	local y = -bounds.size[2] / 2
	return {
		c[1] + c[4] * x + c[5] * y + c[6] * z,
		c[2] + c[7] * x + c[8] * y + c[9] * z,
		c[3] + c[10] * x + c[11] * y + c[12] * z,
	}
end

-- Somme cumulée (cols + 1) × (rows + 1) d'une grille 0/1.
local function prefix(cols: number, rows: number, cells: { number }): { number }
	local w = cols + 1
	local sums = table.create(w * (rows + 1), 0)
	for j = 1, rows do
		local acc = 0
		for i = 1, cols do
			acc += cells[(j - 1) * cols + i]
			sums[j * w + i + 1] = sums[(j - 1) * w + i + 1] + acc
		end
	end
	return sums
end

-- Somme du rectangle de cases [i0, i1] × [j0, j1] (bornes comprises, déjà dans la grille).
local function sumOf(sums: { number }, cols: number, i0: number, i1: number, j0: number, j1: number): number
	local w = cols + 1
	return sums[j1 * w + i1 + 1] - sums[(j0 - 1) * w + i1 + 1] - sums[j1 * w + i0] + sums[(j0 - 1) * w + i0]
end

-- Cases (indices) que touche le rectangle local [x0, x1] × [z0, z1] (chevauchement strict), bornées à la grille.
local function span(grid: { cols: number, rows: number, cell: number, halfX: number, halfZ: number }, x0: number, x1: number, z0: number, z1: number): (number, number, number, number)
	local c = grid.cell
	local i0 = math.max(1, math.floor((x0 + grid.halfX) / c + EPS) + 1)
	local i1 = math.min(grid.cols, math.ceil((x1 + grid.halfX) / c - EPS))
	local j0 = math.max(1, math.floor((z0 + grid.halfZ) / c + EPS) + 1)
	local j1 = math.min(grid.rows, math.ceil((z1 + grid.halfZ) / c - EPS))
	return i0, i1, j0, j1
end

function AutoFloorSpot.Grid(params: Params, bounds: Box, parts: { Part }, door: Box?, slots: { { number } }): Grid
	local c = params.Cell
	local halfX, halfZ = bounds.size[1] / 2, bounds.size[3] / 2
	local cols, rows = math.max(1, math.floor(2 * halfX / c + EPS)), math.max(1, math.floor(2 * halfZ / c + EPS))
	local shape = { cols = cols, rows = rows, cell = c, halfX = halfX, halfZ = halfZ }
	local n = cols * rows
	local floor = table.create(n, 0)
	local bad = table.create(n, 0)
	local function mark(list: { number }, x0: number, x1: number, z0: number, z1: number)
		local i0, i1, j0, j1 = span(shape, x0, x1, z0, z1)
		for j = j0, j1 do
			for i = i0, i1 do
				list[(j - 1) * cols + i] = 1
			end
		end
	end
	for _, part in parts do
		local r = AutoFloorSpot.ToLocal(bounds, part)
		if part.Query and math.abs(r.MaxY) <= params.FloorTolerance then
			-- sol : cases dont le centre est sur la pièce
			local i0 = math.max(1, math.ceil((r.MinX + halfX) / c - 0.5 - EPS) + 1)
			local i1 = math.min(cols, math.floor((r.MaxX + halfX) / c - 0.5 + EPS) + 1)
			local j0 = math.max(1, math.ceil((r.MinZ + halfZ) / c - 0.5 - EPS) + 1)
			local j1 = math.min(rows, math.floor((r.MaxZ + halfZ) / c - 0.5 + EPS) + 1)
			for j = j0, j1 do
				for i = i0, i1 do
					floor[(j - 1) * cols + i] = 1
				end
			end
		end
		if r.MinY < params.ClearHeight and r.MaxY > params.Lift then
			if part.Glass then
				local g = params.GlassClearance
				mark(bad, r.MinX - g, r.MaxX + g, r.MinZ - g, r.MaxZ + g)
			elseif part.Collide then
				mark(bad, r.MinX, r.MaxX, r.MinZ, r.MaxZ)
			end
		end
	end
	-- Bord de Bounds.
	local e = params.EdgeMargin
	for j = 1, rows do
		for i = 1, cols do
			local x0, z0 = -halfX + (i - 1) * c, -halfZ + (j - 1) * c
			if x0 < -halfX + e - EPS or x0 + c > halfX - e + EPS or z0 < -halfZ + e - EPS or z0 + c > halfZ - e + EPS then
				bad[(j - 1) * cols + i] = 1
			end
		end
	end
	-- Places du rez-de-chaussée : aucune case à moins de StandClearance.
	local clear = params.StandClearance
	for _, slot in slots do
		local sx, sy, sz = AutoFloorSpot.LocalPoint(bounds, slot)
		if sy < params.ClearHeight then
			local i0, i1, j0, j1 = span(shape, sx - clear, sx + clear, sz - clear, sz + clear)
			for j = j0, j1 do
				for i = i0, i1 do
					local x0, z0 = -halfX + (i - 1) * c, -halfZ + (j - 1) * c
					local dx = math.max(x0 - sx, 0, sx - (x0 + c))
					local dz = math.max(z0 - sz, 0, sz - (z0 + c))
					if dx * dx + dz * dz < clear * clear - EPS then
						bad[(j - 1) * cols + i] = 1
					end
				end
			end
		end
	end
	-- Passage de la porte, et l'entrée (visée de repli).
	local entranceX, entranceZ = 0, 0
	if door ~= nil then
		local r = AutoFloorSpot.ToLocal(bounds, door)
		local cx, cz = (r.MinX + r.MaxX) / 2, (r.MinZ + r.MaxZ) / 2
		local m, depth = params.DoorMargin, params.DoorClearance
		local reach = depth + params.EntranceDepth
		if math.abs(cz) / halfZ >= math.abs(cx) / halfX then
			if cz <= 0 then
				mark(bad, r.MinX - m, r.MaxX + m, r.MinZ - m, r.MaxZ + depth)
				entranceX, entranceZ = cx, r.MaxZ + reach
			else
				mark(bad, r.MinX - m, r.MaxX + m, r.MinZ - depth, r.MaxZ + m)
				entranceX, entranceZ = cx, r.MinZ - reach
			end
		else
			if cx <= 0 then
				mark(bad, r.MinX - m, r.MaxX + depth, r.MinZ - m, r.MaxZ + m)
				entranceX, entranceZ = r.MaxX + reach, cz
			else
				mark(bad, r.MinX - depth, r.MaxX + m, r.MinZ - m, r.MaxZ + m)
				entranceX, entranceZ = r.MinX - reach, cz
			end
		end
	end
	for k = 1, n do
		if floor[k] == 0 then
			bad[k] = 1
		end
	end
	return {
		cols = cols,
		rows = rows,
		cell = c,
		halfX = halfX,
		halfZ = halfZ,
		bad = prefix(cols, rows, bad),
		entranceX = entranceX,
		entranceZ = entranceZ,
	}
end

function AutoFloorSpot.Pick(params: Params, grid: Grid, occupied: { Rect }, sizeX: number, sizeZ: number, tx: number?, tz: number?): (number?, number?, number?)
	local cols, rows, c = grid.cols, grid.rows, grid.cell
	local occ = table.create(cols * rows, 0)
	for _, r in occupied do
		local i0, i1, j0, j1 = span(grid, r.MinX, r.MaxX, r.MinZ, r.MaxZ)
		for j = j0, j1 do
			for i = i0, i1 do
				occ[(j - 1) * cols + i] = 1
			end
		end
	end
	local taken = prefix(cols, rows, occ)
	local targetX, targetZ = grid.entranceX, grid.entranceZ
	if finite(tx) and finite(tz) and math.abs(tx :: number) <= grid.halfX and math.abs(tz :: number) <= grid.halfZ then
		targetX, targetZ = tx :: number, tz :: number
	end
	local gap = math.max(0, math.ceil(params.Gap / c - EPS))
	local function cellsOf(size: number, least: number): number
		local s = if finite(size) and size > 0 then size else least
		return math.max(1, math.ceil(math.max(s, least) / c - EPS))
	end
	local sizes = {
		{ cellsOf(sizeX, params.MinSizeX), cellsOf(sizeZ, params.MinSizeZ) },
		{ cellsOf(params.MinSizeX, params.MinSizeX), cellsOf(params.MinSizeZ, params.MinSizeZ) },
	}
	local pass = 0
	for _, wd in sizes do
		local w, d = math.min(wd[1], cols), math.min(wd[2], rows)
		for mode = 1, 3 do
			pass += 1
			local bestX, bestZ, bestScore, bestOver = nil :: number?, nil :: number?, math.huge, math.huge
			for j0 = 1, rows - d + 1 do
				local j1 = j0 + d - 1
				local z = -grid.halfZ + (j0 - 1 + d / 2) * c
				for i0 = 1, cols - w + 1 do
					local i1 = i0 + w - 1
					if sumOf(grid.bad, cols, i0, i1, j0, j1) == 0 then
						local over: number
						if mode == 3 then
							over = sumOf(taken, cols, i0, i1, j0, j1)
						else
							local g = if mode == 1 then gap else 0
							over = sumOf(taken, cols, math.max(1, i0 - g), math.min(cols, i1 + g), math.max(1, j0 - g), math.min(rows, j1 + g))
						end
						if mode == 3 or over == 0 then
							local x = -grid.halfX + (i0 - 1 + w / 2) * c
							local score = (x - targetX) ^ 2 + (z - targetZ) ^ 2
							if over < bestOver or (over == bestOver and score < bestScore - EPS) then
								bestX, bestZ, bestScore, bestOver = x, z, score, over
							end
						end
					end
				end
			end
			if bestX ~= nil then
				return bestX, bestZ, pass
			end
		end
	end
	return nil, nil, nil
end

function AutoFloorSpot.Choose(params: Params, bounds: Box, parts: { Part }, door: Box?, slots: { { number } }, occupied: { Box }, sizeX: number, sizeZ: number, aim: { number }?): ({ number }?, number?)
	local grid = AutoFloorSpot.Grid(params, bounds, parts, door, slots)
	local rects = {}
	for _, box in occupied do
		table.insert(rects, AutoFloorSpot.ToLocal(bounds, box))
	end
	local tx, tz: number? = nil, nil
	if aim ~= nil and finite(aim[1]) and finite(aim[2]) and finite(aim[3]) then
		local x, _, z = AutoFloorSpot.LocalPoint(bounds, aim)
		tx, tz = x, z
	end
	local x, z, pass = AutoFloorSpot.Pick(params, grid, rects, sizeX, sizeZ, tx, tz)
	if x == nil or z == nil then
		return nil, nil
	end
	return AutoFloorSpot.ToWorld(bounds, x, z), pass
end

------------------------------------------------------------------------------
-- Dans le jeu (Roblox)
------------------------------------------------------------------------------

function AutoFloorSpot.Params(): Params
	local Config = (script :: any).Parent.Config
	local Unbox = require(Config.Unbox) :: any
	local auto = Unbox.Auto
	return {
		Cell = auto.Cell,
		Gap = auto.Gap,
		Lift = auto.Lift,
		ClearHeight = auto.ClearHeight,
		GlassClearance = auto.GlassClearance,
		DoorMargin = auto.DoorMargin,
		DoorClearance = auto.DoorClearance,
		EntranceDepth = auto.EntranceDepth,
		EdgeMargin = Unbox.EdgeMargin,
		StandClearance = Unbox.StandClearance,
		FloorTolerance = Unbox.FloorTolerance,
		MinSizeX = Unbox.BoxFootprint.X,
		MinSizeZ = Unbox.BoxFootprint.Z,
	}
end

function AutoFloorSpot.On(): boolean
	local shared = (script :: any).Parent
	local ok, on = pcall(function(): boolean
		local live = shared:FindFirstChild("LiveFeatures")
		if live ~= nil then
			return (require(live) :: any).On("AutoFloorPlace") == true
		end
		local Features = require(shared.Config.Features) :: any
		local isDev = false
		pcall(function()
			isDev = (require(shared.Config.ProductIds) :: any).IsDev == true
		end)
		return Features.AutoFloorPlace == true or (Features.AutoFloorPlaceDev == true and isDev)
	end)
	return ok and on == true
end

function AutoFloorSpot.Box(cf: CFrame, size: Vector3): Box
	return { cf = { cf:GetComponents() }, size = { size.X, size.Y, size.Z } }
end

-- Un objet (exposé, posé au sol, tenu) : un ancêtre Model porte l'attribut ItemUid. Il n'est ni sol ni décor.
local function isItemPart(part: Instance, plot: Instance): boolean
	local node = part.Parent
	while node ~= nil and node ~= plot do
		if node:IsA("Model") and node:GetAttribute("ItemUid") ~= nil then
			return true
		end
		node = node.Parent
	end
	return false
end

function AutoFloorSpot.Collect(plot: Instance, bounds: BasePart, glassTag: string): ({ Part }, Box?)
	local CollectionService = game:GetService("CollectionService")
	local parts: { Part } = {}
	for _, inst in plot:GetDescendants() do
		if inst:IsA("BasePart") and inst ~= bounds then
			local part = inst :: BasePart
			local glass = part.Transparency < 1 and CollectionService:HasTag(part, glassTag)
			if (part.CanCollide or part.CanQuery or glass) and not isItemPart(part, plot) then
				table.insert(parts, {
					cf = { part.CFrame:GetComponents() },
					size = { part.Size.X, part.Size.Y, part.Size.Z },
					Collide = part.CanCollide,
					Query = part.CanQuery,
					Glass = glass,
				} :: Part)
			end
		end
	end
	local door: Box? = nil
	local model = plot:FindFirstChild("PlotDoor")
	if model ~= nil and model:IsA("Model") then
		local ok, cf, size = pcall(model.GetBoundingBox, model)
		if ok and typeof(cf) == "CFrame" and typeof(size) == "Vector3" then
			door = AutoFloorSpot.Box(cf, size)
		end
	end
	return parts, door
end

return AutoFloorSpot
