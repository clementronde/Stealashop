--!nocheck
-- Banc prime, partie « vol » (voir run.sh) : vrais BountyService, StealStreakService, BatService, PvPService, CarryService,
-- DisplayService, WindowService, Prize/Grant et Net sur le faux Roblox d'a32 ; vrais coups de batte (remote SwingBat) et vrais
-- vols entre joueurs. Bouchons : profil en mémoire, temps de jeu, vigiles, UnboxService (écouteurs d'objet rangé).
-- Attentes en littéraux : 5 vols, 120 s puis 30 s de plus par vol, 50 $ par minute au moins (chasseur sans revenu : 100 $).
local PASS = PRIME_PASS
local ON = PASS == "on"
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
for _, name in { "StealStreak", "BeginnerRobShield", "ShopLock", "BatFreePvP", "ThiefHitByAnyone", "TutorialSafe", "ShopAttackerMark", "Gear" } do
	setFeature(name, true)
end

STOWED, CATCH, PLAYED, ECONOMY = {}, {}, {}, {}
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy(p, kind, amount, sku) table.insert(ECONOMY, { p, kind, amount, sku }) end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "return { IsActive = function() return false end }"
SOURCES["stub/TrainingService"] = "return { IsTraining = function() return false end }"
SOURCES["stub/UnboxService"] = "return { OnItemStowed = function(fn) table.insert(STOWED, fn) return function() end end }"
SOURCES["stub/GlassThrowService"] = "return { IsThrown = function() return false end }"
SOURCES["stub/GuardService"] = "return { IsStunned = function() return false end, OnCatch = function(fn) table.insert(CATCH, fn) return function() end end }"
SOURCES["stub/MonetizationService"] = "return { Priority = 150, GetRewardTemporary = function() return 1 end, GetTemporaryIncomeMultiplier = function() return 1 end }"
SOURCES["stub/PotionService"] = "return {}"
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return SHIELDED[player] == true end
function N.GetShieldPlayed(player) return PLAYED[player] or 3600 end
return N
]==]
for _, name in { "TelemetryService", "TutorialService", "TrainingService", "UnboxService", "GuardService", "MonetizationService", "PotionService", "GlassThrowService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")
moduleScript(folder(SERVICES, "Prize"), "Grant", "server/Services/Prize/Grant.luau")
moduleScript(SERVICES, "StealStreakService", "server/Services/StealStreakService.luau")
moduleScript(SERVICES, "BountyService", "server/Services/BountyService.luau")
moduleScript(SERVICES, "InvisibleService", "server/Services/InvisibleService.luau")
moduleScript(SERVICES, "GearService", "server/Services/GearService.luau")
startServer()
local Bounty = serverModule("BountyService")

local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
local dan = join("Dan", newProfile())
advance(1)
for _, p in { ada, bob, dan } do
	giveBat(p)
