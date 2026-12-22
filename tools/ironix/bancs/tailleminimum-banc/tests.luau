-- Banc tailleminimum (Cantin 17/12) : voir run.sh. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.
-- Attentes en littéraux (positions relevées dans Assets/Plots/PLOT_Shop le 17/12, minimums de Clément L-354).

local checks, fails = 0, 0

local function check(cond: boolean, label: string)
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

local function near(a: any, b: number, eps: number?): boolean
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-6)
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

-- Texte d'une fonction de premier niveau : de `header` jusqu'au premier « end » en début de ligne ; nil si absente.
local function body(name: string, header: string): string?
	local s = src(name)
	local a = string.find(s, header, 1, true)
	if a == nil then
		return nil
	end
	local b = string.find(s, "\nend\n", a, true)
	assert(b ~= nil, "fin de " .. header .. " introuvable dans " .. name)
	return string.sub(s, a :: number, (b :: number) + 4)
end

------------------------------------------------------------------------------
-- Vrais modules de Config (faux script.Parent)
------------------------------------------------------------------------------

local function color(...: any): any
	return { ... }
end
Color3 = { fromHex = color, new = color, fromRGB = color }

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local loaded: { [string]: any } = { DeepFreeze = DEEP }
local extra: { [string]: any } = {}

local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local parent = {}
	setmetatable(parent, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(_, child: string): any
					return if extra[child] ~= nil then child else nil
				end
			end
			return key
		end,
	})
	return chunk({ Parent = parent }, function(x: any): any
		if extra[x] ~= nil then
			return extra[x]
		end
		if loaded[x] == nil then
			loaded[x] = config(x)
		end
		return loaded[x]
	end)
end

local Features = config("Features")
loaded.Rarities = config("Rarities")
loaded.Weight = config("Weight")
local ShopGrowth = config("ShopGrowth")
local Balance = config("Balance")

local function displaySize(features: any, isDev: boolean): any
	extra = { Features = features, ProductIds = { IsDev = isDev } }
	local m = config("DisplaySize")
	extra = {}
	return m
end

-- 22/12 : allumé partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2) ; « PROD » coupé = X remis à false.
check(Features.DisplayMinSizeFix == true and Features.DisplayMinSizeFixDev == true,
	"F1 interrupteur : DisplayMinSizeFix et DisplayMinSizeFixDev = true (Cantin 17/12)")
check(ShopGrowth.Floor2.GroundSlots == 8 and Balance.Display.MaxSlots == 20, "F2 gabarit : 8 présentoirs au bas avec l'étage, 20 sans")

local function features(fix: boolean, dev: boolean): any
	return { DisplayRaritySize = true, DisplayRaritySizeDev = true, DisplayMinSizeFix = fix, DisplayMinSizeFixDev = dev }
end
local DEV = displaySize(Features, true)
local PROD = displaySize(features(false, true), false)
local hasFix = type(DEV.MinSizeFixOn) == "function"
check(hasFix, "F3 Config/DisplaySize.MinSizeFixOn présent")
local function on(ds: any): boolean
	return hasFix and ds.MinSizeFixOn() == true
end
check(on(DEV) and on(displaySize(Features, false)), "F4 allumé dans le jeu DEV et en PROD (valeurs du fichier)")
check(not on(PROD), "F4b PROD, DisplayMinSizeFix coupé (…Dev seul allumé) : éteint")
check(on(displaySize(features(true, false), false)) and not on(displaySize(features(false, false), true)),
	"F5 DisplayMinSizeFix = true : allumé partout ; les deux à false : coupé même en DEV")
check(DEV.MinFor("Rare") == 4 and DEV.MinFor("Common") == 4, "F6 minimum des Rares et des Communs : 4 studs (Clément, L-354)")

------------------------------------------------------------------------------
-- Faux Vector3 / CFrame / Model / Attachment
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
V.__mul = function(a, b)
	if type(a) == "number" then
		return vec(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return vec(a.X * b, a.Y * b, a.Z * b)
	end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, n)
	return vec(a.X / n, a.Y / n, a.Z / n)
end
local Vector3 = { new = vec }
local C = {}
C.__index = C
local function cf(p: any): any
	return setmetatable({ P = p }, C)
end
C.__mul = function(a, v)
	return a.P + v
end
function C.PointToObjectSpace(a, v)
	return v - a.P
end
local function model(size: any): any
	local p = {
		Size = size,
		CFrame = cf(vec(0, size.Y / 2, 0)),
		Transparency = 0,
		IsA = function(_, class: string): boolean
			return class == "BasePart"
		end,
	}
	return {
		GetDescendants = function()
			return { p }
		end,
		GetAttribute = function()
			return nil
		end,
	}
end

