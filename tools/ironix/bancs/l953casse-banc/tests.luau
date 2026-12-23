--!nocheck
-- Banc l953casse, fonctionnement (L-953, casse F27) : vrais StoreSmashService, StoreSmashController, Shared/StoreSmash
-- (Volume, Contacts, Frame), Net et modules de rendu de Clément (Controllers/StoreSmash) sur le faux Roblox d'a53 (horloge
-- simulée). Faux CarryService (écoutes pilotées) et faux StoreHeistService (table vide : l'accroche y est posée).
-- Passe « on » : copie de src, StoreSmash = true. Passe « off » : src tel quel (StoreSmash et StoreSmashDev à false).
-- Attentes en littéraux (échelles ×2, ×106,667, 5 s, repères de la courbe 3,15 / 4,57 / 6,06 / 7,20 / 9,98).
-- Passe « film » (L-953 suite, Cantin 17/12 tard) : copie de src, StoreSmash = true et UnboxV29 = true ; la casse suit la
-- chronologie du vrai Rendu.luau de Clément (paliers de Branchement.md : 3,66 / 4,96 / 7,12 / 8,85 / 10,47 / 12,65 s, fin
-- 14,40 s ; premier objet de sa zone : révélation 0,38 s) au lieu de la courbe F27. Passe « on » : film coupé, courbe F27.

---------------------------------------------------------------- compléments du faux Roblox
do
	local mt = getmetatable(Vector3.zero)
	local old = mt.__index
	local extra = {
		Abs = function(a) return Vector3.new(math.abs(a.X), math.abs(a.Y), math.abs(a.Z)) end,
		Max = function(a, b) return Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z)) end,
		Min = function(a, b) return Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z)) end,
	}
	mt.__index = function(v, k)
		return extra[k] or old(v, k)
	end
	local cmt = getmetatable(CFrame.new(0, 0, 0))
	local oldC = cmt.__index
	cmt.__index = function(c, k)
		if k == "ToAxisAngle" then
			return function(self)
				local x, y, z = self.XVector, self.YVector, self.ZVector
				local trace = x.X + y.Y + z.Z
				local angle = math.acos(math.clamp((trace - 1) / 2, -1, 1))
				if angle < 1e-9 then
					return Vector3.new(1, 0, 0), 0
				end
				local axis = Vector3.new(y.Z - z.Y, z.X - x.Z, x.Y - y.X)
				if axis.Magnitude < 1e-9 then
					return Vector3.new(0, 1, 0), angle -- demi-tour : axe vertical (seul cas du banc)
				end
				return axis.Unit, angle
			end
		end
		return oldC(c, k)
	end
	local colorMT = getmetatable(Color3.new(0, 0, 0))
	local oldColor = colorMT.__index
	colorMT.__index = function(c, k)
		if k == "ToHex" then
			return function(self)
				return string.format("%02x%02x%02x", math.floor(self.R * 255 + 0.5), math.floor(self.G * 255 + 0.5), math.floor(self.B * 255 + 0.5))
			end
		end
		if type(oldColor) == "function" then return oldColor(c, k) end
		return if oldColor then oldColor[k] else nil
	end
end
NumberSequenceKeypoint = NumberSequenceKeypoint or { new = function(t, v, e) return { Time = t, Value = v, Envelope = e } end }
EMITTED = 0
Methods.Emit = function(_, n) EMITTED += n end
Methods.Play = function(self) self.IsPlaying = true end
Methods.RemoveTag = function() end
Methods.GetScale = function(self) return rawget(self, "_scale") or 1 end
Methods.ScaleTo = function(self, s) rawset(self, "_scale", s) end
-- Raccords F27-R2 et F27-Z4 (Contacts, Decor, PanneauxZ4).
CFrame.fromMatrix = CFrame.fromMatrix or function(pos, x, y, z)
	z = z or x:Cross(y)
	return setmetatable({ p = pos, r = { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z } }, getmetatable(CFrame.identity))
end
Methods.FindFirstAncestor = function(self, name)
	local p = self.Parent
	while p ~= nil do
		if p.Name == name then return p end
		p = p.Parent
	end
	return nil
end

---------------------------------------------------------------- raccord Z4 : données SurfacesZ4 du banc
-- run.sh retire les vraies données (générées, hors dépôt) de chaque copie ; le banc pose les siennes, au format de PreparerZ4
-- (« <I4I4 » clé et nombre de faces, puis 3 sommets « <I2I2I2 » par face, en fraction de la pièce), sans zstd ni base64 :
-- le faux EncodingService les rend telles quelles. Maillage 9001 : panneau de 20 × 10 × 1, face avant (z = +0,5 local),
-- deux cellules de deux triangles : gauche (x de −10 à 0), droite (x de 0 à 10). Le maillage 9002 n'a pas de données.
Z4_DATA = nil
do
	local function q(v, size) return math.clamp(math.round((v / size + 0.5) * 65535), 0, 65535) end
	local function vtx(x, y, z) return string.pack("<I2I2I2", q(x, 20), q(y, 10), q(z, 1)) end
	local function cell(key, x0, x1)
		return string.pack("<I4I4", key, 2) .. vtx(x0, -5, 0.5) .. vtx(x1, -5, 0.5) .. vtx(x1, 5, 0.5) .. vtx(x0, -5, 0.5) .. vtx(x1, 5, 0.5) .. vtx(x0, 5, 0.5)
	end
	Z4_DATA = cell(1, -10, 0) .. cell(2, 0, 10)
	SOURCES["shared/StoreSmash/SurfacesZ4.luau"] = "return { [\"9001\"] = " .. string.format("%q", Z4_DATA) .. " }"
end

---------------------------------------------------------------- arbre du jeu
local sharedRoot = folder(ReplicatedStorage, "Shared")
local dirs = { [""] = sharedRoot }
local function dirFor(path)
	if dirs[path] then return dirs[path] end
	local parentPath, name = string.match(path, "^(.-)/?([^/]+)$")
	local f = folder(dirFor(parentPath), name)
	dirs[path] = f
	return f
end
for key in SOURCES do
	local rest = string.match(key, "^shared/(.+)%.luau$")
	if rest then
		local dir, name = string.match(rest, "^(.-)/?([^/]+)$")
		moduleScript(dirFor(dir), name, key)
	end
end
local function shared(path, side)
	local current = sharedRoot
	for segment in string.gmatch(path, "[^/]+") do current = current:FindFirstChild(segment) end
	return requireModule(current, side)
end
-- Faux CarryService et StoreHeistService (le service de casse ne lit qu'eux).
CARRY = { started = {}, ended = {}, carrying = {} }
SOURCES["banc/CarryService"] = [[
local C = {}
function C.OnCarryStarted(fn) table.insert(CARRY.started, fn) return function() end end
function C.OnCarryEnded(fn) table.insert(CARRY.ended, fn) return function() end end
function C.IsCarrying(player) return CARRY.carrying[player] == true end
return C]]
SOURCES["banc/StoreHeistService"] = "return {}"
local services = folder(folder(ServerScriptService, "Server"), "Services")
moduleScript(services, "CarryService", "banc/CarryService")
local heistModule = moduleScript(services, "StoreHeistService", "banc/StoreHeistService")
local smashModule = moduleScript(services, "StoreSmashService", "server/Services/StoreSmashService.luau")
local controllers = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
local controllerModule = moduleScript(controllers, "StoreSmashController", "client/Controllers/StoreSmashController.luau")
local renderFolder = folder(controllers, "StoreSmash")
for _, name in { "Navire", "Fragments", "Decoupe", "Nuage", "Ouvriers", "Son", "Cadence", "FacadeZ4", "SurfaceZ4", "Volume", "Contacts" } do
	moduleScript(renderFolder, name, `client/Controllers/StoreSmash/{name}.luau`)
end
-- Le film V29 de Clément, là où Script Sync le pose (lu par Shared/StoreSmash/Film sur le serveur et le client).
moduleScript(folder(folder(controllers, "ShelfOpen"), "V29"), "Rendu", "client/Controllers/ShelfOpen/V29/Rendu.luau")
SOURCES["banc/probe"] = "return game"
local probe = moduleScript(folder(ReplicatedStorage, "Banc"), "Probe", "banc/probe")
local opener = make("Player", { Name = "Ouvreur", UserId = 1 }, Players)
for _, side in { "server", "client" } do
	local g = requireModule(probe, side)
	g.ReplicatedStorage = ReplicatedStorage
	do -- raccord Z4 : EncodingService de PanneauxZ4 (données du banc non compressées)
		local encoding = { Base64Decode = function(_, b) return b end, DecompressBuffer = function(_, b) return b end }
		local before = g.GetService
		g.GetService = function(self, name)
			if name == "EncodingService" then return encoding end
			return before(self, name)
		end
	end
	if side == "client" then
		local playersService = setmetatable({ LocalPlayer = opener }, { __index = Players })
		local old = g.GetService
		g.GetService = function(self, name)
			if name == "Players" then return playersService end
			return old(self, name)
		end
	end
end
local camera = make("Camera", { Name = "Camera", CFrame = CFrame.new(0, 10, 60) }, Workspace)
Workspace.CurrentCamera = camera

-- Objets : un cube de 4 studs par objet du catalogue (facteur de rareté ×1 : médiane = son côté).
local Items = shared("Config/Items", "server")
local itemsFolder = folder(folder(ReplicatedStorage, "Assets"), "Items")
local ITEM = nil
for _, item in Items.List do
	if item.Rarity == "Common" and ITEM == nil and item.TutorialOnly ~= true then ITEM = item end
end
local itemModel = make("Model", { Name = ITEM.Asset }, itemsFolder)
itemModel.PrimaryPart = make("Part", { Name = "Corps", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 2, 0) }, itemModel)
-- Passe film : le même cube pour chaque objet de la zone (l'Index du film a besoin des modèles) ; un objet d'une autre
-- zone reste sans modèle (hors du film).
local OUTSIDE = nil
for _, item in Items.List do
	if item.Zone ~= ITEM.Zone and OUTSIDE == nil and item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly then OUTSIDE = item end
	if SMASH_PASS == "film" and item.Zone == ITEM.Zone and itemsFolder:FindFirstChild(item.Asset) == nil then
		local m = make("Model", { Name = item.Asset }, itemsFolder)
		m.PrimaryPart = make("Part", { Name = "Corps", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 2, 0) }, m)
	end