end
FRAME = 0.1 -- images plus larges : parcours longs, rien ici ne se joue à l'image
local GRAB = sharedModule("Config/PvP").StealGrabTime
local STREET = Vector3.new(450, 3, 0) -- hors de la zone safe (hub : 300 studs autour de l'origine)
local DROP = { Kind = "NPCItem", ItemId = "Z1_Donut", Rarity = "Common", Zone = 1, StoreId = "S", SlotId = "1", Luck = 1 }

local function streak(p) return p:GetAttribute("StealStreak") or 0 end
local function cash(p) return STORE[p.UserId].Cash end
local function npc(p, n) -- n objets de magasin rapportés
	for _ = 1, n do
		for _, fn in STOWED do
			fn(p, "uid", "Z1_Donut", "STORE_Z1")
		end
		flush()
	end
end
local function announces(p, text)
	return #remotes("Announce", function(e) return e.to == p and string.find(e.args[1] .. "|" .. e.args[2], text, 1, true) ~= nil end)
end
local function carry(p)
	CarryService.Fail(p, "Bat")
	flush()
	return CarryService.StartCarry(p, table.clone(DROP)) ~= false and CarryService.IsCarrying(p)
end
local function aim(hitter, target, gap)
	moveTo(hitter, rootOf(target).Position + Vector3.new(gap or -3, 0, 0), Vector3.new(if (gap or -3) < 0 then 1 else -1, 0, 0))
	if not holdsBat(hitter) then
		humanoidOf(hitter):EquipTool(batOf(hitter))
	end
end
local function swing(hitter, target, gap)
	aim(hitter, target, gap)
	advance(0.9)
	aim(hitter, target, gap)
	fireAs(hitter, "SwingBat")
	flush()
end
local function rest() -- étourdissements finis, personne ne porte rien, chacun loin des autres
	for i, p in { ada, bob, dan } do
		if p.Parent == Players then
			CarryService.Fail(p, "Bat")
			moveTo(p, Vector3.new(-60 * i, 3, -30))
		end
	end
	advance(8)
end
local function grab(thief, plot, slot) -- vraie prise sur un présentoir, porte cassée
	breakDoor(thief, plot, 300)
	standBy(thief, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(thief, "StealItem", index, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", index, slot, "End")
	flush()
	local held = CarryService.GetPayload(thief)
	return held ~= nil and held.Kind == "PlayerItem"
end
local function steal(thief, plot, slot) -- vrai vol entier, jusqu'au dépôt
	local ok = grab(thief, plot, slot)
	runHome(thief, plot)
	advance(1)
	return ok and not CarryService.IsCarrying(thief)
end
local function newDay() -- les notes datent d'hier (une journée entière simulée : partie « profil »)
	for _, p in { ada, bob, dan } do
		local memory = STORE[p.UserId].BountyDay
		if memory then
			memory.Day -= 1
		end
	end
end

section(`1. ouverture (passe {PASS})`)
local plotA = shopOf(ada)
npc(bob, 4)
check(streak(bob) == 4 and Bounty.Get(bob) == nil, "4 vols : pas de prime")
check(announces(bob, "") + announces(dan, "") == 0, "4 vols : aucune annonce")
check(steal(bob, plotA, 1), "5e vol : un vrai vol chez Ada, déposé")
check(streak(bob) == 5, `série de 5 ({streak(bob)})`)
check(Bounty.Get(bob) == (if ON then 120 else nil), `prime de 120 s ({tostring(Bounty.Get(bob))})`)
for _, p in { ada, bob, dan } do
	check(announces(p, "BOUNTY on Bob: 5 steals in a row!") == (if ON then 1 else 0), `{p.Name} : annonce, une fois`)
end
check(announces(dan, "Hit them outside the safe zone while they carry an item: $100!") == (if ON then 1 else 0), "Dan : sa prime à lui, 100 $")
check(announces(bob, "|That's you! Every steal raises it. Don't get hit!") == (if ON then 1 else 0), "Bob : sa propre ligne")
if not ON then
	carry(bob)
	moveTo(bob, STREET)
	swing(dan, bob)
	check(streak(bob) == 0 and not CarryService.IsCarrying(bob), "coupé : le coup porte et la série tombe, comme avant")
	check(cash(dan) == 1000 and STORE[dan.UserId].BountyDay == nil and STORE[bob.UserId].BountyDay == nil, "coupé : ni argent ni champ")
	check(#remotes("Notify", function(e) return string.find(string.lower(e.args[1]), "bounty", 1, true) ~= nil end) == 0, "coupé : aucun message")
	summary(`banc prime, vol ({PASS})`)
	return
end

section("2. elle monte ; une même victime ne compte qu'une fois par série")
check(steal(bob, plotA, 2), "2e vrai vol chez Ada")
check(streak(bob) == 6 and Bounty.Get(bob) == 120, `série de 6, 5 vols réels : toujours 120 s ({tostring(Bounty.Get(bob))})`)
npc(bob, 1)
check(Bounty.Get(bob) == 150, `6 vols réels : 150 s ({tostring(Bounty.Get(bob))})`)
check(#notifies(bob, "The bounty on you went up! Don't get hit!") == 1, "Bob prévenu de la hausse")
npc(bob, 3)
check(Bounty.Get(bob) == 240 and announces(dan, "BOUNTY on Bob") == 1, "9 vols réels : 240 s, pas de nouvelle annonce")
npc(bob, 1)
check(Bounty.Get(bob) == 270 and announces(dan, "BOUNTY on Bob: 10 steals in a row!") == 1, "10 vols réels : 270 s, réannoncée")

section("3. touchée")
check(carry(bob), "Bob porte un objet de magasin")
moveTo(bob, STREET)
swing(dan, bob)
check(not CarryService.IsCarrying(bob) and streak(bob) == 0, "le coup fait tomber l'objet et la série, comme avant")
check(cash(dan) == 1225, `Dan touche 270 s à 50 $ la minute : 225 $ ({cash(dan) - 1000})`)
check(#notifies(dan, "BOUNTY! You stopped Bob: +$225!") == 1 and #notifies(bob, "Dan collected the bounty on you!") == 1, "messages au chasseur et au voleur")
check(Bounty.Get(bob) == nil and cash(bob) == 1000, "prime finie, Bob ne perd pas d'argent")
check(#ECONOMY == 1 and ECONOMY[1][1] == dan and ECONOMY[1][3] == 225 and ECONOMY[1][4] == "Bounty", "télémétrie : un gain de 225 $")
swing(dan, bob)
check(cash(dan) == 1225, "deuxième coup : rien")

section("4. un couple, une prime par jour, dans les deux sens")
rest()
npc(bob, 5)
check(announces(dan, "|No bounty left for you on this thief today.") == 1, "Dan prévenu qu'il ne la touchera pas")
check(carry(bob), "Bob porte")
moveTo(bob, STREET)
swing(dan, bob)
check(streak(bob) == 0 and cash(dan) == 1225, "Dan refrappe Bob : rien")
check(#notifies(dan, "No bounty left for you on this thief today.") == 1, "et il sait pourquoi")
rest()
npc(dan, 5)
check(Bounty.Get(dan) == 120, "Dan devient le voleur recherché")
check(carry(dan), "Dan porte")
moveTo(dan, STREET)
swing(bob, dan)
check(streak(dan) == 0 and cash(bob) == 1000, "sens inverse, même couple : rien")
rest()
npc(bob, 5)
check(carry(bob), "Bob porte")
moveTo(bob, STREET)
swing(ada, bob)
local adaPaid = cash(ada) - 1000
check(adaPaid >= 100 and STORE[ada.UserId].BountyDay.Pairs[tostring(bob.UserId)] == true, `autre chasseur : Ada touche ({adaPaid})`)

section("4 bis. annonce sans preneur")
rest()
local heard = announces(dan, "") + announces(ada, "") + announces(bob, "")
npc(bob, 6)
check(Bounty.Get(bob) == 150, "Dan et Ada ont déjà eu leur prime du jour sur Bob : série de 6")
check(announces(dan, "") + announces(ada, "") + announces(bob, "") == heard, "personne ne peut la toucher : aucune annonce")
check(#notifies(bob, "The bounty on you went up!") == 4, `ni message de hausse, toujours 4 ({#notifies(bob, "The bounty on you went up!")})`)
newDay()
npc(bob, 1)
check(announces(dan, "BOUNTY on Bob: 7 steals in a row!") == 1, "un chasseur redevient possible : annoncée au vol suivant")

section("5. mains vides et zone safe")
rest()
kill(bob)
spawnCharacter(bob, Vector3.new(0, 3, 0))
giveBat(bob)
advance(1)
check(streak(bob) == 0, "nouvelle série")
npc(bob, 5)
moveTo(bob, STREET)
swing(dan, bob)
check(streak(bob) == 0 and cash(dan) == 1225, `Bob ne porte rien : coup libre, série cassée, rien de touché ({streak(bob)}, {cash(dan)})`)
rest()
npc(bob, 5)
check(grab(bob, plotA, 3), "Bob prend un objet d'Ada")
moveTo(bob, HUB_CENTER)
advance(0.3)
swing(dan, bob)
check(streak(bob) == 0 and cash(dan) == 1225, "voleur frappé en zone safe : rien")
rest()
npc(bob, 5)
check(grab(bob, plotA, 4), "Bob reprend un objet d'Ada")
moveTo(bob, Vector3.new(302, 3, 0))
advance(0.3)
swing(dan, bob, -4)
check(streak(bob) == 0 and cash(dan) == 1225, "chasseur encore dans la zone safe (298) : rien")
rest()
npc(bob, 5)
check(grab(bob, plotA, 5), "Bob prend le dernier")
moveTo(bob, Vector3.new(298, 3, 0))
advance(0.3)
moveTo(dan, Vector3.new(302, 3, 0), Vector3.new(-1, 0, 0))
if not holdsBat(dan) then
	humanoidOf(dan):EquipTool(batOf(dan))
end
fireAs(dan, "SwingBat")
flush()
check(streak(bob) == 0 and cash(dan) == 1225, "voleur encore dans la zone safe, chasseur dehors : rien")

section("6. débutant protégé")
rest()
SHIELDED[bob] = true
npc(bob, 6)
check(Bounty.Get(bob) == nil, "bouclier de 10 min : pas de prime")
SHIELDED[bob] = nil
PLAYED[bob] = 700
npc(bob, 1)
check(Bounty.Get(bob) == nil, "protégé contre le vol (15 min) : pas de prime")
PLAYED[bob] = nil
npc(bob, 1)
check(Bounty.Get(bob) == 210, "protection finie : prime au vol suivant (8 vols : 210 s)")
check(carry(bob), "Bob porte")
PLAYED[bob] = 700
moveTo(bob, STREET)
swing(dan, bob)
check(streak(bob) == 0 and cash(dan) == 1225, `protégé au moment du coup : rien ({streak(bob)}, {cash(dan)})`)
PLAYED[bob] = nil

section("7. deux chasseurs au même instant")
rest()
npc(bob, 5)
check(carry(bob), "Bob porte")
moveTo(bob, STREET)
local before = cash(ada) + cash(dan)
aim(dan, bob, -3)
aim(ada, bob, 3)
advance(1)
aim(dan, bob, -3)
aim(ada, bob, 3)
fireAs(dan, "SwingBat")
fireAs(ada, "SwingBat")
flush()
check(cash(dan) == 1325 and cash(ada) + cash(dan) - before == 100, `une seule prime de 100 $ ({cash(ada) + cash(dan) - before}, {cash(dan)}, {streak(bob)}, porte {CarryService.IsCarrying(bob)})`)

section("7 bis. gifle (équipement, vrai GearService)")
newDay()
rest()
npc(bob, 5)
check(carry(bob), "Bob porte")
moveTo(bob, STREET)
STORE[dan.UserId].Gear = { "Slap" }
for _, tool in dan.Character:GetChildren() do
	if tool:IsA("Tool") then
		tool.Parent = dan:FindFirstChild("Backpack")
	end
end
local slap = make("Tool", { Name = "TOOL_Slap" })
slap:SetAttribute("GearId", "Slap")
slap.Parent = dan.Character
moveTo(dan, STREET + Vector3.new(-3, 0, 0), Vector3.new(1, 0, 0))
advance(0.1)
local danBefore = cash(dan)
fireAs(dan, "UseGear", "Slap")
flush()
check(not CarryService.IsCarrying(bob) and streak(bob) == 0, "la gifle fait tomber l'objet et la série")
check(cash(dan) - danBefore == 100, `une prime de 100 $ ({cash(dan) - danBefore})`)
fireAs(dan, "UseGear", "Slap")
slap:Destroy()
swing(dan, bob)
advance(9)
swing(dan, bob)
check(cash(dan) - danBefore == 100, "une seule, même en refrappant")

section("8. la prime tombe avec la série")
rest()
npc(ada, 5)
check(Bounty.Get(ada) == 120, "prime sur Ada")
for _, fn in CATCH do
	fn(ada, 2, false, true)
end
flush()
check(Bounty.Get(ada) == nil, "attrapée par un vigile : plus de prime")
npc(ada, 5)
kill(ada)
flush()
check(Bounty.Get(ada) == nil, "morte : plus de prime")

section("9. départ")
npc(bob, 5)
check(Bounty.Get(bob) == 120, `prime sur Bob ({tostring(Bounty.Get(bob))}, {streak(bob)})`)
leave(bob)
advance(1)
check(Bounty.Get(bob) == nil, "parti : plus de prime")
npc(dan, 1)
for _, line in LOG do
	if line.kind == "WARN" and string.find(line.text, "Bounty", 1, true) then
		check(false, `sortie : {line.text}`)
		break
	end
end
summary(`banc prime, vol ({PASS})`)
