-- Banc animaux (L-1018). run.sh pose devant : SOURCES.actuel (src), SOURCES.base (même code sans Shared/ItemJoints, ou une vraie
-- révision), ../ancienprofil-banc/monde.luau. Attentes écrites à la main (places, compte de pièces, distances).
local total, echecs = 0, 0
local function verifie(ok, label, detail)
	total += 1
	if ok then
		if VERBOSE then
			print("  ok " .. label)
		end
	else
		echecs += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " : " .. tostring(detail) else ""))
	end
	return ok
end

-- Faux Roblox : joints et géométrie des objets (modèles marqués Geo, posés par le banc et gardés par Clone) ---------------------
local JOINTS = { Motor6D = true, Weld = true }
local isAvant = isA
isA = function(class, c)
	return isAvant(class, c) or (c == "JointInstance" and JOINTS[class] == true)
end
local function pieces(model)
	local out = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end
local cloneAvant = METHODS.Clone
local profondeur = 0
METHODS.Clone = function(self)
	profondeur += 1
	local copy = cloneAvant(self)
	profondeur -= 1
	if profondeur == 0 then -- références internes (PrimaryPart, Part0, Part1) vers les pièces de la copie, comme Roblox
		local from, to, twin = self:GetDescendants(), copy:GetDescendants(), {}
		for i, d in from do
			twin[d] = to[i]
		end
		table.insert(to, copy)
		for _, d in to do
			for _, key in { "PrimaryPart", "Part0", "Part1", "Adornee" } do
				if twin[d._p[key]] then
					d._p[key] = twin[d._p[key]]
				end
			end
		end
	end
	return copy
end
local function geo(self)
	return self._p.Geo == true and self._p.PrimaryPart ~= nil
end
local avant = { GetPivot = METHODS.GetPivot, PivotTo = METHODS.PivotTo, ScaleTo = METHODS.ScaleTo, GetBoundingBox = METHODS.GetBoundingBox, GetExtentsSize = METHODS.GetExtentsSize }
METHODS.GetPivot = function(self)
	return if geo(self) then self._p.PrimaryPart.CFrame else avant.GetPivot(self)
end
METHODS.PivotTo = function(self, at)
	if not geo(self) then
		return avant.PivotTo(self, at)
	end
	local delta = at.Position - self:GetPivot().Position
	for _, part in pieces(self) do
		part.CFrame = CFrame.new(part.Position + delta)
	end
end
METHODS.ScaleTo = function(self, k)
	if geo(self) then
		local factor, pivot = k / (self._p.Scale or 1), self:GetPivot().Position
		for _, d in self:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = CFrame.new(pivot + (d.Position - pivot) * factor)
				d.Size = d.Size * factor
			elseif d:IsA("JointInstance") then
				d.C0, d.C1 = CFrame.new(d.C0.Position * factor), CFrame.new(d.C1.Position * factor)
			elseif d:IsA("Attachment") then
				d.CFrame = CFrame.new(d.CFrame.Position * factor)
			end
		end
	end
	return avant.ScaleTo(self, k)
end
METHODS.GetBoundingBox = function(self)
	if not geo(self) then
		return avant.GetBoundingBox(self)
	end
	local lo, hi
	for _, part in pieces(self) do
		local a, b = part.Position - part.Size / 2, part.Position + part.Size / 2
		lo = if lo then vec(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) else a
		hi = if hi then vec(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z)) else b
	end
	return CFrame.new((lo + hi) / 2), hi - lo
end
METHODS.GetExtentsSize = function(self)
	if not geo(self) then
		return avant.GetExtentsSize(self)
	end
	local _, size = self:GetBoundingBox()
	return size
end
METHODS.EquipTool = function(self, tool) -- comme Roblox : l'outil passe dans le personnage
	tool.Parent = self.Parent
end

