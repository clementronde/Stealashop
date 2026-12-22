--!nocheck
-- Banc etiquettetaille (Cantin, 17/12 tard ; Features.ItemLabelScale / ItemLabelScaleDev) : l'étiquette au-dessus d'un objet
-- (BB_Item exposé ou en main, BB_Carry porté, BB_HeldIncome en main) garde sa taille à 10 kg et grandit comme le modèle avec
-- son poids. Vrais modules de src/shared (Shared/ItemLabelScale, Config/Weight, Mutations, ItemWeight, Features…) et vrai
-- ItemLabelScaleController dans un faux arbre ; faux Roblox (instances, tags, signaux, UDim2, Vector3) ici.
-- Attentes en littéraux (calculées à part, à la main sur la courbe de Config/Weight : 10 kg ×2, 100 kg ×5, 500 kg ×12,
-- 1 000 kg ×20, 10 000 kg ×160 ; plafond présentoir ×16), jamais avec la formule testée. SOURCES et VERBOSE posés par run.sh.
local checks, fails = 0, 0
local function check(ok, what, detail)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-9)
end

-- Faux Vector3, Vector2, UDim2 ----------------------------------------------------------------------------------------
local V3 = {}
local function v(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V3)
end
V3.__index = V3
V3.__add = function(a, b)
	return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
-- Faux Enum (Config/Hud lit Enum.EasingStyle… au chargement) : tout nom donne un jeton.
local function enumProxy(path)
	return setmetatable({ Name = path }, {
		__index = function(_, k)
			return enumProxy(path .. "." .. tostring(k))
		end,
	})
end
local FakeEnum = enumProxy("Enum")
local function v2(x, y)
	return { X = x, Y = y }
end
local function udim2(xs, xo, ys, yo)
	return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } }
end

local function newSignal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		local conn = { Connected = true }
		function conn:Disconnect()
			self.Connected = false
			for i, f in s.fns do
				if f == fn then
					table.remove(s.fns, i)
					break
				end
			end
		end
		return conn
	end
	function s:Fire(...)
		for _, f in table.clone(self.fns) do
			f(...)
		end
	end
	return s
end

-- Fausses instances (Model, Tool, Attachment, BillboardGui), tags d'un CollectionService par monde ---------------------
local function newCollection()
	local tags = {} -- tag -> { [inst] = true }
	local added, removed = {}, {}
	local cs = {}
	local function sig(list, tag)
		list[tag] = list[tag] or newSignal()
		return list[tag]
	end
	function cs:HasTag(inst, tag)
		return tags[tag] ~= nil and tags[tag][inst] == true
	end
	function cs:GetTagged(tag)
		local out = {}
		for inst in tags[tag] or {} do
			table.insert(out, inst)
		end
		return out
	end
	function cs:GetInstanceAddedSignal(tag)
		return sig(added, tag)
	end
	function cs:GetInstanceRemovedSignal(tag)
		return sig(removed, tag)
	end
	function cs:AddTag(inst, tag)
		tags[tag] = tags[tag] or {}
		tags[tag][inst] = true
		sig(added, tag):Fire(inst)
	end
	function cs:RemoveTag(inst, tag)
		if tags[tag] then
			tags[tag][inst] = nil
		end
		sig(removed, tag):Fire(inst)
	end
	return cs
end

local Inst = {}
local function newInst(class, name, props)
	local n = {
		ClassName = class,
		Name = name or class,
		kids = {},
		attrs = {},
		ChildAdded = newSignal(),
		DescendantAdded = newSignal(),
		AttributeChanged = newSignal(),
	}
	for k, val in props or {} do
		n[k] = val
	end
	return setmetatable(n, Inst)
end
Inst.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "parentRaw")
	end
	return Inst[k]
end
Inst.__newindex = function(t, k, val)
	if k == "Parent" then
		rawset(t, "parentRaw", val)
		table.insert(val.kids, t)
		val.ChildAdded:Fire(t)
		local p = val
		while p ~= nil do
			p.DescendantAdded:Fire(t)
			for _, d in t:GetDescendants() do
				p.DescendantAdded:Fire(d)
			end
			p = rawget(p, "parentRaw")
		end
	else
		rawset(t, k, val)
	end
