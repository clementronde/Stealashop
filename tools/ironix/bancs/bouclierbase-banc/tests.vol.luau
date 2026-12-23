--!nocheck
-- Banc bouclierbase, partie « vol » (L-981, phase 2). Vrais PvPService, WindowService, DisplayService, CarryService,
-- SkillTreeService (verrou), LockTrapService (mini-jeu du verrou), GlassThrowService, RevengeService, BaseShieldService et
-- ShopGlassExitController (client). Bouchons : profil (DataService d'a32), objets au sol (UnboxService), MonetizationService.
-- Attendus écrits à la main : bouclier de 600 s et de 60 s, piège du verrou de 15 s, vitre solide à 3 studs dehors.

local MUTANT = string.match(SCENARIO, "^vol%-mut%-(.+)$")
local OFF = SCENARIO == "vol-off"
local REVENGE = SCENARIO == "vol-revenge"
local ACHAT = SCENARIO == "vol-achat" -- vrai MonetizationService : le bouclier arrive par un reçu
local PVP = "server/Services/PvPService.luau"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value, optional)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
for name, value in {
	BaseShield = not OFF,
	BeginnerRobShield = false,
	ShopLock = true,
	LockTrapGame = true,
	OwnerWindowExit = false,
	LongLockFactor = false,
	LockPlusFive = false,
	ShopLockFloorButton = false,
	ShopGlassThrow = false,
	LockShopServerRange = false,
	ShopInsideBackWall = false,
	LockBrokenDoor = true,
	LockNoCooldown = true,
	LockNoGap = true,
	LockExitNoReentry = true,
	ShopLockNoReentry = true,
	ShopGlassExitThrough = true,
	ShopGlassRebuildWithInside = true,
	Revenge = REVENGE,
	StealWin = REVENGE,
} do
	setFeature(name, value)
	setFeature(name .. "Dev", value and name ~= "BaseShield", true)
end
if REVENGE then
	patch("shared/Config/Monetization.luau", "local REVENGE_READY = false", "local REVENGE_READY = true")
	patch("shared/Config/Monetization.luau", '{ Id = 0, Price = 19, Rarities', '{ Id = 9919, Price = 19, Rarities')
	setFeature("RobuxShop", true)