-- Places du gabarit PLOT_Shop (repère du gabarit, relevé MCP du 17/12) : bas 01 à 04 (y 1,94), rayons 05 à 20 (y 2,74,
-- RayonAnchor), étage 21 à 24 (bonus) et 31 à 38 (y 25,35).
local POS: { [number]: { number } } = {
	[1] = { -24, 1.94, -33 }, [2] = { 24, 1.94, -33 }, [3] = { -24, 1.94, -23 }, [4] = { 24, 1.94, -23 },
	[5] = { -24, 2.74, -13 }, [6] = { 24, 2.74, -13 }, [7] = { -24, 2.74, -3 }, [8] = { 24, 2.74, -3 },
	[9] = { -24, 2.74, -4 }, [10] = { 24, 2.74, -4 }, [11] = { -24, 2.74, 3 }, [12] = { 24, 2.74, 3 },
	[13] = { -24, 2.74, 10 }, [14] = { 24, 2.74, 10 }, [15] = { -24, 2.74, 17 }, [16] = { 24, 2.74, 17 },
	[17] = { -24, 2.74, 24 }, [18] = { 24, 2.74, 24 }, [19] = { -24, 2.74, 31 }, [20] = { 24, 2.74, 31 },
	[21] = { -9, 25.35, -30 }, [22] = { 9, 25.35, -30 }, [23] = { -9, 25.35, -16 }, [24] = { 9, 25.35, -16 },
	[31] = { -24, 25.35, -33 }, [32] = { 24, 25.35, -33 }, [33] = { -24, 25.35, -23 }, [34] = { 24, 25.35, -23 },
	[35] = { -24, 25.35, -13 }, [36] = { 24, 25.35, -13 }, [37] = { -24, 25.35, -3 }, [38] = { 24, 25.35, -3 },
}
local function refsOf(floorCount: number): any
	local slots = {}
	for index, p in POS do
		if floorCount > 0 or index <= 20 then
			local at = vec(p[1], p[2], p[3])
			slots[index] = { WorldCFrame = cf(at), WorldPosition = at, Parent = {} }
		end
	end
	return { slots = slots, floorCount = floorCount }
end
local FIT = vec(6.5, 12.5, 6) -- FitSize des présentoirs du gabarit

------------------------------------------------------------------------------
-- Vrai code de DisplayService
------------------------------------------------------------------------------

local S = "server/Services/DisplayService.luau"
local srcS = src(S)
local cornersText = string.match(srcS, "\nlocal CORNERS = %b{}\n")
assert(cornersText ~= nil, "CORNERS introuvable dans DisplayService")
local placeText = "local Attributes, Vector3 = ...\n"
	.. cornersText
	.. assert(body(S, "local function fitFactor("))
	.. assert(body(S, "local function neighborRoom("))
	.. assert(body(S, "local function standBox("))
	.. "return fitFactor, neighborRoom, standBox\n"
local fitFactor, neighborRoom, standBox = (assert(loadstring(placeText, "DisplayService place")) :: any)({ Idle = { Name = "Idle" } }, Vector3)

local slotsText = body(S, "local function neighborSlots(")
local neighborSlots: any = nil
if slotsText then
	neighborSlots = (assert(loadstring("local ShopGrowth, Balance = ...\n" .. slotsText .. "return neighborSlots\n", "neighborSlots")) :: any)(ShopGrowth, Balance)
end

-- Début de buildVisual : choix des voisins (de « local room = » jusqu'à l'appel de buildItemModel), exécuté tel quel.
local a1 = string.find(srcS, "\tlocal room = if RARITY_SIZE", 1, true)
local a2 = string.find(srcS, "\tlocal display, income = buildItemModel(", a1 or 1, true)
assert(a1 ~= nil and a2 ~= nil, "choix des voisins introuvable dans buildVisual")
local roomChunk = assert(loadstring(
	"local RARITY_SIZE, neighborRoom, neighborSlots, refs, slot, fitSize, DisplaySize = ...\n"
		.. string.sub(srcS, a1 :: number, (a2 :: number) - 1)
		.. "return room\n",
	"buildVisual voisins"
)) :: any
local function roomFor(ds: any, refs: any, slot: number): any
	return roomChunk(true, neighborRoom, neighborSlots, refs, slot, FIT, ds)
end
-- Plus grande dimension montrée d'un objet déjà à `side` studs (avant la place physique) sur la place `slot`.
local origin = cf(vec(0, 0, 0))
local function shownSide(ds: any, refs: any, slot: number, size: any): (number, number)
	local fit = fitFactor(model(size), origin, standBox(FIT, roomFor(ds, refs, slot)))
	return math.max(size.X, size.Y, size.Z) * fit, fit
end

-- Galaxy Projector (ITM_Z3_ProjecteurGalaxie, Rare) : 0,9444 × 0,8607 × 1,0042 studs, ramené au minimum des Rares (4 studs)
-- avant la place physique ; Couronne de houx (Commun) : même minimum.
local GALAXY = vec(0.9444 * 4 / 1.0042, 0.8607 * 4 / 1.0042, 4)
-- Même objet à sa vraie taille d'avant la place physique dans le Play du 17/12 (échelle 20,74 : trophées), 5,83 studs.
local GALAXY_PLAY = vec(0.9444 * 5.8073, 0.8607 * 5.8073, 1.0042 * 5.8073)

