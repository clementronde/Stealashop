-- Banc depotdedans (11/12, Cantin) : dépôt d'un objet volé seulement DANS sa boutique (devant le mur du fond posé).
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. En-tête (check, src) repris du banc l759.

local checks, fails = 0, 0

local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

------------------------------------------------------------------------------
-- Faux Vector3 et CFrame (rotation autour de Y seulement, comme les parcelles)
------------------------------------------------------------------------------

local V = {}
V.__index = V
local function vec(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, V)
end
V.__add = function(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V.__div = function(a, k)
	return vec(a.X / k, a.Y / k, a.Z / k)
end
V.__mul = function(a, k)
	return vec(a.X * k, a.Y * k, a.Z * k)
end
Vector3 = { new = vec }

local C = {}
C.__index = C
-- yaw en degrés ; repère Roblox : Right = (cos, 0, −sin), Back = (sin, 0, cos), avant (LookVector) = −Back.
local function cf(x: number, y: number, z: number, yaw: number?): any
	local r = math.rad(yaw or 0)
	return setmetatable({ Position = vec(x, y, z), c = math.cos(r), s = math.sin(r) }, C)
end
function C:PointToObjectSpace(p: any): any
	local d = p - self.Position
	return vec(d.X * self.c - d.Z * self.s, d.Y, d.X * self.s + d.Z * self.c)
end
function C:PointToWorldSpace(o: any): any
	return self.Position + vec(o.X * self.c + o.Z * self.s, o.Y, -o.X * self.s + o.Z * self.c)
end
function C:Offset(x: number, y: number, z: number): any
	local w = self:PointToWorldSpace(vec(x, y, z))
	local out = setmetatable({ Position = w, c = self.c, s = self.s }, C)
	return out
end

------------------------------------------------------------------------------
-- Faux arbre et require
------------------------------------------------------------------------------

local function folder(name: string, children: { [string]: any }?): any
	local f: any = { Name = name, __children = children or {} }
	f.FindFirstChild = function(self, n)
		return self.__children[n]
	end
	f.IsA = function(_, c)
		return c == "Folder"
	end
	setmetatable(f, {
		__index = function(self, k)
			local child = rawget(self, "__children")[k]
			if child == nil then
				error("enfant absent : " .. tostring(k))
			end
			return child
		end,
	})
	for _, child in f.__children do
		child.Parent = f
	end
	return f
end

local function add(parent: any, child: any)
	parent.__children[child.Name] = child
	child.Parent = parent
end

local fakeRequire
local function module(name: string, path: string?, value: any?): any
	local m: any = { Name = name, __path = path, __value = value }
	m.IsA = function(_, c)
		return c == "ModuleScript"
	end
	return m
end
fakeRequire = function(m: any): any
	if m.__loaded ~= nil then
		return m.__loaded
	end
	if m.__value ~= nil then
		m.__loaded = m.__value
		return m.__value
	end
	local text = src(m.__path)
	assert(#text > 2, "module vide : " .. m.__path)
	local chunk = assert(loadstring("local script, require = ...\n" .. text, m.Name)) :: any
	m.__loaded = chunk(m, fakeRequire)
	return m.__loaded
end

-- Shared avec ses modules ; features : table qui remplace Config/Features (nil : le vrai fichier) ; isDev : ProductIds.
local function shared(features: any?, isDev: boolean): any
	local config = folder("Config")
	add(config, module("DeepFreeze", "shared/Config/DeepFreeze.luau"))
	add(config, module("ShopGrowth", "shared/Config/ShopGrowth.luau"))
	add(config, if features then module("Features", nil, features) else module("Features", "shared/Config/Features.luau"))
	add(config, module("LiveFeatures", "shared/Config/LiveFeatures.luau"))
	add(config, module("ProductIds", nil, { IsDev = isDev }))
	local root = folder("Shared")
	add(root, config)
	add(root, module("ShopInside", "shared/ShopInside.luau"))
	return root
end

------------------------------------------------------------------------------
-- Géométrie de la place DEV (relevé du 11/12, repère du pivot de la parcelle)
------------------------------------------------------------------------------
-- Bounds (0, 18.5, 0) 64 × 36.3 × 80 ; DepositZone (0, 8.9, 0) 63.4 × 17.1 × 79 ; mur du fond du niveau 1 en z +8
-- (PlotBarrier/Barrier_B1) ; sol de l'étage (Floor_2) en y 23.7 : tête de perso debout à y ≈ 26.7.

local function plotAt(pivot: any, attrs: { [string]: any }): any
	local p: any = { Name = "PLOT_Shop_test" }
	p.IsA = function(_, c)
		return c == "Model"
	end
	p.GetAttribute = function(_, k)
		return attrs[k]
	end
	p.GetPivot = function()
		return pivot
	end
	p.Bounds = { CFrame = pivot:Offset(0, 18.5, 0), Size = vec(64, 36.3, 80) }
	p.Deposit = { CFrame = pivot:Offset(0, 8.9, 0), Size = vec(63.4, 17.1, 79) }
	return p
end

-- Copies des deux tests de PvPService (overFootprint, inside), inchangés par le correctif.
local function overFootprint(part: any, point: any): boolean
	local q = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(q.X) <= h.X and math.abs(q.Z) <= h.Z
end
local function inside(part: any, point: any): boolean
	local q = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(q.X) <= h.X and math.abs(q.Y) <= h.Y and math.abs(q.Z) <= h.Z
end

------------------------------------------------------------------------------
-- depositAllowed, extraite de PvPService
------------------------------------------------------------------------------

local PVP = src("server/Services/PvPService.luau")
local a = string.find(PVP, "local depositInside: any = (function(): any", 1, true)
local b = string.find(PVP, "\nlocal function ejectStep", 1, true)
check(a ~= nil and b ~= nil and a < b, "S1 PvPService : depositInside et depositAllowed avant ejectStep")
if a == nil or b == nil then
	print(`banc depotdedans : {checks} vérification(s), {fails} échec(s)`)
	return
end
local CHUNK = "local script, require, EjectFeatures, ejectInDevGame, ShopInside = ...\n"
	.. string.sub(PVP, a, b)
	.. "\nreturn depositAllowed"

-- Une instance de depositAllowed : features (table Config/Features), isDev, avec ou sans le module PvP/DepositInside.
local function allowedFn(features: any, isDev: boolean, withModule: boolean): any
	local sh = shared(features, isDev)
	local shopInside = fakeRequire(sh.ShopInside)
	local pvp = folder("PvP")
	if withModule then
		add(pvp, module("DepositInside", "server/Services/PvP/DepositInside.luau"))
	end
	local services = folder("Services")
	add(services, pvp)
	local fakeScript = module("PvPService")
	fakeScript.Parent = services
	local chunk = assert(loadstring(CHUNK, "depositAllowed")) :: any
	return chunk(fakeScript, fakeRequire, features, isDev, shopInside)
end

-- La décision de dépôt de PvPService (tick), avec la vraie depositAllowed.
local function deposits(fn: any, plot: any, point: any): boolean
	return overFootprint(plot.Deposit, point) and inside(plot.Bounds, point) and fn(plot, point)
end

------------------------------------------------------------------------------
-- Valeurs du fichier
------------------------------------------------------------------------------

local FEATURES = fakeRequire(shared(nil, false).Config.Features)
check(FEATURES.DepositInsideOnly == false, "F1 Features.DepositInsideOnly = false (PROD, règle C2)")
check(FEATURES.DepositInsideOnlyDev == true, "F2 Features.DepositInsideOnlyDev = true (DEV)")
local LIVE = fakeRequire(shared(nil, false).Config.LiveFeatures)
check(LIVE.Hot.DepositInsideOnly == true and LIVE.Hot.DepositInsideOnlyDev == true, "F3 LiveFeatures.Hot : DepositInsideOnly et …Dev")

------------------------------------------------------------------------------
-- Scénarios
------------------------------------------------------------------------------

local devFn = allowedFn(FEATURES, true, true) -- jeu DEV, fichier tel quel
local prodFn = allowedFn(FEATURES, false, true) -- PROD, fichier tel quel (coupé)
local hotOn = table.clone(FEATURES) :: any
hotOn.DepositInsideOnly = true
local prodHotFn = allowedFn(hotOn, false, true) -- PROD, rallumé à chaud

local ZERO = cf(0, 0, 0)
local lvl1 = plotAt(ZERO, {})
local GROUND = 3 -- HumanoidRootPart d'un perso debout au rez-de-chaussée
local UP = 26.7 -- debout à l'étage

-- DEV : niveau 1
check(deposits(devFn, lvl1, vec(0, GROUND, -20)), "D1 DEV niveau 1 : au milieu de la boutique, dépôt")
check(deposits(devFn, lvl1, vec(28, GROUND, 6)), "D2 DEV niveau 1 : coin du fond, à l'intérieur, dépôt")
check(deposits(devFn, lvl1, vec(0, GROUND, 7.9)), "D3 DEV niveau 1 : contre le mur du fond (z 7,9), dépôt")
check(not deposits(devFn, lvl1, vec(0, GROUND, 8.5)), "D4 DEV niveau 1 : juste derrière le mur du fond (z 8,5), pas de dépôt")
check(not deposits(devFn, lvl1, vec(0, GROUND, 20)), "D5 DEV niveau 1 : derrière la boutique (z 20), pas de dépôt")
check(not deposits(devFn, lvl1, vec(-30, GROUND, 39)), "D6 DEV niveau 1 : coin arrière de la DepositZone (z 39), pas de dépôt")
check(not deposits(devFn, lvl1, vec(0, GROUND, -45)), "D7 DEV : devant la porte, dans la rue, pas de dépôt")
check(not deposits(devFn, lvl1, vec(40, GROUND, -20)), "D8 DEV : à côté de la boutique, pas de dépôt")
-- Étage
check(deposits(devFn, lvl1, vec(-20, UP, -30)), "E1 DEV : à l'étage, dans la boutique, dépôt (comme avant)")
check(not deposits(devFn, lvl1, vec(0, UP, 20)), "E2 DEV : à hauteur d'étage derrière la boutique, pas de dépôt")
check(not deposits(devFn, lvl1, vec(0, 43.5, -20)), "E3 DEV : sur le toit de l'étage (y 40,5), pas de dépôt (comme avant)")

-- Boutique agrandie
local grown = plotAt(ZERO, { StageLevel = 3, StageDepth = 24 })
check(deposits(devFn, grown, vec(0, GROUND, 20)), "G1 DEV boutique agrandie (fond z 24) : z 20, dépôt")
check(not deposits(devFn, grown, vec(0, GROUND, 30)), "G2 DEV boutique agrandie (fond z 24) : z 30, pas de dépôt")
local whole = plotAt(ZERO, { StageLevel = 2 })
check(deposits(devFn, whole, vec(0, GROUND, 30)), "G3 DEV boutique entière (StageDepth absent) : Bounds seul, dépôt en z 30")

-- Parcelle tournée (PLOT_Shop_02 : pivot (−143, 0, 148), avant (0,71 ; −0,71))
local turned = plotAt(cf(-143, 0, 148, -45), {})
check(math.abs(turned:GetPivot():PointToWorldSpace(vec(0, 0, -1)).X - (-143 + 0.7071)) < 1e-3, "R0 faux repère : avant de PLOT_Shop_02 vers (0,71 ; −0,71)")
check(deposits(devFn, turned, turned:GetPivot():PointToWorldSpace(vec(5, GROUND, -20))), "R1 DEV parcelle tournée : dedans, dépôt")
check(not deposits(devFn, turned, turned:GetPivot():PointToWorldSpace(vec(5, GROUND, 25))), "R2 DEV parcelle tournée : derrière, pas de dépôt")

-- PROD : coupé = la règle d'avant ; rallumé à chaud = la nouvelle
check(deposits(prodFn, lvl1, vec(0, GROUND, 20)), "P1 PROD coupé : derrière la boutique, dépôt comme avant")
check(deposits(prodFn, lvl1, vec(0, GROUND, -20)), "P2 PROD coupé : dedans, dépôt")
check(not deposits(prodHotFn, lvl1, vec(0, GROUND, 20)), "P3 PROD DepositInsideOnly allumé : derrière, pas de dépôt")
check(deposits(prodHotFn, lvl1, vec(0, GROUND, -20)), "P4 PROD DepositInsideOnly allumé : dedans, dépôt")
local devOff = table.clone(FEATURES) :: any
devOff.DepositInsideOnlyDev = false
check(deposits(allowedFn(devOff, true, true), lvl1, vec(0, GROUND, 20)), "P5 DEV avec …Dev coupé : derrière, dépôt comme avant")

-- Indépendant de ShopInsideBackWall
local wallOff = table.clone(FEATURES) :: any
wallOff.ShopInsideBackWall = false
wallOff.ShopInsideBackWallDev = false
check(not deposits(allowedFn(wallOff, true, true), lvl1, vec(0, GROUND, 20)), "W1 ShopInsideBackWall coupé : le dépôt garde le mur du fond")
local si = fakeRequire(shared(wallOff, true).ShopInside)
check(si.Back(lvl1) == nil and si.BackWall(lvl1) == 8, "W2 ShopInside : Back coupé (nil), BackWall = 8 (MinBack)")

-- Sans le module (faux arbres) : la règle d'avant
check(deposits(allowedFn(FEATURES, true, false), lvl1, vec(0, GROUND, 20)), "M1 sans PvP/DepositInside : règle d'avant, sans erreur")

-- Le tick de PvPService appelle bien depositAllowed avant deposit(theft, root)
local t1 = string.find(PVP, "and depositAllowed(plot, root.Position)", 1, true)
local t2 = if t1 then string.find(PVP, "deposit(theft, root)", t1, true) else nil
check(t1 ~= nil and t2 ~= nil and t2 - t1 < 80, "S2 PvPService (tick) : depositAllowed(plot, root.Position) dans la condition du dépôt")

print(`banc depotdedans : {checks} vérification(s), {fails} échec(s)`)