-- Modèles du banc ----------------------------------------------------------------------------------------------------------------------
local ANIMAL, ORDINAIRE = "Z1_ChocolatDeDubai", nil -- ORDINAIRE : 2e objet du catalogue, choisi plus bas
local VU = { "Body", "Head", "Leg", "Tail", "Eye" } -- pièces de l'animal portées par Root
-- Place de chaque pièce au repos, depuis Root (studs, échelle 1).
local PLACES = { Body = { 0, 2, 0 }, Head = { 0, 3, -2 }, Leg = { 1, 1, 0 }, Tail = { 0, 2, 2 }, Eye = { 0, 3.25, -2.5 }, Fly = { 0, 5, 0 } }
local function piece(s, model, name, transparency)
	local part = node(s, "MeshPart", name, model)
	local p = PLACES[name] or { 0, 0, 0 }
	part.Size, part.CFrame, part.Transparency = vec(1, 1, 1), CFrame.new(p[1], p[2], p[3]), transparency or 0
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless, part.Anchored = true, true, true, false, true
	return part
end
local function boucle(s, model)
	node(s, "Animator", "Animator", node(s, "AnimationController", "AnimationController", model))
	node(s, "Animation", "Boucle", node(s, "Folder", "Animations", model)).AnimationId = "rbxassetid://1"
end
local function gabarit(s, name)
	local assets = s.game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local items = assets:FindFirstChild("Items") or node(s, "Folder", "Items", assets)
	local model = node(s, "Model", name, items)
	model._p.Geo = true
	local root = piece(s, model, "Root", 1)
	model.PrimaryPart = root
	return model, root
end
-- L'animal : Root > Body > Head (> Eye collé par une WeldConstraint), Body > Leg, et Tail relié à l'envers (Part1 = Body) ; Fly
-- n'est relié à rien. CarryAttachment dans Body, à 1 stud sous son centre.
local function animal(s, name)
	local model, root = gabarit(s, name)
	local p = { Root = root }
	for _, key in { "Body", "Head", "Leg", "Tail", "Eye", "Fly" } do
		p[key] = piece(s, model, key)
	end
	local function motor(a, b, c0, c1)
		local joint = node(s, "Motor6D", b .. "Joint", p[a])
		joint.Part0, joint.Part1, joint.C0, joint.C1 = p[a], p[b], CFrame.new(c0[1], c0[2], c0[3]), CFrame.new(c1[1], c1[2], c1[3])
	end
	motor("Root", "Body", { 0, 1.5, 0 }, { 0, -0.5, 0 })
	motor("Body", "Head", { 0, 0.5, -1 }, { 0, -0.5, 1 })
	motor("Body", "Leg", { 1, -0.5, 0 }, { 0, 0.5, 0 })
	motor("Tail", "Body", { 0, 0, -1 }, { 0, 0, 1 })
	local colle = node(s, "WeldConstraint", "Colle", p.Eye)
	colle.Part0, colle.Part1 = p.Head, p.Eye
	node(s, "Attachment", "CarryAttachment", p.Body).CFrame = CFrame.new(0, -1, 0)
	boucle(s, model)
	return model
end
local function ordinaire(s, name)
	local model = gabarit(s, name)
	for _, key in { "Body", "Head" } do
		piece(s, model, key)
	end
	boucle(s, model)
	return model
end

-- Le moteur, vu par le banc : assemblage de `from` (joints et soudures) ; une pièce ancrée ne se laisse porter par personne.
local function joints(root)
	local out = {}
	for _, d in root:GetDescendants() do
		if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and d.Part0 and d.Part1 then
			table.insert(out, d)
		end
	end
	return out
end
-- { pièce = nombre de Motor6D traversés depuis `from` }, au plus court : 0 = collée à `from`, donc figée avec lui.
local function portees(from, list)
	local seen, queue, i = { [from] = 0 }, { from }, 1
	for _, soudures in { true, false } do -- d'abord tout ce qui est rigide
		i = 1
		while queue[i] do
			local at = queue[i]
			i += 1
			for _, j in list do
				local other = if j.Part0 == at then j.Part1 elseif j.Part1 == at then j.Part0 else nil
				if other and seen[other] == nil and other.Anchored ~= true and (not soudures or j.ClassName ~= "Motor6D") then
					seen[other] = seen[at] + (if j.ClassName == "Motor6D" then 1 else 0)
					table.insert(queue, other)
				end
			end
		end
	end
	return seen
