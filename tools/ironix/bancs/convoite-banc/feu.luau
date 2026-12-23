-- Banc convoite, passe « feu » (L-1007, 23/12) : VRAIS CovetedFxController et ItemIdleController (flottement, tour) sur un petit
-- monde à CFrame complètes (rotations). SOURCES vient de run.sh. Attentes en littéraux.
local total, echecs = 0, 0
local function verifie(ok, label, detail)
	total += 1
	if ok then
		if VERBOSE then print("  ok " .. label) end
	else
		echecs += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " : " .. tostring(detail) else ""))
	end
end

-- Vector3, CFrame -----------------------------------------------------------------------------
local V, C = {}, {}
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
V.__index = function(v, k) return if k == "Magnitude" then math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) else nil end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, k) return vec(a.X * k, a.Y * k, a.Z * k) end
V.__div = function(a, k) return vec(a.X / k, a.Y / k, a.Z / k) end
V.__tostring = function(v) return string.format("(%.2f ; %.2f ; %.2f)", v.X, v.Y, v.Z) end
local function cf(p, r) return setmetatable({ Position = p, r = r or { 1, 0, 0, 0, 1, 0, 0, 0, 1 } }, C) end
local function tourne(r, v)
	return vec(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z)
end
local function transpose(r) return { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] } end
local METH = {}
C.__index = function(c, k)
	if METH[k] then return METH[k] end
	local r = c.r
	if k == "Rotation" then return cf(vec(), r) elseif k == "UpVector" then return vec(r[2], r[5], r[8]) end
	return c.Position[k]
end
C.__mul = function(a, b)
	if getmetatable(b) == V then return a.Position + tourne(a.r, b) end
	local m = {}
	for i = 0, 2 do
		for j = 1, 3 do
			m[i * 3 + j] = a.r[i * 3 + 1] * b.r[j] + a.r[i * 3 + 2] * b.r[3 + j] + a.r[i * 3 + 3] * b.r[6 + j]
		end
	end
	return cf(a.Position + tourne(a.r, b.Position), m)
end
function METH.Inverse(c) local t = transpose(c.r) return cf(tourne(t, c.Position) * -1, t) end
function METH.ToObjectSpace(a, b) return a:Inverse() * b end
function METH.PointToObjectSpace(a, p) return a:Inverse() * p end
local function axe(x, y, z)
	local function rx(a) local c, s = math.cos(a), math.sin(a) return cf(vec(), { 1, 0, 0, 0, c, -s, 0, s, c }) end
	local function ry(a) local c, s = math.cos(a), math.sin(a) return cf(vec(), { c, 0, s, 0, 1, 0, -s, 0, c }) end
	local function rz(a) local c, s = math.cos(a), math.sin(a) return cf(vec(), { c, -s, 0, s, c, 0, 0, 0, 1 }) end
	return rx(x) * ry(y) * rz(z)
end
local Vector3 = { new = vec, zero = vec(), one = vec(1, 1, 1), yAxis = vec(0, 1, 0) }
local CFrame = { identity = cf(vec()), Angles = axe, new = function(a, b, c) return cf(if type(a) == "table" then a else vec(a, b, c)) end }
local function pres(a, b) return (a - b).Magnitude < 1e-6 end
local function couleur(nom) return { couleur = nom } end

-- Instances -----------------------------------------------------------------------------------
local function signal()
	local s = { liste = {} }
	function s.Connect(_, fn)
		table.insert(s.liste, fn)
		return { Disconnect = function() local i = table.find(s.liste, fn) if i then table.remove(s.liste, i) end end }
	end
	function s.Fire(_, ...) for _, fn in table.clone(s.liste) do fn(...) end end
	return s