------------------------------------------------------------------------------
-- Symptôme (allumé, jeu DEV, boutique avec étage)
------------------------------------------------------------------------------

local floor = refsOf(8)
local r8 = roomFor(DEV, floor, 8)
check(r8 ~= nil and near(r8.X, 48) and near(r8.Z, 10),
	"S1 place 08 : voisins = 06 (10 studs) et 07 (allée, 48) ; la place 10 de l'ancien gabarit, à 1 stud, ignorée (obtenu "
		.. (if r8 then string.format("%.2f × %.2f", r8.X, r8.Z) else "nil") .. ")")
local g8, fit8 = shownSide(DEV, floor, 8, GALAXY)
check(g8 >= 4 - 1e-6 and near(fit8, 1),
	"S2 Galaxy Projector (Rare) sur la place 08 : jamais sous le minimum des Rares, 4 studs (obtenu " .. string.format("%.2f, réduction ×%.3f", g8, fit8) .. ")")
local gp = shownSide(DEV, floor, 8, GALAXY_PLAY)
check(near(gp, 1.0042 * 5.8073, 1e-4), "S3 Galaxy Projector à sa taille du Play (5,83 studs) : gardé entier (obtenu " .. string.format("%.2f", gp) .. ")")
local g7 = shownSide(DEV, floor, 7, GALAXY)
check(g7 >= 4 - 1e-6, "S4 place 07 (Couronne de houx du Play, Commun) : au moins 4 studs (obtenu " .. string.format("%.2f", g7) .. ")")
local r5, r6 = roomFor(DEV, floor, 5), roomFor(DEV, floor, 6)
check(r5 ~= nil and near(r5.Z, 10) and r6 ~= nil and near(r6.Z, 10), "S5 places 05 et 06 : 10 studs jusqu'aux voisins 03 et 07 (la place 09 à 9 studs ne compte plus)")
local r1 = roomFor(DEV, floor, 1)
check(r1 ~= nil and near(r1.X, 48) and near(r1.Z, 10), "S6 place 01 inchangée (48 × 10)")
local wide = vec(12, 3, 3)
local w8 = shownSide(DEV, floor, 8, wide)
check(near(w8, 12), "S7 un objet de 12 studs le long de l'allée (48 studs libres) : pas réduit (obtenu " .. string.format("%.2f", w8) .. ")")
local deep = vec(3, 3, 14)
local d8, dfit = shownSide(DEV, floor, 8, deep)
check(near(dfit, 10 / 14, 1e-6) and near(d8, 10, 1e-6), "S8 un objet de 14 studs vers le voisin 06 (10 studs) est réduit juste assez : 10 studs")

------------------------------------------------------------------------------
-- Ce qui ne change pas
------------------------------------------------------------------------------

local o8 = roomFor(PROD, floor, 8)
local og, ofit = shownSide(PROD, floor, 8, GALAXY)
check(o8 ~= nil and near(o8.Z, 1) and near(ofit, 0.25) and near(og, 1),
	"O1 coupé (PROD, X à false) : comme avant, place de 1 stud vers la place 10, objet réduit à 1 stud (×0,25)")
local off = displaySize(features(false, false), true)
local f8 = roomFor(off, floor, 8)
check(f8 ~= nil and near(f8.Z, 1), "O2 les deux interrupteurs à false, jeu DEV : comme avant")
local old = refsOf(0)
local n8 = roomFor(DEV, old, 8)
check(n8 ~= nil and near(n8.Z, 1), "O3 boutique sans étage (ancien gabarit, 20 places au bas) : toutes les places comptent, comme avant")
local r31 = roomFor(DEV, floor, 31)
check(r31 ~= nil and near(r31.X, 15) and near(r31.Z, 10), "O4 étage : places 31 à 38 et bonus 21 à 24 toujours voisines (31 : 15 × 10)")
local x31 = roomFor(PROD, floor, 31)
check(x31 ~= nil and near(x31.X, 15) and near(x31.Z, 10), "O5 étage identique coupé")
local alone = roomChunk(false, neighborRoom, neighborSlots, floor, 8, FIT, DEV)
check(alone == nil, "O6 taille par rareté coupée (RARITY_SIZE) : aucun voisin lu, comme avant")
if neighborSlots then
	local kept = neighborSlots(floor, 9)
	local keys = {}
	for index in kept do
		table.insert(keys, index)
	end
	table.sort(keys)
	check(table.concat(keys, ",") == "1,2,3,4,5,6,7,8,9,21,22,23,24,31,32,33,34,35,36,37,38",
		"N1 voisins avec l'étage : 01 à 08, la place elle-même, bonus et étage (obtenu " .. table.concat(keys, ",") .. ")")
	check(neighborSlots(old, 8) == old.slots, "N2 sans étage : la table des places telle quelle")
else
	check(false, "N1 neighborSlots absent de DisplayService (avant le correctif)")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
