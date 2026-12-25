--!nocheck
-- Banc offresuncoup (L-817, L-905). Scénarios et bouchons : run.sh. Attendus écrits à la main : 30 min = 1800 s ; 19 R$ (Lock 30 min
-- et porte) ; Ids de banc 9201 (verrou), 9202 (porte), 9203 (vitrine), 9204 (Quick Grab, 3 prises de banc).

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local SERVICE = "server/Services/ContextOfferService.luau"
local MONEY = "server/Services/MonetizationService.luau"
local WINDOW = "server/Services/WindowService.luau"
local PVP = "server/Services/PvPService.luau"
local CONFIG = "shared/Config/Monetization.luau"
-- [nom] = { passe, fichier, avant, après, … }
local MUTANTS = {
	-- reçus
	cumul = { "on", SERVICE, "math.max(0, math.floor(finite(paid[offer.Key]))) + uses", "uses" },
	deuxfois = { "on", SERVICE, '{offer.Key} écrit, mais {err}`)', '{offer.Key} écrit, mais {err}`) error(err)' },
	refus = { "on", MONEY, "if ok ~= true then\n\t\terror(`ContextOfferService", "if false then\n\t\terror(`ContextOfferService" },
	ventecoupee = { "vente", MONEY, "for _, offer in Monetization.ContextOffers do", "for _, offer in if Monetization.ContextOfferFor(\"DoorSmash\") then Monetization.ContextOffers else {} do" },
	effetcoupe = { "off", MONEY, "elseif not service.IsOn() then\n\t\treturn \"offres selon", "elseif false then\n\t\treturn \"offres selon" },
	verroucoupe = { "verrou", MONEY, "return MonetizationService.Lock10.problem(player, offer.Product)", "return nil" },
	-- un coup
	gratuit = { "on", SERVICE, "paid[key] = if left > 0 then left else nil", "local _ = left" },
	toutprendre = { "on", SERVICE, "ContextOfferService.Uses(player, key) - 1", "0" },
	sanseffet = { "on", WINDOW, "damage = window.HP\n", "damage = damage\n" },
	gaspille = { "on", WINDOW, "and damage < window.HP then\n\t\tlocal ok, taken", "then\n\t\tlocal ok, taken" },
	evenement = { "on", WINDOW, 'if window.Kind ~= "Event" and damage < window.HP', "if damage < window.HP", SERVICE, "local key = ONE_HIT[kind]\n", 'local key = ONE_HIT[kind]\n\t\tif kind == "Event" then return true end\n' },
	avantrefus = { "on", WINDOW, "\tif not gatesAllow(player, window) then\n\t\treturn\n\tend\n", "\tlocal _, early = pcall(WindowService.TakeOneHit, player, window.Kind, window.Model, 1)\n\tif not gatesAllow(player, window) and not early then\n\t\treturn\n\tend\n" },
	protege = { "on", PVP, "\t\tif beginnerSafe(victim) then\n\t\t\tnotice(player, \"BeginnerSafe\"", "\t\tif false then\n\t\t\tnotice(player, \"BeginnerSafe\"" },
	confondu = { "on", SERVICE, 'Plot = "DoorSmash", NPC = "WindowSmash"', 'Plot = "DoorSmash", NPC = "DoorSmash"' },
	tuto = { "on", SERVICE, "ContextOfferService.Uses(player, key) > 0 and not Monetization.TutorialNoPaidOffers(player)", "ContextOfferService.Uses(player, key) > 0" },
	offsert = { "off", SERVICE, "local paid = if ContextOfferService.IsOn() then paidOf(player) else nil", "local paid = paidOf(player)" },
	-- Quick Grab
	portee = { "on", PVP, "PvPService.QuickGrab(player, false, plot) and stealRefusal(player, plot, slotIndex) == nil then", "PvPService.QuickGrab(player, false, plot) then" },
	prise = { "on", PVP, "\tif hold.Quick then\n\t\tPvPService.QuickGrab(player, true, plot)", "\tif false then\n\t\tPvPService.QuickGrab(player, true, plot)" }, -- L-1051 : dépense dans takeHeld
	rate = { "on", PVP, "\tif thefts[player] == nil then\n\t\treturn -- pas pris", "\tif thefts[player] == nil then\n\t\tif hold.Quick then PvPService.QuickGrab(player, true, plot) end\n\t\treturn -- pas pris" },
	sol = { "on", PVP, "if PvPService.QuickGrab(player, false, plot) then -- L-905 (floor", "if false then -- L-905 (floor" },
	fileattend = { "file", PVP, "if firstComeOn() and behindAnother(hold", "if firstComeOn() and not hold.Quick and behindAnother(hold" }, -- L-1051 : passe devant
	filedepense = { "file", PVP, "\t\thold.Done = true\n", "\t\thold.Done = true\n\t\tif hold.Quick then PvPService.QuickGrab(player, true, hold.Plot) end\n" },
	-- verrou
	perdu = { "on", SERVICE, "if owed - left > 1 then", "if false then" },
	repose = { "on", SERVICE, "arm(player, plot, owed - left)", "arm(player, plot, 1800)" },
	compte = { "on", SERVICE, "paid[LOCK_FIELD] = if owed > 0 then owed else nil", "local _ = owed" },
	panne = { "on", SERVICE, "if left > before + seconds - 1 then", "if true then" },
	megalock = { "on", SERVICE, "owed = math.min(owed, endAt - Workspace:GetServerTimeNow())", "owed = math.min(owed, endAt - Workspace:GetServerTimeNow(), lockLeft(plot))" },
	megaretire = { "on", SERVICE, "if owed - left > 1 then", "if endAt == nil and owed - left > 1 then" },
	rallume = { "on", SERVICE, "\tsyncLock(player, on)\n", "\tif on then syncLock(player, on) else lockEnds[player] = nil end\n" },
	rallumefin = { "on", SERVICE, "if on or wasOn or next(lockEnds) ~= nil then", "if on or wasOn then" },
	-- cible et limites
	cible = { "on", SERVICE, "\t\t\tor not aimedAt(player, key, model)\n", "" },
	cibleproprio = { "on", SERVICE, " and aim.Owner == PlotService.GetOwner(model)", "" },
	entamee = { "on", SERVICE, "\t\t\tor share < ContextOffers.MinTargetHP\n", "" },
	offreentamee = { "on", SERVICE, "or model == nil or share < ContextOffers.MinTargetHP then", "or model == nil then" },
	attributperdu = { "on", SERVICE, "pcall(publish :: any, player) -- une", "true, publish(player) -- une" },
	offreautrevitrine = { "on", WINDOW, 'or (window.Kind == "NPC" and startedElsewhere(player, window, true))', "" },
	offrebraquage = { "on", SERVICE, " or StoreHeistService.BusyElsewhere(player, model)", "" },
	offredeguise = { "on", SERVICE, "DisguiseService.IsDisguised(player) or ", "" },
	lockbouclier = { "on", SERVICE, "\t\tand BaseShield.Left(own, Workspace:GetServerTimeNow()) <= 0\n", "" },
	lockdebutant = { "on", SERVICE, "\t\tand not PvPService.IsBeginnerProtected(player)\n", "" },
	a19 = { "on", SERVICE, "and (LIMITS.OneLock == 0 or lockLeft(own) <= 0)", "" },
	a20 = { "on", SERVICE, "return last ~= nil and", "return false and" },
	a20offre = { "on", SERVICE, " or limited(player, key, model) then\n\t\treturn true", " then\n\t\treturn true" },
	a21 = { "on", SERVICE, "+ LIMITS.WindowZonesAbove", "+ 99" },
	a22 = { "on", SERVICE, "return ready(player, QUICK_GRAB) and ContextOffers.QuickGrabHere(plot)", "return ready(player, QUICK_GRAB)" },
	a22casse = { "on", SERVICE, "if smashing == info.Model then true else nil", "if smashing ~= nil then true else info.Model:GetAttribute(ContextOffers.SmashedAttribute)" },
	a22client = { "on", "shared/Config/ContextOffers.luau", "plot ~= nil and ContextOffers.QuickGrabHere(plot) then 0", "plot ~= nil then 0" },
	zero19 = { "libre", SERVICE, "LIMITS.OneLock == 0 or ", "" },
	zero21 = { "libre", SERVICE, "elseif LIMITS.WindowZonesAbove == 0 then", "elseif false then" },
	zero22 = { "libre", "shared/Config/ContextOffers.luau", "ContextOffers.Limits.NoQuickGrabAfterSmash == 0 or ", "" },
	invite = { "on", "client/Controllers/PvPController.luau", "\t\t\tprompt.HoldDuration = state.Hold\n", "" },
	invitedebut = { "on", "client/Controllers/PvPController.luau", 'if prompt.HoldDuration > 0 then "End" else "Begin"', '"End"' },
	-- propositions
	vendu = { "vente", CONFIG, "if switchOn(offer.Feature) and offer.Id", "if offer.Id" },
	id0 = { "id0", CONFIG, "offer.Id ~= 0 and offer.Price > 0", "offer.Price > 0" },
	prix0 = { "prix0", CONFIG, "and offer.Price > 0 and offer.Uses ~= 0", "" },
	offreverrou = { "on", SERVICE, "return lockLeft(model) > 0\n\t\t\tor ", "return " },
	offrebouclier = { "on", SERVICE, "or BaseShield.Left(model, Workspace:GetServerTimeNow()) > 0", "" },
	offreinterdite = { "on", PVP, 'return if banLeft(player, plot) > 0 then "interdit de voler cette boutique" else nil', "return nil" },
	offredebutant = { "on", PVP, "elseif tutorialSafe(victim) or loadingSafe(victim) or beginnerSafe(victim) then", "elseif tutorialSafe(victim) or loadingSafe(victim) then" },
	offretuto = { "on", PVP, "elseif tutorialSafe(victim) or loadingSafe(victim) or beginnerSafe(victim) then", "elseif loadingSafe(victim) or beginnerSafe(victim) then" },
	offresafe = { "on", SERVICE, "return SafeZone.ContainsPlayer(player) or", "return" },
	offretutojoueur = { "on", SERVICE, "\t\tor Monetization.TutorialNoPaidOffers(player)\n", "" },
	offreportee = { "on", SERVICE, "or CarryService.IsCarrying(player)", "" },
	offrereserve = { "on", SERVICE, "then not aimedAt(player, key, model) else", "then true else" },
	fenetrepayee = { "on", SERVICE, "\t\tplayer:SetAttribute(ContextOffers.Attribute, nil)\n\t\treturn\n", "" },
	fenetre = { "on", SERVICE, "\tif offered ~= key then\n\t\treturn\n\tend\n", "" },
}
local PASS = if MUTANT then assert(MUTANTS[MUTANT], "mutant inconnu")[1] else SCENARIO
local FILE = PASS == "file" -- L-1051 : « on » avec Features.StealFirstCome, et un voleur qui a commencé avant l'acheteur
if FILE then
	PASS = "on"
	CLASS_EVENTS.TriggerEnded = true -- absent du faux Roblox d'a32
