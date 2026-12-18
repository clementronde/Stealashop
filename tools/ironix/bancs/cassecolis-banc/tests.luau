--!nocheck
-- Banc cassecolis (L-953, casse F27 ; Cantin 18/12 : colis et étagères jamais cassés ; Features.SmashKeepShelves /
-- SmashKeepShelvesDev ; Shared/StoreSmash/Shelves) : vrais StoreSmashService, StoreSmashController, Shared/StoreSmash
-- (Volume, Contacts, Frame, Shelves), Net et modules de rendu de Clément sur le faux Roblox d'a53 (horloge simulée).
-- Magasin du banc : deux ShelfSlot (Attachments du sol, comme dans la place DEV) avec leur présentoir (plateau, pied,
-- décor posé dessus), un colis du rayon (dossier ShelfBoxes, tag ShelfBox, ProximityPrompt et BB_Box), un objet posé
-- sur l'autre rayon, et des pièces qui cassent (murs, pilier, enseigne, vitrine, rideau, lampe au-dessus du rayon, caisse
-- à 6 studs, comptoir de 9 studs collé au rayon). Objet de 10 000 kg (cube de 640 studs) né au pied du rayon : son volume
-- englobe tout le magasin.
-- Passe « on » (copie de src : SmashKeepShelves = true, film V29 coupé) : 7 pièces gardées (présentoirs, colis, objet posé),
-- intactes chez l'ouvreur, un témoin et un client dont le magasin arrive en retard ; les 10 autres cassent comme avant.
-- Passe « off » (SmashKeepShelves et SmashKeepShelvesDev à false) : comme avant, les 17 pièces cassent.
-- Attentes en littéraux.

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


---------------------------------------------------------------- magasin du banc
local KEEP = SMASH_PASS ~= "off"
local ALL = {} -- pièce → { Name, CFrame, Transparency, CanCollide, Parent, LocalTransparencyModifier }
local function part(parent, name, size, pos, props)
	local p = make("Part", { Name = name, Size = size, CFrame = CFrame.new(pos), Anchored = true, Archivable = true, Material = "Enum.Material.Plastic" }, parent)
	for k, v in props or {} do p[k] = v end
	ALL[p] = { Name = name, CFrame = p.CFrame, Transparency = p.Transparency, CanCollide = p.CanCollide, Parent = p.Parent, LTM = p.LocalTransparencyModifier }
	return p
