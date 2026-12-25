--!nocheck
-- Banc volverrou2512 (L-1051). Scénarios et bouchons : run.sh. Attendus écrits à la main : maintien 1 s (0,1 s de tolérance),
-- place perdue 2 s après le début sans conclusion, reprise par le suivant en 0,1 s, textes anglais.

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local PVP = "server/Services/PvPService.luau"
-- [nom] = { passage, avant, après }
local MUTANTS = {
	sorti = { "on", "local hold = if firstComeOn() then holds[player] else nil\n", "local hold = nil\n" }, -- prise en cours : sorti au verrou
	enferme = { "piege", "\tlocal reason, key, message = stealRefusal(player, plot, slotIndex, starting)\n", '\tlocal reason, key, message = stealRefusal(player, plot, slotIndex, starting)\n\tif reason == nil and starting and GlassExit.Locked(plot, Workspace:GetServerTimeNow()) then reason = "verrou" end\n' }, -- l'enfermé ne peut plus commencer
	ordre = { "on", "if theirs.Order < hold.Order and", "if false and" }, -- le premier qui finit
	attente = { "on", "xpcall(serveHolds, warnSubStep, now)", "local _ = serveHolds" }, -- le suivant n'est jamais servi
	perdu = { "on", "if not holdLost(other, theirs, now) then\n\t\t\t\treturn true", "if true then\n\t\t\t\treturn true" }, -- place gardée hors de portée
	quick = { "on", "if firstComeOn() and behindAnother(hold", "if firstComeOn() and not hold.Quick and behindAnother(hold" }, -- Quick Grab passe devant
	depense = { "on", "\t\thold.Done = true\n\t\treturn\n", "\t\thold.Done = true\n\t\tif hold.Quick then PvPService.QuickGrab(player, true, hold.Plot) end\n\t\treturn\n" },
	perime = { "on", "elseif reason == nil and hold.Quick and not PvPService.QuickGrab(player, false, plot) then", "elseif false then" },
	bouclier = { "on", 'return "boutique sous bouclier (L-981)"', 'local _ = "boutique sous bouclier (L-981)"' },
	mot = { "on", '\t\t\tnotice(other, "GrabbedFirst", string.format(MESSAGES.GrabbedFirst, player.DisplayName))\n', "" },
	boucle = { "on", "\tholdCount += 1\n\tlocal hold: Hold =", "\tlocal old = holds[player]\n\tif old == nil then holdCount += 1 end\n\tlocal holdCount = if old then old.Order else holdCount\n\tlocal hold: Hold =" },
	expire = { "on", "if now - hold.StartedAt > PvP.StealGrabTime + HOLD_EXPIRY and", "if false and" },
	delai = { "on", " and not (hold.Done and firstComeOn()) then", " then" }, -- le suivant perd sa place en même temps que le premier
	rappui = { "on", "if hold and hold.Done and matching and firstComeOn() and not", "if false and not" },
	lache = { "on", 'matching and firstComeOn() and not (hold.Quick and phase == "Cancel") then', "matching and firstComeOn() then" }, -- Quick Grab lâché garde sa place
	boutonlache = { "on", "tapped = prompt.HoldDuration <= 0", "tapped = false", "client/Controllers/PvPController.luau" }, -- le bouton ne dit plus qu'il est lâché
	redemande = { "on", " and not hold.UnderLock", "" }, -- « Begin » renvoyé sous verrou : jamais sorti
	coupe = { "off", "(features.StealFirstCome == true or", "(true or" }, -- interrupteur ignoré
}
local PASS = if MUTANT then assert(MUTANTS[MUTANT], "mutant inconnu")[1] else SCENARIO
local ON = PASS == "on" or PASS == "piege"
local TRAP = PASS == "piege" or PASS == "offpiege"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	assert(string.find(source, from, stop + 1, true) == nil, `patch ambigu dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
if MUTANT then
	patch(MUTANTS[MUTANT][4] or PVP, MUTANTS[MUTANT][2], MUTANTS[MUTANT][3])
	local count, realCheck = 0, check -- un mutant s'arrête au premier échec
	function check(ok, label)
		count += 1
		realCheck(ok, label)
		if not ok then
			print(`scénario {SCENARIO} : {count} vérification(s), 1 échec(s)`)
			error("mutant vu, arrêt", 0)
		end
	end
end
local function setFeature(name, value, optional)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
local function both(name, value)
	setFeature(name, value)
	setFeature(name .. "Dev", value, true)
end
CLASS_EVENTS.TriggerEnded = true -- absent du faux Roblox d'a32
both("StealFirstCome", ON)
both("LockTrapGame", TRAP)
both("LockDuelIntro", TRAP) -- écran de duel : il ne doit pas toucher à la prise en cours
for _, name in { "ShopLock", "LockBrokenDoor", "LockNoCooldown", "LockNoGap", "ShopInsideBackWall", "NoIntactDoorEject", "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "TutorialSafe", "BeginnerRobShield", "BaseShield", "ThiefHitByAnyone" } do
	both(name, true)
end
for _, name in { "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "ShopGlassThrow", "LockShopServerRange", "OwnerWindowExit", "StealHoldLonger", "DisplayGlass", "ShopHiddenWhileLoading", "OneWindowAtATime" } do
	both(name, false)
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/MonetizationService"] = "local M = {} function M.HasPass() return false end return M"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return SHIELDED[player] == true end
function N.GetShieldPlayed(player) return PLAYED[player] or 3600 end
return N
]==]
-- Bot : une boutique, deux objets tenus comme chez le vrai (Hold, Release, TakeHeld).
SOURCES["stub/BotService"] = [==[
local B = {}
function B.IsBotPlot(plot) return BOT.plot ~= nil and plot == BOT.plot end
function B.GetExposed(plot)
	local out = {}
	for slot, item in BOT.items do if BOT.held[item.Uid] == nil then out[slot] = item end end
	return out
end
function B.Hold(plot, uid, thief) if BOT.held[uid] then return false end BOT.held[uid] = thief return true end
function B.Release(plot, uid, thief) if BOT.held[uid] ~= thief then return false end BOT.held[uid] = nil return true end
function B.IsHeld(plot, uid) return BOT.held[uid] ~= nil end
function B.TakeHeld(plot, uid, thief) for slot, item in BOT.items do if item.Uid == uid then BOT.items[slot] = nil end end return true end
return B
]==]
-- Objets sous antivol au sol (UnboxService) : un objet d'Ada, tenu une seule fois.
SOURCES["stub/UnboxService"] = [==[
local U = {}
function U.GetFloorItem(owner, uid) return if FLOOR.owner == owner and FLOOR.item.Uid == uid and not FLOOR.held then FLOOR.item else nil end
function U.IsStealable(owner, uid) return U.GetFloorItem(owner, uid) ~= nil end
function U.HoldFloorItem(owner, uid) if U.GetFloorItem(owner, uid) == nil then return false end FLOOR.held = true FLOOR.holds += 1 return true end
function U.ReleaseFloorItem(owner, uid) FLOOR.held = false return true end
function U.TakeFloorItem(owner, uid) return FLOOR.held end
function U.IsFloorHeld(owner, uid) return FLOOR.held end
return U
]==]
IN_TUTO, PLAYED, BOT, FLOOR = {}, {}, { items = {}, held = {} }, { held = false, holds = 0, item = {} }
for _, name in { "TelemetryService", "MonetizationService", "TutorialService", "BotService", "UnboxService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end
for _, name in { "SkillTreeService", "GlassThrowService", "LockTrapService", "BaseShieldService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
-- Faux PhysicsService d'a32 complété, comme verroupiege (GlassThrowService, passage des vitres).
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
local SkillTreeService = serverModule("SkillTreeService")
local BaseShieldService = serverModule("BaseShieldService")
local ShopInside = sharedModule("ShopInside")
-- Prises Quick Grab de chacun (accroche de ContextOfferService).
local QUICK = {}
PvPService.QuickGrab = function(player, spend)
	local left = QUICK[player] or 0
	if spend then
		QUICK[player] = left - 1
		return true
	end
	return left > 0
end

-- Objets d'Ada pris dans le catalogue du passage (vieux ou neuf), sous les mêmes uid : la vérification marche dans les deux réglages.
local Items = sharedModule("Config/Items")
local ids = {}
for itemId, item in Items.ById do
	if item.Zone == 1 then
		table.insert(ids, itemId)
	end
end
table.sort(ids)
local ITEM = ids[1]
local adaProfile = newProfile()
for slot, uid in { "v-soda", "v-chips", "v-noodles" } do
	addItem(adaProfile, uid, ids[slot], slot)
end
adaProfile.BaseShieldTrial = true -- essai du bouclier déjà eu : son premier vol subi ne protège plus sa boutique
local ada = join("Ada", adaProfile)
local eve = join("Eve", newProfile())
local bob = join("Bob", newProfile())
local dan = join("Dan", newProfile())
for _, p in { ada, eve, bob, dan } do
	giveBat(p)
end
advance(1)
for _, d in Workspace:GetDescendants() do
	if d:IsA("BasePart") and d.CollisionGroup == nil then
		d.CollisionGroup = "Default"
	end
end
local THIEVES = { eve, bob, dan }
local plot = shopOf(ada)
local id, S = windowIdOf(plot), refsOfShop(plot)
local bounds = plot:FindFirstChild("Bounds")
local index = plot:GetAttribute("PlotIndex")
local FIRST = "%s grabbed it first!"

local function carrier()
	local names = {}
	for _, p in THIEVES do
		if p.Parent ~= nil and CarryService.IsCarrying(p) then
			table.insert(names, p.Name)
		end
	end
	return if #names == 0 then "personne" else table.concat(names, "+")
end
local function uidOf(player)
	local payload = CarryService.GetPayload(player)
	return payload and payload.ItemUid
end
local function isInside(player)
	local root = rootOf(player)
	return root ~= nil and ShopInside.Contains(plot, bounds, root.Position)
end
local function holdOf(phase)
	return function(player, slot)
		fireAs(player, "StealItem", index, slot or 1, phase)
		flush()
	end
end
local Begin, End, Cancel = holdOf("Begin"), holdOf("End"), holdOf("Cancel")
local function count(player, text)
	return #notifies(player, text)
end
-- Faits à l'heure dite : { { 0, function }, … }, puis `tail` s de plus.
local function play(steps, tail)
	table.sort(steps, function(a, b)
		return a[1] < b[1]
	end)
	local t = 0
	for _, step in steps do
		if step[1] > t + 1e-9 then
			advance(step[1] - t)
			t = step[1]
		end
		step[2]()
	end
	advance(tail or 0.2)
end
local function lock(seconds)
	assert(SkillTreeService.LockFor(ada, seconds))
	flush()
end
-- Remise à neuf : objets rendus, tous dehors, verrou et interdictions finis, porte cassée, les trois voleurs au présentoir 1.
local function reset()
	for _, p in THIEVES do
		if p.Parent ~= nil then
			if humanoidOf(p) == nil or humanoidOf(p).Health <= 0 then
				spawnCharacter(p, S.outside)
				giveBat(p)
			end
			if CarryService.IsCarrying(p) then
				CarryService.Fail(p, "Bat")
			end
			moveTo(p, S.outside)
		end
	end
	moveTo(ada, S.outside + S.front * 30)
	local untilAt = plot:GetAttribute("LockedUntil")
	if type(untilAt) == "number" then
		advance(math.max(0, untilAt - Workspace:GetServerTimeNow()) + 0.5)
	end
	advance(3.2) -- étourdissements, et un message par raison toutes les 3 s
	for _, p in THIEVES do
		if p.Parent ~= nil then
			local left = PvPService.GetRobCooldown(p, plot)
			if left > 0 then
				advance(left + 0.2)
			end
		end
	end
	if WindowService.IsBroken(id) and plot:GetAttribute("StealOpen") == true then
		WindowService.Rebuild(id)
		advance(0.2)
	end
	assert(plot:GetAttribute("StealOpen") == nil, "fenêtre de vol fermée avant chaque cas")
	local breaker = if dan.Parent ~= nil then dan else eve
	if not breakDoor(breaker, plot, 400) then
		dumpLog()
		for _, e in notifies(breaker) do print("NOTIF", e.t, e.args[1]) end
		print(plot:GetAttribute("LockedUntil"), Workspace:GetServerTimeNow(), WindowService.GetHP and WindowService.GetHP(id))
		error("porte pas cassée")
	end
	for _, p in THIEVES do
		if p.Parent ~= nil then
			standBy(p, plot, 1)
		end
	end
	advance(0.2)
	assert(carrier() == "personne" and DataService.Get(ada).Display["1"] == "v-soda", "objet de nouveau sur son présentoir")
end

section(`réglages (passage {PASS})`)
check(sharedModule("Config/PvP").StealGrabTime == 1, "maintien de 1 s")
check(sharedModule("LiveFeatures").On("StealFirstCome") == ON and serverModule("LockTrapService").IsOn() == TRAP, "interrupteurs du passage")

section("verrou posé pendant une prise")
do
	reset()
	-- Le bouton d'Eve (vrai PvPController) : il ne doit pas s'éteindre pendant qu'elle tient.
	Players.LocalPlayer, CLIENT_PLAYER = eve, eve
	local panel = requireModule(moduleScript(folder(folder(CONTROLLERS.Parent, "OfEve"), "Controllers"), "PvPController", "client/Controllers/PvPController.luau"), "client")
	taskLib.spawn(panel.Start)
	advance(0.5)
	local item
	for _, d in plot:GetDescendants() do
		if hasTag(d, "DisplayItem") and d:GetAttribute("DisplaySlot") == 1 then
			item = d
		end
	end
	local prompt = item and panel.GetPrompt(item)
	check(prompt ~= nil and prompt.Enabled == true, "bouton « Steal » allumé avant le verrou")
	-- Quick Grab (invite sans maintien) : tapé puis relâché, le bouton le dit au serveur (interrupteur allumé seulement).
	prompt.HoldDuration = 0
	moveTo(eve, S.outside)
	local calls = #serverCalls("StealItem")
	prompt.Triggered:Fire(eve)
	prompt.TriggerEnded:Fire(eve)
	flush()
	local list = serverCalls("StealItem")
	check(list[calls + 1].args[3] == "Begin" and (if ON then list[calls + 2] ~= nil and list[calls + 2].args[3] == "Cancel" else list[calls + 2] == nil), "bouton Quick Grab tapé puis relâché : « Begin », puis « Cancel » (allumé seulement)")
	prompt.HoldDuration = 1
	standBy(eve, plot, 1)
	advance(0.5)
	local dropped, moved = false, false
	local at = rootOf(eve).Position
	local locked = false
	ON_FRAME = function()
		if locked and carrier() == "personne" then
			dropped = dropped or prompt.Enabled ~= true or plot:GetAttribute("StealOpen") ~= true
			moved = moved or (rootOf(eve).Position - at).Magnitude > 0.01
		end
	end
	play({
		{ 0, function() Begin(eve) end },
		{ 0.4, function() lock(20) locked = true end },
		{ 1.0, function() End(eve) end },
	}, 0)
	ON_FRAME = nil
	local got = ON or TRAP
	check((carrier() == "Eve") == got, `verrou à mi-prise : l'objet va à {carrier()}`)
	check(not WindowService.IsBroken(id) and plot:GetAttribute("LockedUntil") ~= nil, "boutique verrouillée, porte refaite")
	check((not dropped and not moved) == got, "ni bouton éteint, ni voleuse sortie pendant qu'elle tient")
	if got then
		check(PvPService.IsThiefOf(eve, ada) and uidOf(eve) == "v-soda", "c'est l'objet d'Ada")
		check(DataService.Get(ada).Items["v-soda"] ~= nil and DataService.Get(eve).Items["v-soda"] == nil, "il reste à Ada jusqu'au dépôt")
		advance(0.4)
		check(CarryService.IsCarrying(eve), "elle le garde après le verrou")
		check(isInside(eve) == TRAP, if TRAP then "elle reste enfermée : mini-jeu comme avant" else "sans mini-jeu : sortie devant la porte avec l'objet")
		check((eve:GetAttribute("LockTrapState") == "Trapped") == TRAP, `état du mini-jeu : {tostring(eve:GetAttribute("LockTrapState"))}`)
		if not TRAP then
			runHome(eve, plot)
			check(DataService.Get(eve).Items["v-soda"] ~= nil and DataService.Get(ada).Items["v-soda"] == nil, "déposé chez elle : un seul exemplaire, plus chez Ada")
			addItem(DataService.Get(ada), "v-soda", ITEM)
			DataService.Get(eve).Items["v-soda"] = nil
			assert(DisplayService.PlaceAuto(ada, "v-soda", S.slots[1]) == 1, "objet reposé pour la suite")
		end
	else
		advance(0.3)
		check(not isInside(eve), "avant : sortie devant la porte, prise perdue")
	end
end

section("boutique déjà verrouillée")
do
	reset()
	moveTo(bob, S.outside)
	moveTo(dan, S.outside)
	lock(8)
	advance(0.3)
	check(isInside(eve) == TRAP, "Eve, dedans au verrou, enfermée seulement avec le mini-jeu")
	if TRAP then
		check(PvPService.Refusal(eve, plot, true) == nil and plot:GetAttribute("LockedUntil") ~= nil, "enfermée, boutique verrouillée : aucun refus")
		play({ { 0, function() Begin(eve) end }, { 1, function() End(eve) end } })
		check(carrier() == "Eve" and uidOf(eve) == "v-soda", `enfermée, prise commencée après le verrou : l'objet va à {carrier()} (Cantin 17/12 et 25/12)`)
	end
	standBy(bob, plot, 2)
	play({ { 0, function() Begin(bob, 2) end }, { 1, function() End(bob, 2) end } })
	check(not CarryService.IsCarrying(bob), "Bob, dehors au verrou puis posé dedans (triche) : prise refusée")
end

if ON then
	section("verrou à mi-prise : relâcher, ne jamais finir, être frappé")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.3, function() lock(5) end }, { 0.6, function() Cancel(eve) end }, { 1, function() End(eve) end } }, 0.3)
	check(carrier() == "personne" and isInside(eve) == TRAP, "relâchée : pas d'objet, et sans mini-jeu elle sort")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.3, function() lock(5) end } }, 1.5)
	check(isInside(eve), "à 1,8 s elle tient encore : dedans")
	advance(0.5)
	check(carrier() == "personne" and isInside(eve) == TRAP, "à 2,3 s, jamais conclue : la prise tombe, le serveur ne la garde plus dedans")
	End(eve)
	check(carrier() == "personne", "une fin tardive ne donne rien")