end
local CLASSES = {
	Part = { "BasePart", "PVInstance" }, Model = { "PVInstance" }, TextLabel = { "GuiObject" }, Frame = { "GuiObject" }, ImageLabel = { "GuiObject" },
}
local M, meta = {}, {}
local function cree(class, name, parent, props, attrs)
	local o = setmetatable({ ClassName = class, _p = props or {}, _a = attrs or {}, _c = {}, _s = {} }, meta)
	o._p.Name = name
	if (class == "Part" or class == "Attachment") and o._p.CFrame == nil then o._p.CFrame = cf(vec()) end
	if class == "BillboardGui" then
		if o._p.Enabled == nil then o._p.Enabled = true end
		o._p.StudsOffset = o._p.StudsOffset or vec()
	end
	if parent then o.Parent = parent end
	return o
end
local function signalDe(o, cle) o._s[cle] = o._s[cle] or signal() return o._s[cle] end
meta.__index = function(o, k)
	if M[k] then return M[k] end
	local p = rawget(o, "_p")
	if k == "WorldCFrame" then return p.Parent.CFrame * p.CFrame end
	if k == "WorldPosition" then return (p.Parent.CFrame * p.CFrame).Position end
	if k == "Position" and p.CFrame then return p.CFrame.Position end
	if k == "DescendantAdded" or k == "DescendantRemoving" then return signalDe(o, k) end
	if p[k] ~= nil then return p[k] end
	for _, enfant in o._c do if enfant._p.Name == k then return enfant end end
	return nil
end
meta.__newindex = function(o, k, v)
	if k == "Parent" then
		local avant = o._p.Parent
		if avant then table.remove(avant._c, table.find(avant._c, o)) end
		o._p.Parent = v
		if v then
			table.insert(v._c, o)
			local haut = v
			while haut do
				if haut._s.DescendantAdded then haut._s.DescendantAdded:Fire(o) end
				haut = haut._p.Parent
			end
		end
		return
	end
	if k == "WorldCFrame" then k, v = "CFrame", o._p.Parent.CFrame:Inverse() * v end
	o._p[k] = v
	if o._s["." .. k] then o._s["." .. k]:Fire() end
end
function M.IsA(o, c) return o.ClassName == c or (CLASSES[o.ClassName] ~= nil and table.find(CLASSES[o.ClassName], c) ~= nil) end
function M.GetChildren(o) return table.clone(o._c) end
function M.GetDescendants(o)
	local out = {}
	for _, e in o._c do
		table.insert(out, e)
		for _, d in e:GetDescendants() do table.insert(out, d) end
	end
	return out
end
function M.FindFirstChild(o, n, profond)
	for _, e in if profond then o:GetDescendants() else o._c do if e._p.Name == n then return e end end
	return nil
end
function M.WaitForChild(o, n) return o:FindFirstChild(n) or error("absent du banc : " .. n) end
function M.FindFirstChildWhichIsA(o, c, profond)
	for _, e in if profond then o:GetDescendants() else o._c do if e:IsA(c) then return e end end
	return nil
end
M.FindFirstChildOfClass = function(o, c) for _, e in o._c do if e.ClassName == c then return e end end return nil end
function M.IsDescendantOf(o, autre)
	local n = o._p.Parent
	while n do if n == autre then return true end n = n._p.Parent end
	return false
end
function M.GetAttribute(o, k) return o._a[k] end
function M.SetAttribute(o, k, v) o._a[k] = v if o._s["@" .. k] then o._s["@" .. k]:Fire() end end
function M.GetAttributeChangedSignal(o, k) return signalDe(o, "@" .. k) end
function M.GetPropertyChangedSignal(o, k) return signalDe(o, "." .. k) end
function M.Clone(o)
	local copie = cree(o.ClassName, o._p.Name, nil, table.clone(o._p), table.clone(o._a))
	copie._p.Parent = nil
	for _, e in o._c do e:Clone().Parent = copie end
	return copie