end

-- Magasin du banc : Bounds 40 × 20 × 40 autour de l'origine, vitrine côté +Z (la rue), enseigne, murs, étagère, pilier,
-- décor hors du modèle (tag et attribut), et un autre magasin plus loin (jamais touché).
local ORIGINAL = {} -- pièce → transparence d'origine
local function part(parent, name, size, pos, props)
	local p = make("Part", { Name = name, Size = size, CFrame = CFrame.new(pos), Anchored = true, Archivable = true, Material = "Enum.Material.Plastic" }, parent)
	for k, v in props or {} do p[k] = v end
	ORIGINAL[p] = p.Transparency
	return p
end
local function buildShop(name, at, tagged)
	local shop = make("Model", { Name = name }, folder(Workspace, "Map_" .. name))
	part(shop, "Bounds", Vector3.new(40, 20, 40), at + Vector3.new(0, 10, 0), { Transparency = 1, CanCollide = false })
	part(shop, "Window", Vector3.new(20, 8, 1), at + Vector3.new(0, 5, 20), { Transparency = 0.5, Material = "Enum.Material.Glass" })
	local fractured = make("Model", { Name = "WindowFractured" }, shop)
	for i = 1, 4 do part(fractured, "Shard_0" .. i, Vector3.new(2, 2, 0.2), at + Vector3.new(i * 2 - 5, 5, 20), { Transparency = 1 }) end
	part(shop, "SignPart", Vector3.new(6, 3, 1), at + Vector3.new(0, 14, 20.5))
	part(shop, "MurGauche", Vector3.new(1, 20, 40), at + Vector3.new(-19.5, 10, 0))
	part(shop, "MurDroit", Vector3.new(1, 20, 40), at + Vector3.new(19.5, 10, 0))
	part(shop, "MurFond", Vector3.new(40, 20, 1), at + Vector3.new(0, 10, -19.5))
	part(shop, "Etagere_1", Vector3.new(2, 4, 2), at + Vector3.new(-12, 2, -12))
	part(shop, "Pilier", Vector3.new(1, 12, 1), at + Vector3.new(0, 6, 10))
	part(shop, "Floor", Vector3.new(40, 1, 40), at + Vector3.new(0, -0.5, 0))
	part(shop, "Shutter", Vector3.new(20, 8, 0.5), at + Vector3.new(0, 16, 19))
	local decor = part(shop.Parent, "Coque_" .. name, Vector3.new(8, 2, 2), at + Vector3.new(0, 19, 23))
	if tagged then
		addTag(decor, "StoreSmashDecor")
		decor:SetAttribute("StoreId", name)
	end
	addTag(shop, "NPCStore")
	return shop, decor
end
local shop, decor = buildShop("STORE_Z1_Banc", Vector3.new(0, 0, 0), true)
local other, otherDecor = buildShop("STORE_Z1_Autre", Vector3.new(300, 0, 0), true)
local SHOP_PARTS = 0
for p in ORIGINAL do
	if p:IsDescendantOf(shop) or p == decor then SHOP_PARTS += 1 end
end

-- Personnage de l'ouvreur.
local function character(player, pos)
	local model = make("Model", { Name = player.Name }, Workspace)
	local root = make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(pos) }, model)
	make("Part", { Name = "Head", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0)) }, model)
	make("Humanoid", { Name = "Humanoid" }, model)
	model.PrimaryPart = root
	player.Character = model
	return model, root
end
local char, root = character(opener, Vector3.new(5, 3, 0))
local function carryVisual(side)
	local visual = make("Model", { Name = "CarryVisual" }, char)
	visual.PrimaryPart = make("Part", { Name = "Corps", Size = Vector3.new(side, side, side), CFrame = root.CFrame + Vector3.new(0, 2 + side / 2, 0) }, visual)
	return visual
end
local function moveTo(pos)
	local delta = pos - root.CFrame.Position
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then p.CFrame = p.CFrame + delta end
	end
end
local function sent(name, to)
	return remotes(name, function(e) return e.to == to end)
end

---------------------------------------------------------------- Volume : courbe et échelle (attentes en littéraux)
section("Volume : poids non tabulés, mutations, pose réelle")
local Volume = shared("StoreSmash/Volume", "server")
local frame = shared("StoreSmash/Frame", "server").Of(shop)
check(frame ~= nil and near(frame.Position.X, 0) and near(frame.Position.Y, 0) and near(frame.Position.Z, 20), "repère de la façade : au sol, au milieu de la vitrine (0, 0, 20)")
check(frame ~= nil and near(frame.ZVector.Z, 1) and near(frame.YVector.Y, 1), "repère : +Z vers la rue, Y vers le haut")
shop:SetAttribute("SmashFrame", CFrame.new(1, 2, 3))
check(shared("StoreSmash/Frame", "server").Of(shop).Position.X == 1, "repère : l'attribut SmashFrame du magasin l'emporte")
shop:SetAttribute("SmashFrame", nil)
local anchor = CFrame.new(5, 0, 0)
local function shapeOf(kg, mutation)
	return Volume(ITEM.Id, kg, frame, mutation and mutation.Effect, { Anchor = anchor, Mutation = mutation })
end
for _, row in { { 10, 3.15 }, { 100, 4.57 }, { 500, 6.06 }, { 1000, 7.20 }, { 10000, 9.98 } } do
	check(near(shapeOf(row[1]).mark, row[2], 1e-9), `repère du film à {row[1]} kg = {row[2]} s (table de Clément)`)
