--!nocheck
-- Banc v22partout (Cantin 16/12, ouverture v22b partout ; Features.UnboxCinemaEverywhere / UnboxCinemaEverywhereDev ;
-- Reveal/Everywhere, RevealController.beginV22). PASS, VERBOSE, SOURCES, BEGINV22_AVANT posés par run.sh, faux Roblox
-- d'a53 chargé avant. Attentes en littéraux.
--   A. Reveal/Everywhere (vrai module) : interrupteur, ouvertures sans magasin, hauteur de la caisse du film, côté dégagé
--      pour la caméra du film (rayons contre Workspace.Map, comme le film).
--   B. Choix de l'hôte : la vraie beginV22 d'aujourd'hui et celle de la base b16a0dc1 (beginv22-avant.txt), extraites et
--      jouées sur les mêmes ouvertures recensées, avec des faux pour le film et Reveal/Unbox. Coupé (off, prod) : les deux
--      font exactement la même chose. Allumé : seules les ouvertures sans magasin changent.
--   C. Exceptions et plafond : camions, fourgon et Fortune Vault n'envoient aucun RevealStarted (texte des services) ;
--      caisse et colis offerts finissent au plafond UnboxPlan.serverMaxSeconds, au moins 38,7 s (film 24,7 + sons 6 +
--      marge 8) quand le film partout est allumé (vrai UnboxPlan).
local ON = PASS == "on" or PASS == "prodon" -- prodon : jeu non DEV, fichier du dépôt (allumé depuis l'alignement du 17/12 tard)
local IS_DEV = PASS ~= "prod" and PASS ~= "prodon"

local function typeOf(v)
	local mt = getmetatable(v)
	if type(v) == "table" and type(mt) == "table" and mt.__type then
		return mt.__type
	end
	return type(v)
end
local function close(a, b)
	return a ~= nil and b ~= nil and math.abs(a - b) < 1e-3
end
local function sameDir(v, x, z)
	return v ~= nil and close(v.X, x) and close(v.Y, 0) and close(v.Z, z)
end

-- Arbre du jeu : ReplicatedStorage.Shared (sources shared/ de la copie de la passe), client Controllers/Reveal/Everywhere.
local sharedRoot = folder(ReplicatedStorage, "Shared")
local dirs = { [""] = sharedRoot }
local function dirFor(path)
	if dirs[path] then
		return dirs[path]
	end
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
function sharedModule(path, side)
	local current = sharedRoot
	for segment in string.gmatch(path, "[^/]+") do
		current = current:FindFirstChild(segment)
	end
	return requireModule(current, side or "client")
end
local controllers = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
-- Faux ShelfOpen/CinemaV22 : seules ses largeurs (le vrai fichier est relu plus bas : mêmes valeurs).
SOURCES["banc/CinemaV22"] = "return { Largeurs = { Common = 3.20, Uncommon = 10.04, Rare = 10.86, Epic = 10.92, Legendary = 11.70, Mythic = 11.94, Secret = 12.36 } }"
moduleScript(folder(controllers, "ShelfOpen"), "CinemaV22", "banc/CinemaV22")
local everywhereModule = moduleScript(folder(controllers, "Reveal"), "Everywhere", "client/Controllers/Reveal/Everywhere.luau")
-- Colis du film : BOX_Rare de 2 × 2 × 2 studs.
local boxes = folder(folder(ReplicatedStorage, "Assets"), "Boxes")
local boxModel = make("Model", { Name = "BOX_Rare" }, boxes)
boxModel.PrimaryPart = make("Part", { Name = "Body", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(0, 1, 0) }, boxModel)
-- Map : un grand sol (le colis posé dessus, en 0, 0, 0).
local map = folder(Workspace, "Map")
make("Part", { Name = "Sol", Size = Vector3.new(400, 1, 400), CFrame = CFrame.new(0, -0.5, 0) }, map)

local FEATURES = sharedModule("Config/Features")
local E = requireModule(everywhereModule, "client")

section("Interrupteur (" .. PASS .. ")")
check(FEATURES.UnboxCinemaEverywhere == (PASS == "on" or PASS == "prodon"), "UnboxCinemaEverywhere : true dans le dépôt (alignement du 17/12 tard ; avant : false, C2), false dans les passes off et prod")
check(FEATURES.UnboxCinemaEverywhereDev == (PASS ~= "off"), "UnboxCinemaEverywhereDev = " .. tostring(PASS ~= "off") .. " dans cette passe")
check(E.Enabled() == ON, "Everywhere.Enabled() = " .. tostring(ON))
check(E.On({ UnboxCinemaEverywhere = true, UnboxV22Fixes = true }, false) == true, "règle : X et UnboxV22Fixes → allumé")
check(E.On({ UnboxCinemaEverywhere = true, UnboxV22Fixes = false }, true) == false, "règle : sans UnboxV22Fixes (plafond du serveur) → éteint")
check(E.On({ UnboxCinemaEverywhereDev = true, UnboxV22FixesDev = true }, false) == false, "règle : variantes Dev hors du jeu DEV → éteint")
check(E.On({ UnboxCinemaEverywhereDev = true, UnboxV22FixesDev = true }, true) == true, "règle : variantes Dev dans le jeu DEV → allumé")
check(E.On(nil, true) == false, "règle : Features illisible → éteint")

section("Ouvertures sans magasin")
check(E.CrateShopId == "ExclusiveCrate", "ShopId de la caisse et des colis offerts : ExclusiveCrate (Config/Monetization.Crate.Reveal)")
check(string.find(SOURCES["shared/Config/Monetization.luau"], '\t\t\tShopId = "ExclusiveCrate",', 1, true) ~= nil, "Config/Monetization : Crate.Reveal.ShopId = \"ExclusiveCrate\"")
check(E.Loose("ExclusiveCrate") == true, "caisse exclusive, lots, colis offerts, roue : sans magasin")
for _, id in { "STORE_Z1_Superette", "Z3_Bijouterie", "Truck_3", "Truck_ArmoredVan_1", "Truck_Fortune_2", "Truck_ItemRain", "" } do
	check(E.Loose(id) == false, "ShopId « " .. id .. " » : pas une ouverture sans magasin")
end
check(E.Loose(nil) == false, "ShopId absent : pas une ouverture sans magasin")
local film = SOURCES["client/Controllers/ShelfOpen/CinemaV22.luau"]
check(string.find(film, "\nlocal LARGEURS={Common=3.20,Uncommon=10.04,Rare=10.86,Epic=10.92,Legendary=11.70,Mythic=11.94,Secret=12.36}\n", 1, true) ~= nil
	and string.find(film, "\nCinemaV22.Largeurs=LARGEURS\n", 1, true) ~= nil, "vrai film : largeurs du faux CinemaV22 identiques, exportées")
check(string.find(film, "local cf=base*CFrame.lookAt(Vector3.new(-1.75,4.2,-9.6),Vector3.new(0,1.8,0))", 1, true) ~= nil, "vrai film : caméra à base × lookAt((-1,75 ; 4,2 ; -9,6), (0 ; 1,8 ; 0))")
check(string.find(film, "local haut,cible=LARGEURS[q.boite]*box:GetExtentsSize().Y/(1.08*box:GetExtentsSize().X),1.08", 1, true) ~= nil, "vrai film : hauteur de la caisse = largeur × Y / (1,08 × X)")
check(string.find(film, "            assert(not hit or hit.Instance.Transparency>.94,\"Obstacle dans l'allée\")", 1, true) ~= nil
	and string.find(film, "    param.FilterDescendantsInstances={workspace.Map}", 1, true) ~= nil, "vrai film : sans dégagement, arrêt sur une pièce visible de Workspace.Map")
-- La caisse exclusive : ses objets sont exclusifs, et le vrai film (Options, puis son assert) les refuse.
local SCENE = SOURCES["client/Controllers/ShelfOpen/CinemaV22Scene.luau"]
check(string.find(SCENE, "\tif not (item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly) then\n\t\treturn nil, \"objet hors tirage\"\n\tend\n", 1, true) ~= nil
	and string.find(film, "    assert(not f.OutOfDraw and not f.Exclusive and not f.TutorialOnly,id)", 1, true) ~= nil, "vrai film : objet exclusif refusé (CinemaV22Scene.Options, assert de la démo)")
do
	local Items = sharedModule("Config/Items")
	-- Config/Monetization ne se charge pas sur le faux Roblox (Config/Boosts) : sa liste Crate.Items est lue comme du texte.
	-- Deux listes depuis L-985 (ExclusiveCrateFive, Cantin 22/12, éteint) : 5 objets, ou les 6 d'avant.
	local five, six = string.match(SOURCES["shared/Config/Monetization.luau"], "\n\t\tItems = %(if CRATE_FIVE\n\t\t\tthen {\n(.-)\n\t\t\t}\n\t\t\telse {\n(.-)\n\t\t\t}%) :: { string },")
	for want, list in { [5] = five or "", [6] = six or "" } do
		local n, exclusive = 0, 0
		for id in string.gmatch(list, "\"([%w_]+)\"") do
			n += 1
			local def = Items.ById[id]
			if def and def.Exclusive == true then
				exclusive += 1
			end
		end
		check(n == want and exclusive == want, `caisse exclusive : ses {want} objets sont exclusifs ({exclusive} sur {n})`)
	end
end
check(close(E.Height("Rare"), 10.0556), "hauteur de la caisse Rare (2 × 2 × 2) : 10,0556")
check(E.Height("Divine") == nil, "rareté sans largeur dans le film : nil")

section("Côté dégagé pour la caméra du film")
local O, AISLE = Vector3.new(0, 0, 0), Vector3.new(1, 0, 0)
local base = E.Spot(O, AISLE, 3)
check(base ~= nil and sameDir(base.LookVector, 1, 0) and close((base.Position - O).Magnitude, 0), "terrain dégagé : face à l'allée, au point d'Unbox.Place")
local front = make("Part", { Name = "MurDevant", Size = Vector3.new(1, 20, 40), CFrame = CFrame.new(5, 10, 0) }, map)
base = E.Spot(O, AISLE, 3)
check(base ~= nil and sameDir(base.LookVector, -1, 0), "mur entre la caisse et la caméra : demi-tour")
front.Transparency = 1
base = E.Spot(O, AISLE, 3)
check(base ~= nil and sameDir(base.LookVector, 1, 0), "mur invisible (Transparency 1, comme le film) : face à l'allée")
front.Parent = Workspace
front.Transparency = 0
base = E.Spot(O, AISLE, 3)
check(base ~= nil and sameDir(base.LookVector, 1, 0), "pièce hors de Workspace.Map (comme le film) : face à l'allée")
front.Parent = map
local back = make("Part", { Name = "MurDerriere", Size = Vector3.new(1, 20, 40), CFrame = CFrame.new(-5, 10, 0) }, map)
base = E.Spot(O, AISLE, 3)
check(base ~= nil and math.abs(base.LookVector.X) < 1e-3 and close(math.abs(base.LookVector.Z), 1), "devant et derrière bouchés : quart de tour")
local left = make("Part", { Name = "MurGauche", Size = Vector3.new(40, 20, 1), CFrame = CFrame.new(0, 10, 5) }, map)
local right = make("Part", { Name = "MurDroite", Size = Vector3.new(40, 20, 1), CFrame = CFrame.new(0, 10, -5) }, map)
check(E.Spot(O, AISLE, 3) == nil, "enclos de quatre murs : nil (l'ouverture d'aujourd'hui)")
for _, p in { front, back, left, right } do
	p.Parent = nil
end
local pillar = make("Part", { Name = "Pilier", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(9.6, 4.2, -1.75) }, map)
base = E.Spot(O, AISLE, 3)
check(base ~= nil and sameDir(base.LookVector, -1, 0), "caméra du film dans un pilier : demi-tour")
pillar.Parent = nil
check(E.Spot(O, Vector3.new(0, 1, 0), 3) == nil, "allée verticale : nil")
check(E.Spot(O, AISLE, nil) == nil, "hauteur inconnue : nil")

section("Choix de l'hôte (beginV22 d'aujourd'hui et de la base)")
local RC = SOURCES["client/Controllers/RevealController.luau"]
local function extract(text, name)
	local s = string.find(text, "\nlocal function " .. name .. "(", 1, true)
	assert(s, "fonction " .. name .. " introuvable")
	local e = string.find(text, "\nend\n", s, true)
	return string.sub(text, s + 1, e + 4)
end
local nowText = extract(RC, "beginV22")
local avantText = BEGINV22_AVANT
check(string.find(avantText, "or store == nil or scene.direct then", 1, true) ~= nil, "base b16a0dc1 : sans magasin, jamais de film")
check(string.find(RC, "\nlocal Everywhere: any = (function(): any\n\tlocal module = RevealFolder:FindFirstChild(\"Everywhere\")", 1, true) ~= nil, "RevealController : Reveal/Everywhere chargé (protégé)")
check(string.find(RC, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui\n\tif scene.v22 then\n\t\treturn\n\tend\n\tbeginChest(", 1, true) ~= nil,
	"begin : beginV22 puis, sans film, beginChest et la suite d'aujourd'hui")
check(string.find(nowText, "\tscene.maxT = CinemaV22Scene.MaxSeconds\n", 1, true) ~= nil, "beginV22 : plafond du client = celui du film (CinemaV22Scene.MaxSeconds)")

local V22_ON = FEATURES.UnboxCinemaV22 == true or (FEATURES.UnboxCinemaV22Dev == true and IS_DEV)
local EXCLUSIVE = "EXCL_Crown"
local rec
local fakeFilm = {
	MaxSeconds = 60,
	Enabled = function()
		return V22_ON
	end,
	Options = function(input)
		rec.options += 1
		rec.input = input
		if input.ItemId == EXCLUSIVE then
			return nil, "objet hors tirage"
		end
		return { base = input.Base }, nil
	end,
	Start = function(options)
		rec.started += 1
		rec.base = options.base
		return { fini = false }
	end,
}
local fakeUnbox = {
	Place = function(ctx)
		rec.place += 1
		return Vector3.new(0, 0, 0), Vector3.new(1, 0, 0)
	end,
}
local fakePlan = { parse = function(text) return if text then { Steps = { { Rarity = "Rare" } }, Odds = 10 } else nil end }
local signal = { Connect = function() return { Disconnect = function() end } end }
local fakePlayer = { Character = nil, CharacterRemoving = signal }
local header = "local CinemaV22Scene, Unbox, UnboxPlan, Everywhere, taggedIn, SHELF_BOX_TAG, fxFolder, sayOnce, scaleOf, localPlayer, takeCamera, HudMask, Reveal, finish, hideLocal, typeof = ...\n"
local function load(text, label, everywhere)
	local fn = assert(loadstring(header .. text .. "return beginV22\n", "=" .. label))
	return fn(fakeFilm, fakeUnbox, fakePlan, everywhere,
		function() return nil end, "ShelfBox",
		function() return Workspace end,
		function(key) rec.said[key] = true end,
		function() return nil end,
		fakePlayer,
		function() end,
		{ Push = function() end },
		{ MaskKey = "Reveal", KeepScreens = {} },
		function() end,
		function() end,
		typeOf)
end
local beginNow = load(nowText, "beginV22 (aujourd'hui)", E)
local beginAvant = load(avantText, "beginV22 (base b16a0dc1)", nil)

local SHOP = make("Model", { Name = "STORE_Z1_Superette" }, Workspace)
local function play(fn, case)
	rec = { options = 0, started = 0, place = 0, said = {}, base = nil, input = nil }
	local scene = {
		payload = { ShopId = case.shop, RevealId = case.id, Plan = "P", ItemId = case.item or "ITM_Z1_Rubber_Duck", Weight = 10 },
		store = case.store,
		slot = "ShelfSlot_01",
		opener = case.opener ~= false,
		pick = case.pick == true,
		handed = case.handed,
		direct = case.direct == true,
		connections = {},
	}
	local ok, err = pcall(fn, scene, CFrame.new(0, 0, -4), Vector3.new(1, 0, 0))
	return { ok = ok, err = err, options = rec.options, started = rec.started, place = rec.place, base = rec.base, said = rec.said, input = rec.input }
end

-- Recensement des ouvertures qui envoient RevealStarted (ShopId, RevealId comme les services) et ce qu'on attend allumé.
local CASES = {
	{ name = "colis de rayon (StoreHeistService)", shop = "STORE_Z1_Superette", id = "R1", store = SHOP, film = true },
	{ name = "colis de rayon après le crochetage (handOverPick)", shop = "STORE_Z1_Superette", id = "R2", store = SHOP, handed = { lucks = { [0] = 1, 2 } }, film = true },
	{ name = "colis de rayon, admin ForceNextUnbox (même chemin)", shop = "STORE_Z1_Superette", id = "R3", store = SHOP, film = true },
	{ name = "colis de rayon, magasin pas chargé chez l'ouvreur", shop = "Z3_Bijouterie", id = "R4", store = nil, film = false },
	{ name = "caisse exclusive ×1 (Crate1, objet exclusif)", shop = "ExclusiveCrate", id = "Crate1", item = EXCLUSIVE, film = false, tried = true },
	{ name = "caisse exclusive, lot ×3 ou ×10 (Crate2, CrateEachReveal)", shop = "ExclusiveCrate", id = "Crate2", item = EXCLUSIVE, film = false, tried = true },
	{ name = "colis du jour (RewardService, Gift1)", shop = "ExclusiveCrate", id = "Gift1", film = true, loose = true },
	{ name = "colis du temps de jeu (RewardService, Gift2)", shop = "ExclusiveCrate", id = "Gift2", film = true, loose = true },
	{ name = "colis de la semaine (RewardService, Gift3)", shop = "ExclusiveCrate", id = "Gift3", film = true, loose = true },
	{ name = "colis de la roue (WheelService, Gift4)", shop = "ExclusiveCrate", id = "Gift4", film = true, loose = true },
	{ name = "colis offert pendant le tuto (TutorialDirectRoll)", shop = "ExclusiveCrate", id = "Gift5", direct = true, film = false },
	{ name = "colis de rayon pendant le tuto (TutorialDirectRoll)", shop = "STORE_Z1_Superette", id = "R5", store = SHOP, direct = true, film = false },
	{ name = "scène de crochetage (RevealPick)", shop = "STORE_Z1_Superette", id = "R6", store = SHOP, pick = true, film = false },
	{ name = "spectateur d'un colis offert", shop = "ExclusiveCrate", id = "Gift6", opener = false, film = false },
	{ name = "camion largué (si un RevealStarted arrivait sans rayon)", shop = "Truck_3", id = "T1", store = nil, film = false },
	{ name = "fourgon blindé (idem)", shop = "Truck_ArmoredVan_1", id = "T2", store = nil, film = false },
	{ name = "Fortune Vault (idem)", shop = "Truck_Fortune_1", id = "T3", store = nil, film = false },
}
for _, case in CASES do
	local now = play(beginNow, case)
	local avant = play(beginAvant, case)
	check(now.ok and avant.ok, case.name .. " : joué sans erreur" .. (if now.ok then "" else " (" .. tostring(now.err) .. ")"))
	if not V22_ON then
		check(now.started == 0 and now.options == 0 and avant.started == 0 and avant.options == 0, case.name .. " : film v22b éteint, jamais consulté (comme avant)")
	elseif ON and case.loose then
		check(avant.started == 0 and avant.options == 0, case.name .. " : base, jamais le film")
		check(now.started == 1 and now.options == 1, case.name .. " : allumé, le film v22b")
		check(now.base ~= nil and sameDir(now.base.LookVector, 1, 0), case.name .. " : film posé au point d'Unbox.Place, face à l'allée dégagée")
		check(now.input ~= nil and now.input.Store == nil and now.input.ShelfBox == nil, case.name .. " : ni magasin ni colis de rayon donnés au film (son contrôle d'obstacle à lui)")
	elseif ON and case.tried then
		check(avant.options == 0, case.name .. " : base, jamais le film")
		check(now.options == 1 and now.started == 0, case.name .. " : allumé, le film refuse l'objet exclusif → l'ouverture d'aujourd'hui")
	else
		local want = if case.film and not case.loose then 1 else 0
		check(now.started == want and avant.started == want, case.name .. " : film " .. (if want == 1 then "joué" else "pas joué") .. ", comme avant")
		check(now.options == avant.options and now.place == avant.place, case.name .. " : mêmes appels que la base (Options " .. avant.options .. ", Place " .. avant.place .. ")")
		if want == 1 then
			check(now.base ~= nil and avant.base ~= nil and cfClose(now.base, avant.base), case.name .. " : même base de scène que la base")
		end
	end
end
if V22_ON and ON then
	-- Colis offert dans un enclos : aucun côté dégagé → l'ouverture d'aujourd'hui, avec un message.
	local walls = {}
	for _, spec in { { 5, 0, 1, 40 }, { -5, 0, 1, 40 }, { 0, 5, 40, 1 }, { 0, -5, 40, 1 } } do
		table.insert(walls, make("Part", { Name = "Enclos", Size = Vector3.new(spec[3], 20, spec[4]), CFrame = CFrame.new(spec[1], 10, spec[2]) }, map))
	end
	local r = play(beginNow, { shop = "ExclusiveCrate", id = "Gift9" })
	check(r.ok and r.started == 0 and r.options == 0 and r.said["v22:spot"] == true, "colis offert dans un enclos : pas de film, message « aucun côté dégagé », l'ouverture d'aujourd'hui")
	for _, w in walls do
		w.Parent = nil
	end
	-- Mur devant : la scène du film tourne (demi-tour), le film reste le même.
	local wall = make("Part", { Name = "MurDevant", Size = Vector3.new(1, 20, 40), CFrame = CFrame.new(5, 10, 0) }, map)
	r = play(beginNow, { shop = "ExclusiveCrate", id = "Gift10" })
	check(r.started == 1 and r.base ~= nil and sameDir(r.base.LookVector, -1, 0), "colis offert, mur côté allée : film posé en demi-tour")
	wall.Parent = nil
end

section("Exceptions et plafond du serveur")
local SH = SOURCES["server/Services/StoreHeistService.luau"]
check(string.find(SH, "\nlocal function singleBoxReveal(store: Store): boolean\n\treturn not store.Event\nend\n", 1, true) ~= nil, "StoreHeistService : rayon d'événement → pas de cinématique")
check(string.find(SH, "\tif singleBoxReveal(slot.Store) then\n\t\tstartReveal(player, slot, box) -- vague 62 : tout est tiré maintenant, puis la cinématique\n\telse\n\t\tstartOpening(player, slot, box)\n\tend\n", 1, true) ~= nil,
	"StoreHeistService : rayon d'événement → startOpening (aucun RevealStarted)")
check(string.find(SH, "\t\tEvent = true,\n", 1, true) ~= nil, "StoreHeistService.AddEventShelf : store.Event = true")
check(string.find(SOURCES["server/Services/TruckEventService.luau"], "local storeId = `Truck_{truck.Number}`", 1, true) ~= nil
	and string.find(SOURCES["server/Services/TruckEventService.luau"], "local storeId = `Truck_{c.Number}`", 1, true) ~= nil, "camions : rayons d'événement Truck_<n>")
check(string.find(SOURCES["server/Services/ArmoredVanService.luau"], 'local DROP_PREFIX = "Truck_ArmoredVan_"', 1, true) ~= nil, "fourgon blindé : rayon d'événement Truck_ArmoredVan_")
check(string.find(SOURCES["server/Services/FortuneTowerService.luau"], 'local STORE_PREFIX = "Truck_Fortune_"', 1, true) ~= nil, "Fortune Vault : rayon d'événement Truck_Fortune_")
local MS = SOURCES["server/Services/MonetizationService.luau"]
check(string.find(MS, "\t\t\tmaxSeconds = plans.serverMaxSeconds(def.Rarity, \"Small\", #parsed.Steps)\n", 1, true) ~= nil, "caisse et colis offerts : plafond UnboxPlan.serverMaxSeconds")
check(string.find(MS, "\ttask.delay(maxSeconds, function()\n\t\tfinishCrateReveal(reveal, \"plafond de temps\")\n\tend)\n", 1, true) ~= nil, "caisse et colis offerts : fin au plafond, sinon au RevealDone du film")
check(string.find(MS, "\t\tid = `{kind}{crateRevealCount}`,\n", 1, true) ~= nil, "MonetizationService : RevealId Crate<n> ou Gift<n>")
local UnboxPlan = sharedModule("UnboxPlan")
local lowest = math.huge
for _, rarity in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	for n = 1, 3 do
		lowest = math.min(lowest, UnboxPlan.serverMaxSeconds(rarity, "Small", n))
	end
end
if E.Enabled() then
	check(lowest >= 38.7 - 1e-6, string.format("film partout allumé : plafond du serveur ≥ 38,7 s pour toute caisse (le plus court : %.1f s)", lowest))
else
	check(lowest > 0, string.format("film partout éteint : plafond d'avant (le plus court : %.1f s)", lowest))
end

summary("banc v22partout " .. PASS)