end
function M.Destroy(o) o.Parent = nil end
function M.GetPivot(o) return if o.ClassName == "Part" then o._p.CFrame * (o._p.PivotOffset or cf(vec())) else o._p.Pivot end
function M.GetScale() return 1 end
function M.ScaleTo(o, k) o._p.Echelle = k end
-- Boîte des pièces dans les axes du pivot, comme Roblox pour un modèle droit.
function M.GetBoundingBox(o)
	local bas, haut = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
	for _, d in o:GetDescendants() do
		if d:IsA("BasePart") then
			for _, sx in { -0.5, 0.5 } do for _, sy in { -0.5, 0.5 } do for _, sz in { -0.5, 0.5 } do
				local p = o._p.Pivot:PointToObjectSpace(d.CFrame * vec(d.Size.X * sx, d.Size.Y * sy, d.Size.Z * sz))
				bas = vec(math.min(bas.X, p.X), math.min(bas.Y, p.Y), math.min(bas.Z, p.Z))
				haut = vec(math.max(haut.X, p.X), math.max(haut.Y, p.Y), math.max(haut.Z, p.Z))
			end end end
		end
	end
	return o._p.Pivot * CFrame.new((bas + haut) / 2), haut - bas
end

-- Monde ---------------------------------------------------------------------------------------
local horloge, attente = 0, {}
local tache = {}
function tache.wait(s) table.insert(attente, { quand = horloge + (s or 0), fil = coroutine.running() }) coroutine.yield() end
function tache.spawn(fn, ...) local ok, err = coroutine.resume(coroutine.create(fn), ...) if not ok then verifie(false, "aucune erreur de script", err) end end
local battement = signal()
local tags, arrive, part = {}, {}, {}
local function de(map, tag) map[tag] = map[tag] or signal() return map[tag] end
local function pose(o, tag) tags[tag] = tags[tag] or {} table.insert(tags[tag], o) de(arrive, tag):Fire(o) end
local function retire(o, tag) table.remove(tags[tag], table.find(tags[tag], o)) de(part, tag):Fire(o) end
local Workspace = cree("Workspace", "Workspace")
Workspace._p.CurrentCamera = { CFrame = cf(vec(10, 5, 20)), ViewportSize = { X = 1920, Y = 1080 }, FieldOfView = 70 }
M.BulkMoveTo = function(_, pieces, cibles) for i, piece in pieces do piece.CFrame = cibles[i] end end
local moi = cree("Player", "Moi")
local RS = cree("ReplicatedStorage", "ReplicatedStorage")
local services = {
	Workspace = Workspace, ReplicatedStorage = RS, Players = { LocalPlayer = moi }, RunService = { Heartbeat = battement },
	CollectionService = {
		GetTagged = function(_, t) return table.clone(tags[t] or {}) end,
		HasTag = function(_, o, t) return table.find(tags[t] or {}, o) ~= nil end,
		GetInstanceAddedSignal = function(_, t) return de(arrive, t) end, GetInstanceRemovedSignal = function(_, t) return de(part, t) end,
	},
}
local charges = {}
local function charge(module)
	if charges[module] == nil then
		local fn = assert(loadstring(SOURCES.actuel[module._p.Chemin] or error("module absent : " .. module._p.Chemin), module._p.Chemin))
		setfenv(fn, setmetatable({
			script = module, require = charge, task = tache, Vector3 = Vector3, CFrame = CFrame, Enum = setmetatable({}, { __index = function() return {} end }),
			game = { GetService = function(_, n) return services[n] or error("service absent : " .. n) end },
			ColorSequence = { new = function(points) return { points = points } end }, ColorSequenceKeypoint = { new = function(t, c) return { t = t, c = c } end },
			Color3 = { fromRGB = couleur, fromHex = couleur, new = couleur },
			typeof = function(v) return if type(v) == "table" and v.couleur then "Color3" else type(v) end,
		}, { __index = _G }))
		charges[module] = fn()
	end
	return charges[module]
end
local Shared = cree("Folder", "Shared", RS)
for dossier, noms in { Config = { "Coveted", "DisplayHalo", "ItemLabelScale", "Settings", "Music", "DeepFreeze", "DisplayMotion", "ItemIdle" }, Contract = { "Attributes" } } do
	local f = cree("Folder", dossier, Shared)
	for _, nom in noms do cree("ModuleScript", nom, f, { Chemin = `shared/{dossier}/{nom}.luau` }) end
