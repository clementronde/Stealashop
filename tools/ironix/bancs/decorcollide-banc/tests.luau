--!nocheck
-- Banc decorcollide (Cantin, 14/12 : « tout ce qui est stand de fruits, stand de t-shirts, stand fresh veg, les bancs,
-- tout ça, même les poteaux […] ça nous arrête net et on se fait attraper » ; précision : « tu ne dois pas retirer la
-- collision de tout »). Vrais Server/Services/DecorCollideService, Config/DecorCollide, Contract/Tags et
-- Config/DeepFreeze sur un faux Workspace : une map avec du petit décor (étals, bancs, mâts, lampadaires, jardinières)
-- et des pièces « jamais » (sol, murs, magasin PNJ tagué et ses enfants du contrat, parcelle, mur de nuit, pièce
-- d'un tag du contrat, décor douteux pas encore accordé : clôture, arbre, patinoire, abribus, roue du hub).
-- Passe BANC_PASS (run.sh) :
--   on   jeu DEV, valeurs du fichier (DecorNoCollide = false, DecorNoCollideDev = true) : seules les pièces du décor
--        retenu perdent CanCollide (CanQuery et CanTouch gardés), au Start et quand un modèle arrive après ;
--   off  jeu PROD, mêmes valeurs : rien ne change, aucune connexion.
-- Attentes en littéraux (noms des pièces, nombres comptés à la main dans l'arbre ci-dessous).
local PASS = BANC_PASS
local ON = PASS == "on"
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end

---------------------------------------------------------------- faux Roblox
local function Signal()
	local s = { fns = {}, connects = 0 }
	function s:Connect(fn)
		self.connects += 1
		local entry = { fn = fn, on = true }
		table.insert(self.fns, entry)
		return {
			Disconnect = function()
				entry.on = false
			end,
		}
	end
	function s:Fire(...)
		for _, e in table.clone(self.fns) do
			if e.on then
				e.fn(...)
			end
		end
	end
	function s:Live()
		local n = 0
		for _, e in self.fns do
			if e.on then
				n += 1
			end
		end
		return n
	end
	return s
end

local PART_CLASSES = { Part = true, MeshPart = true, UnionOperation = true }
local Inst = {}
Inst.__index = Inst
local function new(className, name, props)
	local i = setmetatable({
		ClassName = className,
		Name = name,
		Parent = nil,
		Kids = {},
		Tags = {},
		DescendantAdded = Signal(),
		ChildAdded = Signal(),
	}, Inst)
	if PART_CLASSES[className] then
		i.CanCollide = true
		i.CanQuery = true
		i.CanTouch = true
	end
	for k, v in props or {} do
		i[k] = v
	end
	return i
end
function Inst:IsA(c)
	return c == self.ClassName or c == "Instance" or (c == "BasePart" and PART_CLASSES[self.ClassName] == true)
end
function Inst:GetChildren()
	return table.clone(self.Kids)
end
function Inst:GetDescendants()
	local out = {}
	local function walk(node)
		for _, k in node.Kids do
			table.insert(out, k)
			walk(k)
		end
	end
	walk(self)
	return out
end
function Inst:IsDescendantOf(other)
	local node = self.Parent
	while node do
		if node == other then
			return true
		end
		node = node.Parent
	end
	return false
end
function Inst:FindFirstChild(name)
	for _, k in self.Kids do
		if k.Name == name then
			return k
		end
	end
	return nil
end
-- Comme Roblox : poser un parent déclenche ChildAdded du parent et DescendantAdded de chaque ancêtre, pour l'objet puis
-- pour chacun de ses descendants.
local function put(child, parent)
	child.Parent = parent
	table.insert(parent.Kids, child)
	parent.ChildAdded:Fire(child)
	local list = { child }
	for _, d in child:GetDescendants() do
		table.insert(list, d)
	end
	local node = parent
	while node do
		for _, d in list do
			node.DescendantAdded:Fire(d)
		end
		node = node.Parent
	end
	return child
end
-- Construction sans signaux (l'arbre de la place au chargement).
local function build(parent, className, name, props)
	local child = new(className, name, props)
	child.Parent = parent
	table.insert(parent.Kids, child)
	return child
end

---------------------------------------------------------------- monde et service
local function newWorld(features, isDev)
	local w = { waits = 0 }
	local Workspace = new("Workspace", "Workspace")
	w.Workspace = Workspace
	local CollectionService = {
		GetTags = function(_, inst)
			return table.clone(inst.Tags)
		end,
	}
	local function module(value)
		return { Value = value }
	end
	local configFolder = { DecorCollide = { Source = DECOR_SOURCE, Name = "DecorCollide" }, DeepFreeze = { Source = DEEPFREEZE_SOURCE, Name = "DeepFreeze" } }
	local liveFeatures = module({
		On = function(name)
			return features[name] == true or (isDev and features[name .. "Dev"] == true)
		end,
	})
	local Shared = {
		Config = configFolder,
		Contract = { Tags = { Source = TAGS_SOURCE, Name = "Tags" } },
		LiveFeatures = liveFeatures,
	}
	local ReplicatedStorage = { Shared = Shared }
	local services = { CollectionService = CollectionService, ReplicatedStorage = ReplicatedStorage, Workspace = Workspace }
	local env
	local loaded = {}
	local function load(m)
		if m.Value ~= nil then
			return m.Value
		end
		if loaded[m] == nil then
			local fn = assert(loadstring(m.Source, m.Name))
			local menv = setmetatable({ script = { Parent = configFolder } }, { __index = env })
			setfenv(fn, menv)
			loaded[m] = fn()
		end
		return loaded[m]
	end
	env = setmetatable({
		game = { GetService = function(_, name)
			return assert(services[name], name)
		end },
		task = {
			wait = function()
				w.waits += 1
			end,
		},
		print = function(...)
			w.printed = table.concat({ ... }, " ")
			if VERBOSE then
				print("[service]", ...)
			end
		end,
		require = load,
	}, { __index = _G })
	local fn = assert(loadstring(SERVICE_SOURCE, "DecorCollideService"))
	setfenv(fn, env)
	w.service = fn()
	return w
end

-- La map : décor retenu (D = doit perdre la collision) et pièces « jamais » (K = la garde).
local function makeMap(Workspace)
	local parts = { D = {}, K = {}, already = {} }
	local function P(parent, name, kind, props)
		local p = build(parent, "Part", name, props)
		if kind == "D" then
			table.insert(parts.D, p)
		elseif kind == "K" then
			table.insert(parts.K, p)
		end
		return p
	end
	local map = build(Workspace, "Folder", "Map")
	-- Zone 1 : sol, marché, rue
	local z1 = build(map, "Folder", "Zone_1")
	P(z1, "Ground", "K", { Size = 1 })
	local marche = build(z1, "Folder", "Marche")
	local etal = build(marche, "Model", "Etal_20")
	P(etal, "Table", "D")
	P(etal, "Pied", "D")
	P(etal, "Montant", "D")
	local fruit = P(etal, "Bien_Fruit", nil, { CanCollide = false }) -- déjà sans collision : jamais réécrite
	table.insert(parts.already, fruit)
	local banc = build(marche, "Model", "Banc")
	P(banc, "Seat", "D")
	P(banc, "Backrest", "D")
	local terrasse = build(marche, "Model", "Terrasse_Cafe")
	local parasol = build(terrasse, "Model", "Parasol")
	P(parasol, "Parasol_Mat", "D")
	P(terrasse, "Chaise", "D")
	local fanions = build(marche, "Model", "Fanions")
	P(fanions, "Mat_Fanions", "D")
	-- un étal qui contient une pièce d'un tag posé par le code (ShelfBox) : elle garde sa collision, pas ses voisines
	local etalTag = build(marche, "Model", "Etal_7")
	P(etalTag, "Planche", "D")
	P(etalTag, "Caisse", "K", { Tags = { "ShelfBox" } })
	local caddie = build(marche, "Model", "Caddie_Abri_1") -- hors de la règle : garde sa collision
	P(caddie, "Panier", "K")
	local street = build(z1, "Folder", "Street_Zone1")
	local lamp = build(street, "Model", "Lamp_S1")
	P(lamp, "Pole", "D")
	P(lamp, "Base", "D")
	P(lamp, "Bulb", "K", { Tags = { "NightLight" } }) -- tag du contrat : protégée
	local abri = build(street, "Model", "AbriBus_S") -- douteux, pas accordé : garde sa collision
	P(abri, "Toit", "K")
	local poubelle = build(build(street, "Folder", "Trottoir_Retrait"), "Model", "Poubelle_Retrait")
	P(poubelle, "Cuve", "D")
	P(poubelle.Parent, "Dalles_Retrait", "K") -- dalle voisine de la poubelle : sol
	-- Magasin PNJ tagué : enfants du contrat et un étal ou un lampadaire à l'intérieur gardent tout
	local store = build(z1, "Model", "STORE_Z1_Kiosque", { Tags = { "NPCStore" } })
	P(store, "Window", "K")
	P(store, "Door", "K")
	P(store, "Shutter", "K")
	P(store, "Bounds", "K")
	P(build(store, "Model", "Etal_Interieur"), "Comptoir", "K")
	P(build(store, "Model", "Lamp_Vitrine"), "Pole", "K")
	-- Arche de zone : tag du contrat sur un nom qui ressemble à un lampadaire
	P(z1, "Lamp_Gate", "K", { Tags = { "ZoneGate" } })
	-- Hub : jardin, parcelle, roue
	local hub = build(map, "Folder", "Hub")
	local garden = build(hub, "Model", "Garden")
	P(build(garden, "Model", "ENV_Prop_Bench"), "Seat", "D")
	P(build(garden, "Model", "ENV_Prop_LampPost"), "Post", "D")
	P(build(garden, "Model", "ENV_Prop_Planter_Marble", { Tags = { "WindSway" } }), "Pot", "D") -- WindSway ne protège pas
	P(build(garden, "Model", "ENV_Prop_Fence"), "Rail", "K") -- douteux : pas accordé
	P(build(garden, "Model", "ENV_Prop_Statue_Trophy"), "Statue", "K") -- douteux
	P(build(garden, "Model", "ENV_Nature_Tree_Oak", { Tags = { "WindSway" } }), "Trunk", "K") -- douteux
	P(build(garden, "Model", "ENV_Nature_Rock_Boulder"), "Rock", "K") -- douteux
	local plot = build(build(hub, "Folder", "Shops"), "Model", "PLOT_Shop_01", { Tags = { "PlayerPlot" } })
	P(build(plot, "Model", "Banc"), "Seat", "K") -- banc dans une parcelle : jamais
	P(build(plot, "Model", "Treadmill_Belt", { Tags = { "Treadmill" } }), "Belt", "K")
	P(build(hub, "Model", "ENV_Hub_Wheel"), "Base", "K")
	P(hub, "SafeZone", nil, { CanCollide = false, Tags = { "SafeZone" } })
	-- Entrée : mur de nuit
	local entry = build(map, "Folder", "Entry")
	P(build(entry, "Model", "NightWall", { Tags = { "NightWall" } }), "Bar", "K")
	-- Zone 3 : étals de Noël (pièces nommées Etal* dans un dossier Etals), patinoire et sapin (douteux)
	local z3 = build(build(build(map, "Folder", "Zone_3"), "Folder", "Z3_Decor"), "Folder", "Decor")
	local etals = build(z3, "Folder", "Etals")
	P(etals, "Etal0_couronnes_Comptoir", "D")
	P(etals, "Etal0_couronnes_Fond", "D")
	P(build(z3, "Folder", "Patinoire"), "Patinoire_Bande_1", "K")
	P(build(z3, "Folder", "Sapin"), "Sapin_Tronc", "K")
	-- Zone 5 : grappes (douteux)
	P(build(build(map, "Folder", "Zone_5"), "Folder", "Grappes"), "Tete", "K")
	-- Hors de la map : jamais
	P(build(Workspace, "Model", "Etal_Hors_Map"), "Table", "K")
	parts.map = map
	return parts
end

local function allCollide(list)
	for _, p in list do
		if p.CanCollide ~= true then
			return false, p.Name
		end
	end
	return true
end
local function noneCollide(list)
	for _, p in list do
		if p.CanCollide ~= false then
			return false, p.Name
		end
	end
	return true
end
local function queryTouchKept(list)
	for _, p in list do
		if p.CanQuery ~= true or p.CanTouch ~= true then
			return false, p.Name
		end
	end
	return true
end

local FILE = { DecorNoCollide = false, DecorNoCollideDev = true } -- valeurs du fichier (contrôlées en 5)
local IS_DEV = ON -- on : jeu DEV ; off : jeu PROD

---------------------------------------------------------------- 1. au démarrage
do
	local w = newWorld(FILE, IS_DEV)
	local parts = makeMap(w.Workspace)
	check(#parts.D == 17, "1.0 arbre du banc : 17 pièces de décor retenu (compte à la main)")
	check(#parts.K == 25, "1.0 arbre du banc : 25 pièces « jamais » (compte à la main)")
	w.service.Start()
	if ON then
		local ok, name = noneCollide(parts.D)
		check(ok, "1a allumé : chaque pièce du décor retenu sans collision" .. (name and (" (" .. name .. ")") or ""))
		local ok2, name2 = allCollide(parts.K)
		check(ok2, "1b allumé : aucune pièce « jamais » touchée (sol, magasin, parcelle, tags, décor douteux, hors map)" .. (name2 and (" (" .. name2 .. ")") or ""))
		local ok3, name3 = queryTouchKept(parts.D)
		check(ok3, "1c allumé : CanQuery et CanTouch gardés sur le décor" .. (name3 and (" (" .. name3 .. ")") or ""))
		check(parts.already[1].CanCollide == false, "1d pièce déjà sans collision : inchangée")
		check(w.printed ~= nil and string.find(w.printed, "17 pièce", 1, true) ~= nil, "1e sortie : 17 pièces coupées annoncées")
		check(parts.map.DescendantAdded:Live() == 1, "1f une seule connexion sur la map (pièces ajoutées ensuite)")
	else
		local ok, name = allCollide(parts.D)
		check(ok, "1a coupé : le décor garde sa collision, comme avant" .. (name and (" (" .. name .. ")") or ""))
		local ok2 = allCollide(parts.K)
		check(ok2, "1b coupé : rien d'autre ne change")
		check(parts.already[1].CanCollide == false, "1d coupé : pièce déjà sans collision inchangée")
		check(w.printed == nil, "1e coupé : aucune sortie")
		check(parts.map.DescendantAdded:Live() == 0 and w.Workspace.ChildAdded:Live() == 0, "1f coupé : aucune connexion")
	end
end

---------------------------------------------------------------- 2. modèles ajoutés après le démarrage
do
	local w = newWorld(FILE, IS_DEV)
	local parts = makeMap(w.Workspace)
	w.service.Start()
	local marche = parts.map:FindFirstChild("Zone_1"):FindFirstChild("Marche")
	-- un étal posé d'un bloc (modèle complet parenté d'un coup)
	local etal = new("Model", "Etal_99")
	local t = new("Part", "Table")
	t.Parent = etal
	table.insert(etal.Kids, t)
	local s = new("MeshPart", "Store")
	s.Parent = etal
	table.insert(etal.Kids, s)
	put(etal, marche)
	-- un banc posé vide, puis rempli pièce par pièce
	local banc = put(new("Model", "Banc"), marche)
	local seat = put(new("Part", "Seat"), banc)
	-- une pièce posée dans un dossier qui n'est pas du décor
	local mur = put(new("Part", "Mur"), marche)
	-- une copie de magasin PNJ (tag) avec un lampadaire dedans
	local store = new("Model", "STORE_Z9_Copie")
	store.Tags = { "NPCStore" }
	local lampIn = new("Model", "Lamp_Dedans")
	lampIn.Parent = store
	table.insert(store.Kids, lampIn)
	local pole = new("Part", "Pole")
	pole.Parent = lampIn
	table.insert(lampIn.Kids, pole)
	put(store, marche)
	-- un éclat ajouté dans le magasin d'origine
	local shard = put(new("Part", "Shard_01"), parts.map:FindFirstChild("Zone_1"):FindFirstChild("STORE_Z1_Kiosque"))
	if ON then
		check(t.CanCollide == false and s.CanCollide == false, "2a allumé : étal ajouté d'un bloc après le démarrage sans collision")
		check(seat.CanCollide == false, "2b allumé : pièce ajoutée dans un banc déjà posé sans collision")
		check(t.CanQuery == true and t.CanTouch == true, "2c allumé : CanQuery et CanTouch gardés")
	else
		check(t.CanCollide == true and s.CanCollide == true and seat.CanCollide == true, "2a coupé : décor ajouté ensuite garde sa collision")
		check(true, "2b coupé : (rien à suivre)")
		check(t.CanQuery == true and t.CanTouch == true, "2c coupé : CanQuery et CanTouch inchangés")
	end
	check(mur.CanCollide == true, "2d pièce ajoutée hors du décor : garde sa collision")
	check(pole.CanCollide == true, "2e lampadaire dans une copie de magasin PNJ (tag) : garde sa collision")
	check(shard.CanCollide == true, "2f pièce ajoutée dans un magasin PNJ : garde sa collision")
end

---------------------------------------------------------------- 3. map posée après le démarrage
do
	local w = newWorld(FILE, IS_DEV)
	w.service.Start()
	local holder = new("Workspace", "tmp")
	local parts = makeMap(holder)
	local map = parts.map
	-- on la détache de l'arbre de construction, puis on la pose dans le Workspace
	table.clear(holder.Kids)
	map.Parent = nil
	put(map, w.Workspace)
	if ON then
		check(noneCollide(parts.D), "3a allumé : map arrivée après le Start, décor sans collision")
		check(allCollide(parts.K), "3b allumé : map arrivée après le Start, pièces « jamais » intactes")
	else
		check(allCollide(parts.D), "3a coupé : map arrivée après le Start, rien ne change")
		check(allCollide(parts.K), "3b coupé : rien d'autre")
	end
end

---------------------------------------------------------------- 4. IsDecor (API pure) et interrupteurs
do
	local w = newWorld(FILE, true)
	local parts = makeMap(w.Workspace)
	local map = parts.map
	local okD, okK = true, true
	for _, p in parts.D do
		okD = okD and w.service.IsDecor(p, map)
	end
	for _, p in parts.K do
		okK = okK and not w.service.IsDecor(p, map)
	end
	check(okD, "4a IsDecor : vrai pour chaque pièce du décor retenu")
	check(okK, "4b IsDecor : faux pour chaque pièce « jamais »")
	check(not w.service.IsDecor(map:FindFirstChild("Zone_1"):FindFirstChild("Marche"):FindFirstChild("Etal_20"), map), "4c IsDecor : un modèle n'est pas une pièce")
	-- la variante Dev hors du DEV ne fait rien ; l'interrupteur PROD allume partout
	local w2 = newWorld({ DecorNoCollide = false, DecorNoCollideDev = true }, false)
	local p2 = makeMap(w2.Workspace)
	w2.service.Start()
	check(allCollide(p2.D), "4d DecorNoCollideDev hors du DEV : rien")
	local w3 = newWorld({ DecorNoCollide = true, DecorNoCollideDev = false }, false)
	local p3 = makeMap(w3.Workspace)
	w3.service.Start()
	check(noneCollide(p3.D) and allCollide(p3.K), "4e DecorNoCollide (PROD) : allumé partout, même règle")
	local w4 = newWorld({ DecorNoCollide = false, DecorNoCollideDev = false }, true)
	local p4 = makeMap(w4.Workspace)
	w4.service.Start()
	check(allCollide(p4.D), "4f les deux coupés dans le DEV : rien")
end

---------------------------------------------------------------- 5. sources
do
	local function flat(s)
		return (string.gsub(s, "%s+", " "))
	end
	local features = flat(FEATURES_SOURCE)
	check(string.find(features, "DecorNoCollide = false,", 1, true) ~= nil and string.find(features, "DecorNoCollideDev = true,", 1, true) ~= nil, "5a Config/Features : DecorNoCollide = false (C2), DecorNoCollideDev = true")
	check(string.find(TAGS_SOURCE, 'Tag = "NPCStore"', 1, true) ~= nil and string.find(TAGS_SOURCE, 'Tag = "WindSway"', 1, true) ~= nil, "5b Contract/Tags : NPCStore et WindSway au contrat")
	check(string.find(SERVICE_SOURCE, "Workspace/Map", 1, true) ~= nil and string.find(SERVICE_SOURCE, "GetFullName", 1, true) == nil, "5c service : aucune recherche par chemin complet")
end

print(`{checks} vérification(s), {fails} échec(s)`)