end
if MUTANT then -- un mutant s'arrête au premier échec : le banc entier tient dans le délai du lanceur
	local count, realCheck = 0, check
	function check(ok, label)
		count += 1
		realCheck(ok, label)
		if not ok then
			print(`scénario {SCENARIO} : {count} vérification(s), 1 échec(s)`)
			error("mutant vu, arrêt", 0)
		end
	end
end
local DEPOT = PASS == "dev" or PASS == "prod"

local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch ambigu dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value, optional)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
for name, value in {
	RobuxShop = true,
	AdminTargetBoosts = true, -- vrai méga lock (AdminTargetService)
	OneWindowAtATime = true,
	BaseShield = true,
	StealFirstCome = FILE,
	BeginnerRobShield = true,
	TutorialSafe = true,
	TutorialNoPaidOffers = true,
	ShopLock = PASS ~= "verrou",
	LockTrapGame = false,
	LongLockFactor = false,
	ShopLockFloorButton = false,
	ShopGlassThrow = false,
	ShopHiddenWhileLoading = false,
	ShopInsideBackWall = false,
	LockShopServerRange = false,
} do
	setFeature(name, value)
	setFeature(name .. "Dev", false, true)
end
if DEPOT then
	for _, key in { "shared/Config/GameEnv.luau", "shared/Config/ProductIds.luau" } do
		patch(key, 'return if ok and type(id) == "number" then id else nil', "return " .. (if PASS == "dev" then "10774974820" else "10774998269"))
	end
else
	setFeature("ContextOffers", PASS ~= "off")
	for _, name in { "ContextShopLock30", "ContextDoorSmash", "ContextWindowSmash", "ContextQuickGrab" } do
		setFeature(name, PASS ~= "vente")
	end
	if PASS ~= "id0" then
		patch(CONFIG, "ShopLock30 = 0, DoorSmash = 0, WindowSmash = 0, QuickGrab = 0", "ShopLock30 = 9201, DoorSmash = 9202, WindowSmash = 9203, QuickGrab = 9204")
	end
	if PASS ~= "prix0" then
		patch("shared/Config/ContextOffers.luau", "Price = 0, Uses = 1", "Price = 25, Uses = 1")
		patch("shared/Config/ContextOffers.luau", "Price = 0, Uses = 0", "Price = 15, Uses = 3")
	end
end
if PASS == "libre" then
	for from, to in { ["OneLock = 1,"] = "OneLock = 0,", ["DoorShopCooldown = 600,"] = "DoorShopCooldown = 0,", ["WindowZonesAbove = 1,"] = "WindowZonesAbove = 0,", ["NoQuickGrabAfterSmash = 1,"] = "NoQuickGrabAfterSmash = 0," } do
		patch("shared/Config/ContextOffers.luau", from, to)
	end
end
if MUTANT then
	local steps = MUTANTS[MUTANT]
	for i = 2, #steps, 3 do
		patch(steps[i], steps[i + 1], steps[i + 2])
	end
end