end
local shop = make("Model", { Name = "STORE_Z1_Colis" }, folder(Workspace, "Map_Colis"))
part(shop, "Bounds", Vector3.new(40, 20, 40), Vector3.new(0, 10, 0), { Transparency = 1, CanCollide = false })
part(shop, "Window", Vector3.new(20, 8, 1), Vector3.new(0, 5, 20), { Transparency = 0.5, Material = "Enum.Material.Glass" })
local fractured = make("Model", { Name = "WindowFractured" }, shop)
for i = 1, 4 do part(fractured, "Shard_0" .. i, Vector3.new(2, 2, 0.2), Vector3.new(i * 2 - 5, 5, 20), { Transparency = 1 }) end
part(shop, "SignPart", Vector3.new(6, 3, 1), Vector3.new(0, 14, 20.5))
part(shop, "MurGauche", Vector3.new(1, 20, 40), Vector3.new(-19.5, 10, 0))
part(shop, "MurDroit", Vector3.new(1, 20, 40), Vector3.new(19.5, 10, 0))
part(shop, "MurFond", Vector3.new(40, 20, 1), Vector3.new(0, 10, -19.5))
part(shop, "Pilier", Vector3.new(1, 12, 1), Vector3.new(0, 6, 10))
part(shop, "Shutter", Vector3.new(20, 8, 0.5), Vector3.new(0, 16, 19))
local floor = part(shop, "Floor", Vector3.new(40, 1, 40), Vector3.new(0, -0.5, 0))
-- ShelfSlot : Attachments du sol (comme STORE_Z3, Z4, Z5, Z6 dans la place DEV), au-dessus du plateau de leur présentoir.
make("Attachment", { Name = "ShelfSlot_01", CFrame = CFrame.new(-12, 2.5, -12) }, floor) -- monde (−12, 2, −12)
make("Attachment", { Name = "ShelfSlot_02", CFrame = CFrame.new(12, 2.5, -12) }, floor) -- monde (12, 2, −12)
local interior = folder(shop, "Interieur")
part(interior, "Pres1_Plateau", Vector3.new(4.2, 0.3, 2.9), Vector3.new(-12, 1.85, -12))
part(interior, "Pres1_Pied", Vector3.new(1, 1.4, 1), Vector3.new(-12, 1, -12))
part(interior, "Pres1_Deco", Vector3.new(0.5, 0.5, 0.5), Vector3.new(-9.5, 3.5, -12)) -- à 2,5 studs, 1,5 au-dessus
part(interior, "Pres2_Plateau", Vector3.new(4.2, 0.3, 2.9), Vector3.new(12, 1.85, -12))
part(interior, "Pres2_Pied", Vector3.new(1, 1.4, 1), Vector3.new(12, 1, -12))
part(interior, "Lampe", Vector3.new(0.5, 0.5, 0.5), Vector3.new(-12, 7, -12)) -- 5 studs au-dessus du rayon : casse
part(interior, "Caisse", Vector3.new(1, 1, 1), Vector3.new(-12, 1, -6)) -- 6 studs du rayon : casse
part(interior, "Comptoir", Vector3.new(9, 1.5, 2), Vector3.new(-12, 0.75, -9.8)) -- collé au rayon, 9 studs de long : casse
-- Dossier ShelfBoxes (StoreHeistService) : un colis sur le rayon 1, un objet posé sur le rayon 2.
local boxes = folder(shop, "ShelfBoxes")
local box = make("Model", { Name = "ShelfBox_01" }, boxes)
addTag(box, "ShelfBox")
local boxBody = part(box, "Corps", Vector3.new(2, 2, 2), Vector3.new(-12, 3, -12))
local prompt = make("ProximityPrompt", { Name = "Prompt", ActionText = "Ouvrir" }, boxBody)
local label = make("BillboardGui", { Name = "BB_Box" }, boxBody)
local item = make("Model", { Name = "ShelfItem_02" }, boxes)
addTag(item, "ShelfItem")
part(item, "Objet", Vector3.new(1.5, 1.5, 1.5), Vector3.new(12, 2.75, -12))
addTag(shop, "NPCStore")

local KEPT_NAMES = { "Corps", "Objet", "Pres1_Deco", "Pres1_Pied", "Pres1_Plateau", "Pres2_Pied", "Pres2_Plateau" }
local BROKEN_NAMES = { "Caisse", "Comptoir", "Lampe", "MurDroit", "MurFond", "MurGauche", "Pilier", "Shutter", "SignPart", "Window" }
local byName = {}
for p, rec in ALL do byName[rec.Name] = p end

local function intact(p)
	local rec = ALL[p]
	return p.Parent == rec.Parent and p.CFrame == rec.CFrame and p.Transparency == rec.Transparency and p.CanCollide == rec.CanCollide and p.LocalTransparencyModifier == rec.LTM and not isDestroyed(p)
end
local function keptIntact(what)
	local bad = {}
	for _, n in KEPT_NAMES do
		if not intact(byName[n]) then table.insert(bad, n) end
	end
	local ok = #bad == 0 and prompt.Parent == boxBody and prompt.Enabled == true and label.Parent == boxBody and label.Enabled == true and box.Parent == boxes and boxes.Parent == shop
	check(ok, `{what} : colis, objet posé et présentoirs intacts (mêmes CFrame, transparence, collisions, parent ; prompt et BB_Box actifs) ; abîmés : {table.concat(bad, ", ")}`)