end
check(near(shapeOf(50).mark, 4.06, 0.02), `repère à 50 kg ≈ 4,06 s (table de Clément), lu {shapeOf(50).mark}`)
local m237, m1600 = shapeOf(237).mark, shapeOf(1600).mark
check(m237 > 4.90 and m237 < 6.06, `237 kg (non tabulé) : repère entre 100 kg (4,90) et 500 kg (6,06), lu {m237}`)
check(m1600 > 7.46 and m1600 < 8.39, `1 600 kg (non tabulé) : repère entre 1 000 kg (7,46) et 5 000 kg (8,39), lu {m1600}`)
check(shapeOf(60).mark > shapeOf(50).mark and shapeOf(238).mark > m237, "repère croissant avec le poids")
check(near(shapeOf(25000).mark, 9.98, 1e-9) and near(shapeOf(0.4).mark, 2.38, 1e-9), "au-delà de 10 000 kg : 9,98 s ; sous 1 kg : 2,38 s")
check(shapeOf(10).variant == "snap" and shapeOf(237).variant == "lock" and shapeOf(2500).variant == "rupture", "variantes : snap (10 kg commun), lock (237 kg), rupture (2 500 kg)")
check(shapeOf(10, { Effect = "Gold" }).variant == "lock", "mutation d'effet : variante lock même à 10 kg")
check(near(shapeOf(10).length, 2.59, 1e-6) and near(shapeOf(10000).length, 11.54, 1e-6) and near(shapeOf(25000).length, 11.54, 1e-6), "durées : 2,59 s à 10 kg, 11,54 s à 10 000 kg et au-delà")
-- Échelle finale = celle du portage (courbe de Config/Weight : gros objets 1,5 fois plus petits, Cantin 21/12, ec4c1021 : 10 kg ×2,
-- 100 kg ×4,2, 500 kg ×8, 1 000 kg ×13,333, 2 500 kg ×26,667, 5 000 kg ×53,333, 10 000 kg ×106,667 ; droite en log-log entre deux
-- points) : 237 kg ×5,9331 ; 1 600 kg ×19,026 (avant : ×7,9953, ×28,539, plafond ×160).
local function finalOf(kg, mutation)
	local s = shapeOf(kg, mutation)
	local cf, size, k = s.pose(s.length + 1)
	return k, size, cf
end
local k10, size10, cf10 = finalOf(10)
check(near(k10, 2, 1e-6) and near(size10.X, 8, 1e-6), `10 kg : ×2, cube de 8 studs (lu ×{k10})`)
check(near(cf10.Position.X, 5) and near(cf10.Position.Y, 4, 1e-6) and near(cf10.Position.Z, 0), "pose réelle : posé au pied donné (5, 0, 0), centre à mi-hauteur")
check(near((finalOf(237)), 5.9331, 1e-3), `237 kg : ×5,9331 (lu ×{(finalOf(237))})`)
check(near((finalOf(1600)), 19.026, 1e-2), `1 600 kg : ×19,026 (lu ×{(finalOf(1600))})`)
check(near((finalOf(10000)), 106.66667, 1e-4) and near((finalOf(25000)), 106.66667, 1e-4), "10 000 kg et au-delà : ×106,667 (plafond de taille)")
check(near((finalOf(237, { Size = "Huge", Effect = "Gold" })), 5.9331, 1e-3), "237 kg avec mutations (taille et effet) : la même échelle, celle du poids")
do
	local s = shapeOf(237)
	local _, early = s.pose(s.lead * 0.5)
	local _, mid = s.pose(s.lead + (s.mark - 2.38) * 0.6)
	local _, late = s.pose(s.length)
	check(early.X < mid.X and mid.X < late.X and near(late.X, 4 * 5.9331, 0.01), `croissance : {early.X} < {mid.X} < {late.X} studs`)
	local old = Volume(ITEM.Id, 10, frame, nil)
	local cf = old.pose(old.length)
	check(near(cf.Position.Z, 20 - 23.76, 1e-6), "sans pose réelle : la pose du tournage de Clément (23,76 studs derrière la façade)")
end