end
-- Contract/Models charge tout le catalogue : seuls ses deux préfixes de pièces mobiles servent ici.
charges[cree("ModuleScript", "Models", Shared.Contract)] = { Item = { SpinPrefix = "Spin_", WavePrefix = "Wave_" } }
local function controleur(nom) return charge(cree("ModuleScript", nom, nil, { Chemin = `client/Controllers/{nom}.luau` })) end
local function avance(s, chaque)
	local fin = horloge + s
	while horloge < fin - 1e-9 do
		horloge += 1 / 60
		battement:Fire(1 / 60)
		for i = #attente, 1, -1 do
			local a = attente[i]
			if a.quand <= horloge then
				table.remove(attente, i)
				local ok, err = coroutine.resume(a.fil)
				if not ok then verifie(false, "aucune erreur de script", err) end
			end
		end
		if chaque then chaque() end
	end
end
local function camera(x, y, z) Workspace._p.CurrentCamera.CFrame = cf(vec(x, y, z)) end

-- Ce que Clément pose --------------------------------------------------------------------------
local Assets = cree("Folder", "Assets", RS)
local UI = cree("Folder", "UI", Assets)
cree("BillboardGui", "BB_Item", UI, { Size = { Y = { Scale = 3, Offset = 0 } } })
cree("BillboardGui", "BB_Carry", UI, { Size = { Y = { Scale = 2, Offset = 0 } } })
local FX = cree("Folder", "FX", Assets)
local function poseModeles()
	for palier = 1, 3 do
		local modele = cree("Model", "FX_Coveted_" .. palier, FX, { Pivot = cf(vec()) }, {
			TexteHaut = couleur("haut" .. palier), TexteMilieu = couleur("milieu" .. palier), TexteBas = couleur("bas" .. palier),
			TexteContour = couleur("contour" .. palier), Grandeur = 1 + palier / 10,
		})
		local root = cree("Part", "Root", modele, { Size = vec(1, 1, 1) })
		cree("Attachment", "Feu" .. palier, root, { CFrame = cf(vec(9, 9, 9)) }, { SurEtiquette = true, Hauteur = 2 })
		cree("Attachment", "Gauche", root, { CFrame = cf(vec(0, 0, 0)) }, { CoteObjet = -0.5, HauteurObjet = 0.25 })
		cree("Attachment", "Droite", root, { CFrame = cf(vec(0, 0, 0)) }, { CoteObjet = 0.5, HauteurObjet = 0.75 })
		cree("Attachment", "Libre", root, { CFrame = cf(vec(1, 2, 3)) })
	end
end
-- Objet de 2 × 4 × 6 studs (largeur, hauteur, profondeur), bas à `y`, tourné d'un quart de tour, sa pièce couchée comme un
-- mesh importé ; étiquette accrochée à 0,8 stud au-dessus de son haut.
local function objet(nom, x, y, count, tier, label, options)
	local o = options or {}
	local pivot = cf(vec(x, y, 0)) * axe(0, math.pi / 2, 0)
	local m = cree("Model", nom, Workspace, { Pivot = pivot }, { StolenCount = count, StolenTier = tier, DisplaySlot = 1 })
	local corps = cree("Part", o.piece or "Corps", m, { Size = vec(2, 6, 4), Transparency = 0, CFrame = pivot * CFrame.new(0, 2, 0) * axe(math.pi / 2, 0, 0), PivotOffset = o.pivotPiece })
	m._p.PrimaryPart = corps
	if label then
		local point = cree("Attachment", "BillboardPoint", corps)
		point.WorldCFrame = cf(vec(x, y + 4.8, 0)) * corps.CFrame.Rotation
		local gui = cree("BillboardGui", label, m, { Adornee = point, Size = { Y = { Scale = if label == "BB_Item" then 3 else 2, Offset = 0 } } })
		local convoite = cree("Folder", "Convoite", gui)
		cree("TextLabel", "Mot", convoite, { Text = "STOLEN", Visible = true })
		local texte = cree("TextLabel", "StolenLabel", convoite, { Text = "x99", Visible = true })
		cree("UIScale", "Taille", texte, { Scale = 1 })
		local devant = cree("TextLabel", "StolenFront", texte, { Text = "x99", Visible = true })
		cree("UIGradient", "Degrade", devant, { Color = "dégradé de Clément" })
		cree("UIStroke", "UIStroke", devant, { Color = "contour de Clément" })
	end
	return m, corps, if label then m:FindFirstChild(label) else nil