end
if ACHAT then
	patch("shared/Config/Monetization.luau", "BaseShield72h = 0", "BaseShield72h = 9103")
	setFeature("RobuxShop", true)
	setFeature("BaseShieldShop", true)
	-- Ce que le reçu demande au profil en plus du faux DataService d'a32 : sauvegarde confirmée tout de suite.
	patch("stub/DataService", "function DataService._load(", [==[
function DataService.SaveAsync(player, isSaved)
	return DataService.Save(player) and isSaved(DataService.saves[#DataService.saves].snapshot) == true
end
function DataService.GetDataSuffix() return "" end
function DataService._load(]==])
end
local MUTANTS = {
	prises = { PVP, "if victim then shieldLeft(plot) else 0", "0" },
	reste = { PVP, "elseif shieldLeft(shop.Plot) > 0 then", "elseif false then" },
	sortie = { "shared/ShopGlassExit.luau", "return ShopGlassExit.On() and not ShopGlassExit.Locked(plot, now)", "return ShopGlassExit.On() and not ShopGlassExit.Locked(plot, now) and ((plot:GetAttribute(\"BaseShieldUntil\") :: any) or 0) <= now" },
	casseur = { PVP, "shop.BrokenBy ~= player.UserId", "true" },
	autrui = { PVP, "or shop.BrokenBy ~= player.UserId then", "then" },
	dedans = { PVP, "\t\t\tshop.Breaker = nil\n\t\t\tlog(", "\t\t\tshop.Breaker, shop.BrokenBy = nil, nil\n\t\t\tlog(" },
	surprise = { "server/Services/BaseShieldService.luau", "return warnedFor(thief,", "return true or warnedFor(thief," },
	accroche = { PVP, "\n\temitEnded(theft, \"Stolen\", \"Deposited\")", "\n\tif PvPService.AfterSteal == nil then emitEnded(theft, \"Stolen\", \"Deposited\") end" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return false end return T"
SOURCES["stub/AdminService"] = "local A = {} function A.IsAdmin(p) return true end return A"
SOURCES["stub/MonetizationService"] = [==[
return { Revenge = {}, HasPass = function() return false end, IsEnabled = function() return true end }
]==]
-- Objets au sol : FLOOR[uid] = { Owner, Position, Held }, volables.
FLOOR = {}
SOURCES["stub/UnboxService"] = [==[
local U = {}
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
return U
]==]
if ACHAT then
	-- Voisins de MonetizationService sans rôle ici : toute fonction demandée existe et ne fait rien.
	SOURCES["stub/Muet"] = "return setmetatable({ Priority = 100 }, { __index = function() return function() return nil end end })"
	moduleScript(SERVICES, "ShopService", "stub/Muet")
	moduleScript(SERVICES, "TrainingService", "stub/Muet")
	SOURCES["stub/UnboxService"] = string.gsub(SOURCES["stub/UnboxService"], "return U%s*$", "U.Priority = 100 return setmetatable(U, { __index = function() return function() return nil end end })")
	SOURCES["stub/ToolService"] = string.gsub(SOURCES["stub/ToolService"], "return ToolService%s*$", "ToolService.Priority = 100 return setmetatable(ToolService, { __index = function() return function() return nil end end })")
end
for _, name in { "TelemetryService", "TutorialService", "AdminService", "MonetizationService", "UnboxService" } do
	moduleScript(SERVICES, name, if name == "MonetizationService" and ACHAT then "server/Services/MonetizationService.luau" else `stub/{name}`)
end
for _, name in { "SkillTreeService", "GlassThrowService", "LockTrapService", "BaseShieldService", "RevengeService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(CONTROLLERS, "ShopGlassExitController", "client/Controllers/ShopGlassExitController.luau")
-- Faux Roblox d'a32 complété : fenêtres d'achat (RevengeService s'y abonne), groupes de collision (GlassThrowService).
do
	local base = games.server
	MARKET = {
		PromptProductPurchaseFinished = newSignal(),
		PromptGamePassPurchaseFinished = newSignal(),
		PromptProductPurchase = function() end,
		UserOwnsGamePassAsync = function() return false end,
		GetProductInfoAsync = function() return { PriceInRobux = 0 } end,
	}
	games.server = setmetatable({
		GetService = function(_, name)
			return if name == "MarketplaceService" then MARKET else base:GetService(name)
		end,
	}, { __index = base })
end
SOURCES["stub/Physics"] = 'return game:GetService("PhysicsService")'
local Physics = requireModule(moduleScript(folder(ServerScriptService, "BancAide"), "Physics", "stub/Physics"), "server")
Physics.GetRegisteredCollisionGroups = function()
	local list = {}
	for name in COLLISION_GROUPS do
		table.insert(list, { name = name })
	end
	return list
end
Physics.CollisionGroupsAreCollidable = function(_, a, b)
	return COLLIDABLE[a .. "|" .. b] ~= false
end

startServer()
local Shield = serverModule("BaseShieldService")
local SkillTree = serverModule("SkillTreeService")
local LockTrap = serverModule("LockTrapService")
local ShopInside = sharedModule("ShopInside")
WindowService.GetPlotRegen = function()
	return 0
end

local function data6(data)
	data.Upgrades.DisplaySlots = 6
	return data
end
local adaData = data6(victimProfile())
addItem(adaData, "v-six", "Z1_Donut", 6)
adaData.Monetization = { Passes = {} } -- toujours là dans un vrai profil (gabarit de DataService)
local ada = join("Ada", adaData)
local bob = join("Bob", data6(newProfile()))
local eve = join("Eve", data6(newProfile()))
local dan = join("Dan", data6(newProfile()))
advance(1.2)
Players.LocalPlayer = bob -- le client du banc : Bob
clientModule("ShopGlassExitController").Start()

local plot = shopOf(ada)
local S = refsOfShop(plot)
local id = windowIdOf(plot)
local index = plot:GetAttribute("PlotIndex")
local bounds = plot:FindFirstChild("Bounds")
local glass = plot.PlotDoor.Window.Leaf_L.Glass
local REFUSED = "This shop has a shield! It ends in "
local function defaultGroups()
	for _, d in Workspace:GetDescendants() do
		if d:IsA("BasePart") and d.CollisionGroup == nil then
			d.CollisionGroup = "Default"
		end
	end
end
defaultGroups()
local function P(x, y, z)
	return S.origin * Vector3.new(x, y, z)
end
local function isInside(player)
	return ShopInside.Contains(plot, bounds, rootOf(player).Position)
end
local function at(player, position)
	return (rootOf(player).Position - position).Magnitude < 0.01
end
local function groupOf(player)
	return rootOf(player).CollisionGroup
end
local function take(player, slot)
	standBy(player, plot, slot)
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	defaultGroups()
	return CarryService.IsCarrying(player)
end
local function takeFloor(player, uid)
	moveTo(player, FLOOR[uid].Position + Vector3.new(0, 3, 0))
	fireAs(player, "StealFloorItem", index, uid, "Begin")
	advance(1.0)
	fireAs(player, "StealFloorItem", index, uid, "End")
	flush()
	defaultGroups()
	return CarryService.IsCarrying(player)
end
local function open(player)
	if not (WindowService.IsBroken(id) or breakDoor(player, plot, 400)) then
		check(false, "(porte cassée par " .. player.Name .. ")")
	end
end
-- Sort Bob à pied par la vitre de la façade, pas à pas ; vrai s'il a pu passer (vitre sans collision au passage).
local function walkOut(player)
	moveTo(player, P(-3, 3, -36))
	advance(0.3)
	local passable = glass.CanCollide == false
	walkTo(player, P(-3, 3, -45), 14)
	advance(0.3)
	return passable
end

if ACHAT then
	section("achat reçu pendant son propre braquage, vraies portes, vrai reçu")
	local bobData = STORE[bob.UserId]
	bobData.Purchases, bobData.Monetization = {}, { Passes = {} }
	local plotB = shopOf(bob)
	open(eve) -- la porte de Bob, cassée par Eve pendant qu'il braque Ada
	WindowService.Rebuild(id)
	check(breakDoor(eve, plotB, 400), "(porte de Bob cassée par Eve)")
	open(bob)
	moveTo(bob, S.center)
	local function receipt(purchaseId)
		local decision
		taskLib.spawn(function()
			decision = MARKET.ProcessReceipt({ PlayerId = bob.UserId, ProductId = 9103, PurchaseId = purchaseId, CurrencySpent = 119 })
		end)
		advance(1)
		return if type(decision) == "table" then decision.Name else string.match(tostring(decision), "[^%.]+$")
	end
	check(receipt("R1") == "PurchaseGranted" and Shield.TimeLeft(bob) > 259190 and Shield.TimeLeft(bob) <= 259200, "reçu accepté : 72 h")
	check(plotB:GetAttribute("BaseShieldUntil") == bobData.BaseShieldUntil and not WindowService.IsBroken(windowIdOf(plotB)), "sa boutique est protégée, sa porte refaite")
	check(WindowService.IsBroken(id) and isInside(bob), "la porte d'Ada reste cassée, Bob dedans")
	check(not breakDoor(eve, plotB, 60), "Eve ne casse plus la porte de Bob")
	check(not take(bob, 1) and Shield.IsShielded(bob) and #notifies(bob, "Stealing here will end YOUR shield! Grab again to do it.") == 1, "première prise : retenue, averti, 72 h gardées")
	check(receipt("R1") == "PurchaseGranted" and Shield.TimeLeft(bob) <= 259200, "reçu rejoué pendant le braquage : rien de plus")
	check(take(bob, 1) and bobData.BaseShieldUntil == nil and plotB:GetAttribute("BaseShieldUntil") == nil, "deuxième prise : acceptée, bouclier tombé")
	check(#notifies(bob, "You broke a player's door: your shield is gone!") == 1, "Bob prévenu")
	runHome(bob, plot)
	check(adaData.Items["v-soda"] == nil and bobData.Items["v-soda"] ~= nil, "le vol va au bout")
	check(receipt("R1") == "PurchaseGranted" and not Shield.IsShielded(bob), "reçu rejoué après la chute : bouclier pas rendu")
	check(breakDoor(eve, plotB, 400), "la porte de Bob se casse de nouveau")
elseif OFF then
	section("coupé : l'attribut seul ne protège rien, prises et intrus comme avant")
	check(Shield.GrantFor(ada, 600) == false and plot:GetAttribute("BaseShieldUntil") == nil and #notifies(ada, "hield") == 0, "aucun bouclier posé ni annoncé")
	open(eve)
	local eveUntil = Workspace:GetServerTimeNow() + 600 -- temps payé avant la coupure
	STORE[eve.UserId].BaseShieldUntil = eveUntil
	plot:SetAttribute("BaseShieldUntil", Workspace:GetServerTimeNow() + 600) -- interrupteur coupé en route : attribut resté
	FLOOR["f-1"] = { Owner = ada, Position = P(5, 0, 0) }
	check(take(eve, 1), "présentoir : pris du premier coup, même par une casseuse qui a du temps payé")
	check(STORE[eve.UserId].BaseShieldUntil == eveUntil, "son temps payé reste")
	check(takeFloor(bob, "f-1"), "sol : pris")
	check(#notifies(eve, "shield") == 0 and #notifies(bob, "shield") == 0, "aucun message de bouclier")
	WindowService.Rebuild(id)
	moveTo(dan, S.outside)
	advance(0.3)
	check(plot:GetAttribute("StealOpen") ~= nil, "porte refaite avec des intrus dedans : fenêtre gardée pour eux, comme avant")
else
	section(`1. vol réussi et essai offert, Revenge {if REVENGE then "allumé" else "éteint"}`)
	check(PvPService.AfterSteal ~= nil, "les deux accroches sont posées (AfterSteal, OnTheftEnded)")
	open(eve)
	check(take(eve, 1), "(prise d'Eve)")
	runHome(eve, plot)
	check(adaData.Items["v-soda"] == nil, "objet perdu")
	check(adaData.BaseShieldTrial == true and Shield.TimeLeft(ada) > 590 and Shield.TimeLeft(ada) <= 600, "essai de 10 min donné")
	local thefts = adaData.Monetization and adaData.Monetization.Revenge and adaData.Monetization.Revenge.Thefts or {}
	local records = 0
	for _, record in thefts do
		records += if record.Thief == eve.UserId and record.Tier == 1 then 1 else 0
	end
	local function sent(name, to)
		return #remotes(name, function(e)
			return e.to == to
		end)
	end
	if REVENGE then
		check(records == 1, `une copie de l'objet à vendre au profil d'Ada (trouvé {records})`)
		check(sent("RevengeOffer", ada) == 1, "copie proposée à Ada")
		check(sent("StealWin", eve) == 1, "Eve sait qui elle a volée")
	else
		check(records == 0 and sent("RevengeOffer", ada) == 0 and sent("StealWin", eve) == 0, "aucune copie proposée ni écrite")
	end
	Shield.Handle(ada, "/shield reset")
	adaData.BaseShieldTrial = true

	section("2. bouclier allumé pendant un vol : le vol parti continue, aucune nouvelle prise")
	FLOOR["f-1"] = { Owner = ada, Position = P(5, 0, 0) }
	open(eve)
	check(take(eve, 2), "(Eve porte les chips)")
	moveTo(eve, S.center)
	standBy(bob, plot, 3)
	fireAs(bob, "StealItem", index, 3, "Begin") -- maintien commencé avant le bouclier
	advance(0.5)
	local stand = rootOf(bob).Position
	check(Shield.GrantFor(ada, 600) == true, "(bouclier de 600 s)")
	flush()
	check(not WindowService.IsBroken(id), "porte refaite tout de suite")
	advance(0.5)
	fireAs(bob, "StealItem", index, 3, "End")
	flush()
	check(not CarryService.IsCarrying(bob) and adaData.Items["v-noodles"] ~= nil, "maintien commencé avant : prise refusée")
	check(#notifies(bob, REFUSED) >= 1, "Bob sait pourquoi")
	advance(3)
	check(not take(bob, 4), "présentoir : refusé")
	check(not takeFloor(bob, "f-1") and FLOOR["f-1"].Held ~= true, "sol : refusé")
	check(plot:GetAttribute("StealOpen") == nil, "fenêtre de vol fermée")
	check(CarryService.IsCarrying(eve) and PvPService.IsThiefOf(eve, ada) and isInside(eve), "Eve porte toujours, pas déplacée")
	runHome(eve, plot)
	check(STORE[eve.UserId].Items["v-chips"] ~= nil and adaData.Items["v-chips"] == nil, "son vol va au bout")

	section("3. les intrus sortent librement, sans retour ; propriétaire comme avant")
	moveTo(bob, stand)
	advance(1)
	check(at(bob, stand), "Bob reste où il est : ni téléporté ni bloqué")
	check(walkOut(bob), "la vitre se traverse vers dehors")
	check(not isInside(bob) and glass.CanCollide == true, "dehors : vitre de nouveau solide")
	moveTo(bob, P(-3, 3, -41))
	advance(0.3)
	check(glass.CanCollide == true, "revenu contre la vitre : solide, il ne rentre pas")
	moveTo(ada, S.center)
	advance(1)
	check(at(ada, S.center), "Ada chez elle : jamais déplacée")
	walkTo(ada, S.outside)
	walkTo(ada, S.center)
	advance(0.5)
	check(at(ada, S.center) and groupOf(ada) == "Default", "Ada sort et rentre comme avant")

	section("4. porte restée ouverte : rien ne se prend quand même")
	Shield.Handle(ada, "/shield reset")
	advance(3)
	open(bob)
	plot:SetAttribute("BaseShieldUntil", Workspace:GetServerTimeNow() + 600) -- le bouclier sans refaire la porte
	check(WindowService.IsBroken(id) and plot:GetAttribute("StealOpen") ~= nil, "(porte cassée, fenêtre de vol ouverte)")
	check(not take(bob, 4) and not takeFloor(bob, "f-1"), "présentoir et sol : refusés")
	check(isInside(bob), "Bob entre et sort librement")
	plot:SetAttribute("BaseShieldUntil", nil)
	advance(3)
	check(take(bob, 4), "contrôle : bouclier retiré, la même prise passe")
	kill(bob)
	advance(1)
	spawnCharacter(bob, HUB_CENTER)
	defaultGroups()
	advance(61)

	section("5. resté dedans jusqu'à la fin du bouclier : il doit recasser la porte")
	open(dan)
	moveTo(dan, S.center)
	advance(0.3)
	Shield.GrantFor(ada, 60)
	advance(62)
	check(Shield.TimeLeft(ada) == 0 and isInside(dan), "(bouclier fini, Dan toujours dedans)")
	check(not take(dan, 5) and adaData.Items["v-banana"] ~= nil, "prise refusée : porte intacte")
	moveTo(dan, S.outside)
	advance(1)

	section("6. bouclier puis verrou, un intrus dedans : piège de 15 s, aucune prise, sortie par les vitres")
	open(eve)
	moveTo(eve, S.center)
	advance(0.3)
	Shield.GrantFor(ada, 600)
	assert(SkillTree.LockFor(ada, 100))
	advance(0.3)
	check(eve:GetAttribute("LockTrapState") == "Trapped" and at(eve, S.center), "Eve enfermée par le verrou, comme avant")
	check(not take(eve, 5) and not takeFloor(eve, "f-1"), "mini-jeu du verrou : aucune prise")
	advance(13)
	check(eve:GetAttribute("LockTrapState") == "Escape" and groupOf(eve) == "GlassThrown", "15 s : sortie ouverte par les vitres")
	walkTo(eve, P(-37, 3, 0))
	advance(0.3)
	check(not isInside(eve) and groupOf(eve) == "Default" and LockTrap.GetState(eve) == nil, "Eve dehors, tout est rendu")

	section("7. verrou puis bouclier ; verrou fini avant lui : l'intrus sort à pied")
	advance(100)
	Shield.Handle(ada, "/shield reset")
	advance(1)
	open(bob)
	moveTo(bob, S.center)
	advance(0.3)
	assert(SkillTree.LockFor(ada, 10))
	advance(0.5)
	check(bob:GetAttribute("LockTrapState") == "Trapped", "(Bob enfermé)")
	Shield.GrantFor(ada, 600)
	advance(0.3)
	check(not take(bob, 5), "bouclier pendant le piège : aucune prise")
	advance(10)
	check(plot:GetAttribute("LockedUntil") == nil or plot:GetAttribute("LockedUntil") < Workspace:GetServerTimeNow(), "(verrou fini, bouclier actif)")
	check(isInside(bob) and bob:GetAttribute("LockTrapState") == nil, "Bob dedans, plus retenu")
	check(walkOut(bob) and not isInside(bob), "il sort par la vitre")

	section("8. le propriétaire frappe un intrus sous son bouclier : sorti, comme avant")
	Shield.Handle(ada, "/shield reset")
	advance(1)
	open(dan)
	moveTo(dan, S.center)
	Shield.GrantFor(ada, 600)
	advance(0.3)
	check(PvPService.KickOut(plot, dan, "banc") == true and not isInside(dan), "Dan sorti devant la porte")

	local WARNING = "Stealing here will end YOUR shield! Grab again to do it."
	local DROPPED = "You broke a player's door: your shield is gone!"
	local bobData = STORE[bob.UserId]
	local function reset() -- Bob mort (son objet rentre), sans bouclier ; interdiction de 60 s passée ; porte d'Ada refaite
		kill(bob)
		advance(1)
		spawnCharacter(bob, HUB_CENTER)
		defaultGroups()
		Shield.Handle(bob, "/shield reset")
		advance(61)
		WindowService.Rebuild(id)
		advance(1)
	end
	Shield.Handle(ada, "/shield reset")
	adaData.BaseShieldTrial = true
	FLOOR["f-1"].Held = false
	reset()

	section("9. bouclier reçu en plein braquage : la première prise est retenue, la suivante le fait tomber")
	open(bob)
	Shield.GrantFor(bob, 259200)
	check(not take(bob, 4) and Shield.TimeLeft(bob) > 259190, "première prise refusée, 72 h gardées")
	check(#notifies(bob, WARNING) == 1 and #notifies(bob, DROPPED) == 0, "Bob averti")
	check(take(bob, 4), "deuxième prise : acceptée")
	check(bobData.BaseShieldUntil == nil and shopOf(bob):GetAttribute("BaseShieldUntil") == nil, "bouclier tombé, profil et parcelle propres")
	check(#notifies(bob, DROPPED) == 1 and #notifies(bob, WARNING) == 1, "même message que pour la porte")
	reset()

	section("10. pareil : porte refaite avec lui dedans, objet au sol, bouclier reçu pendant le maintien")
	open(bob)
	moveTo(bob, S.center)
	advance(0.3)
	WindowService.Rebuild(id)
	advance(0.3)
	check(not WindowService.IsBroken(id) and plot:GetAttribute("StealOpen") ~= nil, "(porte refaite, Bob dedans peut encore voler)")
	Shield.GrantFor(bob, 3600)
	check(not takeFloor(bob, "f-1") and Shield.IsShielded(bob), "au sol : première prise refusée")
	check(takeFloor(bob, "f-1") and not Shield.IsShielded(bob), "au sol : la suivante compte, bouclier tombé")
	reset()
	FLOOR["f-1"] = { Owner = ada, Position = P(5, 0, 0) }
	open(bob)
	standBy(bob, plot, 5)
	fireAs(bob, "StealItem", index, 5, "Begin")
	advance(0.5)
	Shield.GrantFor(bob, 3600)
	advance(0.5)
	fireAs(bob, "StealItem", index, 5, "End")
	flush()
	check(not CarryService.IsCarrying(bob) and Shield.IsShielded(bob) and #notifies(bob, WARNING) == 3, "maintien commencé avant le bouclier : retenu et averti")
	reset()

	section("11. gardé : porte cassée par un autre, bot ou objet déjà pris")
	open(dan)
	moveTo(dan, S.outside)
	Shield.GrantFor(bob, 3600)
	check(take(bob, 5) and Shield.IsShielded(bob) and #notifies(bob, WARNING) == 3, "porte de Dan : pris du premier coup, bouclier gardé")
	reset()
	open(bob)
	check(take(bob, 5), "(pris sans bouclier)")
	moveTo(bob, S.outside)
	Shield.GrantFor(bob, 3600)
	runHome(bob, plot)
	check(adaData.Items["v-banana"] == nil and Shield.IsShielded(bob), "bouclier reçu pendant la fuite : gardé, le vol va au bout")
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("passage :", "WARN"), "aucune erreur du mini-jeu du verrou")
check(not logHas("AfterSteal (", "WARN"), "aucune erreur de Revenge")
summary(`scénario {SCENARIO}`)