---------------------------------------------------------------- Contacts : le magasin et son décor, jamais un autre
section("Contacts : magasin par le contrat, décor par tag et attribut")
do
	local Contacts = shared("StoreSmash/Contacts", "server")
	local scan, total, roots = Contacts(shop)
	check(#roots == 2 and roots[2] == decor, `racines : le magasin et son décor tagué (lu {#roots})`)
	check(scan(CFrame.new(0, 300, 0), Vector3.new(4, 4, 4)) == nil, "volume loin de tout : aucun contact")
	local hit = scan(CFrame.new(-12, 2, -12), Vector3.new(3, 3, 3))
	check(hit ~= nil and #hit.hits == 1 and hit.hits[1].Name == "Etagere_1" and not hit.full, "volume sur l'étagère : elle seule")
	check(scan(CFrame.new(-12, 2, -12), Vector3.new(3, 3, 3)) == nil, "une pièce touchée ne l'est qu'une fois")
	check(scan(CFrame.new(0, 5, 20), Vector3.new(6, 6, 0.5)) == nil, "vitre jouable (Window, WindowFractured) : jamais un contact")
	local all = scan(CFrame.new(0, 10, 0), Vector3.new(600, 600, 600))
	local foreign = 0
	for _, p in all.hits do
		if p:IsDescendantOf(other) or p == otherDecor then foreign += 1 end
	end
	check(all.full == true and foreign == 0, `magasin entier : effondrement, aucune pièce d'un autre magasin (lu {foreign})`)
	do -- F27-R2 : forceFull (troisième argument) l'emporte sur le calcul
		local scanF = Contacts(shop)
		check(scanF(CFrame.new(0, 10, 0), Vector3.new(600, 600, 600), false).full == false, "forceFull = false : volume géant rejoué en impact partiel (pas d'effondrement local par arrondi)")
		local scanT = Contacts(shop)
		local forced = scanT(CFrame.new(-12, 2, -12), Vector3.new(3, 3, 3), true)
		check(forced ~= nil and forced.full == true and scanT(CFrame.new(0, 300, 0), Vector3.new(1, 1, 1)) == nil, "forceFull = true : effondrement, puis plus rien")
	end
	otherDecor:SetAttribute("StoreId", "STORE_Z1_Banc")
	local _, _, roots2 = Contacts(shop)
	check(#roots2 == 3, "décor tagué avec l'attribut StoreId de ce magasin : pris, où qu'il soit")
	otherDecor:SetAttribute("StoreId", "STORE_Z1_Autre")
end

---------------------------------------------------------------- zone 6 Grèce v3 (L-1031) : façade en grands maillages, ancienne façade
-- Vraies cotes de la place DEV (23/12), magasin ramené à l'origine : Bounds 67,5 × 14 × 94,5, façade à Z +47,25 (rue côté +Z).
-- v3 : tout est dans STORE_Z6_*/Facade. Avant (PROD) : pièces dans Zone_6/Retouches/Facades et Retouches_03, trouvées par Decor.
section("zone 6 Grèce : façade v3 et façade d'avant, même code")
do
	local Contacts = shared("StoreSmash/Contacts", "server")
	local function z6(zoneName, at)
		local zone = folder(folder(Workspace, zoneName), "Zone_6")
		local s = make("Model", { Name = "STORE_Z6_Sparte" }, zone)
		part(s, "Bounds", Vector3.new(67.5, 14, 94.5), at + Vector3.new(0, 7.5, 0), { Transparency = 1, CanCollide = false })
		part(s, "Window", Vector3.new(46.2, 20.4, 0.5), at + Vector3.new(0, 11, 47.9), { Transparency = 0.3 })
		make("Model", { Name = "WindowFractured" }, s)
		return zone, s, folder(s, "Facade")
	end
	local function mesh(parent, name, size, pos)
		local p = make("MeshPart", { Name = name, Size = size, CFrame = CFrame.new(pos), Anchored = true, Archivable = true, Transparency = 0, Material = "Enum.Material.SmoothPlastic" }, parent)
		ORIGINAL[p] = 0
		return p
	end
	local function has(hit, p)
		return hit ~= nil and table.find(hit.hits, p) ~= nil
	end
	local at = Vector3.new(3000, 0, 0)
	local _, new, facade = z6("Map_Z6v3", at)
	folder(folder(new.Parent, "Retouches"), "Facades") -- dossiers laissés vides par la pose
	folder(folder(new.Parent, "Retouches_03"), "Facade_Sparte")
	local base = mesh(facade, "Z6R_f_026_0", Vector3.new(88, 2.4, 17.8), at + Vector3.new(0, 1.2, 47.9))
	local sill = mesh(facade, "Z6R_f_012_0", Vector3.new(80.8, 2.9, 0.4), at + Vector3.new(0, 2.2, 48))
	local columns = mesh(facade, "Z6R_f_013_0", Vector3.new(81.2, 19.9, 6), at + Vector3.new(0, 13.6, 50.6))
	local statue = mesh(facade, "Z6R_f_022_0", Vector3.new(16.8, 23.7, 27.9), at + Vector3.new(0, 58.3, 46.2))
	local latte = part(new, "Latte_01", Vector3.new(46, 1, 0.4), at + Vector3.new(0, 20.5, 47))
	local scan, _, roots, indexed = Contacts(new)
	check(#roots == 2 and roots[2].Name == "Facade_Sparte", `v3 : racines, le magasin et le dossier Facade_Sparte resté vide (lu {#roots}), aucune erreur`)
	check(indexed[base] and indexed[sill] and indexed[columns] and indexed[statue], "v3 : les quatre maillages de la façade sont dans l'index du magasin")
	-- Objet de 12 studs posé au sol devant le présentoir 2, à 13 studs de la façade.
	local hit = scan(CFrame.new(at + Vector3.new(-8, 6, 38)), Vector3.new(12, 12, 12), false)
	check(not has(hit, base), "v3 : le socle de 88 studs ne disparaît pas en entier parce qu'un objet frôle une marche")
	hit = scan(CFrame.new(at + Vector3.new(0, 14, 48)), Vector3.new(24, 24, 24), false)
	check(has(hit, latte) and not has(hit, columns) and not has(hit, sill) and not has(hit, base), "v3 : objet porté de 24 studs par la vitrine : le rideau casse, les maillages d'un seul tenant restent")
	hit = scan(CFrame.new(at + Vector3.new(0, 55, 46)), Vector3.new(4, 4, 4), false)
	check(has(hit, statue), "v3 : un maillage plus étroit que le magasin (statue, 16,8 studs) casse encore au contact")
	local all = scan(CFrame.new(at + Vector3.new(0, 20, 0)), Vector3.new(70, 40, 100))
	check(all ~= nil and all.full and has(all, base) and has(all, sill) and has(all, columns), "v3 : effondrement, toute la façade part, socle compris")

	local at2 = Vector3.new(4000, 0, 0)
	local zone, old = z6("Map_Z6avant", at2)
	local facades = folder(folder(zone, "Retouches"), "Facades")
	local corbel = part(facades, "Sparte_Console1_2", Vector3.new(2, 2, 2), at2 + Vector3.new(0, 24, 50))
	local plinth = part(facades, "Sparte_Plinthe1", Vector3.new(12, 1.5, 1), at2 + Vector3.new(-28, 1.4, 49))
	local neighbour = part(facades, "Olympus_Cle_D0_H", Vector3.new(2, 2, 2), at2 + Vector3.new(4, 24, 50))
	local column = part(folder(folder(zone, "Retouches_03"), "Facade_Sparte"), "Colonne", Vector3.new(3, 18, 3), at2 + Vector3.new(20, 10, 50))
	local scan2, _, _, indexed2 = Contacts(old)
	check(indexed2[corbel] and indexed2[plinth] and indexed2[column] and not indexed2[neighbour], "façade d'avant (PROD) : pièces de Retouches et de Facade_Sparte trouvées, jamais celles d'Olympus")
	local hit2 = scan2(CFrame.new(at2 + Vector3.new(0, 14, 48)), Vector3.new(24, 24, 24), false)
	check(has(hit2, corbel) and not has(hit2, plinth) and not has(hit2, column), "façade d'avant : le même objet casse la console touchée, elle seule")
end

---------------------------------------------------------------- raccord Z4 (Mammoth Mart, RexCo) : PanneauxZ4 ou repli R2
-- Deux magasins sous un dossier Zone_4 : STORE_Z4_Banc (maillage 9001, données du banc) et STORE_Z4_Trou (maillage 9002,
-- sans données : préparation incomplète). Passe « on » : StoreSmashZ4 = true ; passe « z4off » : StoreSmashZ4 et
-- StoreSmashZ4Dev = false.
local zone4 = folder(Workspace, "Zone_4")
local function z4Shop(name, at, meshId)
	local s = buildShop(name, at, false)
	s.Parent.Parent = zone4
	local maillages = make("Model", { Name = "Maillages" }, s)
	local mesh = make("MeshPart", { Name = "ENV_Z4_Banc_Coque", MeshId = "rbxassetid://" .. meshId, Size = Vector3.new(20, 10, 1), CFrame = CFrame.new(at + Vector3.new(0, 8, -10)), Anchored = true, Archivable = true, Transparency = 0, Material = "Enum.Material.Plastic" }, maillages)
	ORIGINAL[mesh] = 0
	return s, mesh
end
local z4, z4Mesh = z4Shop("STORE_Z4_Banc", Vector3.new(600, 0, 0), 9001)
local z4Hole, z4HoleMesh = z4Shop("STORE_Z4_Trou", Vector3.new(900, 0, 0), 9002)
local Z4_ON = SMASH_PASS ~= "z4off"
section(if Z4_ON then "raccord Z4 : données présentes, contacts des vrais maillages (PanneauxZ4)" else "raccord Z4 coupé : la casse R2")
do
	local Contacts = shared("StoreSmash/Contacts", "server")
	local function count(...) return select("#", ...) end
	local leftAt = z4Mesh.Position + Vector3.new(-5, 0, 0.5) -- face avant, cellule gauche
	local rightAt = z4Mesh.Position + Vector3.new(5, 0, 0.5) -- face avant, cellule droite
	local box = Vector3.new(2, 2, 2)
	if Z4_ON then
		local scan, total, roots, indexed, panels, refresh = Contacts(z4)
		check(count(Contacts(z4)) == 6 and type(refresh) == "function" and panels[z4Mesh] ~= nil and #panels[z4Mesh].cells == 2, "Zone_4 avec données : six retours (PanneauxZ4), le maillage 9001 et ses 2 cellules")
		check(type(total) == "number" and roots[1] == z4 and indexed[z4Mesh] == true, "les quatre premiers retours restent ceux de R2 (le maillage est indexé)")
		local hit = scan(CFrame.new(leftAt), box, false)
		check(hit ~= nil and not hit.full and #hit.panels == 1 and hit.panels[1].panel.part == z4Mesh and hit.panels[1].cell.id == "1", "contact sur la face avant, à gauche : la cellule 1 du maillage, elle seule")
		local onlyMesh = hit ~= nil and #hit.hits == 1 and hit.hits[1] == z4Mesh
		check(onlyMesh, `contact : la pièce touchée est le maillage, une fois (lu {hit and #hit.hits})`)
		check(scan(CFrame.new(leftAt), box, false) == nil, "même endroit une 2e fois : plus rien (cellule retirée)")
		local again = scan(CFrame.new(rightAt), box, false)
		check(again ~= nil and #again.panels == 1 and again.panels[1].panel.part == z4Mesh and again.panels[1].cell.id == "2", "même pièce touchée ailleurs (cellule droite) : un nouvel impact")
		check(scan(CFrame.new(rightAt + Vector3.new(0, 0, 3)), box, false) == nil, "volume devant la face sans la toucher (3 studs) : aucun contact")
		local _, _, _, _, panels2 = Contacts(z4)
		check(panels2[z4Mesh] ~= nil and next(panels2[z4Mesh].removed) == nil, "nouvelle session : toutes les cellules de retour")
		-- Préparation incomplète : maillage sans données dans ce magasin.
		local scanH, _, _, _, panelsH, refreshH = Contacts(z4Hole)
		check(count(Contacts(z4Hole)) == 4 and panelsH == nil and refreshH == nil, "Zone_4, maillage sans données : quatre retours (R2), aucune erreur")
		local hitH = scanH(CFrame.new(z4HoleMesh.Position + Vector3.new(-5, 0, 0.5)), box)
		check(hitH ~= nil and #hitH.hits == 1 and hitH.hits[1] == z4HoleMesh and hitH.panels == nil, "repli R2 : le maillage touché comme une pièce entière")
		check(count(Contacts(shop)) == 4, "magasin hors Zone_4 : quatre retours (R2)")
	else
		local scan, _, _, _, panels, refresh = Contacts(z4)
		check(count(Contacts(z4)) == 4 and panels == nil and refresh == nil, "StoreSmashZ4 coupé, données présentes : quatre retours (R2)")
		local hit = scan(CFrame.new(leftAt), box)
		check(hit ~= nil and #hit.hits == 1 and hit.hits[1] == z4Mesh and hit.panels == nil, "coupé : le maillage touché comme une pièce entière (R2)")
		check(scan(CFrame.new(rightAt), box) == nil, "coupé : une pièce touchée ne l'est qu'une fois (R2)")
		summary("banc l953casse z4off")
		return
	end
end

---------------------------------------------------------------- serveur
local heist = requireModule(heistModule, "server")
local Smash = requireModule(smashModule, "server")
local Net = shared("Net/Net", "server")
local beatsBefore = HEARTBEAT:ConnectionCount()
Smash.Init()
local function begin(id, kg, slot, mutation)
	return heist.Smash.Begin(opener, shop, { Id = id, ItemId = ITEM.Id, Weight = kg, Mutation = mutation, Slot = slot or Vector3.new(5, 3, 0) })
end
local function startCarry(side)
	local visual = carryVisual(side)
	CARRY.carrying[opener] = true
	for _, fn in CARRY.started do fn(opener, { ItemId = ITEM.Id }) end
	return visual
end
local function endCarry(reason)
	CARRY.carrying[opener] = nil
	local visual = char:FindFirstChild("CarryVisual")
	if visual then visual:Destroy() end
	for _, fn in CARRY.ended do fn(opener, { ItemId = ITEM.Id }, "Failed", reason) end
end

if SMASH_PASS == "off" then
	section("interrupteur coupé : rien")
	check(Smash.On() == false, "StoreSmash et StoreSmashDev à false : service coupé")
	check(heist.Smash == nil, "aucune accroche posée dans StoreHeistService")
	check(#CARRY.started == 0 and #CARRY.ended == 0, "aucune écoute du portage")
	check(Smash.Begin(opener, shop, { Id = "R1", ItemId = ITEM.Id, Weight = 10000, Slot = Vector3.new(5, 3, 0) }) == false, "Begin appelé quand même : refusé")
	advance(3)
	check(next(Smash.Sessions()) == nil and HEARTBEAT:ConnectionCount() == beatsBefore, "aucune session, aucune boucle par image")
	local n = 0
	for _, e in REMOTE_LOG do
		if string.find(e.name, "^StoreSmash") then n += 1 end
	end
	check(n == 0, "aucun remote StoreSmash envoyé")
	local controller = requireModule(controllerModule, "client")
	controller.Start()
	Net.Server.StoreSmashStarted:FireAll(opener, "STORE_Z1_Banc", "R1", ITEM.Id, 237, "", Workspace:GetServerTimeNow(), Vector3.new(5, 0, 0), 1)
	advance(1)
	check(HEARTBEAT:ConnectionCount() == beatsBefore and Workspace:FindFirstChild("StoreSmash_R1") == nil, "client coupé : pas abonné (un StoreSmashStarted forcé par le banc ne lance rien), aucune boucle")
	summary("banc l953casse off")
	return
end

local Film = shared("StoreSmash/Film", "server")
if SMASH_PASS == "on" then
	section("film V29 coupé : la courbe F27")
	check(FEATURES_FILE_V29_OFF == true and Film.On() == false and Film.For(ITEM.Id, 10000) == nil, "UnboxV29 et UnboxV29Dev à false : aucune chronologie de film (la suite de cette passe est la courbe F27, comme avant)")
end
if SMASH_PASS == "film" then
	section("film V29 allumé : la casse suit la chronologie du film")
	check(Smash.On() == true and Film.On() == true, "StoreSmash et UnboxV29 allumés dans la copie")
	local pool = Film.Pool(itemsFolder, ITEM)
	check(pool ~= nil and #pool >= 3, `Index de la zone {ITEM.Zone} : {pool and #pool or 0} objets`)
	local FIRST, LAST = Items.ById[pool[1].Id], Items.ById[pool[#pool].Id]
	check(FIRST.Id ~= LAST.Id, "deux objets du film : le premier de la zone (révélation courte) et le plus rare")
	-- Chronologie seule (échelle neutre) : paliers de Branchement.md, grand parcours.
	local line = Film.For(LAST.Id, 10000)(function() return 1 end)
	check(line ~= nil and near(line.reveal, 2.64, 1e-9) and near(line.mark, 12.65, 1e-6) and near(line.duration, 14.40, 1e-9), `10 000 kg : révélation 2,64 s, poids final à 12,65 s, fin 14,40 s (lu {line and line.mark})`)
	for _, row in { { 2.0, 0 }, { 3.66, 10 }, { 4.96, 100 }, { 7.12, 500 }, { 7.60, 500 }, { 8.85, 1000 }, { 10.47, 5000 }, { 12.65, 10000 }, { 14.40, 10000 }, { 99, 10000 } } do
		local kg = line.at(row[1])
		check(near(kg, row[2], 1e-6), `10 000 kg : à {row[1]} s le film montre {row[2]} kg (lu {kg})`)
	end
	check((line.at(9.98)) < 5000 and (line.at(12.0)) < 10000, "10 000 kg : pas encore 5 000 kg à 9,98 s (fin de la courbe F27), pas encore 10 000 kg à 12 s")
	local l500 = Film.For(LAST.Id, 500)(function() return 1 end)
	check(near(l500.reveal, 2.64, 1e-9) and near(l500.mark, 7.12, 1e-6) and near(l500.duration, 8.60, 1e-9), `500 kg : poids final à 7,12 s, fin 8,60 s (lu {l500.mark})`)
	-- Repères qui changent avec V29-QTE (Raccord.md de Clément : moins de 10 kg 4,00 s ; plus de raccourci au premier rang,
	-- révélation toujours à 2,64 s ; poids final du petit objet à révélation + 0,30 s).
	check(RENDU_V29 == "v29" or RENDU_V29 == "qte", `film V29 de la copie : révision connue (lu {RENDU_V29})`)
	local QTE = RENDU_V29 == "qte"
	local W1 = if QTE then { 2.64, 2.94, 4.00 } else { 1.49, 1.79, 2.85 }
	local WF = if QTE then { 2.64, 12.65, 14.40 } else { 0.38, 10.39, 12.14 }
	local l1 = Film.For(LAST.Id, 1.6)(function() return 1 end)
	check(near(l1.reveal, W1[1], 1e-9) and near(l1.mark, W1[2], 1e-6) and near(l1.duration, W1[3], 1e-9), `1,6 kg ({RENDU_V29}) : révélation {W1[1]} s, poids final à {W1[2]} s, fin {W1[3]} s (lu {l1.reveal}, {l1.mark}, {l1.duration})`)
	local first = Film.For(FIRST.Id, 10000)(function() return 1 end)
	check(near(first.reveal, WF[1], 1e-9) and near(first.mark, WF[2], 1e-6) and near(first.duration, WF[3], 1e-9), `premier objet de sa zone, 10 000 kg ({RENDU_V29}) : révélation {WF[1]} s, poids final à {WF[2]} s, fin {WF[3]} s (lu {first.mark})`)
	local clientLine = shared("StoreSmash/Film", "client").For(LAST.Id, 10000)(function() return 1 end)
	check(clientLine ~= nil and near(clientLine.reveal, 2.64, 1e-9) and near(clientLine.mark, 12.65, 1e-6), "client : la même chronologie que le serveur")
	check(Film.For(OUTSIDE.Id, 10000) == nil, "objet sans modèle dans l'Index de sa zone (la v22b chez l'ouvreur) : pas de chronologie, courbe F27")
	check(Film.For("Inconnu", 10000) == nil and Film.For(LAST.Id, 0) == nil and Film.For(LAST.Id, 0 / 0) == nil, "objet inconnu, poids nul ou illisible : pas de chronologie")

	-- Volume avec le film : tailles en littéraux (cube de 4 studs ; ×8 à 500 kg, ×13,333 à 1 000 kg, ×106,667 à 10 000 kg).
	local function filmShape(id, kg)
		return Volume(id, kg, frame, nil, { Anchor = anchor, Film = Film.For(id, kg) })
	end
	local f27 = Volume(LAST.Id, 10000, frame, nil, { Anchor = anchor })
	local s = filmShape(LAST.Id, 10000)
	check(near(s.lead, 2.64, 1e-9) and near(s.length, 14.40, 1e-9) and near(s.mark, 2.38 + 10.01, 1e-6) and s.variant == "rupture", "forme à 10 000 kg : avance 2,64 s, durée 14,40 s, repère 10,01 s après la révélation, variante rupture gardée")
	check(near(f27.lead, 2.38, 1e-9) and near(f27.length, 11.54, 1e-6) and near(f27.mark, 9.98, 1e-9), "sans film (même objet) : avance 2,38 s, durée 11,54 s, repère 9,98 s (courbe F27)")
	local function sizeAt(shape, t)
		local cf, size, k, kg = shape.pose(t)
		return size.X, k, kg, cf
	end
	do
		local x, k, kg, cf = sizeAt(s, 7.3)
		check(near(kg, 500, 1e-6) and near(k, 8, 1e-6) and near(x, 32, 1e-6), `film à 7,3 s : 500 kg, ×8, cube de 32 studs (lu {kg} kg, {x} studs)`)
		check(near(cf.Position.X, 5) and near(cf.Position.Y, 16, 1e-6) and near(cf.Position.Z, 0), "film : toujours posé au pied réel (5, 0, 0), centre à mi-hauteur")
		local x27, k27, kg27 = sizeAt(f27, 7.3)
		check(near(kg27, 1000, 1e-6) and near(k27, 13.33333, 1e-4) and near(x27, 53.33333, 1e-4), `courbe F27 à 7,3 s : déjà 1 000 kg, ×13,333, 53,3 studs (lu {kg27} kg)`)
		local x10 = sizeAt(s, 10.0)
		local y10 = sizeAt(f27, 10.0)
		check(near(y10, 426.66667, 1e-4) and x10 > 53.33334 and x10 < 213.33333, `à 10 s : F27 fini (426,7 studs), film encore entre 1 000 et 5 000 kg ({x10} studs)`)
		check(sizeAt(s, 12.6) < 426.6 and near((sizeAt(s, 12.65)), 426.66667, 1e-4) and near((sizeAt(s, 20)), 426.66667, 1e-4), "film : 426,7 studs (×106,667) à 12,65 s seulement, gardés ensuite")
		local before = sizeAt(s, 2.0)
		check(before > 0 and before < 8, `avant la révélation (2 s) : l'objet au poids minimal ({before} studs)`)
		check(near((sizeAt(s, 0)), before, 1e-9), "t = 0 : même volume qu'avant la révélation (aucune erreur)")
	end
	do
		local a = filmShape(FIRST.Id, 10000)
		check(near(a.lead, WF[1], 1e-9) and near(a.length, WF[3], 1e-9) and near((sizeAt(a, 0.1)), (sizeAt(a, 0.3)), 1e-9), `premier objet de sa zone : avance {WF[1]} s, durée {WF[3]} s, aucun instant négatif donné au film`)
		local out = Volume(ITEM.Id, 10000, frame, nil, { Anchor = anchor, Film = Film.For(OUTSIDE.Id, 10000) })
		check(near(out.lead, 2.38, 1e-9) and near(out.length, 11.54, 1e-6), "Film nil : la forme F27")
	end

	-- Serveur : la session prend la chronologie du film et balaie à son rythme.
	section("film V29 allumé : session du serveur et client")
	local controller = requireModule(controllerModule, "client")
	controller.Start()
	check(heist.Smash.Begin(opener, shop, { Id = "F1", ItemId = LAST.Id, Weight = 10000, Slot = Vector3.new(5, 3, 0) }) == true, "Begin (10 000 kg, objet du film) : session créée")
	local session = Smash.Sessions().F1
	check(session ~= nil and near(session.Lead, 2.64, 1e-9) and near(session.Length, 14.40, 1e-9) and session.Variant == "rupture", "session : avance 2,64 s et durée 14,40 s du film")
	advance(2.6)
	check(session.LastCFrame == nil and #sent("StoreSmashImpact", nil) == 0, "film : 2,6 s, avant la révélation à 2,64 s : aucun balayage, aucun impact (pas de casse à la chute du colis)")
	advance(4.7)
	do
		local early = 0
		for _, e in sent("StoreSmashImpact", nil) do
			if e.args[1] == "F1" and e.args[2] < 2.64 then early += 1 end
		end
		check(early == 0, `film : aucun impact daté d'avant la révélation (lu {early})`)
	end
	check(session.LastSize ~= nil and near(session.LastSize.X, 32, 1e-6), `7,3 s : le serveur balaie un cube de 32 studs (500 kg du film ; F27 : 53,3), lu {session.LastSize and session.LastSize.X}`)
	advance(2.8)
	check(session.LastSize.X > 53.33334 and session.LastSize.X < 213.33333, `10,1 s : pas encore le volume final (F27 : 426,7 studs depuis 9,98 s), lu {session.LastSize.X}`)
	local biggest = 0
	for _, e in sent("StoreSmashImpact", nil) do
		biggest = math.max(biggest, e.args[5].X)
	end
	check(biggest > 0 and biggest < 213.33333, `10,1 s : aucun impact d'un volume de 426,7 studs envoyé ({biggest} studs au plus)`)
	advance(2.7)
	check(near(session.LastSize.X, 426.66667, 1e-4), `12,8 s : volume final de 426,7 studs (×106,667), lu {session.LastSize.X}`)
	check(Workspace:FindFirstChild("StoreSmash_F1") ~= nil and #Workspace.StoreSmash_F1:GetChildren() > 10, "client : la session se joue avec les modules de Clément (aucune erreur avec la chronologie du film)")
	heist.Smash.Ended(opener, "F1")
	flush()
	check(Smash.Sessions().F1 == nil and #sent("StoreSmashEnded", nil) == 1, "fin de la cinématique sans portage : session finie, comme avant")
	-- Un autre objet du film : sa propre chronologie (révélation courte s'il est le premier de sa zone).
	check(heist.Smash.Begin(opener, shop, { Id = "F2", ItemId = ITEM.Id, Weight = 10000, Slot = Vector3.new(5, 3, 0) }) == true, "Begin d'un 2e objet du film")
	local s2 = Smash.Sessions().F2
	local wantLead = if ITEM.Id == FIRST.Id then WF[1] else 2.64
	check(s2 ~= nil and near(s2.Lead, wantLead, 1e-9), `2e session : avance du film ({wantLead} s)`)
	heist.Smash.Ended(opener, "F2")
	flush()
	summary("banc l953casse film")
	return
end

section("session : une par ouverture, impacts ordonnés à tous")
check(Smash.On() == true and heist.Smash ~= nil and #CARRY.started == 1 and #CARRY.ended == 1, "allumé : accroche posée, portage écouté")
local controller = requireModule(controllerModule, "client")
controller.Start()
local idle = HEARTBEAT:ConnectionCount()
local startAt = Workspace:GetServerTimeNow()
-- 380 kg (×7,167 : cube de 28,7 studs) et non plus 237 (23,7 studs depuis le 21/12) : il faut atteindre le pilier ET le mur droit.
check(begin("R1", 380) == true, "Begin (380 kg, magasin avec Bounds) : session créée")
check(begin("R1", 380) == false, "même ouverture une 2e fois : refusée (une session par ouverture)")
do
	local started = sent("StoreSmashStarted", nil)
	local a = started[1] and started[1].args or {}
	check(#started == 1 and a[1] == opener and a[2] == "STORE_Z1_Banc" and a[3] == "R1" and a[4] == ITEM.Id and a[5] == 380 and a[6] == "", "StoreSmashStarted à tous, une fois : ouvreur, magasin, id, objet, 380 kg, sans mutation")
	check(near(a[7], startAt) and a[8] == Vector3.new(5, 0, 0) and a[9] % 1 == 0, "début à l'heure du serveur, pied de l'objet au sol sous le rayon (5, 0, 0), graine entière")
	local s = Smash.Sessions().R1
	check(s ~= nil and s.Variant == "lock" and near(s.Lead, 1.76) and s.Length > 4 and s.Length < 6, "session du serveur : variante, avance et durée de la courbe")
	check(HEARTBEAT:ConnectionCount() == idle + 2, "une boucle serveur et une boucle client pendant la session")
end
check(#sent("StoreSmashImpact", nil) == 0, "aucun impact avant la croissance")
do -- F27-R2 / V29-QTE : rien n'est balayé avant la révélation (Lead = 1,76 s pour « lock ») ; premier balayage aussitôt après
	local s = Smash.Sessions().R1
	check(s.NextSweep == 0, "session neuve : NextSweep = 0 (premier balayage à la première image utile)")
	advance(1.7)
	check(s.LastCFrame == nil and #sent("StoreSmashImpact", nil) == 0, "1,7 s (avant la révélation à 1,76 s) : aucun balayage, aucun impact")
	advance(0.2)
	check(s.LastCFrame ~= nil, "1,9 s : le serveur balaie (au plus une image et un intervalle après la révélation)")
end
advance(5.1)
local impacts = sent("StoreSmashImpact", nil)
do
	local ordered, grow = true, true
	for i, e in impacts do
		if i > 1 and e.args[2] < impacts[i - 1].args[2] then ordered = false end
		if bit32.band(e.args[7], 8) ~= 0 then grow = false end
		if e.args[1] ~= "R1" then ordered = false end
	end
	check(#impacts >= 2 and ordered and grow, `croissance (cube de 28,7 studs au pied 5, 0, 0) : {#impacts} impacts, dans l'ordre, aucun « porté »`)
	local last = impacts[#impacts] and impacts[#impacts].args or {}
	check(last[2] ~= nil and last[2] > 1 and last[2] < 5.2, `dernier impact de la croissance avant la fin de la courbe (à {last[2]} s)`)
	local function isV3(v) return type(v) == "table" and getmetatable(v) == getmetatable(Vector3.zero) end
	check(isV3(last[3]) and isV3(last[4]) and isV3(last[5]) and last[6] >= 1 and #last == 7, "un impact = position, rotation, taille et nombre de pièces (jamais une référence de pièce)")
	local s = Smash.Sessions().R1
	check(s.Damaged == true and #s.Impacts == #impacts, "le serveur garde les impacts (reprise)")
end
-- Client : le magasin est masqué là où il est touché, dans le dossier local.
local sceneFolder = Workspace:FindFirstChild("StoreSmash_R1")
do
	local masked = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then masked += 1 end
	end
	check(sceneFolder ~= nil and #sceneFolder:GetChildren() > 10, "client : dossier local de la session, modules de Clément lancés")
	check(masked >= 1, `client : {masked} pièce(s) du magasin masquée(s) après les impacts`)
end

section("reprise : un joueur qui arrive en cours")
local late = make("Player", { Name = "Arrivant", UserId = 2 }, Players)
Players.PlayerAdded:Fire(late)
do
	local started, resent = sent("StoreSmashStarted", late), sent("StoreSmashImpact", late)
	local first = sent("StoreSmashStarted", nil)[1]
	local same = #started == 1
	for i = 1, 9 do
		same = same and started[1] ~= nil and started[1].args[i] == first.args[i]
	end
	check(same, "l'arrivant reçoit StoreSmashStarted avec le même début, le même pied et la même graine")
	local equal = #resent == #impacts
	for i, e in resent do
		for j = 1, 7 do
			equal = equal and impacts[i] ~= nil and e.args[j] == impacts[i].args[j]
		end
	end
	check(equal and #resent >= 2, `l'arrivant reçoit les {#resent} impacts, les mêmes, dans le même ordre`)
	check(#sent("StoreSmashExit", late) == 0, "pas de sortie annoncée avant la sortie")
end

section("portage : volume du modèle porté, sortie une seule fois, 5 s, restauration")
heist.Smash.Ended(opener, "R1")
startCarry(32)
flush()
check(Smash.Sessions().R1 ~= nil and Smash.Sessions().R1.Phase == "Carry", "fin de la cinématique avec portage : la session continue sur le modèle porté")
advance(0.5)
for z = 2, 18, 2 do
	moveTo(Vector3.new(5, 3, z))
	advance(0.2)
end
do
	local all = sent("StoreSmashImpact", nil)
	local carried, sign, decorHit = 0, false, false
	for i = #impacts + 1, #all do
		local f = all[i].args[7]
		if bit32.band(f, 8) ~= 0 then carried += 1 end
		if bit32.band(f, 2) ~= 0 then sign = true end
	end
	check(carried >= 1 and carried == #all - #impacts, `portage vers la rue : {carried} impact(s) de plus, tous « portés »`)
	check(sign, "l'enseigne touchée par l'objet porté : impact « enseigne »")
	check(#sent("StoreSmashExit", nil) == 0, "encore dans Bounds : pas de sortie")
	impacts = all
end
local exitAt = Workspace:GetServerTimeNow()
moveTo(Vector3.new(5, 3, 26))
advance(0.2)
moveTo(Vector3.new(5, 3, 10)) -- revient dedans
advance(0.3)
moveTo(Vector3.new(5, 3, 30)) -- ressort
advance(0.5)
do
	local exits = sent("StoreSmashExit", nil)
	check(#exits == 1 and exits[1].args[1] == "R1" and near(exits[1].args[2], exitAt, 0.05), "sortie de Bounds avec des dégâts : StoreSmashExit une seule fois (même en rentrant et ressortant)")
	check(#sent("StoreSmashImpact", nil) == #impacts, "plus aucun impact après la sortie")
	Players.PlayerAdded:Fire(late)
	check(#sent("StoreSmashExit", late) == 1, "un arrivant pendant la réparation reçoit aussi la sortie")
end
advance(3.7)
check(#sent("StoreSmashEnded", nil) == 0 and Smash.Sessions().R1 ~= nil, "4,7 s après la sortie : les ouvriers travaillent encore")
do
	local workers = sceneFolder:FindFirstChild("CharpentierBabord")
	check(workers ~= nil and #workers:GetChildren() > 20, "client : les ouvriers de Clément sont dans le dossier pendant la réparation")
end
advance(0.5)
do
	local ended = sent("StoreSmashEnded", nil)
	check(#ended == 1 and ended[1].args[1] == "R1" and near(ended[1].t + SERVER_TIME_OFFSET - exitAt, 5, 0.05), `5 s après la sortie : StoreSmashEnded une fois (lu {ended[1] and ended[1].t + SERVER_TIME_OFFSET - exitAt} s)`)
	check(next(Smash.Sessions()) == nil and HEARTBEAT:ConnectionCount() == idle, "plus de session, plus de boucle (serveur et client)")
	local diff = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then diff += 1 end
	end
	check(diff == 0, `client : façade restaurée, {diff} différence sur {SHOP_PARTS} pièces du magasin`)
	check(isDestroyed(sceneFolder) and Workspace:FindFirstChild("StoreSmash_R1") == nil, "client : dossier local retiré")
end
endCarry("Consumed")
advance(1)
check(#sent("StoreSmashEnded", nil) == 1 and #sent("StoreSmashExit", nil) == 1, "fin du portage après la session : rien de plus")

section("sans dégât, sans portage, mort, départ, nouvelle ouverture, téléportation")
local function counts()
	return #sent("StoreSmashStarted", nil), #sent("StoreSmashImpact", nil), #sent("StoreSmashExit", nil), #sent("StoreSmashEnded", nil)
end
moveTo(Vector3.new(5, 3, 0))
do -- objet léger : aucun contact, sortie sans ouvriers
	local _, i0, x0, e0 = counts()
	check(begin("R2", 10) == true, "R2 (10 kg, cube de 8 studs)")
	advance(4)
	heist.Smash.Ended(opener, "R2")
	startCarry(8)
	advance(0.5)
	moveTo(Vector3.new(5, 3, 12))
	advance(0.3)
	moveTo(Vector3.new(5, 3, 30))
	advance(0.3)
	local _, i1, x1, e1 = counts()
	check(i1 == i0 and x1 == x0 and e1 == e0 + 1, "objet léger sorti sans rien toucher : aucun impact, aucune sortie annoncée, session finie tout de suite")
	endCarry("Consumed")
end
moveTo(Vector3.new(5, 3, 0))
do -- cinématique finie sans portage (objet posé sur le rayon)
	local _, _, x0, e0 = counts()
	begin("R3", 237)
	advance(6)
	heist.Smash.Ended(opener, "R3")
	flush()
	advance(0.1)
	local _, _, x1, e1 = counts()
	check(e1 == e0 + 1 and x1 == x0 and Smash.Sessions().R3 == nil, "cinématique finie sans portage, magasin abîmé : fin immédiate (restauration), pas d'ouvriers")
	check(Workspace:FindFirstChild("StoreSmash_R3") == nil, "client : rendu de R3 retiré")
end
do -- mort pendant le portage
	local _, _, x0, e0 = counts()
	begin("R4", 237)
	advance(6)
	heist.Smash.Ended(opener, "R4")
	startCarry(32)
	advance(0.3)
	endCarry("Died")
	local _, _, x1, e1 = counts()
	check(e1 == e0 + 1 and x1 == x0 and next(Smash.Sessions()) == nil, "mort du porteur : fin immédiate, magasin restauré")
end
do -- portage fini dans le magasin (attrapé) après des dégâts : ouvriers
	local _, _, x0, e0 = counts()
	begin("R5", 237)
	advance(6)
	heist.Smash.Ended(opener, "R5")
	startCarry(32)
	advance(0.3)
	endCarry("Caught")
	local _, _, x1, e1 = counts()
	check(x1 == x0 + 1 and e1 == e0, "objet perdu dans le magasin après des dégâts : les ouvriers réparent (sortie annoncée)")
	-- nouvelle ouverture du même joueur pendant la réparation
	begin("R6", 237)
	local _, _, _, e2 = counts()
	check(e2 == e0 + 1 and Smash.Sessions().R5 == nil and Smash.Sessions().R6 ~= nil, "nouvelle ouverture du même joueur : la session d'avant finit tout de suite")
	advance(6)
	-- départ de l'ouvreur
	Players.PlayerRemoving:Fire(opener)
	local _, _, _, e3 = counts()
	check(e3 == e2 + 1 and next(Smash.Sessions()) == nil and HEARTBEAT:ConnectionCount() == idle, "départ de l'ouvreur : fin immédiate, plus de boucle")
	local diff = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then diff += 1 end
	end
	check(diff == 0, `client : tout est restauré après ces fins ({diff} différence)`)
end
do -- téléportation : rien n'est balayé entre les deux poses ; marche : le pilier (0, 6, 10) est touché
	local function crossing(id, teleport)
		moveTo(Vector3.new(-15, 3, 10))
		local _, i0 = counts()
		begin(id, 10, Vector3.new(-10, 3, -5))
		advance(4)
		heist.Smash.Ended(opener, id)
		local visual = startCarry(2)
		advance(0.3)
		if teleport then
			moveTo(Vector3.new(16, 3, 10))
			advance(0.3)
		else
			for x = -15, 16, 15.5 do
				moveTo(Vector3.new(x, 3, 10))
				advance(0.3)
			end
		end
		local _, i1 = counts()
		endCarry("Died")
		return i1 - i0, visual
	end
	local walked = crossing("R7", false)
	-- le pilier a 12 studs de haut : l'objet porté (centre vers y = 6) le traverse en marchant
	check(walked == 1, `marche de 31 studs en deux pas devant le pilier : il est touché entre deux poses (lu {walked} impact)`)
	local jumped = crossing("R8", true)
	check(jumped == 0, `téléportation de 31 studs (plus de 30) : rien n'est balayé entre les deux (lu {jumped} impact)`)
end

section("hors magasin et erreurs")
do
	local s0 = counts()
	local bare = make("Model", { Name = "Truck_Shelf" }, Workspace)
	check(heist.Smash.Begin(opener, bare, { Id = "R9", ItemId = ITEM.Id, Weight = 10000, Slot = Vector3.new(0, 0, 0) }) == false, "modèle sans Bounds (camion, fourgon, Fortune Vault) : aucune session")
	check(heist.Smash.Begin(opener, shop, { Id = "R10", ItemId = "ObjetInconnu", Weight = 10, Slot = Vector3.new(0, 0, 0) }) == false, "objet inconnu : aucune session, aucune erreur propagée")
	local s1 = counts()
	check(s1 == s0 and next(Smash.Sessions()) == nil and HEARTBEAT:ConnectionCount() == idle, "aucun remote, aucune boucle")
	-- effondrement : 10 000 kg (×106,667, cube de 426,7 studs)
	moveTo(Vector3.new(5, 3, 0))
	begin("R11", 10000)
	advance(12)
	local full, countAll = false, 0
	for _, e in sent("StoreSmashImpact", nil) do
		if e.args[1] == "R11" then
			countAll += e.args[6]
			if bit32.band(e.args[7], 1) ~= 0 then full = true end
		end
	end
	check(full, "10 000 kg : impact « magasin entier »")
	check(SHOP_PARTS == 15 and countAll == 9, `10 000 kg : les 9 pièces visibles du magasin et de son décor (15 sans Bounds, Floor ni les 4 éclats invisibles de la vitre), aucune d'un autre (lu {countAll})`)
	Players.PlayerRemoving:Fire(opener)
	local diff = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then diff += 1 end
	end
	check(diff == 0 and next(Smash.Sessions()) == nil, `effondrement puis départ : tout restauré ({diff} différence)`)
end
section("raccord Z4 : session sur un magasin de la Zone_4 (serveur, client, repli graphique)")
do
	-- Ouvreur dans STORE_Z4_Banc, objet de 237 kg (×5,9331 : cube d'environ 24 studs) au pied (600, 0, −10) : il atteint la
	-- face avant du maillage (z = −9,5) ; le client joue NavireZ4, FacadeZ4 et SurfaceZ4 (sans AssetService dans le faux
	-- Roblox : leur repli en plaques), puis restaure tout.
	moveTo(Vector3.new(600, 3, -5))
	local before = #sent("StoreSmashImpact", nil)
	check(heist.Smash.Begin(opener, z4, { Id = "Z4A", ItemId = ITEM.Id, Weight = 237, Slot = Vector3.new(600, 3, -10) }) == true, "Begin dans STORE_Z4_Banc : session créée")
	advance(6)
	local onMesh = 0
	local all = sent("StoreSmashImpact", nil)
	for i = before + 1, #all do
		if all[i].args[1] == "Z4A" then onMesh += 1 end
	end
	check(onMesh >= 1, `Zone_4 : {onMesh} impact(s) envoyés`)
	local sceneZ4 = Workspace:FindFirstChild("StoreSmash_Z4A")
	check(sceneZ4 ~= nil, "client : la session de la Zone_4 se joue (aucune erreur des modules Z4 de Clément)")
	local surface, faces = nil, 0
	if sceneZ4 then
		for _, d in sceneZ4:GetDescendants() do
			if d.Name == "Surface_ENV_Z4_Banc_Coque" then surface = d end
			if string.find(d.Name, "Face_ENV_Z4_Banc_Coque", 1, true) then faces += 1 end
		end
	end
	check(surface ~= nil, "client : FacadeZ4 remplace le maillage touché par sa surface locale (SurfaceZ4, repli en plaques sans AssetService)")
	check(z4Mesh.Transparency == 1, "client : le maillage d'origine masqué pendant la brèche (la surface le remplace)")
	if VERBOSE then
		local names = {}
		for _, d in (sceneZ4 and sceneZ4:GetChildren() or {}) do table.insert(names, d.Name) end
		print("    enfants : " .. table.concat(names, ", ") .. ` ; facettes détachées : {faces}`)
	end
	heist.Smash.Ended(opener, "Z4A")
	flush()
	advance(0.5)
	local diff = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then diff += 1 end
	end
	check(Smash.Sessions().Z4A == nil and Workspace:FindFirstChild("StoreSmash_Z4A") == nil and diff == 0, `fin : session finie, dossier retiré, tout restauré ({diff} différence)`)
end
do -- RaccordZ4 point 3 : magasin incomplet chez un témoin au départ : session, impacts et sortie gardés, rendu au retour
	local window = z4.Window
	window.Parent = nil
	local t0 = Workspace:GetServerTimeNow()
	Net.Server.StoreSmashStarted:FireAll(opener, "STORE_Z4_Banc", "Z4B", ITEM.Id, 237, "", t0, Vector3.new(600, 0, -10), 7)
	Net.Server.StoreSmashImpact:FireAll("Z4B", 2.0, z4Mesh.Position + Vector3.new(-5, 0, 0.5), Vector3.zero, Vector3.new(2, 2, 2), 1, 0)
	advance(1)
	check(Workspace:FindFirstChild("StoreSmash_Z4B") == nil, "magasin sans Window chez ce client : pas de rendu, la session attend")
	window.Parent = z4
	advance(1)
	local scene = Workspace:FindFirstChild("StoreSmash_Z4B")
	check(scene ~= nil, "Window revenue : le rendu démarre (impact gardé rejoué à l'heure du serveur)")
	Net.Server.StoreSmashEnded:FireAll("Z4B")
	advance(0.5)
	local diff = 0
	for p, base in ORIGINAL do
		if p.Transparency ~= base then diff += 1 end
	end
	check(Workspace:FindFirstChild("StoreSmash_Z4B") == nil and diff == 0, `fin : dossier retiré, tout restauré ({diff} différence)`)
	Net.Server.StoreSmashStarted:FireAll(opener, "STORE_Z4_Banc", "Z4C", ITEM.Id, 237, "", Workspace:GetServerTimeNow(), Vector3.new(600, 0, -10), 7)
	window.Parent = nil
	Net.Server.StoreSmashStarted:FireAll(opener, "STORE_Z4_Banc", "Z4D", ITEM.Id, 237, "", Workspace:GetServerTimeNow(), Vector3.new(600, 0, -10), 7)
	Net.Server.StoreSmashEnded:FireAll("Z4D")
	window.Parent = z4
	advance(1)
	check(Workspace:FindFirstChild("StoreSmash_Z4D") == nil, "session en attente finie avant le retour du magasin : jamais rendue")
	Net.Server.StoreSmashEnded:FireAll("Z4C")
	advance(0.5)
end
summary("banc l953casse on")