end
local function trouve(model, name)
	return model:FindFirstChild(name, true)
end
local function proche(a, b)
	return (a - b).Magnitude < 1e-6
end
local function lieu(model, name, scale)
	local p = PLACES[name]
	return proche(trouve(model, name).Position - trouve(model, "Root").Position, vec(p[1], p[2], p[3]) * scale)
end
-- `support` : la pièce qui tient l'objet (Root ancré, tête, poignée). Chaque pièce de l'animal doit en dépendre par un Motor6D.
local function controle(model, support, list, titre)
	local seen = portees(support, list)
	for _, name in VU do
		local part = trouve(model, name)
		verifie(part.Anchored == false and (seen[part] or 0) >= 1, `{titre} : {name} libre`, `ancrée {part.Anchored}, articulations {seen[part]}`)
	end
	local ok = true
	for _, name in VU do
		local part = trouve(model, name)
		ok = ok and part.CanCollide == false and part.CanTouch == false and part.CanQuery == false and part.Massless == true
	end
	verifie(ok, `{titre} : pièces sans collision, contact, requête ni masse`)
	local scale, juste = model:GetScale(), true
	for _, name in VU do
		juste = juste and lieu(model, name, scale)
	end
	verifie(juste, `{titre} : pièces à leur place (échelle {scale})`)
end

-- Serveur --------------------------------------------------------------------------------------------------------------------------------
local VRAIS = {}
for name in string.gmatch("Data Display Inventory Stats Plot Carry PvP Unbox HeldItem Index", "%w+") do
	table.insert(VRAIS, name .. "Service")
end
local function serveur(version)
	local s = Serveur({ gameId = 10774974820, version = version, vrais = VRAIS, passKo = true, bouchons = {
		WindowService = function(server)
			return { CanBeHit = function() return true end, OnBroken = function(f) server.casse = f end, OnRebuilt = function() end, OnHit = function() end,
				AddRebuildGate = function() end, IsBroken = function() return true end, IsBreaking = function() return false end,
				GetWindowId = function(plot) return plot.Name end }
		end,
		AntiCheatService = function() return { Verify = function() return true end, Allow = function() end } end,
	} })
	for index = 1, 6 do
		local plot = s.Workspace:FindFirstChild("PLOT_Shop_" .. index)
		plot.DepositZone.Position, plot.DepositZone.Size = plot.Bounds.Position, plot.Bounds.Size
	end
	s.Plot, s.Display, s.Carry, s.Held = s.module("Services/PlotService"), s.module("Services/DisplayService"), s.module("Services/CarryService"), s.module("Services/HeldItemService")
	local Items = s.shared("Config/Items")
	s.Items = Items
	for _, item in Items.List do
		if ORDINAIRE == nil and item.Id ~= ANIMAL and item.Rarity == "Rare" then
			ORDINAIRE = item.Id
		end
	end
	animal(s, Items.ById[ANIMAL].Asset)
	ordinaire(s, Items.ById[ORDINAIRE].Asset)
	return s
end
local function entre(s, id, name)
	local p = s.arrive(name, id)
	local d = s.Data.Get(p)
	d.Tutorial.Done = true
	d.Lifetime.PlaySeconds = 1000000
	for _, part in p.Character:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
	return p
end
local function objet(id)
	return { Id = id, Source = "NPC", At = 1, Zone = 1, Weight = 20 }
end
local function expose(s, p, uid, id)
	s.Data.Get(p).Items[uid] = objet(id)
	s.Display.PlaceAuto(p, uid)
	Attendre(0.2)
	for _, d in s.Workspace:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("ItemUid") == uid and d:GetAttribute("DisplaySlot") ~= nil then
			return d
		end
	end
	return nil