-- Ce que le reçu demande au profil en plus du faux DataService d'a32 : sauvegarde confirmée tout de suite.
patch("stub/DataService", "function DataService._load(", [==[
function DataService.SaveAsync(player, isSaved)
	return DataService.Save(player) and isSaved(DataService.saves[#DataService.saves].snapshot) == true
end
function DataService.GetDataSuffix() return "" end
function DataService._load(]==])
IN_TUTO, PLAYED, FLOOR = {}, {}, {}
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded() return false end
function N.GetShieldPlayed(player) return PLAYED[player] or 3600 end
return N
]==]
-- Boutique de bot : la vraie parcelle réservée (PlotService.ReserveForBot), sans avatar ni objet (comme bouclierbase).
SOURCES["stub/BotService"] = [==[
local PlotService = require(script.Parent.PlotService)
local B = { Priority = 125, IsBotPlot = PlotService.IsBotPlot }
return setmetatable(B, { __index = function() return function() return nil end end })
]==]
SOURCES["stub/AdminService"] = "local A = {} function A.IsAdmin() return false end return A"
SOURCES["stub/Muet"] = "return setmetatable({ Priority = 100 }, { __index = function() return function() return nil end end })"
-- Objets au sol : FLOOR[uid] = { Owner, Position, Held }, volables (comme bouclierbase).
SOURCES["stub/UnboxService"] = [==[
local U = { Priority = 100 }
local function of(owner, uid) local f = FLOOR[uid] return if f and f.Owner == owner then f else nil end
function U.GetFloorItem(owner, uid)
	local f = of(owner, uid)
	return if f and not f.Held then { Uid = uid, ItemId = "Z1_Donut", Rarity = "Common", Income = 1, Position = f.Position, UnlockAt = 0 } else nil
end
function U.IsStealable(owner, uid) local f = of(owner, uid) return f ~= nil and not f.Held end
function U.HoldFloorItem(owner, uid) local f = of(owner, uid) if f == nil or f.Held then return false end f.Held = true return true end
function U.ReleaseFloorItem(owner, uid) local f = of(owner, uid) if f then f.Held = false end return f ~= nil end
function U.TakeFloorItem(owner, uid) FLOOR[uid] = nil return true end
function U.IsFloorHeld(owner, uid) local f = of(owner, uid) return f ~= nil and f.Held == true end
return setmetatable(U, { __index = function() return function() return nil end end })
]==]
SOURCES["stub/ToolService"] = string.gsub(SOURCES["stub/ToolService"], "return ToolService%s*$", "ToolService.Priority = 100 return setmetatable(ToolService, { __index = function() return function() return nil end end })")
-- Tolérance de portée du début d'un maintien (StoreHeistService.ReachPad) : 2 studs.
BUSY, DISGUISED = {}, {}
SOURCES["stub/StoreHeistService"] = "return { Priority = 100, ReachPad = function() return 2 end, BusyElsewhere = function(p) return BUSY[p] == true end }"
SOURCES["stub/DisguiseService"] = "return { Priority = 100, IsDisguised = function(p) return DISGUISED[p] == true end }"
for name, source in {
	StoreHeistService = "stub/StoreHeistService",
	DisguiseService = "stub/DisguiseService",
	AdminTargetService = "server/Services/AdminTargetService.luau",
	TelemetryService = "stub/Muet",
	ShopService = "stub/Muet",
	TrainingService = "stub/Muet",
	TutorialService = "stub/TutorialService",
	AdminService = "stub/AdminService",
	BotService = "stub/BotService",
	UnboxService = "stub/UnboxService",
	MonetizationService = MONEY,
	SkillTreeService = "server/Services/SkillTreeService.luau",
	BaseShieldService = "server/Services/BaseShieldService.luau",
	ContextOfferService = SERVICE,
} do
	moduleScript(SERVICES, name, source)
end
-- Coupure à chaud de Features.ContextOffers seul (Shared/LiveFeatures.On).
patch(SERVICE, 'return LiveFeatures.On("ContextOffers")', 'return LiveFeatures.On("ContextOffers") and not OFF_NOW')
PROMPTS = {}
do
	local base = games.server
	MARKET = {
		PromptProductPurchaseFinished = newSignal(),
		PromptGamePassPurchaseFinished = newSignal(),
		PromptProductPurchase = function(_, player, id)
			table.insert(PROMPTS, { player = player, id = id })
		end,
		UserOwnsGamePassAsync = function() return false end,
		GetProductInfoAsync = function() return { PriceInRobux = 0 } end,
	}
	games.server = setmetatable({
		GetService = function(_, name)
			return if name == "MarketplaceService" then MARKET else base:GetService(name)
		end,
	}, { __index = base })
end

-- Magasins PNJ : deux hors du hub, un en zone safe.
local function makeStore(name, position, zone)
	local store = make("Model", { Name = name })
	make("Part", { Name = "Window", Anchored = true, Size = Vector3.new(12, 8, 0.4), CFrame = CFrame.new(position) }, store)
	store:SetAttribute("Zone", zone or 1)
	addTag(store, "NPCStore")
	store.Parent = MAP
	return store
end
local STORE1, STORE2 = makeStore("STORE_A", Vector3.new(500, 4, 0)), makeStore("STORE_B", Vector3.new(600, 4, 0))
local STORE3 = makeStore("STORE_C", Vector3.new(700, 4, 0), 3)
local STORE_SAFE = makeStore("STORE_SAFE", Vector3.new(250, 4, 200))

startServer()
local Offers = serverModule("ContextOfferService")
local SkillTree = serverModule("SkillTreeService")
local Shield = serverModule("BaseShieldService")
local AdminTarget = serverModule("AdminTargetService")
local Mon = sharedModule("Config/Monetization")
WindowService.GetPlotRegen = function()
	return 0
end

local function profile(paid, empty)
	local data = if empty then newProfile() else victimProfile() -- les victimes ont les mêmes identifiants d'objet
	data.Upgrades.DisplaySlots = 6
	data.BaseShieldTrial = true -- pas de bouclier offert après le premier vol
	data.Monetization = { Passes = {}, PaidUses = paid }
	return data
end
local function rejoin(player)
	leave(player)
	advance(0.3)
	local again = newPlayer(player.Name)
	again.UserId = player.UserId
	spawnCharacter(again, Vector3.new(0, 3, 0))
	DataService._load(again, STORE[player.UserId])
	advance(1.5)
	return again
end
local function paidOf(player)
	return STORE[player.UserId].Monetization.PaidUses or {}
end
local function receipt(player, productId, purchaseId)
	local decision
	taskLib.spawn(function()
		decision = MARKET.ProcessReceipt({ PlayerId = player.UserId, ProductId = productId, PurchaseId = purchaseId, CurrencySpent = 1 })
	end)
	advance(1)
	return if type(decision) == "table" then decision.Name else string.match(tostring(decision), "[^%.]+$")
end
local GRANTED, LATER = "PurchaseGranted", "NotProcessedYet"
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft(player)
	return (shopOf(player):GetAttribute("LockedUntil") or serverNow()) - serverNow()
end
local function about(value, expected, margin)
	return value ~= nil and math.abs(value - expected) <= (margin or 0.01)
end
-- `count` coups sur la vitrine d'un magasin, juste devant.
local function hitStore(player, store, count)
	local id = WindowService.GetWindowId(store)
	moveTo(player, store.Window.Position + Vector3.new(0, 0, -4))
	local tool = giveTool(player)
	for _ = 1, count do
		fireAs(player, "HitWindow", id)
		advance(0.21)
	end
	tool:Destroy()
	return WindowService.IsBroken(id)
end
local function offerAt(player, position)
	moveTo(player, position)
	advance(1.2)
	return player:GetAttribute("ContextOffer")
end
-- Un achat en réserve : clic sur l'offre de cet endroit, qui vise la cible sans rien acheter.
local function aim(player, key, position)
	local count = #PROMPTS
	local offered = offerAt(player, position)
	fireAs(player, "PromptContextOffer", key)
	advance(1.1)
	return offered == key and #PROMPTS == count and player:GetAttribute("ContextOffer") == nil
end
-- L'heure du serveur passe : fin des limites de temps (A20).
local function later(seconds)
	SERVER_TIME_OFFSET += seconds
	advance(0.3)
end
local function close(plot)
	WindowService.Rebuild(windowIdOf(plot))
	advance(0.3)
end

local bob = join("Bob", profile(nil, true))
local ada = join("Ada", profile())
local eve = join("Eve", profile())
advance(1.5)
for _, player in { bob, ada, eve } do
	DAMAGE[player] = 1
end
local plotA, plotE = shopOf(ada), shopOf(eve)
local doorA, doorE = refsOfShop(plotA).outside, refsOfShop(plotE).outside
local STREET = Vector3.new(500, 3, -8) -- à 8 studs de la vitrine de STORE_A

-- Aucune offre, ni fenêtre d'achat, dans les quatre endroits où elles se proposent.
local function nothingSold(why)
	local open = breakDoor(eve, plotA, 200) -- boutique d'Ada ouverte au vol
	check(offerAt(bob, refsOfShop(plotA).center) == nil, `{why} : rien dans une boutique ouverte au vol`)
	close(plotA)
	check(offerAt(bob, doorE) == nil, `{why} : rien devant une porte`)
	check(offerAt(bob, refsOfShop(shopOf(bob)).center) == nil, `{why} : rien chez lui`)
	check(offerAt(bob, STREET) == nil, `{why} : rien devant une vitrine`)
	for _, key in { "ShopLock30", "DoorSmash", "WindowSmash", "QuickGrab" } do
		check(Mon.ContextOfferFor(key) == nil, `{why} : {key} pas en vente`)
		fireAs(bob, "PromptContextOffer", key)
		advance(1.1)
	end
	check(#PROMPTS == 0, `{why} : aucune fenêtre d'achat`)
end

if DEPOT then
	section(`le dépôt tel quel, jeu {PASS}`)
	local expected = { { "ShopLock30", 19 }, { "DoorSmash", 19 }, { "WindowSmash", 0 }, { "QuickGrab", 0 } }
	check(#Mon.ContextOffers == 4, "quatre offres")
	for i, row in expected do
		local offer = Mon.ContextOffers[i]
		check(offer.Key == row[1] and offer.Price == row[2] and offer.Id == 0, `{row[1]} : {row[2]} R$, Id 0`)
		check(Mon.ProductByKey[row[1]] == nil, `{row[1]} : pas de carte dans la boutique Robux`)
	end
	-- 23/12 (Cantin) : allumé au DEV, éteint en PROD ; aucun produit créé (Id 0), donc rien à vendre dans les deux jeux.
	if PASS == "dev" then
		check(Offers.IsOn() == true, "jeu DEV : allumé")
	else
		check(Offers.IsOn() == false, "PROD : effet éteint")
	end
	nothingSold(PASS)
	check(receipt(bob, 9202, "D1") == LATER, "un reçu inconnu reste à Roblox")
	check(STORE[bob.UserId].Monetization.PaidUses == nil and STORE[ada.UserId].Monetization.PaidUses == nil, "aucun champ écrit au profil")
	local _, hits = breakDoor(bob, plotE, 200)
	check(hits >= 30, `porte : coups d'avant ({hits})`)
elseif PASS == "id0" or PASS == "prix0" then
	section(if PASS == "id0" then "tout allumé, produits pas créés" else "tout allumé, prix et prises pas fixés")
	if PASS == "id0" then
		nothingSold("Id 0")
	else
		check(Mon.ContextOfferFor("ShopLock30") ~= nil and Mon.ContextOfferFor("DoorSmash") ~= nil, "les deux offres à 19 R$ se vendent")
		check(Mon.ContextOfferFor("WindowSmash") == nil and Mon.ContextOfferFor("QuickGrab") == nil, "les deux offres sans prix : pas en vente")
		check(offerAt(bob, STREET) == nil, "rien devant une vitrine")
		check(receipt(bob, 9204, "Z1") == LATER and next(paidOf(bob)) == nil, "Quick Grab sans nombre de prises : reçu laissé à Roblox, rien d'écrit")
	end
elseif PASS == "vente" then
	section("ventes coupées, effet allumé : rien de proposé, ce qui est payé est livré et sert")
	nothingSold("vente coupée")
	check(receipt(bob, 9202, "V1") == GRANTED and paidOf(bob).DoorSmash == 1, "porte : reçu livré")
	check(receipt(bob, 9202, "V1") == GRANTED and paidOf(bob).DoorSmash == 1, "rejoué : une seule fois")
	check(aim(bob, "DoorSmash", doorA), "à viser, sans rien acheter")
	local broken, hits = breakDoor(bob, plotA, 40)
	check(broken and hits == 1, "et elle sert")
	check(receipt(bob, 9201, "V2") == GRANTED and about(lockLeft(bob), 1800, 2), "Lock 30 min : reçu livré")
elseif PASS == "off" then
	section("effet coupé : reçus laissés à Roblox, ce qui est payé attend")
	nothingSold("effet coupé")
	for i, id in { 9201, 9202, 9203, 9204 } do
		check(receipt(bob, id, `O{i}`) == LATER, `reçu {id} laissé à Roblox`)
	end
	check(STORE[bob.UserId].Monetization.PaidUses == nil and next(STORE[bob.UserId].Purchases) == nil and lockLeft(bob) == 0, "rien d'écrit, rien de verrouillé")
	local dan = join("Dan", profile({ DoorSmash = 1, WindowSmash = 1, QuickGrab = 1, LockSeconds = 900 }))
	DAMAGE[dan] = 1
	advance(2)
	local _, hits = breakDoor(dan, plotA, 200)
	check(hits >= 30, `porte : coups d'avant ({hits})`)
	standBy(dan, plotA, 1)
	fireAs(dan, "StealItem", plotA:GetAttribute("PlotIndex"), 1, "Begin")
	advance(0.3)
	check(not CarryService.IsCarrying(dan), "vol : maintien d'avant")
	check(not hitStore(dan, STORE1, 1), "vitrine : coups d'avant")
	local paid = paidOf(dan)
	check(paid.DoorSmash == 1 and paid.WindowSmash == 1 and paid.QuickGrab == 1 and paid.LockSeconds == 900, "payé : tout est gardé")
	check(lockLeft(dan) == 0 and dan:GetAttribute("PaidDoorSmash") == nil, "ni verrou ni attribut")
elseif PASS == "libre" then
	section("limites à 0 : sans limite")
	SkillTree.LockFor(bob, 30)
	check(offerAt(bob, refsOfShop(shopOf(bob)).center) == "ShopLock30", "A19 : proposé même verrouillée")
	check(offerAt(bob, STORE3.Window.Position + Vector3.new(0, 0, -8)) == "WindowSmash", "A21 : toutes les zones")
	paidOf(bob).DoorSmash = nil
	check(receipt(bob, 9202, "I1") == GRANTED and receipt(bob, 9202, "I2") == GRANTED and receipt(bob, 9204, "I3") == GRANTED, "(deux portes, trois prises)")
	for i = 1, 2 do
		check(aim(bob, "DoorSmash", doorA), "(porte visée)")
		local broken, hits = breakDoor(bob, plotA, 40)
		check(broken and hits == 1 and paidOf(bob).DoorSmash == (if i == 1 then 1 else nil), `A20 : porte {i} cassée d'un coup, sans attendre`)
		if i == 1 then
			close(plotA)
		end
	end
	standBy(bob, plotA, 1)
	fireAs(bob, "StealItem", plotA:GetAttribute("PlotIndex"), 1, "Begin")
	advance(0.2)
	check(CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 2, "A22 : Quick Grab sert aussi")
elseif PASS == "verrou" then
	section("verrou du jeu coupé")
	check(receipt(bob, 9201, "K1") == LATER and paidOf(bob).LockSeconds == nil, "Lock 30 min : reçu laissé à Roblox, rien d'écrit")
	check(offerAt(bob, refsOfShop(shopOf(bob)).center) == nil, "pas proposé")
	check(receipt(bob, 9202, "K2") == GRANTED, "les autres offres ne changent pas")
else
	section("1. reçus : livrés une fois, sauvegardés avec leur PurchaseId")
	check(receipt(bob, 9202, "A1") == GRANTED and paidOf(bob).DoorSmash == 1, "porte : 1 utilisation")
	check(bob:GetAttribute("PaidDoorSmash") == 1 and #notifies(bob, "One-Hit Door ready") == 1, "attribut et message")
	local last = DataService.saves[#DataService.saves].snapshot
	check(last.Purchases.A1 ~= nil and last.Monetization.PaidUses.DoorSmash == 1, "sauvegardés ensemble")
	check(receipt(bob, 9202, "A1") == GRANTED and paidOf(bob).DoorSmash == 1, "reçu rejoué : rien de plus")
	check(receipt(bob, 9202, "A2") == GRANTED and paidOf(bob).DoorSmash == 2, "deuxième achat : 2")
	check(receipt(bob, 9204, "A3") == GRANTED and paidOf(bob).QuickGrab == 3, "Quick Grab : 3 prises")
	check(paidOf(bob).WindowSmash == nil, "rien pour la vitrine")

	section("2. panne : dette gardée, donnée une fois au retour ; message en erreur : pas donné deux fois")
	local grantFor = Offers.GrantFor
	Offers.GrantFor = function()
		error("panne (banc)")
	end
	check(receipt(bob, 9203, "B1") == GRANTED and STORE[bob.UserId].PendingGrants.B1 ~= nil and paidOf(bob).WindowSmash == nil, "erreur : dette gardée")
	Offers.GrantFor = function()
		return false, "profile not loaded"
	end
	check(receipt(bob, 9203, "B2") == GRANTED and STORE[bob.UserId].PendingGrants.B2 ~= nil, "refus : dette aussi, jamais perdue")
	Offers.GrantFor = grantFor
	bob = rejoin(bob)
	DAMAGE[bob] = 1
	advance(70, 0.1)
	check(paidOf(bob).WindowSmash == 2 and next(STORE[bob.UserId].PendingGrants) == nil, "au retour : 2 vitrines, dettes réglées")
	check(paidOf(bob).DoorSmash == 2 and paidOf(bob).QuickGrab == 3 and bob:GetAttribute("PaidDoorSmash") == 2, "départ avant usage : rien de perdu")
	local notify = NetServer.Server.Notify.Fire
	NetServer.Server.Notify.Fire = function(...)
		error("panne du message (banc)")
	end
	local ok = pcall(receipt, bob, 9203, "B3")
	NetServer.Server.Notify.Fire = notify
	advance(70, 0.1)
	check(ok and paidOf(bob).WindowSmash == 3, `message en erreur : une seule vitrine de plus (trouvé {paidOf(bob).WindowSmash})`)

	section("3. porte : chaque refus garde l'achat")
	check(aim(bob, "DoorSmash", doorA) and offerAt(bob, doorA) == nil, "(porte d'Ada visée par Bob, plus rien à cliquer)")
	local function kept(why)
		local broken = breakDoor(bob, plotA, 12)
		check(not broken and paidOf(bob).DoorSmash == 2, `{why} : porte debout, achat gardé`)
		if broken then
			close(plotA)
			paidOf(bob).DoorSmash = 2
		end
		check(offerAt(eve, doorA) == nil, `{why} : pas proposé à Eve`)
	end
	check(offerAt(eve, doorA) == "DoorSmash", "(porte libre : proposé à Eve)")
	SkillTree.LockFor(ada, 20)
	kept("verrou")
	advance(20)
	Shield.GrantFor(ada, 20)
	kept("bouclier de base")
	advance(20)
	PLAYED[ada] = 60
	kept("débutante protégée")
	PLAYED[ada] = nil
	IN_TUTO[ada] = true
	kept("propriétaire dans son tuto")
	IN_TUTO[ada] = nil
	PvPService.KickOut(plotA, bob, "banc")
	PvPService.KickOut(plotA, eve, "banc")
	kept("boutique interdite")
	advance(61, 0.1)
	bob:SetAttribute("TutorialStep", 4)
	check(not breakDoor(bob, plotA, 12) and paidOf(bob).DoorSmash == 2, "son propre tuto : le coup compte 1, achat gardé")
	bob:SetAttribute("TutorialStep", 0)
	close(plotA)
	local tool = giveTool(bob)
	moveTo(bob, HUB_CENTER)
	advance(2) -- places récentes oubliées (WindowHitSmooth)
	fireAs(bob, "HitWindow", windowIdOf(plotA))
	moveTo(bob, refsOfShop(shopOf(bob)).outside)
	fireAs(bob, "HitWindow", windowIdOf(shopOf(bob)))
	advance(0.5)
	tool:Destroy()
	check(paidOf(bob).DoorSmash == 2, "trop loin, ou sa propre porte : achat gardé")
	advance(40, 0.1) -- porte réparée
	WindowService.Rebuild(windowIdOf(plotA))

	section("4. un coup, une porte")
	check(aim(bob, "WindowSmash", STORE2.Window.Position + Vector3.new(0, 0, -8)), "(vitrine visée)")
	check(hitStore(bob, STORE2, 1) and paidOf(bob).DoorSmash == 2 and paidOf(bob).WindowSmash == 2, "(une vitrine ne prend pas l'achat de la porte)")
	check(not breakDoor(bob, plotE, 3) and paidOf(bob).DoorSmash == 2, "porte d'Eve, pas visée : un coup normal, achat gardé")
	local damages = {}
	WindowService.OnHit(function(player, _, kind, _, damage)
		if player == bob and kind == "Plot" then
			table.insert(damages, damage)
		end
	end)
	check(breakDoor(eve, plotA, 200), "(porte d'Ada cassée par Eve)")
	close(plotA) -- PV pleins
	local doorHP = plotA.PlotDoor.Window:GetAttribute("MaxHP")
	local setAttribute = Methods.SetAttribute
	Methods.SetAttribute = function(self, name, value)
		if name == "PaidDoorSmash" and self == bob and value == 1 then
			Methods.SetAttribute = setAttribute
			error("panne d'attribut (banc)")
		end
		return setAttribute(self, name, value)
	end
	local broken, hits = breakDoor(bob, plotA, 40) -- la publication du compteur échoue : la casse a lieu quand même
	Methods.SetAttribute = setAttribute
	advance(1.1)
	check(broken and hits == 1 and paidOf(bob).DoorSmash == 1 and bob:GetAttribute("PaidDoorSmash") == 1, "premier coup : cassée, 1 achat retiré")
	check(#damages == 1 and doorHP >= 30 and damages[1] == doorHP, "chiffre du coup : les PV de la porte")
	close(plotA)
	check(offerAt(bob, doorA) == nil and offerAt(eve, doorA) == nil, "A20 : même boutique, moins de 10 min après : pas proposée, à personne")
	later(601)
	check(offerAt(bob, doorA) == "DoorSmash", "A20 : 10 min plus tard : proposée")
	advance(35, 0.1) -- porte d'Eve réparée
	check(breakDoor(ada, plotE, 200), "(porte d'Eve cassée puis refaite)")
	close(plotE)
	check(aim(bob, "DoorSmash", doorE), "(porte d'Eve visée)")
	broken, hits = breakDoor(bob, plotE, 40)
	check(broken and hits == 1 and paidOf(bob).DoorSmash == nil and bob:GetAttribute("PaidDoorSmash") == nil, "deuxième porte : cassée, plus d'achat")
	close(plotE)
	broken, hits = breakDoor(bob, plotA, 200)
	check(broken and hits >= 30, `troisième porte : coups d'avant ({hits})`)
	close(plotA)
	paidOf(bob).DoorSmash = 2
	check(aim(bob, "DoorSmash", doorA), "(porte d'Ada visée)")
	check(breakDoor(bob, plotA, 1) and paidOf(bob).DoorSmash == 1, "(cassée d'un coup)")
	close(plotA)
	later(601)
	check(aim(bob, "DoorSmash", doorA), "(visée de nouveau)")
	SERVER_TIME_OFFSET -= 601
	check(not breakDoor(bob, plotA, 2) and paidOf(bob).DoorSmash == 1, "A20 : visée mais trop tôt : coups normaux, achat gardé")
	SERVER_TIME_OFFSET += 601
	breakDoor(eve, plotA, 200)
	close(plotA)
	breakDoor(eve, plotA, 48) -- plus de la moitié des PV
	check(offerAt(eve, doorA) == nil, "porte presque cassée : pas proposée")
	check(not breakDoor(bob, plotA, 1) and paidOf(bob).DoorSmash == 1, "porte presque cassée : un coup normal, achat gardé")
	breakDoor(eve, plotA, 200)
	close(plotA)
	local realDamage = WindowService.GetDoorDamage
	WindowService.GetDoorDamage = function()
		return 1000
	end
	check(breakDoor(bob, plotA, 1) and paidOf(bob).DoorSmash == 1, "un coup qui cassait déjà : achat gardé")
	check(plotA:GetAttribute("OneHitDoor") == nil, "cassée normalement : pas marquée")
	WindowService.GetDoorDamage = realDamage
	close(plotA)
	WindowService.GetFreePlotHP = function(model)
		return if PlotService.IsBotPlot(model) then 40 else 0
	end
	local bot = PlotService.ReserveForBot("Botty")
	advance(1.5) -- PV de sa porte relus
	paidOf(bob).DoorSmash = nil
	check(offerAt(bob, refsOfShop(bot).outside) == "DoorSmash", "porte du bot : proposé aussi")
	paidOf(bob).DoorSmash = 1
	check(aim(bob, "DoorSmash", refsOfShop(bot).outside), "(porte du bot visée)")
	broken, hits = breakDoor(bob, bot, 40)
	check(broken and hits == 1 and paidOf(bob).DoorSmash == nil, "porte du bot : un coup, achat retiré")
	PlotService.ReleaseBot(bot)

	section("5. vitrine PNJ")
	paidOf(bob).WindowSmash = 1
	WindowService.Rebuild(WindowService.GetWindowId(STORE2))
	check(aim(bob, "WindowSmash", STREET), "(vitrine de STORE_A visée)")
	check(not hitStore(bob, STORE_SAFE, 3) and paidOf(bob).WindowSmash == 1, "en zone safe : refusée, achat gardé")
	local van = make("Model", { Name = "FakeVan" })
	make("Part", { Name = "Body", Anchored = true, Size = Vector3.new(10, 8, 10), CFrame = CFrame.new(900, 4, 0) }, van)
	van.Parent = Workspace
	local vanId = WindowService.AddTarget(van, 500, function()
		return CFrame.new(900, 4, 0), Vector3.new(10, 8, 10)
	end)
	moveTo(bob, Vector3.new(900, 4, -8))
	tool = giveTool(bob)
	fireAs(bob, "HitWindow", vanId)
	advance(0.3)
	tool:Destroy()
	check(van:GetAttribute("HP") == 499 and paidOf(bob).WindowSmash == 1, `cible d'événement : un coup normal, achat gardé (PV {van:GetAttribute("HP")})`)
	WindowService.RemoveTarget(vanId)
	local gateClosed = true
	WindowService.AddHitGate(function()
		return not gateClosed
	end)
	check(not hitStore(bob, STORE1, 2) and paidOf(bob).WindowSmash == 1, "coup refusé par un autre service (un seul braquage à la fois) : achat gardé")
	gateClosed = false
	check(not hitStore(bob, STORE2, 1) and paidOf(bob).WindowSmash == 1, "autre vitrine que la cible : un coup normal, achat gardé")
	check(offerAt(eve, STREET) == "WindowSmash" and offerAt(bob, STREET) == nil, "Eve : proposée ; Bob, une autre vitrine commencée")
	paidOf(bob).WindowSmash = nil
	check(offerAt(bob, STREET) == nil, "une autre vitrine commencée : le coup serait refusé, pas proposée")
	paidOf(bob).WindowSmash = 1
	advance(21, 0.1)
	check(aim(bob, "WindowSmash", STORE2.Window.Position + Vector3.new(0, 0, -8)) and aim(bob, "WindowSmash", STREET), "(cible changée, puis STORE_A de nouveau)")
	BUSY[eve] = true
	check(offerAt(eve, STREET) == nil, "un autre braquage en cours : pas proposée")
	BUSY[eve], DISGUISED[eve] = nil, true
	check(offerAt(eve, STREET) == nil, "déguisée : pas proposée")
	DISGUISED[eve] = nil
	check(hitStore(bob, STORE1, 1) and paidOf(bob).WindowSmash == nil, "premier coup accepté : cassée, achat retiré")
	WindowService.Rebuild(WindowService.GetWindowId(STORE1))
	check(not hitStore(bob, STORE1, 1), "la suivante : coups d'avant")
	WindowService.Rebuild(WindowService.GetWindowId(STORE2))

	-- A21 : STORE_C est en zone 3.
	advance(21, 0.1)
	local STREET3 = STORE3.Window.Position + Vector3.new(0, 0, -8)
	paidOf(bob).WindowSmash = 1
	STORE[bob.UserId].BestHeistZone = 2
	check(aim(bob, "WindowSmash", STREET3), "A21 : meilleure zone 2, vitrine de zone 3 : permise")
	STORE[bob.UserId].BestHeistZone = 1
	check(not hitStore(bob, STORE3, 1) and paidOf(bob).WindowSmash == 1, "A21 : meilleure zone 1 : un coup normal, achat gardé")
	advance(21, 0.1)
	paidOf(bob).WindowSmash = nil
	check(offerAt(bob, STREET3) == nil and offerAt(eve, STREET3) == nil, "A21 : zone 3 pas proposée, ni à Eve qui n'a rien braqué")
	STORE[bob.UserId].BestHeistZone = nil
	WindowService.Rebuild(WindowService.GetWindowId(STORE1))

	section("6. Quick Grab")
	local indexA = plotA:GetAttribute("PlotIndex")
	local function tap(player, slot)
		fireAs(player, "StealItem", indexA, slot, "Begin")
		advance(0.15)
		fireAs(player, "StealItem", indexA, slot, "Cancel")
		return CarryService.IsCarrying(player)
	end
	local function holdSteal(player, slot)
		fireAs(player, "StealItem", indexA, slot, "Begin")
		advance(1.1)
		fireAs(player, "StealItem", indexA, slot, "End")
		flush()
		return CarryService.IsCarrying(player)
	end
	check(breakDoor(bob, plotA, 200), "(porte d'Ada cassée)")
	local spot = refsOfShop(plotA).slots[1]
	moveTo(bob, Vector3.new(spot.X, 3, spot.Z) + Vector3.new(0, 0, 8.5))
	fireAs(bob, "StealItem", indexA, 1, "Begin")
	advance(0.05)
	check(not CarryService.IsCarrying(bob) and not logHas("StealItem", "WARN") and paidOf(bob).QuickGrab == 3, "à la limite de la portée tolérée : pas pris, achat gardé")
	fireAs(bob, "StealItem", indexA, 1, "Cancel")
	local hold = DisplayService.Hold
	DisplayService.Hold = function()
		return nil
	end
	standBy(bob, plotA, 1)
	check(not tap(bob, 1) and paidOf(bob).QuickGrab == 3, "objet pas pris : achat gardé")
	DisplayService.Hold = hold
	advance(0.5)
	if FILE then
		standBy(eve, plotA, 1)
		fireAs(eve, "StealItem", indexA, 1, "Begin")
		advance(0.5)
		fireAs(bob, "StealItem", indexA, 1, "Begin")
		advance(0.2)
		check(not CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 3, "L-1051 : Eve a commencé avant, Bob attend, rien de retiré")
		advance(0.35)
		fireAs(eve, "StealItem", indexA, 1, "End")
		advance(0.2)
		check(CarryService.IsCarrying(eve) and not CarryService.IsCarrying(bob), "Eve prend l'objet")
		check(paidOf(bob).QuickGrab == 3 and bob:GetAttribute("PaidQuickGrab") == 3, "les 3 prises payées de Bob lui restent")
		fireAs(bob, "StealItem", indexA, 1, "Cancel")
		CarryService.Fail(eve, "Bat")
		advance(0.5)
		fireAs(eve, "StealItem", indexA, 1, "Begin")
		advance(0.2)
		check(not tap(bob, 1), "tapé puis lâché derrière Eve : rien")
		fireAs(eve, "StealItem", indexA, 1, "Cancel")
		advance(0.3)
		check(not CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 3, "Eve lâche ensuite : Bob ne reçoit rien, rien de retiré")
		moveTo(eve, refsOfShop(plotA).outside)
		advance(0.2)
	end
	check(tap(bob, 1) and paidOf(bob).QuickGrab == 2 and bob:GetAttribute("PaidQuickGrab") == 2, "un appui : pris, 1 prise retirée")
	check(offerAt(bob, doorE) == nil, "objet porté : rien de proposé")
	runHome(bob, plotA)
	check(STORE[bob.UserId].Items["v-soda"] ~= nil and STORE[ada.UserId].Items["v-soda"] == nil, "le vol va au bout")
	close(plotA)
	check(breakDoor(eve, plotA, 200), "(porte recassée par Eve)")
	standBy(eve, plotA, 2)
	check(not tap(eve, 2), "Eve, sans achat : il faut rester appuyé")
	advance(1.1)
	check(holdSteal(eve, 2), "(et en restant appuyé : pris)")
	runHome(eve, plotA)
	FLOOR.sol = { Owner = ada, Position = refsOfShop(plotA).center }
	STORE[ada.UserId].Items.sol = { Id = "Z1_Donut", Source = "NPC", At = 0, Zone = 1 }
	WindowService.Rebuild(windowIdOf(plotA))
	check(breakDoor(bob, plotA, 200), "(porte recassée)")
	moveTo(bob, refsOfShop(plotA).center + Vector3.new(0, 3, 0))
	fireAs(bob, "StealFloorItem", indexA, "sol", "Begin")
	advance(0.1)
	check(CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 1, "au sol : pris d'un appui, 1 prise retirée")
	runHome(bob, plotA)
	WindowService.Rebuild(windowIdOf(plotA))
	check(breakDoor(bob, plotA, 200), "(porte recassée)")
	Shield.GrantFor(ada, 60)
	standBy(bob, plotA, 3)
	check(not tap(bob, 3) and paidOf(bob).QuickGrab == 1, "boutique sous bouclier : refusé, achat gardé")
	advance(61, 0.1)
	WindowService.Rebuild(windowIdOf(plotA))

	section("6 bis. invite de vol chez Bob (vrai PvPController), et porte cassée d'un coup (A22)")
	Players.LocalPlayer, CLIENT_PLAYER = bob, bob
	local panel = requireModule(moduleScript(CONTROLLERS, "PvPController", "client/Controllers/PvPController.luau"), "client")
	taskLib.spawn(panel.Start)
	local indexE = plotE:GetAttribute("PlotIndex")
	local function promptOf(slot)
		for _, d in plotE:GetDescendants() do
			if d:IsA("ProximityPrompt") and d.Name == "StealPrompt" then
				local model = d.Parent
				while model ~= nil and model:GetAttribute("DisplaySlot") == nil do
					model = model.Parent
				end
				if model ~= nil and model:GetAttribute("DisplaySlot") == slot then
					return d
				end
			end
		end
		return nil
	end
	later(601)
	check(breakDoor(ada, plotE, 200), "(porte d'Eve cassée)")
	paidOf(bob).QuickGrab = nil
	standBy(bob, plotE, 1)
	advance(1.5)
	local prompt = promptOf(1)
	check(prompt ~= nil and prompt.Enabled and prompt.HoldDuration == 1, "sans achat : invite à 1 s")
	paidOf(bob).QuickGrab = 2
	advance(1.5)
	check(prompt.HoldDuration == 0, "prise active : invite sans maintien")
	prompt.Triggered:Fire(bob)
	advance(0.1)
	check(CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 1, "un appui sur l'invite : pris, 1 prise retirée")
	runHome(bob, plotE)
	WindowService.Rebuild(windowIdOf(plotE))
	STORE[ada.UserId].Monetization.PaidUses = { DoorSmash = 1 }
	later(601)
	check(aim(ada, "DoorSmash", doorE) and breakDoor(ada, plotE, 1) and plotE:GetAttribute("OneHitDoor") == true, "(porte d'Eve cassée d'un coup par Ada)")
	standBy(bob, plotE, 2)
	advance(1.5)
	prompt = promptOf(2)
	check(prompt ~= nil and prompt.HoldDuration == 1, "A22 : l'invite garde son maintien")
	fireAs(bob, "StealItem", indexE, 2, "Begin")
	advance(0.2)
	check(not CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 1, "A22 : pas de prise d'un appui, achat gardé")
	advance(1)
	fireAs(bob, "StealItem", indexE, 2, "End")
	advance(0.1)
	check(CarryService.IsCarrying(bob) and paidOf(bob).QuickGrab == 1, "A22 : en restant appuyé, le vol se fait")
	runHome(bob, plotE)
	paidOf(bob).QuickGrab = nil
	check(offerAt(bob, refsOfShop(plotE).center) == nil, "A22 : Quick Grab pas proposé dedans")
	close(plotE)
	check(breakDoor(ada, plotE, 200) and plotE:GetAttribute("OneHitDoor") == nil, "casse suivante, normale : marque retirée")
	close(plotE)

	section("7. Lock 30 min : s'ajoute, survit au départ, finit")
	SkillTree.LockFor(ada, 60)
	check(receipt(ada, 9201, "L1") == GRANTED and about(lockLeft(ada), 1859, 0.5), `60 s en cours + 1800 (trouvé {lockLeft(ada)})`)
	check(receipt(ada, 9201, "L1") == GRANTED and about(lockLeft(ada), 1858, 0.5), "reçu rejoué : rien de plus")
	advance(100, 0.1)
	check(about(paidOf(ada).LockSeconds, 1758, 2), `le temps du verrou en cours passe d'abord (payé restant {paidOf(ada).LockSeconds})`)
	check(not breakDoor(bob, plotA, 20), "porte refusée")
	local owed = paidOf(ada).LockSeconds
	ada = rejoin(ada)
	DAMAGE[ada] = 1
	plotA = shopOf(ada)
	check(about(lockLeft(ada), owed, 3) and about(paidOf(ada).LockSeconds, owed, 3), `autre serveur : le reste est reverrouillé ({lockLeft(ada)} s sur {owed})`)
	check(receipt(ada, 9201, "L2") == GRANTED and about(lockLeft(ada), owed + 1800, 5), "deuxième achat : + 1800 s")
	ada = rejoin(ada)
	DAMAGE[ada] = 1
	plotA = shopOf(ada)
	check(about(lockLeft(ada), owed + 1800, 8), "encore un départ : tout est là")
	local rebuild, lockFor = WindowService.Rebuild, SkillTree.LockFor
	SkillTree.LockFor = function()
		error("panne du verrou (banc)")
	end
	local before = lockLeft(ada)
	check(receipt(ada, 9201, "L3") == GRANTED, "verrou en panne : reçu accepté")
	advance(2.5)
	SkillTree.LockFor = lockFor
	advance(2.5)
	check(about(lockLeft(ada), before + 1800, 8), `verrou réparé : + 1800 s, une fois (trouvé {lockLeft(ada) - before})`)
	SERVER_TIME_OFFSET += lockLeft(ada) + 1 -- le temps du serveur passe
	advance(2)
	check(lockLeft(ada) <= 0 and paidOf(ada).LockSeconds == nil, "fini : rien ne reste")
	ada = rejoin(ada)
	DAMAGE[ada] = 1
	plotA = shopOf(ada)
	check(lockLeft(ada) == 0, "retour suivant : pas reverrouillé")
	doorA = refsOfShop(plotA).outside

	section("7 bis. méga lock d'un admin, effet coupé à chaud : ni temps perdu, ni temps rendu")
	local function mega(text)
		local ok, message = AdminTarget.Command(bob, "MegaLock", ada, nil, text)
		check(ok == true, `(méga lock « {text} » : {message})`)
		advance(2.5)
	end
	check(receipt(ada, 9201, "M1") == GRANTED and about(lockLeft(ada), 1800, 2), "(1800 s payées)")
	mega("60s")
	check(about(lockLeft(ada), 1796, 4) and about(paidOf(ada).LockSeconds, 1796, 4), `méga lock plus court : le reste payé revient ({lockLeft(ada)} s, payé {paidOf(ada).LockSeconds})`)
	mega("60m")
	check(about(lockLeft(ada), 3600, 5) and about(paidOf(ada).LockSeconds, 1793, 5), "méga lock plus long : il s'affiche, le payé se décompte")
	mega("Clear")
	check(about(lockLeft(ada), 1790, 6) and about(paidOf(ada).LockSeconds, 1790, 6), `retiré : reverrouillée pour le reste payé ({lockLeft(ada)} s)`)
	OFF_NOW = true
	advance(100, 0.1)
	OFF_NOW = false
	advance(2.5)
	check(about(lockLeft(ada), 1688, 8) and about(paidOf(ada).LockSeconds, 1688, 8), `coupé 100 s puis rallumé : 100 s passées, aucune rendue ({lockLeft(ada)} s)`)
	OFF_NOW = true
	advance(50, 0.1)
	owed = paidOf(ada).LockSeconds
	check(about(owed, 1636, 8), "coupé : le verrou payé qui court est décompté au profil")
	ada = rejoin(ada)
	OFF_NOW = false
	DAMAGE[ada] = 1
	plotA = shopOf(ada)
	doorA = refsOfShop(plotA).outside
	advance(2.5)
	check(about(lockLeft(ada), owed, 4), "parti pendant la coupure : retrouve ce reste, pas plus")
	SERVER_TIME_OFFSET += lockLeft(ada) + 1
	advance(2)

	section("8. propositions et fenêtre d'achat, selon l'endroit")
	paidOf(ada).DoorSmash = nil
	paidOf(bob).DoorSmash, paidOf(bob).WindowSmash, paidOf(bob).QuickGrab = nil, nil, nil
	local function opens(key, id)
		local count = #PROMPTS
		fireAs(bob, "PromptContextOffer", key)
		advance(1.1)
		return #PROMPTS == count + 1 and PROMPTS[#PROMPTS].id == id and PROMPTS[#PROMPTS].player == bob
	end
	check(offerAt(bob, doorA) == "DoorSmash" and opens("DoorSmash", 9202), "devant une porte : 9202")
	local count = #PROMPTS
	fireAs(bob, "PromptContextOffer", "WindowSmash")
	advance(1.1)
	fireAs(bob, "PromptContextOffer", "nope")
	advance(1.1)
	check(#PROMPTS == count, "une autre offre que celle de l'endroit : aucune fenêtre")
	check(offerAt(bob, doorA + refsOfShop(plotA).front * 20) == nil, "à 26 studs de la porte : rien")
	paidOf(bob).DoorSmash = 1
	check(offerAt(bob, doorA) == nil and not opens("DoorSmash", 9202), "achat en réserve, porte visée à l'achat : rien de plus")
	paidOf(bob).DoorSmash = nil
	bob:SetAttribute("TutorialStep", 4)
	check(offerAt(bob, doorA) == nil and not opens("DoorSmash", 9202), "pendant son tuto : rien")
	bob:SetAttribute("TutorialStep", 0)
	local home = refsOfShop(shopOf(bob)).center
	check(offerAt(bob, home) == "ShopLock30" and opens("ShopLock30", 9201), "chez lui : 9201")
	Shield.GrantFor(bob, 10)
	check(offerAt(bob, home) == nil and not opens("ShopLock30", 9201), "chez lui, sous bouclier de base : pas de Lock 30 min")
	advance(10, 0.1)
	STORE[bob.UserId].BrokePlayerDoor, PLAYED[bob] = nil, 60
	check(offerAt(bob, home) == nil and not opens("ShopLock30", 9201), "chez lui, protégé débutant : pas de Lock 30 min")
	PLAYED[bob] = nil
	SkillTree.LockFor(bob, 10)
	check(offerAt(bob, home) == nil and not opens("ShopLock30", 9201), "A19 : déjà verrouillée : pas de Lock 30 min")
	advance(10, 0.1)
	check(offerAt(bob, home) == "ShopLock30", "verrou fini : proposé")
	check(offerAt(bob, STREET) == "WindowSmash" and opens("WindowSmash", 9203), "devant une vitrine : 9203")
	check(offerAt(bob, STORE_SAFE.Window.Position + Vector3.new(0, 0, -8)) == nil, "vitrine en zone safe : rien")
	check(breakDoor(eve, plotA, 200) and offerAt(bob, doorA) == nil, "porte déjà cassée : rien devant")
	check(offerAt(bob, refsOfShop(plotA).center) == "QuickGrab" and opens("QuickGrab", 9204), "dedans : 9204")
	Shield.GrantFor(ada, 30)
	check(offerAt(bob, refsOfShop(plotA).center) == nil, "dedans, sous bouclier : rien")
	paidOf(bob).DoorSmash = 1
	later(601)
	check(aim(bob, "DoorSmash", doorE), "(porte d'Eve visée)")
	leave(eve)
	advance(0.5)
	local dan = join("Dan", profile())
	advance(1.5)
	check(shopOf(dan) == plotE and not breakDoor(bob, plotE, 1) and paidOf(bob).DoorSmash == 1, "Eve partie, Dan à sa place : coup normal, achat gardé")
	check(offerAt(bob, doorE) == "DoorSmash", "la porte de Dan se vise à nouveau")
	local rejected = false
	for _, save in DataService.saves do
		local paid = save.snapshot.Monetization and save.snapshot.Monetization.PaidUses
		for _, value in paid or {} do
			rejected = rejected or type(value) ~= "number" or value <= 0
		end
	end
	check(not rejected, "profils : que des nombres positifs")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("relevé de", "WARN"), "aucune erreur dans les relevés des offres")
check(not logHas("AddHitGate : erreur", "WARN"), "aucune erreur dans les accroches de coup")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