end

local function swing(hitter, target)
	local p = rootOf(target).Position
	moveTo(hitter, p + Vector3.new(3, 0, 0), Vector3.new(-1, 0, 0))
	if not holdsBat(hitter) then
		humanoidOf(hitter):EquipTool(batOf(hitter))
	end
	fireAs(hitter, "SwingBat")
	flush()
end

if ON then
	section("deux et trois voleurs : chaque ordre de départ, chaque ordre de fin")
	local ORDERS = { { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }
	for _, starts in ORDERS do
		for _, ends in ORDERS do
			if WindowService.IsBroken(id) and plot:GetAttribute("StealOpen") == true and carrier() == "personne" then
				advance(0.3)
			else
				reset()
			end
			local first = THIEVES[starts[1]]
			local before = {}
			local steps = {}
			for rank, who in starts do
				local p = THIEVES[who]
				before[p] = count(p, string.format(FIRST, first.Name))
				table.insert(steps, { (rank - 1) * 0.1, function() Begin(p) end })
			end
			for rank, who in ends do
				local p = THIEVES[who]
				table.insert(steps, { 1.2 + (rank - 1) * 0.2, function() End(p) end })
			end
			play(steps, 0.2)
			local told = 0
			for _, p in THIEVES do
				told += count(p, string.format(FIRST, first.Name)) - before[p]
			end
			check(carrier() == first.Name, `départ {starts[1]}{starts[2]}{starts[3]}, fin {ends[1]}{ends[2]}{ends[3]} : l'objet va à {carrier()} (attendu {first.Name})`)
			check(count(first, string.format(FIRST, first.Name)) == 0 and told <= 2, "jamais un message au gagnant")
			reset()
		end
	end

	section("deux voleurs : le mot, et rien de plus")
	reset()
	local b0 = count(bob, "Eve grabbed it first!")
	play({ { 0, function() Begin(eve) end }, { 0.3, function() Begin(bob) end }, { 1.3, function() End(bob) end }, { 1.4, function() check(carrier() == "personne", "Bob a fini le premier : il attend, Eve tient toujours") end }, { 1.6, function() End(eve) end } })
	check(carrier() == "Eve", "Eve, commencée la première, finit après : c'est elle qui a l'objet")
	check(count(bob, "Eve grabbed it first!") == b0 + 1, "un mot à Bob")
	advance(1)
	End(bob)
	advance(0.5)
	check(carrier() == "Eve", "Bob ne reçoit rien ensuite")
	reset()
	b0 = count(dan, "Eve grabbed it first!")
	play({ { 0, function() Begin(eve) end }, { 0.6, function() Begin(dan) end }, { 1, function() End(eve) end } })
	check(carrier() == "Eve" and count(dan, "Eve grabbed it first!") == b0 + 1, "Dan encore en train de tenir : prévenu aussi")

	section("le premier perd sa place : le suivant, déjà fini, reçoit l'objet tout de suite")
	local LOSSES = {
		{ "relâche", function() Cancel(eve) end },
		{ "s'éloigne", function() moveTo(eve, S.slots[1] + Vector3.new(0, 0, 14)) end },
		{ "frappée par Ada", function() swing(ada, eve) end },
		{ "meurt", function() kill(eve) end },
		{ "commence un autre objet", function() standBy(eve, plot, 2) Begin(eve, 2) end },
	}
	for _, case in LOSSES do
		reset()
		play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1.1, function() End(bob) end } }, 0)
		check(carrier() == "personne", `{case[1]} : avant, Bob attend`)
		case[2]()
		advance(0.15)
		check(carrier() == "Bob" and uidOf(bob) == "v-soda", `Eve {case[1]} : l'objet va à {carrier()} en 0,15 s`)
	end
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.5, function() Cancel(eve) end }, { 1.1, function() End(bob) end } }, 0)
	check(carrier() == "Bob", "Eve relâche avant que Bob ait fini : il prend l'objet à sa fin, sans attendre")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.5, function() Cancel(eve) end }, { 0.6, function() Begin(eve) end }, { 1.1, function() End(bob) end } }, 0)
	check(carrier() == "Bob", "Eve relâche puis reprend : elle repasse derrière Bob")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.2, function() Begin(dan) end }, { 1.2, function() End(bob) End(dan) moveTo(bob, S.slots[1] + Vector3.new(0, 0, 14)) Cancel(eve) end } }, 0.25)
	check(carrier() == "Dan", "Bob, fini, s'est éloigné pendant son attente : l'objet va à Dan")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1.1, function() End(bob) end }, { 1.2, function() Begin(bob) end }, { 1.3, function() Cancel(bob) end }, { 1.4, function() Cancel(eve) end } }, 0.15)
	check(carrier() == "Bob", "Bob rappuie puis relâche pendant son attente : sa place est gardée")

	section("personne ne garde une place sans la mériter")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1.1, function() moveTo(eve, S.outside) End(bob) end } }, 0)
	check(carrier() == "Bob", "Eve partie hors de portée à l'instant même : Bob servi sans attendre")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1.1, function() End(bob) end }, { 1.9, function() check(carrier() == "personne", "1,9 s : Eve n'a pas conclu, Bob attend encore") end } }, 0.25)
	check(carrier() == "Bob", "2,15 s : Eve n'a jamais conclu, Bob est servi")
	reset()
	play({ { 0, function() Begin(eve) Begin(bob) end }, { 1, function() End(bob) end } }, 1.25)
	check(carrier() == "Bob", "partis au même instant, Eve ne conclut jamais : Bob ne perd pas sa place avec elle")
	reset()
	local loop = { { 0.05, function() Begin(bob) end }, { 1.05, function() End(bob) end } }
	for i = 0, 10 do
		table.insert(loop, { i * 0.1, function() Begin(eve) end })
	end
	play(loop, 0)
	check(carrier() == "Bob", "Eve envoie « Begin » en boucle : Bob a l'objet à la fin de son maintien")
	reset()
	moveTo(eve, S.outside)
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1.1, function() End(bob) end } }, 0)
	check(carrier() == "Bob", "« Begin » envoyé de dehors : aucune place prise")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.3, function() End(bob) end }, { 1, function() End(eve) end } })
	check(carrier() == "Eve", "« End » trop tôt : la prise de Bob tombe, rien ne change pour Eve")

	section("Quick Grab")
	reset()
	QUICK[bob] = 1
	play({ { 0, function() Begin(eve) end }, { 0.5, function() Begin(bob) end }, { 0.7, function() check(carrier() == "personne" and QUICK[bob] == 1, "Eve a commencé avant : Quick Grab attend, rien de dépensé") end }, { 1, function() End(eve) end } })
	check(carrier() == "Eve" and QUICK[bob] == 1, "Eve prend l'objet, la prise payée de Bob lui reste")
	reset()
	QUICK[bob] = 1
	play({ { 0, function() Begin(eve) end }, { 0.5, function() Begin(bob) end }, { 0.8, function() Cancel(eve) end } }, 0.15)
	check(carrier() == "Bob" and QUICK[bob] == 0, "Eve relâche : Quick Grab prend tout de suite, une prise dépensée")
	reset()
	QUICK[bob] = 1
	play({ { 0, function() Begin(eve) end }, { 0.5, function() Begin(bob) end }, { 0.7, function() QUICK[bob] = 0 end }, { 0.8, function() Cancel(eve) end } }, 0.15)
	check(carrier() == "personne" and QUICK[bob] == 0, "plus de prise payée à son tour : rien (il n'a pas tenu)")
	reset()
	QUICK[bob] = 1
	Begin(bob)
	check(carrier() == "Bob" and QUICK[bob] == 0, "premier sur l'objet : pris au tap, une prise dépensée, comme avant")
	QUICK[bob] = nil

	section("Quick Grab derrière quelqu'un : la place est à qui reste appuyé (Cantin 25/12)")
	reset()
	QUICK[bob] = 1
	play({ { 0, function() Begin(eve) end }, { 0.2, function() Begin(bob) end }, { 0.3, function() Cancel(bob) end }, { 0.4, function() Begin(dan) end }, { 0.8, function() Cancel(eve) end }, { 1.2, function() check(carrier() == "personne" and QUICK[bob] == 1, "Bob a lâché : Eve partie, il ne reçoit rien") end }, { 1.4, function() End(dan) end } }, 0)
	check(carrier() == "Dan" and QUICK[bob] == 1, "Dan, resté appuyé, a l'objet ; rien de dépensé pour Bob")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.2, function() Begin(bob) end }, { 0.3, function() Cancel(bob) end }, { 0.4, function() Begin(dan) end }, { 1.4, function() End(dan) end }, { 1.5, function() Cancel(eve) end } }, 0.15)
	check(carrier() == "Dan" and QUICK[bob] == 1, "pareil quand Dan a déjà mené son maintien au bout")
	QUICK[bob] = nil

	section("« Begin » renvoyé sans fin sous verrou")
	reset()
	local again = { { 0, function() Begin(eve) end }, { 0.3, function() lock(8) end } }
	for i = 1, 5 do
		table.insert(again, { i * 0.5, function() Begin(eve) end })
	end
	play(again, 0.2)
	check(isInside(eve) == TRAP, if TRAP then "enfermée par le mini-jeu : dedans, comme avant" else "sans mini-jeu : sortie, la prise recommencée sous verrou ne la retient pas")

	section("les protections font tomber la prise, premier et suivants")
	for _, case in {
		{ "bouclier acheté", function() assert(BaseShieldService.GrantFor(ada, 5)) end, function() advance(5.2) end, "This shop has a shield!" },
		{ "Ada dans son tuto", function() IN_TUTO[ada] = true end, function() IN_TUTO[ada] = nil end, "still in the tutorial" },
		{ "Ada débutante", function() PLAYED[ada] = 60 end, function() PLAYED[ada] = nil end, "This player is new" },
	} do
		reset()
		local told = count(eve, case[4])
		play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.9, function() End(bob) end }, { 0.95, case[2] }, { 1, function() End(eve) end } }, 0.4)
		check(carrier() == "personne", `{case[1]} pendant la prise : personne n'a l'objet`)
		check(count(eve, case[4]) == told + 1, "Eve lit pourquoi")
		check(DataService.Get(ada).Display["1"] == "v-soda", "l'objet est resté sur son présentoir")
		case[3]()
	end
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.4, function() swing(ada, eve) end }, { 1, function() End(eve) end } })
	check(carrier() == "personne" and PvPService.GetRobCooldown(eve, plot) > 0, "seule, frappée par Ada : prise perdue, interdite comme avant")
	check(PvPService.GetRobCooldown(bob, plot) == 0, "Bob pas interdit")

	section("verrou et file ensemble")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 0.5, function() lock(5) end }, { 1.1, function() End(bob) end }, { 1.2, function() Cancel(eve) end } }, 0.15)
	check(carrier() == "Bob", "verrou à mi-prise, Eve relâche : Bob, commencé avant le verrou, part avec l'objet")