end
local function payload(s, id)
	return { Kind = "NPCItem", ItemId = id, Rarity = s.Items.ById[id].Rarity, Luck = 1, Zone = 1, StoreId = "banc", SlotId = "banc." .. id, Weight = 20 }
end
local function porte(s, p)
	local folder = s.Workspace:FindFirstChild("CarryVisuals")
	local slot = folder and folder:FindFirstChild(tostring(p.UserId))
	return (slot or p.Character):FindFirstChildWhichIsA("Model")
end
local function vole(s, thief, victim, uid)
	local plot = s.Plot.GetPlot(victim)
	local slot
	for key, held in s.Data.Get(victim).Display do
		if held == uid then
			slot = tonumber(key)
		end
	end
	s.casse({ Kind = "Plot", Model = plot, WindowId = plot.Name, Breaker = thief })
	thief.Character.HumanoidRootPart.Position = plot:FindFirstChild(string.format("DisplaySlot_%02d", slot)).WorldPosition
	Attendre(0.2)
	local index = plot:GetAttribute("PlotIndex")
	s.demande("StealItem", thief, index, slot, "Begin")
	Attendre(s.shared("Config/PvP").StealGrabTime + 0.1)
	s.demande("StealItem", thief, index, slot, "End")
	Attendre(0.1)
end
local function depose(s, thief)
	local root, home = thief.Character.HumanoidRootPart, s.Plot.GetPlot(thief).Bounds.Position
	Attendre((root.Position - home).Magnitude / 15)
	root.Position = home
	Attendre(0.5)
end

-- Tout ce que les services posent sur un objet, en texte : classe, nom, pièce parente, ancrage, collisions, masse, place, taille, liens.
local function empreinte(root)
	local out = {}
	local function nombre(v)
		return string.format("%.4f,%.4f,%.4f", v.X, v.Y, v.Z)
	end
	for _, d in root:GetDescendants() do
		local line = `{d.ClassName} {d.Name} < {d.Parent.Name}`
		if d:IsA("BasePart") then
			line ..= ` a={d.Anchored} c={d.CanCollide} t={d.CanTouch} q={d.CanQuery} m={d.Massless} {nombre(d.Position)} {nombre(d.Size)}`
		elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") then
			line ..= ` {d.Part0 and d.Part0.Name} > {d.Part1 and d.Part1.Name}`
		elseif d:IsA("Attachment") then
			line ..= ` {nombre(d.CFrame.Position)}`
		end
		table.insert(out, line)
	end
	for k, v in root:GetAttributes() do
		if k ~= "OwnerUserId" and k ~= "CarrierUserId" then -- un compte neuf par parcours
			table.insert(out, `@{k}={v}`)
		end
	end
	table.sort(out)
	return out
end

local compte = 5000
-- Le même parcours avec un objet : exposé, tenu, rangé, porté, lâché, volé, déposé. Rend les modèles et leur empreinte.
local function parcours(version, id)
	local s = serveur(version)
	compte += 2 -- profils neufs : les sauvegardes sont communes à tous les serveurs du banc
	local ada, bob = entre(s, compte, "Ada"), entre(s, compte + 1, "Bob")
	Attendre(90) -- fin de la protection de chargement (ShopHiddenWhileLoading)
	local r = { s = s, ada = ada, bob = bob, empreintes = {} }
	local function note(name, model)
		r[name] = model
		r.empreintes[name] = if model then empreinte(model) else { "absent" }
	end
	note("expose", expose(s, ada, "x", id))
	s.Data.Get(ada).Items.y = objet(id)
	s.Held.Give(ada, "y")
	Attendre(0.2)
	r.outil = ada.Character:FindFirstChildOfClass("Tool")
	note("tenu", r.outil)
	r.listeTenu = if r.outil then joints(r.outil) else {}
	s.Held.Stow(ada)
	r.range = ada.Character:FindFirstChildOfClass("Tool") == nil
	s.Data.Get(ada).Items.y = nil
	r.prise = s.Carry.StartCarry(ada, payload(s, id))
	note("porte", porte(s, ada))
	r.listePorte = joints(s.Workspace)
	r.dropId = s.Carry.Drop(ada, vec(7, 0, 9))
	note("lache", if r.dropId then s.Workspace:FindFirstChild(r.dropId, true) else nil)
	vole(s, bob, ada, "x")
	r.volePorte = s.Carry.IsCarrying(bob)
	note("vole", porte(s, bob))
	r.listeVole = joints(s.Workspace)
	depose(s, bob)
	r.rangeChezBob = s.Data.Get(bob).Items.x ~= nil
	s.Held.Stow(bob)
	s.Display.PlaceAuto(bob, "x")
	Attendre(0.2)
	for _, d in s.Workspace:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("ItemUid") == "x" and d:GetAttribute("OwnerUserId") == bob.UserId and d:GetAttribute("DisplaySlot") ~= nil then
			note("reexpose", d)
		end
	end
	return r