end
local function feuDe(m) for _, d in m:GetDescendants() do if string.sub(d.Name, 1, 3) == "Feu" then return d end end return nil end
local function nbFeux(liste) local n, noms = 0, "" for i, m in liste do if feuDe(m) then n += 1 noms ..= i end end return n, noms end
local function point(gui) return gui.Adornee.WorldPosition end

-- Scénarios -----------------------------------------------------------------------------------
local idle = controleur("ItemIdleController")
tache.spawn(controleur("CovetedFxController").Start)

-- 1. Modèles pas livrés : texte seul, couleurs de Clément intactes, rien ajouté.
local a, aCorps, aGui = objet("a", 10, 3, 3, 1, "BB_Item")
pose(a, "DisplayItem")
avance(0.5)
local texte = aGui.Convoite.StolenLabel
verifie(texte.Text == "x3" and texte.StolenFront.Text == "x3" and texte.Visible, "texte « x3 » dans StolenLabel et StolenFront", texte.StolenFront.Text)
verifie(#aCorps:GetChildren() == 1 and texte.StolenFront.Degrade.Color == "dégradé de Clément", "modèles absents : aucun feu, couleurs intactes")

-- 2. Modèles livrés ensuite : places du feu et des braises (objet immobile).
poseModeles()
avance(0.5)
local feu = feuDe(a)
verifie(feu ~= nil and pres(feu.WorldPosition, vec(10, 9.8, 0)), "feu 2 studs au-dessus du point de l'étiquette", feu and feu.WorldPosition)
verifie(feu ~= nil and pres(feu.WorldCFrame.UpVector, vec(0, 1, 0)), "feu droit, même sur une pièce couchée", feu and feu.WorldCFrame.UpVector)
verifie(pres(aCorps.Gauche.WorldPosition, vec(10, 4, 1.5)), "braise de gauche : 0,5 stud à côté de l'objet, au quart", aCorps.Gauche.WorldPosition)
verifie(pres(aCorps.Droite.WorldPosition, vec(10, 6, -1.5)), "braise de droite, aux trois quarts", aCorps.Droite.WorldPosition)
verifie(pres(aCorps.Libre.WorldPosition, vec(13, 7, -1)), "sans attribut : place de Clément autour du centre", aCorps.Libre.WorldPosition)
retire(a, "DisplayItem")
verifie(feuDe(a) == nil and #aCorps:GetChildren() == 1 and #signalDe(aGui.Adornee, ".CFrame").liste == 0, "objet parti : feu retiré, plus rien d'écouté")

-- 3. Couleurs du palier, et changement de palier.
local b, bCorps, bGui = objet("b", 10, 3, 4, 1, "BB_Item")
pose(b, "DisplayItem")
local devant = bGui.Convoite.StolenLabel.StolenFront
local function degrade() local t = "" for _, p in devant.Degrade.Color.points do t ..= `{p.t}:{p.c.couleur} ` end return t end
verifie(degrade() == "0:haut1 0.5:milieu1 1:bas1 ", "dégradé du palier 1 : haut, milieu, bas", degrade())
verifie(devant.UIStroke.Color.couleur == "contour1" and bGui.Convoite.StolenLabel.Taille.Scale == 1.1, "contour et grandeur du palier 1")
b:SetAttribute("StolenCount", 10)
b:SetAttribute("StolenTier", 3)
verifie(degrade() == "0:haut3 0.5:milieu3 1:bas3 " and devant.Text == "x10" and devant.UIStroke.Color.couleur == "contour3", "palier 3 : ses couleurs, « x10 »", degrade())
verifie(bCorps:FindFirstChild("Feu3") ~= nil and bCorps:FindFirstChild("Feu1") == nil, "palier 3 : son feu, l'ancien retiré")

-- 4. Étiquette agrandie (objet lourd), éteinte, effets coupés.
bGui.Size = { Y = { Scale = 6, Offset = 0 } }
avance(0.5)
verifie(pres(feuDe(b).WorldPosition - point(bGui), vec(0, 4, 0)), "étiquette deux fois plus grande : feu deux fois plus haut", feuDe(b).WorldPosition - point(bGui))
bGui.Enabled = false
avance(0.5)
verifie(feuDe(b) == nil, "étiquette éteinte : pas de feu")
bGui.Enabled = true
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, false)
avance(0.5)
verifie(feuDe(b) == nil and #bCorps:GetChildren() == 1 and devant.Parent.Visible and devant.Text == "x10", "VISUAL EFFECTS sur OFF : pas de feu, texte gardé")
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, true)
avance(0.5)
verifie(feuDe(b) ~= nil, "VISUAL EFFECTS rallumé : feu revenu")
retire(b, "DisplayItem")

-- 5. Sous 3 vols : tout le dossier caché, « STOLEN » compris.
local c, _, cGui = objet("c", 10, 3, 2, 0, "BB_Item")
pose(c, "DisplayItem")
verifie(not cGui.Convoite.StolenLabel.Visible and not cGui.Convoite.Mot.Visible and feuDe(c) == nil, "2 vols : dossier Convoite caché, pas de feu")
c:SetAttribute("StolenCount", 3)
c:SetAttribute("StolenTier", 1)
verifie(cGui.Convoite.StolenLabel.Visible and cGui.Convoite.Mot.Visible and feuDe(c) ~= nil, "3e vol : dossier montré, feu posé")
retire(c, "DisplayItem")

-- 6. Objet porté (point fixe sur une pièce qui penche), puis exposé chez le voleur.
local d, dCorps, dGui = objet("d", 10, 3, 5, 2, "BB_Carry")
pose(d, "CarriedItem")
verifie(pres(feuDe(d).WorldPosition, vec(10, 9.8, 0)) and dGui.Convoite.StolenLabel.Text == "x5", "porté : feu à l'étiquette, « x5 »")
dCorps.CFrame = cf(vec(4, 6, 2)) * axe(0.6, 0.3, -0.4) * dCorps.CFrame.Rotation
avance(0.5)
verifie(pres(feuDe(d).WorldPosition - point(dGui), vec(0, 2, 0)) and pres(feuDe(d).WorldCFrame.UpVector, vec(0, 1, 0)), "porté et penché : feu droit au-dessus de l'étiquette", feuDe(d).WorldPosition - point(dGui))
retire(d, "CarriedItem")
d.Parent = nil
local e, _, eGui = objet("e", 10, 3, 6, 2, "BB_Item")
pose(e, "DisplayItem")
verifie(feuDe(d) == nil and feuDe(e) ~= nil and eGui.Convoite.StolenLabel.StolenFront.Text == "x6", "porté puis exposé : feu passé sur l'objet exposé, « x6 »")
retire(e, "DisplayItem")
e.Parent = nil

-- 7. Sans étiquette : pas de feu en l'air ; le reste de l'effet comme avant.
local f, fCorps = objet("f", 10, 3, 3, 1, nil)
pose(f, "DisplayItem")
verifie(feuDe(f) == nil and fCorps:FindFirstChild("Libre") ~= nil, "sans étiquette : pas de feu, effet autour de l'objet gardé")
retire(f, "DisplayItem")
f.Parent = nil

-- 8. Au plus 4 feux, les plus proches ; la caméra se déplace.
local rangee = {}
for i = 1, 7 do
	rangee[i] = (objet("r" .. i, i * 5, 3, 3, 1, "BB_Item"))
	pose(rangee[i], "DisplayItem")
end
camera(0, 5, 0)
avance(0.5)
local n, noms = nbFeux(rangee)
verifie(n == 4 and noms == "1234", "7 objets : 4 feux, les plus proches", noms)
local montres = 0
for _, m in rangee do if m.BB_Item.Convoite.StolenLabel.Visible then montres += 1 end end
verifie(montres == 7, "les 3 autres gardent leur texte", montres)
camera(40, 5, 0)
avance(0.5)
n, noms = nbFeux(rangee)
verifie(n == 4 and noms == "4567", "caméra à l'autre bout : les 4 feux changent", noms)
camera(24.8, 5, 0) -- 3e objet (feu éteint) à 9,8 studs, 7e (allumé) à 10,2 : moins d'1 stud d'écart
avance(0.5)
n, noms = nbFeux(rangee)
verifie(n == 4 and noms == "4567", "deux objets presque aussi proches : pas de va-et-vient", noms)
camera(15, 5, 0)
avance(0.5)
n, noms = nbFeux(rangee)
verifie(n == 4, "au milieu : toujours 4 feux", noms)
retire(rangee[3], "DisplayItem")
avance(0.5)
n, noms = nbFeux(rangee)
verifie(n == 4 and noms == "1245", "un objet pris : sa place va au suivant", noms)
camera(200, 5, 0)
avance(0.5)
verifie(nbFeux(rangee) == 0, "caméra à plus de 55 studs : aucun feu")
for i, m in rangee do if i ~= 3 then retire(m, "DisplayItem") end m.Parent = nil end

-- 9. Flottement réel (ItemIdleController) : l'objet monte et descend, sa pièce porteuse tourne sur un axe décalé.
camera(10, 5, 20)
idle.Start()
for _, cas in { { "flottement", {} }, { "pièce qui tourne", { piece = "Spin_Anneau", pivotPiece = cf(vec(3, 0, 0)) * axe(0.5, 0, 0) } } } do
	local g, _, gGui = objet("g", 10, 3, 3, 1, "BB_Item", cas[2])
	pose(g, "DisplayItem")
	local suivi = feuDe(g)
	local bas, haut, ecart, droit, decale = math.huge, -math.huge, 0, 0, 0
	local function mesure()
		local p = point(gGui)
		bas, haut = math.min(bas, p.Y), math.max(haut, p.Y)
		ecart = math.max(ecart, (suivi.WorldPosition - p - vec(0, 2, 0)).Magnitude)
		droit = math.max(droit, (suivi.WorldCFrame.UpVector - vec(0, 1, 0)).Magnitude)
		decale = math.max(decale, math.abs(p.X - 10) + math.abs(p.Z))
	end
	avance(3, mesure)
	-- Point à 7,8 au repos ; Config/DisplayMotion : 0,6 stud plus haut, ±0,3 (période 2,6 s).
	verifie(math.abs(bas - 8.1) < 0.01 and math.abs(haut - 8.7) < 0.01 and decale < 1e-6, `{cas[1]} : l'étiquette monte et descend`, `{bas} à {haut}, décalage {decale}`)
	verifie(ecart < 1e-6 and droit < 1e-6, `{cas[1]} : le feu reste 2 studs au-dessus, droit, à chaque image`, `{ecart} ; {droit}`)
	verifie(idle.Hop(g), `{cas[1]} : encaissement`)
	haut = 0
	avance(0.7, mesure)
	verifie(haut > 9 and ecart < 1e-6 and droit < 1e-6, `{cas[1]} : tour et sauts, le feu suit`, `{haut} ; {ecart} ; {droit}`)
	retire(g, "DisplayItem")
	verifie(feuDe(g) == nil, `{cas[1]} : objet retiré, feu retiré`)
	g.Parent = nil
end
verifie(FX.FX_Coveted_1.Root:FindFirstChild("Feu1") ~= nil and pres(FX.FX_Coveted_1.Root.Feu1.Position, vec(9, 9, 9)), "modèle de Clément intact")
print(`{total} vérification(s), {echecs} échec(s)`)