end

if not ON then
	section("coupé : le premier qui finit, comme avant")
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.3, function() Begin(bob) end }, { 1.3, function() End(bob) end }, { 1.4, function() End(eve) end } })
	check(carrier() == "Bob", `Bob finit avant Eve : l'objet va à {carrier()}`)
	check(count(eve, "grabbed it first!") == 0 and count(bob, "grabbed it first!") == 0, "aucun nouveau message")
	reset()
	QUICK[bob] = 1
	play({ { 0, function() Begin(eve) end }, { 0.5, function() Begin(bob) end } }, 0)
	check(carrier() == "Bob" and QUICK[bob] == 0, "Quick Grab passe devant, comme avant")
	QUICK[bob] = nil
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.5, function() Begin(eve) end }, { 1, function() End(eve) end } })
	check(carrier() == "personne", "« Begin » rouvre le maintien à zéro (a265)")
	reset()
	play({ { 0, function() Begin(eve) end }, { 2.2, function() End(eve) end } })
	check(carrier() == "personne", "maintien jamais conclu : perdu après 2 s")
end

section("objet sous antivol au sol")
do
	reset()
	FLOOR.owner = ada
	FLOOR.item = { Uid = "v-sol", ItemId = ITEM, Rarity = "Common", Income = 5, Position = S.slots[1], UnlockAt = math.huge }
	addItem(DataService.Get(ada), "v-sol", ITEM)
	local function floor(player, phase)
		fireAs(player, "StealFloorItem", index, "v-sol", phase)
		flush()
	end
	play({ { 0, function() floor(eve, "Begin") end }, { 0.2, function() floor(bob, "Begin") end }, { 1.2, function() floor(bob, "End") end }, { 1.4, function() floor(eve, "End") end } })
	check(carrier() == (if ON then "Eve" else "Bob"), `deux voleurs au sol : {carrier()}`)
	check(FLOOR.held and FLOOR.holds == 1, "l'objet au sol n'est tenu qu'une fois")
	reset()
	play({ { 0, function() floor(eve, "Begin") end }, { 0.4, function() lock(5) end }, { 1, function() floor(eve, "End") end } })
	check((carrier() == "Eve") == (ON or TRAP), `verrou à mi-prise au sol : {carrier()}`)
	reset()
	if ON then
		play({ { 0, function() floor(eve, "Begin") end }, { 0.2, function() floor(bob, "Begin") end }, { 1.2, function() floor(bob, "End") end }, { 1.3, function() floor(eve, "Cancel") end } }, 0.15)
		check(carrier() == "Bob" and uidOf(bob) == "v-sol", "au sol, Eve relâche : Bob servi")
		reset()
		if TRAP then
			lock(5)
			advance(0.2)
			play({ { 0, function() floor(eve, "Begin") end }, { 1, function() floor(eve, "End") end } })
			check(carrier() == "Eve" and uidOf(eve) == "v-sol", "au sol, enfermée, commencée après le verrou : prise")
		end
	end