end

-- 1. L'animal ----------------------------------------------------------------------------------------------------------------------------
local r = parcours("actuel", ANIMAL)
local s = r.s
if verifie(r.expose ~= nil, "exposé : modèle posé") then
	local root = trouve(r.expose, "Root")
	verifie(root.Anchored == true, "exposé : Root ancré")
	verifie(trouve(r.expose, "Fly").Anchored == true, "exposé : pièce reliée à rien ancrée")
	controle(r.expose, root, joints(r.expose), "exposé")
	local halo = r.expose:FindFirstChild("RarityHalo")
	verifie(halo == nil or halo.Anchored == true, "exposé : halo ancré, comme avant")
end
if verifie(r.tenu ~= nil, "tenu : outil en main") then
	local handle = trouve(r.tenu, "Handle")
	local seen = portees(handle, r.listeTenu)
	verifie(seen[trouve(r.tenu, "Root")] == 0, "tenu : Root soudé à la poignée")
	verifie(seen[trouve(r.tenu, "Fly")] == 0, "tenu : pièce reliée à rien soudée à la poignée")
	controle(r.tenu:FindFirstChildWhichIsA("Model"), handle, r.listeTenu, "tenu")
end
verifie(r.range, "rangé : plus d'outil en main")
local function porteBien(model, player, list, titre)
	if not verifie(model ~= nil, `{titre} : visuel présent`) then
		return
	end
	local head, root = player.Character:FindFirstChild("Head"), trouve(model, "Root")
	local seen = portees(head, list)
	local soude = false
	for _, d in root:GetChildren() do
		soude = soude or (d.ClassName == "Weld" and d.Part1 == root)
	end
	verifie(soude and seen[root] == 0, `{titre} : tenu par Root`)
	verifie(root.Anchored == false and seen[trouve(model, "Fly")] == 0, `{titre} : pièce reliée à rien soudée`)
	controle(model, head, list, titre)
end
-- Le portage est fini quand on regarde : ses liens ont été relevés pendant (listePorte, listeVole).
verifie(r.prise == true, "porté : prise acceptée")
porteBien(r.porte, r.ada, r.listePorte, "porté")
if r.porte then
	-- CarryAttachment à 1 stud au-dessus de Root (Body à 2, attache à −1) : c'est ce point qui se pose 0,25 stud au-dessus de la tête.
	local head = r.ada.Character:FindFirstChild("Head")
	local haut = trouve(r.porte, "Root").Position.Y + 1 * r.porte:GetScale() - head.Position.Y
	local attendu = head.Size.Y / 2 + s.shared("Config/Balance").Carry.HeadGap
	verifie(math.abs(haut - attendu) < 1e-6, "porté : CarryAttachment posé sur la tête", `{haut} pour {attendu}`)
end
if verifie(r.lache ~= nil, "lâché : objet au sol") then
	local root = trouve(r.lache, "Root")
	verifie(root.Anchored == true and trouve(r.lache, "Body").Anchored == false, "lâché : seul Root est ancré")
	controle(r.lache, root, joints(r.lache), "lâché")