end
local function brokenHidden(what, names)
	local ok = {}
	for _, n in names do
		if byName[n].Transparency == 1 then table.insert(ok, n) end
	end
	check(#ok == #names, `{what} : les {#names} pièces qui cassent sont masquées (lu {#ok} : {table.concat(ok, ", ")})`)
end
local function allRestored(what)
	local diff = {}
	for p, rec in ALL do
		if p.Transparency ~= rec.Transparency or p.CFrame ~= rec.CFrame or p.Parent ~= rec.Parent then table.insert(diff, rec.Name) end
	end
	check(#diff == 0 and prompt.Enabled and label.Enabled, `{what} : tout restauré ({#diff} différence : {table.concat(diff, ", ")})`)
end
-- Copies locales de la casse (Decoupe, Navire.burst) : jamais une pièce gardée.
local function noKeptCopy(scene, what)
	local copies, keptCopies = 0, {}
	local kept = {}
	for _, n in KEPT_NAMES do kept[n] = true end
	for _, d in (scene and scene:GetDescendants() or {}) do
		local src = string.match(d.Name, "^Eclat_(.+)$") or string.match(d.Name, "^EnseigneTombee_(.+)$")
		if src then
			copies += 1
			if kept[src] then table.insert(keptCopies, d.Name) end
		end
	end
	check(scene ~= nil and copies >= 1 and #keptCopies == 0, `{what} : {copies} éclat(s) de la casse, aucun d'une pièce gardée ({table.concat(keptCopies, ", ")})`)
end

---------------------------------------------------------------- Shelves et Contacts
local Contacts = shared("StoreSmash/Contacts", "server")
local Shelves = shared("StoreSmash/Shelves", "server")
section(if KEEP then "Shelves : pièces gardées, index et contacts" else "Shelves coupé : les retours de Contacts tels quels")
do
	local rawScan, _, _, rawIndexed = Contacts(shop)
	local names = {}
	for p in Shelves.Kept(shop, rawIndexed) do table.insert(names, p.Name) end
	table.sort(names)
	check(table.concat(names, ",") == table.concat(KEPT_NAMES, ","), `pièces gardées : les 7 attendues (lu {table.concat(names, ",")})`)
	local raw = rawScan(CFrame.new(-12, 2, -12), Vector3.new(3, 3, 3))
	check(raw ~= nil and #raw.hits == 4, `sans Shelves, un volume sur le rayon 1 touche le colis, le plateau, le pied et le comptoir (lu {raw and #raw.hits})`)
	local scan, total, roots, indexed = Shelves.Wrap(shop, Contacts(shop))
	check(type(total) == "number" and roots[1] == shop and type(indexed) == "table", "Wrap rend les quatre retours de Contacts (quatre hors Zone_4)")
	local hit = scan(CFrame.new(-12, 2, -12), Vector3.new(3, 3, 3))
	if KEEP then
		check(hit ~= nil and #hit.hits == 1 and hit.hits[1].Name == "Comptoir", `volume sur le rayon 1 : seul le comptoir est touché (lu {hit and #hit.hits})`)
		check(indexed[boxBody] == nil and indexed[byName.Pres1_Plateau] == nil and indexed[byName.Pilier] == true, "index : colis et présentoir retirés, le pilier reste")
		check(scan(CFrame.new(12, 2, -12), Vector3.new(3, 3, 3)) == nil, "volume sur le rayon 2 (objet posé, présentoir) : aucun contact")
	else
		check(hit ~= nil and #hit.hits == 4, `coupé : volume sur le rayon 1, les 4 pièces comme avant (lu {hit and #hit.hits})`)
		check(indexed[boxBody] == true and indexed[byName.Pres1_Plateau] == true, "coupé : colis et présentoir dans l'index, comme avant")
	end
	local pillar = scan(CFrame.new(0, 6, 10), Vector3.new(2, 2, 2))
	check(pillar ~= nil and #pillar.hits == 1 and pillar.hits[1].Name == "Pilier", "volume sur le pilier : le pilier, comme avant")
	local all = scan(CFrame.new(0, 10, 0), Vector3.new(600, 600, 600))
	local n = if all then #all.hits else -1
	check(all ~= nil and all.full == true and n == (if KEEP then 8 else 12), `effondrement : {if KEEP then 8 else 12} pièces restantes (Pres1_Deco gardé hors du compte) (lu {n})`)
end

---------------------------------------------------------------- session de 10 000 kg chez l'ouvreur
local heist = requireModule(heistModule, "server")
local Smash = requireModule(smashModule, "server")
local Net = shared("Net/Net", "server")
Smash.Init()
local controller = requireModule(controllerModule, "client")
controller.Start()
section("ouvreur : objet de 10 000 kg né au pied du rayon 1")
moveTo(Vector3.new(-8, 3, -8))
check(heist.Smash.Begin(opener, shop, { Id = "K1", ItemId = ITEM.Id, Weight = 10000, Slot = Vector3.new(-12, 2, -12) }) == true, "Begin : session créée")
advance(12)
do
	local count, full = 0, false
	for _, e in sent("StoreSmashImpact", nil) do
		if e.args[1] == "K1" then
			count += e.args[6]
			if bit32.band(e.args[7], 1) ~= 0 then full = true end
		end
	end
	check(full, "impact « magasin entier » (volume qui englobe le magasin)")
	check(count == (if KEEP then 10 else 17), `pièces comptées par le serveur : {if KEEP then 10 else 17} (lu {count})`)
	local scene = Workspace:FindFirstChild("StoreSmash_K1")
	if KEEP then
		keptIntact("ouvreur, après l'effondrement")
		noKeptCopy(scene, "ouvreur")
	else
		check(boxBody.Transparency == 1 and byName.Pres1_Plateau.Transparency == 1 and label.Enabled == false, "coupé : colis et présentoir masqués, BB_Box coupée (comme avant)")
	end
	brokenHidden("ouvreur", BROKEN_NAMES)
end
heist.Smash.Ended(opener, "K1")
flush()
advance(0.5)
check(Smash.Sessions().K1 == nil and Workspace:FindFirstChild("StoreSmash_K1") == nil, "fin de la cinématique sans portage : session finie, dossier retiré")
allRestored("ouvreur, fin")

---------------------------------------------------------------- témoin (l'ouvreur est un autre joueur)
section("témoin : effondrement rendu chez un autre joueur")
local witnessOpener = make("Player", { Name = "Autre", UserId = 3 }, Players)
Net.Server.StoreSmashStarted:FireAll(witnessOpener, "STORE_Z1_Colis", "K2", ITEM.Id, 10000, "", Workspace:GetServerTimeNow(), Vector3.new(-12, 0, -12), 5)
Net.Server.StoreSmashImpact:FireAll("K2", 0.2, Vector3.new(0, 10, 0), Vector3.zero, Vector3.new(600, 600, 600), 17, 1)
advance(1)
if KEEP then
	keptIntact("témoin")
	noKeptCopy(Workspace:FindFirstChild("StoreSmash_K2"), "témoin")
else
	check(boxBody.Transparency == 1, "coupé : le colis masqué chez le témoin (comme avant)")
end
brokenHidden("témoin", BROKEN_NAMES)
Net.Server.StoreSmashEnded:FireAll("K2")
advance(0.5)
allRestored("témoin, fin")

---------------------------------------------------------------- magasin arrivé en retard chez ce client (impacts rejoués)
section("arrivé plus tard : rendu au retour du magasin, impacts rejoués")
local window = byName.Window
window.Parent = nil
Net.Server.StoreSmashStarted:FireAll(witnessOpener, "STORE_Z1_Colis", "K3", ITEM.Id, 10000, "", Workspace:GetServerTimeNow(), Vector3.new(-12, 0, -12), 6)
Net.Server.StoreSmashImpact:FireAll("K3", 0.2, Vector3.new(-12, 2, -12), Vector3.zero, Vector3.new(6, 6, 6), 2, 0)
Net.Server.StoreSmashImpact:FireAll("K3", 0.4, Vector3.new(0, 10, 0), Vector3.zero, Vector3.new(600, 600, 600), 15, 1)
advance(1)
check(Workspace:FindFirstChild("StoreSmash_K3") == nil, "magasin incomplet : la session attend")
window.Parent = shop
advance(1)
check(Workspace:FindFirstChild("StoreSmash_K3") ~= nil, "magasin revenu : rendu démarré")
if KEEP then
	keptIntact("arrivé plus tard")
else
	check(boxBody.Transparency == 1, "coupé : le colis masqué (comme avant)")
end
brokenHidden("arrivé plus tard", BROKEN_NAMES)
Net.Server.StoreSmashEnded:FireAll("K3")
advance(0.5)
allRestored("arrivé plus tard, fin")

summary("banc cassecolis " .. SMASH_PASS)