end
function Inst:IsA(class)
	return self.ClassName == class
end
function Inst:GetDescendants()
	local out = {}
	for _, c in self.kids do
		table.insert(out, c)
		for _, d in c:GetDescendants() do
			table.insert(out, d)
		end
	end
	return out
end
function Inst:FindFirstChild(name)
	for _, c in self.kids do
		if c.Name == name then
			return c
		end
	end
	return nil
end
function Inst:GetAttribute(name)
	return self.attrs[name]
end
function Inst:SetAttribute(name, value)
	self.attrs[name] = value
	self.AttributeChanged:Fire(name)
end

-- Billboards de Clément tels qu'ils sont dans ReplicatedStorage/Assets/UI (relevé du DEV, 17/12) ; BB_Item avec le
-- StudsOffset posé par DisplayService (atTop : la valeur ne compte pas ici, seulement qu'elle reste).
local function bbItem()
	return newInst("BillboardGui", "BB_Item", { Size = udim2(5, 0, 2.4, 0), SizeOffset = v2(0, 0.5), StudsOffset = v(0, -0.35, 0), MaxDistance = 160 })
end
local function bbCarry()
	return newInst("BillboardGui", "BB_Carry", { Size = udim2(5, 120, 1.584, 61), SizeOffset = v2(0, 0.5), StudsOffset = v(0, 0.25, 0), MaxDistance = 80 })
end
local function bbHeld()
	return newInst("BillboardGui", "HeldIncome", { Size = udim2(2.4, 30, 0.6, 10), SizeOffset = v2(0, 0), StudsOffset = v(0, 0.6, 0), MaxDistance = 80 })
end

-- Faux monde : arbre script/require sur les sources de shared, contrôleur chargé ---------------------------------------
local DEV_GAME = 10774974820 -- GameEnv / ProductIds : jeu DEV
local PROD_GAME = 10774998269

local function world(gameId, edit)
	local cs = newCollection()
	local nodes = {}
	local function node(path)
		if nodes[path] then
			return nodes[path]
		end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child)
			return self.__kids[child]
		end
		function n:WaitForChild(child)
			return assert(self.__kids[child], "WaitForChild " .. child)
		end
		function n:GetChildren()
			local l = {}
			for _, k in self.__kids do
				table.insert(l, k)
			end
			return l
		end
		function n:IsA(class)
			return class == "ModuleScript" or class == "Instance"
		end
		function n:GetAttribute()
			return nil
		end
		function n:GetFullName()
			return self.__path
		end
		setmetatable(n, {
			__index = function(self, k)
				return rawget(self, "__kids")[k]
			end,
		})
		return n
	end
	for path in SOURCES do
		if string.sub(path, 1, 7) == "shared/" then
			node((string.gsub(path, "%.luau$", "")))
		end
	end
	local shared = node("shared")
	shared.Name = "Shared"
	local services = {
		CollectionService = cs,
		ReplicatedStorage = { Shared = shared },
		RunService = {},
	}
	function services.ReplicatedStorage:WaitForChild(name)
		return assert(self[name], "WaitForChild " .. name)
	end
	function services.ReplicatedStorage:FindFirstChild(name)
		return self[name]
	end
	function services.RunService:IsStudio()
		return false
	end
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, {
			__index = function()
				return function()
					return false
				end
			end,
		})
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then
			return cache[path]
		end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then
			src = edit(path, src)
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({
			script = n,
			game = fakeGame,
			Vector3 = { new = v, zero = v(0, 0, 0) },
			UDim2 = { new = udim2 },
			Enum = FakeEnum,
		}, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local controllerSource = assert(SOURCES["client/Controllers/ItemLabelScaleController.luau"], "contrôleur absent")
	local fn = assert(loadstring(controllerSource, "=ItemLabelScaleController"))
	local env = setmetatable({
		script = node("client/Controllers/ItemLabelScaleController"),
		game = fakeGame,
		Vector3 = { new = v, zero = v(0, 0, 0) },
		UDim2 = { new = udim2 },
		Enum = FakeEnum,
	}, { __index = getfenv(0) })
	env.require = req
	setfenv(fn, env)
	return {
		cs = cs,
		Label = req(shared.ItemLabelScale),
		Controller = fn(),
	}
end

local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		return src
	end
end

-- Objets tels que les pose le serveur ---------------------------------------------------------------------------------
local function displayItem(w, kg, fit)
	local model = newInst("Model", "Display_01")
	model:SetAttribute("Weight", kg)
	if fit then
		model:SetAttribute("FitScale", fit)
	end
	local label = bbItem()
	label.Parent = model
	w.cs:AddTag(model, "DisplayItem")
	return model, label
end
local function carriedItem(w, kg, sizeId)
	local model = newInst("Model", "CarryVisual")
	model:SetAttribute("Weight", kg)
	model:SetAttribute("MutationSize", sizeId)
	local point = newInst("Attachment", "LabelPoint")
	point.Parent = model
	local label = bbCarry()
	label.Parent = point
	w.cs:AddTag(model, "CarriedItem")
	return model, label
end
local function heldItem(w, kg)
	local tool = newInst("Tool", "Item")
	local model = newInst("Model", "HeldItem")
	model:SetAttribute("Weight", kg)
	local label = bbItem()
	label.Parent = model
	model.Parent = tool
	w.cs:AddTag(model, "CarriedItem")
	return tool, model, label
end
local function sizeIs(gui, xs, xo, ys, yo, what)
	check(near(gui.Size.X.Scale, xs, 1e-9) and gui.Size.X.Offset == xo and near(gui.Size.Y.Scale, ys, 1e-9) and gui.Size.Y.Offset == yo, what,
		`{gui.Size.X.Scale}, {gui.Size.X.Offset}, {gui.Size.Y.Scale}, {gui.Size.Y.Offset}`)
end

-- 1. Règle (Shared/ItemLabelScale.Factor, vrais Config/Weight et Mutations, DEV) ---------------------------------------
local DEV = world(DEV_GAME)
local L = DEV.Label
check(L.Factor("Carry", 10, nil, nil) == 1, "10 kg porté ou en main : ×1 exactement", L.Factor("Carry", 10))
check(L.Factor("Display", 10, nil, nil) == 1, "10 kg exposé : ×1 exactement", L.Factor("Display", 10))
check(near(L.Factor("Carry", 134), 2.3610607716938476, 1e-9), "134 kg porté : ×2,3611 (4,2 × 1,34^0,400 / 2)", L.Factor("Carry", 134))
check(near(L.Factor("Display", 134), 2.3610607716938476, 1e-9), "134 kg exposé : ×2,3611 (même règle sous le plafond du présentoir)", L.Factor("Display", 134))
check(near(L.Factor("Carry", 1000), 20 / 3, 1e-9), "1 000 kg porté ou en main : ×6,7 (13,3 / 2)", L.Factor("Carry", 1000))
check(near(L.Factor("Carry", 10000), 160 / 3, 1e-9), "10 000 kg porté ou en main : ×53,3 (106,7 / 2)", L.Factor("Carry", 10000))
check(near(L.Factor("Display", 1000), 20 / 3, 1e-9), "1 000 kg exposé : ×6,7 (13,3 / 2, sous le plafond ×16)", L.Factor("Display", 1000))
check(near(L.Factor("Display", 10000), 8, 1e-9), "10 000 kg exposé : ×8 (plafond du modèle exposé)", L.Factor("Display", 10000))
check(near(L.Factor("Carry", 25000), 160 / 3, 1e-9), "25 000 kg porté : ×53,3 (taille du modèle plafonnée à ×106,7)", L.Factor("Carry", 25000))
check(near(L.Factor("Display", 1000, nil, 0.5), 10 / 3, 1e-9), "1 000 kg exposé réduit de moitié pour tenir (FitScale 0,5) : ×3,3", L.Factor("Display", 1000, nil, 0.5))
check(near(L.Factor("Display", 134, nil, 0.5), 1.1805303858469238, 1e-9), "134 kg exposé, FitScale 0,5 : ×1,1805 (4,2 × (8/4,2)^(ln 1,34/ln 5) / 4)", L.Factor("Display", 134, nil, 0.5))
check(L.Factor("Display", 20, nil, 0.2) == 1, "20 kg exposé très réduit (FitScale 0,2) : ×1, jamais plus petite qu'aujourd'hui", L.Factor("Display", 20, nil, 0.2))
check(near(L.Factor("Carry", 1000, nil, 0.5), 20 / 3, 1e-9), "FitScale ignoré hors présentoir (porté : ×6,7)", L.Factor("Carry", 1000, nil, 0.5))
check(L.Factor("Carry", 5) == 1, "5 kg : ×1 (jamais plus petite qu'aujourd'hui)", L.Factor("Carry", 5))
check(L.Factor("Carry", 1) == 1, "1 kg : ×1", L.Factor("Carry", 1))
check(near(L.Factor("Carry", nil, "Huge"), 11.83885209338801 / 1.5, 1e-9), "objet d'avant le poids (Huge, 1 250 kg) porté : ×7,89", L.Factor("Carry", nil, "Huge"))
check(L.Factor("Carry", nil, nil) == 1, "aucun poids ni taille : 10 kg de référence, ×1", L.Factor("Carry", nil, nil))
check(L.Factor("Carry", 0 / 0, nil) == 1, "poids illisible (NaN) : ×1", L.Factor("Carry", 0 / 0))

-- 2. Application (Apply) : studs seulement, bas de l'étiquette gardé, distance proportionnelle --------------------------
do
	local gui = bbItem()
	local base = L.BaseOf(gui)
	L.Apply(gui, base, 2.931432153874725)
	sizeIs(gui, 14.657160769373625, 0, 7.03543716929934, 0, "BB_Item ×2,93 : 14,66 × 7,04 studs, pixels de Clément inchangés")
	check(gui.StudsOffset == v(0, -0.35, 0), "BB_Item (SizeOffset 0,5, posé par son bas) : StudsOffset inchangé, le bas ne bouge pas", gui.StudsOffset.Y)
	check(near(gui.MaxDistance, 469.029144619956, 1e-6), "BB_Item ×2,93 : distance d'affichage 160 → 469", gui.MaxDistance)
	L.Apply(gui, base, 2.931432153874725)
	sizeIs(gui, 14.657160769373625, 0, 7.03543716929934, 0, "recalcul depuis les valeurs de départ : aucune accumulation")
	L.Apply(gui, base, 1)
	sizeIs(gui, 5, 0, 2.4, 0, "×1 : taille de Clément rendue exactement")
	check(gui.StudsOffset == v(0, -0.35, 0) and gui.MaxDistance == 160, "×1 : StudsOffset et distance de Clément rendus")
end
do
	local gui = bbCarry()
	L.Apply(gui, L.BaseOf(gui), 80)
	sizeIs(gui, 400, 120, 126.72, 61, "BB_Carry ×80 : 400 × 126,72 studs, + 120 × 61 px de Clément")
	check(gui.StudsOffset == v(0, 0.25, 0) and gui.MaxDistance == 6400, "BB_Carry ×80 : StudsOffset 0,25 gardé, distance 80 → 6 400", gui.MaxDistance)
end
do
	local gui = bbHeld()
	L.Apply(gui, L.BaseOf(gui), 10)
	sizeIs(gui, 24, 30, 6, 10, "BB_HeldIncome ×10 : 24 × 6 studs")
	-- centré (SizeOffset 0) : bas à 0,6 − 0,3 = 0,3 stud au-dessus du point ; ×10 : 3,3 − 3 = 0,3, il ne rentre pas dans l'objet
	check(near(gui.StudsOffset.Y, 3.3, 1e-9), "BB_HeldIncome ×10 : StudsOffset 0,6 → 3,3 (bas gardé à 0,3 stud au-dessus de l'objet)", gui.StudsOffset.Y)
end

-- 3. Contrôleur (DEV, interrupteur Dev allumé) : exposé, porté, en main, arrivées tardives, changement de poids ---------
do
	local W = world(DEV_GAME)
	local before, beforeLabel = displayItem(W, 1000, 0.5) -- posé avant le démarrage
	W.Controller.Start()
	sizeIs(beforeLabel, 50 / 3, 0, 8, 0, "exposé 1 000 kg, FitScale 0,5, déjà là au démarrage : BB_Item ×3,3")
	local _, display10 = displayItem(W, 10)
	sizeIs(display10, 5, 0, 2.4, 0, "exposé 10 kg : BB_Item à la taille d'aujourd'hui")
	local _, carry = carriedItem(W, 134)
	sizeIs(carry, 11.805303858469237, 120, 3.739920262363055, 61, "porté 134 kg : BB_Carry ×2,36 (pixels gardés)")
	local tool, held, heldLabel = heldItem(W, 10000)
	sizeIs(heldLabel, 800 / 3, 0, 128, 0, "tenu en main 10 000 kg : BB_Item ×53,3")
	local income = bbHeld()
	income.Parent = tool -- HeldIncomeController pose sa copie après coup
	sizeIs(income, 128, 30, 32, 10, "tenu en main 10 000 kg : copie de BB_HeldIncome posée ensuite ×53,3")
	check(near(income.StudsOffset.Y, 16.3, 1e-9), "BB_HeldIncome ×53,3 : StudsOffset 0,6 → 16,3 (bas à 0,3 stud)", income.StudsOffset.Y)
	-- étiquette arrivée après le modèle (réplication)
	local late = newInst("Model", "Display_09")
	late:SetAttribute("Weight", 500)
	W.cs:AddTag(late, "DisplayItem")
	local lateLabel = bbItem()
	lateLabel.Parent = late
	sizeIs(lateLabel, 20, 0, 9.6, 0, "exposé 500 kg, BB_Item arrivé après le modèle : ×4")
	-- poids changé : recalcul depuis la taille de départ
	before:SetAttribute("Weight", 10)
	sizeIs(beforeLabel, 5, 0, 2.4, 0, "poids passé à 10 kg : BB_Item revenu exactement à la taille d'aujourd'hui")
	held:SetAttribute("Weight", 1000)
	sizeIs(heldLabel, 100 / 3, 0, 16, 0, "en main, poids passé à 1 000 kg : BB_Item ×6,7")
	sizeIs(income, 16, 30, 4, 10, "en main, poids passé à 1 000 kg : BB_HeldIncome ×6,7")
	-- tag retiré : plus suivi
	W.cs:RemoveTag(late, "DisplayItem")
	late:SetAttribute("Weight", 10000)
	sizeIs(lateLabel, 20, 0, 9.6, 0, "tag retiré : plus de recalcul")
end

-- 4. Deux clients voient la même échelle pour le même objet porté et tenu (données répliquées seulement) ------------------
do
	local A, B = world(DEV_GAME), world(DEV_GAME)
	A.Controller.Start()
	B.Controller.Start()
	-- client A : il porte l'objet et le tient en main ; client B : il les voit chez A (mêmes attributs posés par le serveur)
	local _, carryA = carriedItem(A, 2600, "Colossal")
	local _, carryB = carriedItem(B, 2600, "Colossal")
	local toolA, _, heldA = heldItem(A, 777)
	local toolB, _, heldB = heldItem(B, 777)
	local incomeA, incomeB = bbHeld(), bbHeld()
	incomeA.Parent = toolA
	incomeB.Parent = toolB
	local same = carryA.Size.X.Scale == carryB.Size.X.Scale and carryA.Size.Y.Scale == carryB.Size.Y.Scale and carryA.MaxDistance == carryB.MaxDistance
	check(same and carryA.Size.X.Scale > 5, "deux clients, même objet porté (2 600 kg) : même BB_Carry, agrandi", `{carryA.Size.X.Scale} / {carryB.Size.X.Scale}`)
	same = heldA.Size.X.Scale == heldB.Size.X.Scale and heldA.Size.Y.Scale == heldB.Size.Y.Scale and heldA.StudsOffset == heldB.StudsOffset
	check(same and heldA.Size.X.Scale > 5, "deux clients, même objet tenu (777 kg) : même BB_Item", `{heldA.Size.X.Scale} / {heldB.Size.X.Scale}`)
	same = incomeA.Size.X.Scale == incomeB.Size.X.Scale and incomeA.StudsOffset == incomeB.StudsOffset and incomeA.MaxDistance == incomeB.MaxDistance
	check(same and incomeA.Size.X.Scale > 2.4, "deux clients, même objet tenu : même BB_HeldIncome", `{incomeA.Size.X.Scale} / {incomeB.Size.X.Scale}`)
	-- attendu indépendant : 2 600 kg entre 2 500 (×40) et 5 000 (×80) : 40 × 1,04 = 41,6 ; /2 = ×20,8 ; 777 kg entre 500 (×12) et
	-- 1 000 (×20) : 12 × 1,554^0,737 = 16,61 ; /2 = ×8,30 (largeur 5 → 41,52)
	check(near(carryA.Size.X.Scale, 5 * 20.8 / 1.5, 0.01), "porté 2 600 kg chez les deux clients : BB_Carry ×13,9", carryA.Size.X.Scale)
	check(near(heldA.Size.X.Scale, 41.516 / 1.5, 0.01), "tenu 777 kg chez les deux clients : BB_Item ×5,53", heldA.Size.X.Scale)
end

-- 5. Coupé = comme avant --------------------------------------------------------------------------------------------
do
	-- 22/12 : ItemLabelScale vaut true partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2) : « coupé » remet X à
	-- false (PROD) ou X et …Dev à false (DEV) sur la copie ; la PROD du fichier est allumée.
	local CUT_X, CUT_DEV = { "ItemLabelScale = true,", "ItemLabelScale = false," }, { "ItemLabelScaleDev = true,", "ItemLabelScaleDev = false," }
	local P = world(PROD_GAME, features({ CUT_X }))
	P.Controller.Start()
	local _, d = displayItem(P, 10000)
	local _, c = carriedItem(P, 10000)
	local tool, _, h = heldItem(P, 10000)
	local income = bbHeld()
	income.Parent = tool
	sizeIs(d, 5, 0, 2.4, 0, "PROD (ItemLabelScale = false) : BB_Item exposé inchangé")
	sizeIs(c, 5, 120, 1.584, 61, "PROD : BB_Carry inchangé")
	sizeIs(h, 5, 0, 2.4, 0, "PROD : BB_Item en main inchangé")
	sizeIs(income, 2.4, 30, 0.6, 10, "PROD : BB_HeldIncome inchangé")
	check(c.MaxDistance == 80 and c.StudsOffset == v(0, 0.25, 0), "PROD : distance et StudsOffset inchangés")
	local cut = world(DEV_GAME, features({ CUT_X, CUT_DEV }))
	cut.Controller.Start()
	local _, d2 = displayItem(cut, 10000)
	local _, c2 = carriedItem(cut, 10000)
	sizeIs(d2, 5, 0, 2.4, 0, "DEV, les deux coupés : BB_Item inchangé")
	sizeIs(c2, 5, 120, 1.584, 61, "DEV, les deux coupés : BB_Carry inchangé")
	local on = world(PROD_GAME)
	on.Controller.Start()
	local _, c3 = carriedItem(on, 10000)
	-- Cantin 21/12 (ec4c1021) : gros objets 1,5 fois plus petits, donc 400 / 1,5 et 126,72 / 1,5 (×80 → ×53,3).
	sizeIs(c3, 400 / 1.5, 120, 126.72 / 1.5, 61, "PROD (fichier) : allumé, BB_Carry ×53,3")
end

print(`banc etiquettetaille : {checks} vérification(s), {fails} échec(s)`)