end
verifie(r.volePorte == true, "volé : le voleur le porte")
porteBien(r.vole, r.bob, r.listeVole, "volé")
verifie(r.rangeChezBob, "volé : rangé chez le voleur au dépôt")
if verifie(r.reexpose ~= nil, "volé puis exposé : modèle posé") then
	controle(r.reexpose, trouve(r.reexpose, "Root"), joints(r.reexpose), "volé puis exposé")
end

-- 2. L'objet ordinaire : identique à la base, propriété par propriété ------------------------------------------------------------------
local neuf, base = parcours("actuel", ORDINAIRE), parcours("base", ORDINAIRE)
for _, name in { "expose", "tenu", "porte", "lache", "vole", "reexpose" } do
	local a, b = neuf.empreintes[name] or { "absent" }, base.empreintes[name] or { "absent" }
	local diff = nil
	for i = 1, math.max(#a, #b) do
		if diff == nil and a[i] ~= b[i] then
			diff = `{a[i]} / base {b[i]}`
		end
	end
	verifie(#b >= 5 and diff == nil, `ordinaire, {name} : identique à la base ({#b} lignes)`, diff)
end
verifie(trouve(neuf.expose, "Head").Anchored == true, "ordinaire, exposé : pièces ancrées")

-- 3. ItemJoints seul, avec de vraies rotations ------------------------------------------------------------------------------------------
do
	local R = {}
	R.__index = R
	local function rot(yaw, x, y, z) -- tour autour de Y (degrés), puis position
		return setmetatable({ yaw = yaw % 360, x = x, y = y, z = z }, R)
	end
	local function tourne(yaw, x, z)
		local c, n = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
		return c * x + n * z, -n * x + c * z
	end
	R.__mul = function(a, b)
		local x, z = tourne(a.yaw, b.x, b.z)
		return rot(a.yaw + b.yaw, a.x + x, a.y + b.y, a.z + z)
	end
	function R.Inverse(a)
		local x, z = tourne(-a.yaw, -a.x, -a.z)
		return rot(-a.yaw, x, -a.y, z)
	end
	function R.ToObjectSpace(a, b)
		return a:Inverse() * b
	end
	local chunk = assert(loadstring(SOURCES.actuel["shared/ItemJoints.luau"]))
	setfenv(chunk, setmetatable({ CFrame = { identity = rot(0, 0, 0, 0) } }, { __index = getfenv(0) }))
	local Joints = chunk()
	local model = node(s, "Model", "Essai")
	local p = {}
	for _, name in { "Root", "Body", "Tail", "Eye" } do
		p[name] = node(s, "MeshPart", name, model)
		p[name].Anchored = false
	end
	model.PrimaryPart = p.Root
	verifie(Joints.Driven(model) == nil, "sans Motor6D : pas articulé")
	local function motor(a, b, c0, c1)
		local m = node(s, "Motor6D", "M", model)
		m.Part0, m.Part1, m.C0, m.C1 = a, b, c0, c1
	end
	motor(p.Root, p.Body, rot(90, 0, 2, 0), rot(0, 0, 0, 0)) -- Body : 2 au-dessus, tourné de 90°
	motor(p.Tail, p.Body, rot(0, 0, 0, -3), rot(0, 0, 0, 0)) -- à l'envers : Body est à −3 en Z de Tail, donc Tail à +3 en Z de Body
	local colle = node(s, "WeldConstraint", "W", model)
	colle.Part0, colle.Part1 = p.Body, p.Eye
	p.Body._p.CFrame, p.Eye._p.CFrame = rot(180, 10, 0, 0), rot(180, 10, 0, 1) -- Eye à −1 en Z de Body, où que soit Body
	local places = Joints.Driven(model)
	local function place(name, x, y, z, yaw)
		local at = places[p[name]]
		verifie(at ~= nil and math.abs(at.x - x) + math.abs(at.y - y) + math.abs(at.z - z) < 1e-6 and math.abs(at.yaw - yaw) < 1e-6, `repos : {name}`, at and `{at.x} {at.y} {at.z} {at.yaw}`)
	end
	place("Body", 0, 2, 0, 90)
	place("Tail", 3, 2, 0, 90) -- +Z de Body tourné de 90° = +X de Root
	place("Eye", -1, 2, 0, 90)
	verifie(places[p.Root] == nil, "repos : Root n'est pas une pièce portée")
	p.Body.Anchored = true
	verifie(next(Joints.Driven(model, true)) == nil, "assemblage réel : Body ancré, plus rien n'est porté")
	model.PrimaryPart = nil
	verifie(Joints.Driven(model) == nil, "sans PrimaryPart : pas articulé")
end

-- 4. Côté joueur : le vrai ItemIdleController sur les modèles construits par les services ----------------------------------------------
-- Ecrits : pièces que le contrôleur replace. Le moteur (suivre) pose ensuite les pièces portées, avec la pose `leve` de la tête.
local function client(s, camera)
	local ecrits = {}
	s.Workspace._p.CurrentCamera = { CFrame = CFrame.new(camera), ViewportSize = { X = 0, Y = 0 }, FieldOfView = 70 }
	s.Workspace._p.BulkMoveTo = function(_, parts, cframes)
		for i, part in parts do
			ecrits[part] = true
			part.CFrame = cframes[i]
		end
	end
	return ecrits
end
do
	local x = r.reexpose
	local root = trouve(x, "Root")
	local repos = {}
	for _, part in pieces(x) do
		repos[part] = part.Position
	end
	trouve(x, "Leg").CFrame = CFrame.new(trouve(x, "Leg").Position + vec(0, -50, 0)) -- pose de la boucle en cours : ne doit pas compter
	-- Copie figée du socle « BEST ITEM » (VfxController) : toutes les pièces ancrées.
	local copie = x:Clone()
	for _, part in pieces(copie) do
		part.Anchored = true
	end
	copie.Name, copie.Parent = "RarestItem", s.Workspace
	trouve(copie, "Leg").CFrame = CFrame.new(repos[trouve(x, "Leg")])
	s.tag(copie, "RarestItem")
	local ecrits = client(s, repos[root] + vec(0, 0, 10))
	local Idle = s.module("client/Controllers/ItemIdleController")
	Idle.Start()
	Attendre(1)
	local n = 0
	for _, name in VU do
		n += if ecrits[trouve(x, name)] then 1 else 0
	end
	verifie(ecrits[root] == true and n == 0, "flottement : seul Root est écrit", n)
	verifie(ecrits[trouve(x, "Fly")] == true, "flottement : la pièce reliée à rien est déplacée aussi")
	-- Bas de l'objet visible : la jambe, son centre à 1 stud et sa demi-taille 0,5, à l'échelle de l'objet.
	local pose = Idle.GetPose(x)
	local attendu = s.shared("Config/DisplayMotion").FloatGap - 0.5 * x:GetScale()
	verifie(pose ~= nil and math.abs(pose.Lift - attendu) < 1e-6, "flottement : hauteur sans la pose de la boucle", pose and `{pose.Lift} pour {attendu}`)
	local monte, fly = root.Position.Y - repos[root].Y, trouve(x, "Fly")
	verifie(math.abs(monte - attendu) <= s.shared("Config/DisplayMotion").BobHeight + 1e-6 and math.abs(monte - (fly.Position.Y - repos[fly].Y)) < 1e-6, "flottement : Root à sa hauteur, la pièce libre avec lui", monte)
	local suivies = true
	for _, part in pieces(copie) do
		suivies = suivies and ecrits[part] == true
	end
	verifie(suivies, "copie figée du socle : toutes ses pièces suivent")
	local o = neuf.reexpose
	local ecrits2 = client(neuf.s, trouve(o, "Root").Position + vec(0, 0, 10))
	neuf.s.module("client/Controllers/ItemIdleController").Start()
	Attendre(1)
	local tous = true
	for _, part in pieces(o) do
		tous = tous and ecrits2[part] == true
	end
	verifie(tous, "ordinaire, flottement : toutes les pièces écrites, comme avant")
end

-- 5. Côté joueur : le vrai ItemLoopController, 20 animaux et 20 objets ordinaires ------------------------------------------------------
do
	local s = serveur("actuel")
	METHODS.LoadAnimation = function(self)
		return { Length = 6, TimePosition = 0, Play = function(t) t.joue = true end, Stop = function(t) t.joue = false end, Destroy = function() end }
	end
	local list = { animal = {}, ordinaire = {} }
	local function pose(genre, i, distance)
		local source = s.game:GetService("ReplicatedStorage").Assets.Items:FindFirstChild(s.Items.ById[if genre == "animal" then ANIMAL else ORDINAIRE].Asset)
		local copy = source:Clone()
		copy:PivotTo(CFrame.new(distance, 0, 0))
		copy.Parent = s.Workspace
		s.tag(copy, "DisplayItem")
		list[genre][i] = copy
	end
	for i = 1, 20 do
		pose("animal", i, 21 - i) -- du plus loin (20 studs) au plus près (1 stud)
		pose("ordinaire", i, 90)
	end
	pose("animal", 21, 60) -- au-delà de 50 studs, à portée d'un objet ordinaire (100)
	client(s, vec(0, 0, 0))
	local Loop = s.module("client/Controllers/ItemLoopController")
	Loop.Start()
	Attendre(1.2)
	verifie(Loop.GetStats().Tracked == 41, "boucle : 41 objets suivis", Loop.GetStats().Tracked)
	verifie(Loop.GetStats().Playing == 32, "boucle : 12 animaux au plus", Loop.GetStats().Playing)
	s.Workspace._p.CurrentCamera = { CFrame = CFrame.new(150, 0, 0) } -- ordinaires à 60 studs, animaux à 90 et plus
	Attendre(0.6)
	local ordinaires = Loop.GetStats().Playing
	verifie(ordinaires == 20, "boucle : objets ordinaires tous animés", ordinaires)
	for i = 1, 20 do
		list.ordinaire[i]:PivotTo(CFrame.new(900, 0, 0))
	end
	s.Workspace._p.CurrentCamera = { CFrame = CFrame.new(0, 0, 0) }
	Attendre(0.6)
	verifie(Loop.GetStats().Playing == 12, "boucle : 12 animaux sans les ordinaires", Loop.GetStats().Playing)
	for i = 9, 20 do -- les 12 plus proches (1 à 12 studs) s'en vont : les 8 autres prennent la place
		list.animal[i]:PivotTo(CFrame.new(900, 0, 0))
	end
	Attendre(0.6)
	verifie(Loop.GetStats().Playing == 8, "boucle : la place se libère pour les autres", Loop.GetStats().Playing)
	list.animal[20]:PivotTo(CFrame.new(1, 0, 0))
	for i = 1, 8 do
		list.animal[i]:PivotTo(CFrame.new(30 + i, 0, 0))
	end
	for i = 9, 19 do
		list.animal[i]:PivotTo(CFrame.new(40 + i / 10, 0, 0))
	end
	Attendre(0.6)
	local cache = s.shared("Anim/TrackCache")
	local function joue(model)
		local track = cache.Load(model.AnimationController.Animator, model.Animations.Boucle)
		return track.joue == true
	end
	-- 1 stud, puis 31 à 38 (8), puis les 3 premiers de 40,9 à 41,9 : 9e, 10e et 11e.
	verifie(joue(list.animal[20]) and joue(list.animal[1]) and joue(list.animal[8]) and joue(list.animal[11]), "boucle : les plus proches")
	verifie(not joue(list.animal[12]) and not joue(list.animal[19]) and not joue(list.animal[21]), "boucle : les plus loin au repos")
	list.animal[20]:Destroy()
	Attendre(0.6)
	verifie(joue(list.animal[12]), "boucle : animal retiré, le suivant s'anime")
end

if #Erreurs > 0 then
	verifie(false, "aucune erreur dans les scripts", Erreurs[1])
end
print(`{total} vérification(s), {echecs} échec(s)`)