end

section("boutique du bot")
do
	reset()
	BOT.plot = assert(PlotService.ReserveForBot("Bot"), "boutique du bot")
	BOT.items = { [1] = { Uid = "b-1", ItemId = ITEM, Income = 5, Rarity = "Common" } }
	WindowService.GetFreePlotHP = function(model) -- accroche de BotService
		return if model == BOT.plot then 30 else 0
	end
	advance(0.5)
	local other = refsOfShop(BOT.plot)
	assert(breakDoor(dan, BOT.plot, 400), "porte du bot cassée")
	local botIndex = BOT.plot:GetAttribute("PlotIndex")
	for _, p in { eve, bob } do
		standBy(p, BOT.plot, 1)
	end
	advance(0.2)
	local function bot(player, phase)
		fireAs(player, "StealItem", botIndex, 1, phase)
		flush()
	end
	play({ { 0, function() bot(eve, "Begin") end }, { 0.2, function() bot(bob, "Begin") end }, { 1.2, function() bot(bob, "End") end }, { 1.4, function() bot(eve, "End") end } })
	check(carrier() == (if ON then "Eve" else "Bob"), `deux voleurs chez le bot : {carrier()}`)
	for _, p in { eve, bob } do
		CarryService.Fail(p, "Bat")
		moveTo(p, other.outside)
	end
	advance(0.3)
	check(next(BOT.held) == nil, "l'objet du bot est revenu")
end

section("départs")
do
	reset()
	play({ { 0, function() Begin(eve) end }, { 0.1, function() Begin(bob) end }, { 1, function() if not ON then End(eve) end end }, { 1.1, function() End(bob) end } }, 0)
	leave(eve)
	advance(0.15)
	check(carrier() == (if ON then "Bob" else "personne"), `Eve quitte le jeu : l'objet va à {carrier()}`)
	reset()
	play({ { 0, function() Begin(bob) end }, { 0.1, function() Begin(dan) end }, { 0.5, function() leave(ada) end }, { 1, function() End(bob) End(dan) end } }, 0.5)
	check(carrier() == "personne", "Ada quitte le jeu pendant la prise : personne n'a l'objet")
	check(STORE[ada.UserId].Items["v-soda"] ~= nil, "l'objet est dans la sauvegarde d'Ada")
end
check(logCount("tick :") == 0, "aucune erreur dans les passages du serveur")
summary(`scénario {SCENARIO}`)
