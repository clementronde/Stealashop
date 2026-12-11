-- Banc plotbar (11/12) : barre de PV des boutiques de joueurs ×2 derrière Features.PlotHPBarBig / PlotHPBarBigDev.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then print("ok    " .. label) end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function near(a: any, b: number): boolean
	return type(a) == "number" and math.abs(a - b) <= 1e-6
end
local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

-- Faux types
local VM = {}
VM.__index = VM
local function v(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, VM)
end
VM.__mul = function(a, b)
	if type(a) == "number" then return v(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v(a.X * b, a.Y * b, a.Z * b) end
	return v(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3 = { new = v }
Color3 = { fromRGB = function(...: any): any return { ... } end, new = function(...: any): any return { ... } end, fromHex = function(...: any): any return { ... } end }
UDim2 = { new = function(xs: number, xo: number, ys: number, yo: number): any
	return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } }
end }

local loadedCfg: any = {}
local function cfgParent(): any
	local parent: any = {}
	parent.Parent = parent
	parent.FindFirstChild = function(): any return nil end
	setmetatable(parent, { __index = function(_, key: any) return key end })
	return parent
end
local function loadConfig(name: string): any
	if loadedCfg[name] ~= nil then return loadedCfg[name] end
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local m = chunk({ Parent = cfgParent() }, function(x: any): any
		if type(x) == "string" and SOURCES["shared/Config/" .. x .. ".luau"] then return loadConfig(x) end
		error("require inconnu : " .. tostring(x))
	end)
	loadedCfg[name] = m
	return m
end
local Features: any = loadConfig("Features")
local Shatter: any = loadConfig("Shatter")

local function loadScale(features: any, isDev: boolean): any
	local configFolder = {
		Features = { IsA = function() return true end },
	}
	local modules: any = { Features = features, ProductIds = { IsDev = isDev }, Shatter = Shatter }
	local origPcall = pcall
	local parentCfg: any = {
		WaitForChild = function(_, n: string) return n end,
		FindFirstChild = function(_, n: string) return { IsA = function() return true end, __name = n } end,
	}
	local shared: any = { WaitForChild = function(_, n: string) if n == "Config" then return parentCfg end return "Shatter" end }
	local chunk = assert(loadstring("local script, require, pcall = ...\n" .. src("shared/HPBarScale.luau"), "HPBarScale")) :: any
	return chunk({ Parent = shared }, function(x: any): any
		if type(x) == "table" and x.__name then return modules[x.__name] end
		return Shatter
	end, function(f: any, m: any): (boolean, any) return true, f(m) end)
end

local function gui(): any
	-- BB_WindowHP livrée : 38 × 6 studs, StudsOffset (0 ; 3 ; 0), MaxDistance 300
	return { Size = UDim2.new(0, 38, 0, 6), StudsOffset = v(0, 3, 0), MaxDistance = 300 }
end

check(Shatter.HPBar.PlotBigFactor == 2, "Config : PlotBigFactor = 2")
check(Features.PlotHPBarBig == false and Features.PlotHPBarBigDev == true, "Features : PROD false, DEV true")

-- Boutique de joueur : L-678 (largeur 18) puis ×2
local on = loadScale({ WindowHPScale = true, PlotHPBarBig = true }, false)
local g = gui()
local f = on.apply(g, 18)
check(near(f, 18 / 77), "L-678 : facteur 18/77")
local w0, h0, y0 = g.Size.X.Offset, g.Size.Y.Offset, g.StudsOffset.Y
local md0 = g.MaxDistance
check(near(w0, 38 * 18 / 77) and near(h0, 6 * 18 / 77), "avant ×2 : 8,883 × 1,403 studs")
check(near(y0, 3 * 18 / 77), "avant ×2 : décalage 0,701 (bas de la barre sur le point, haut = point + 1,403)")
check(near(on.plotBig(g), 2), "plotBig renvoie 2")
check(near(g.Size.X.Offset, 2 * w0) and near(g.Size.Y.Offset, 2 * h0), "taille affichée exactement ×2 (largeur et hauteur)")
check(near(g.StudsOffset.Y - 0, 0), "centre sur HealthBarPoint (décalage 0)")
check(near(g.StudsOffset.Y + g.Size.Y.Offset / 2, y0 + h0 / 2), "haut de la barre inchangé (sous la plaque SHOP N)")
check(near(g.StudsOffset.X, 0) and near(g.StudsOffset.Z, 0), "décalage X et Z inchangés")
check(near(g.MaxDistance, md0), "MaxDistance inchangée par ×2")

-- Interrupteur coupé : comme avant
local off = loadScale({ WindowHPScale = true, PlotHPBarBig = false, PlotHPBarBigDev = true }, false)
local g2 = gui()
off.apply(g2, 18)
local s, o = g2.Size, g2.StudsOffset
check(off.plotBig(g2) == nil, "coupé (PROD, PlotHPBarBig=false) : nil")
check(near(g2.Size.X.Offset, s.X.Offset) and near(g2.Size.Y.Offset, s.Y.Offset) and near(g2.StudsOffset.Y, o.Y), "coupé : taille et décalage inchangés")

-- Variante Dev : seulement dans le jeu DEV
check(loadScale({ PlotHPBarBigDev = true }, true).plotBig(gui()) == 2, "Dev allumée + IsDev : ×2")
check(loadScale({ PlotHPBarBigDev = true }, false).plotBig(gui()) == nil, "Dev allumée hors DEV : rien")

-- Magasins PNJ : le contrôleur ne l'applique qu'aux boutiques de joueurs
local wc = src("client/Controllers/WindowController.luau")
local a, b = wc:find("if entry.IsPlot then\n\t\t\tHPBarScale.plotBig(gui)\n\t\tend", 1, true)
check(a ~= nil, "WindowController : plotBig seulement sous entry.IsPlot")
local _, count = wc:gsub("HPBarScale%.plotBig", "")
check(count == 1, "WindowController : un seul appel à plotBig")
check(wc:find("HPBarScale.apply(gui, width)", 1, true) ~= nil, "WindowController : apply (L-678) gardé pour tous")

print(("banc plotbar : %d vérification(s), %d échec(s)"):format(checks, fails))
