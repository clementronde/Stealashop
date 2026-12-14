--!nocheck
-- Banc longlock (14/12, L-901, Clément : Long Lock ×2 sur le verrou de la boutique, et plus de trou après le verrou, à la
-- main seulement). SCENARIO (posé par run.sh) :
--   on         Features.LongLockFactor et LockNoGap allumés (avec LockNoCooldown), LockPlusFive coupé ;
--   plus5      les mêmes, avec LockPlusFive (30 / 35 / 40 s) ;
--   off        LongLockFactor et LockNoGap coupés : exactement comme avant (gamepass sans effet, trou de 30 s) ;
--   verrouoff  allumés, mais Features.ShopLock = false : LockShop ignoré.
-- MonetizationService en bouchon : HasPass(player, "FastOpen") vrai pour les joueurs de PASS ; chaque clé demandée est notée.
-- Attentes en littéraux. Régressions attrapées : ×2 absent, appliqué sans le gamepass, appliqué coupé, appliqué avant le
-- bonus VIP ; trou ou recharge restés allumés ; verrou relancé sans demande (fin du verrou, joueur immobile sur le bouton au
-- sol) ; texte de l'invite qui ne suit pas ; DelayFactor (antivol) demandé à la place.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO ~= "off"
local PLUS5 = SCENARIO == "plus5"
setFeature("ShopLock", SCENARIO ~= "verrouoff")
setFeature("LongLockFactor", ON)
setFeature("LongLockFactorDev", false)
setFeature("LockNoGap", ON)
setFeature("LockNoGapDev", false)
setFeature("LockNoCooldown", true)
setFeature("LockNoCooldownDev", false)
setFeature("LockPlusFive", PLUS5)
setFeature("LockPlusFiveDev", false)
setFeature("UpgradesList", false)
setFeature("UpgradesListDev", false)
setFeature("SkillTreeV2", false)
setFeature("SkillTreeV2Dev", false)
setFeature("ShopLockFloorButton", true)
setFeature("ShopLockFloorButtonDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
SOURCES["stub/MonetizationService"] = [==[
local MonetizationService = { Asked = {}, Owners = {} }
function MonetizationService.HasPass(player, key)
	table.insert(MonetizationService.Asked, key)
	return key == "FastOpen" and MonetizationService.Owners[player.Name] == true
end
return MonetizationService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "MonetizationService", "stub/MonetizationService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(CONTROLLERS, "ShopLockController", "client/Controllers/ShopLockController.luau")

-- Bouton au sol d'Ada (comme le banc lockbutton).
local function addButton(shopModel)
	local origin = shopModel.PrimaryPart.CFrame
	return make("Part", { Name = "LockButton", Anchored = true, CanCollide = false, Size = Vector3.new(4, 0.3, 4), CFrame = origin * CFrame.new(10, 0.3, -30) }, shopModel)
end
local adaButton = addButton(SHOPS[1].model)

startServer()
local SkillTree = sharedModule("Config/SkillTree")
local Monetization = serverModule("MonetizationService")
local SkillTreeService = serverModule("SkillTreeService")
-- VIP : 10 s de plus pour Vic (CurtainBonus), comme l'accroche de MonetizationService.
SkillTreeService.GetLockBonus = function(player)
	return if player.Name == "Vic" then 10 else 0
end
Monetization.Owners = { Bob = true, Cy = true, Dan = true, Vic = true }

local function profile(level)
	local data = newProfile()
	data.SkillTree = { Curtain = level }
	return data
end
local ada = join("Ada", victimProfile()) -- boutique 1, sans le gamepass
local bob = join("Bob", profile(0))
local cy = join("Cy", profile(1))
local dan = join("Dan", profile(2))
local vic = join("Vic", profile(0))
advance(1.2)
bob:SetAttribute("PassFastOpen", true) -- posé par MonetizationService dans le vrai jeu
startClient(bob)
advance(0.5)

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft(player)
	local u = shopOf(player):GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end
local function gapAfterEnd(player)
	local u, r = shopOf(player):GetAttribute("LockedUntil"), player:GetAttribute("LockReadyAt")
	return if type(u) == "number" and type(r) == "number" then r - u else nil
end
local function lastNote(player)
	local l = notifies(player)
	return if #l > 0 then l[#l].args[1] else nil
end
local function lock(player)
	fireAs(player, "LockShop")
	flush()
end
local function promptText(player)
	local p = shopOf(player):FindFirstChild("LockPrompt", true)
	return if p then p.ActionText else nil
end
local function touch(player, moving)
	rootOf(player).AssemblyLinearVelocity = if moving then Vector3.new(16, 0, 0) else Vector3.zero
	adaButton.Touched:Fire(rootOf(player))
	flush()
end
local function near(a, b)
	return math.abs(a - b) < 0.2
end

section(`configuration (passe {SCENARIO})`)
check(SkillTree.Lock.BaseDuration == 30 and SkillTree.Lock.Cooldown == 120, "Lock : 30 s offertes, recharge 120 s (inchangés)")
check(SkillTree.LongLockFactor() == (if ON then 2 else 1), `LongLockFactor = {if ON then 2 else 1} (trouvé {SkillTree.LongLockFactor()})`)
check(SkillTree.LockCooldown() == (if ON then 0 else 30), `trou après le verrou = {if ON then 0 else 30} s (trouvé {SkillTree.LockCooldown()})`)
local cyEffect, danEffect = if PLUS5 then 35 else 45, if PLUS5 then 40 else 60
check(SkillTree.ById.Curtain.Effects[1] == cyEffect and SkillTree.ById.Curtain.Effects[2] == danEffect, `Curtain niveaux 1 et 2 = {cyEffect}, {danEffect} s`)

section("invite du propriétaire du gamepass (client de Bob)")
if SCENARIO == "verrouoff" then
	check(promptText(bob) == nil, "verrou éteint : pas d'invite")
else
	local expected = if ON then "Lock (60s)" else "Lock (30s)"
	check(promptText(bob) == expected, `« {expected} » (trouvé « {promptText(bob)} »)`)
	bob:SetAttribute("PassFastOpen", nil)
	advance(0.3)
	check(promptText(bob) == "Lock (30s)", `sans l'attribut PassFastOpen : « Lock (30s) » (trouvé « {promptText(bob)} »)`)
	bob:SetAttribute("PassFastOpen", true)
	advance(0.3)
end

if SCENARIO == "verrouoff" then
	section("verrou éteint : LockShop ignoré, gamepass ou non")
	local notes = #notifies(bob)
	lock(bob)
	lock(ada)
	check(shopOf(bob):GetAttribute("LockedUntil") == nil and shopOf(ada):GetAttribute("LockedUntil") == nil, "aucun verrou")
	check(#notifies(bob) == notes, "aucun message")
	check(#Monetization.Asked == 0, `gamepass jamais demandé (trouvé {#Monetization.Asked})`)
else
	section("durée du verrou par joueur")
	-- { joueur, durée attendue (s) } en littéraux.
	local cases
	if PLUS5 then
		cases = { { ada, 30 }, { bob, 60 }, { cy, 70 }, { dan, 80 }, { vic, 80 } }
	elseif ON then
		cases = { { ada, 30 }, { bob, 60 }, { cy, 90 }, { dan, 120 }, { vic, 80 } }
	else
		cases = { { ada, 30 }, { bob, 30 }, { cy, 45 }, { dan, 60 }, { vic, 40 } }
	end
	for _, case in cases do
		local player, seconds = case[1], case[2]
		lock(player)
		check(near(lockLeft(player), seconds), `{player.Name} : verrou de {seconds} s (trouvé {lockLeft(player)})`)
		check(lastNote(player) == `Shop locked for {seconds}s!`, `{player.Name} : « Shop locked for {seconds}s! » (trouvé « {lastNote(player)} »)`)
		local gap = gapAfterEnd(player)
		local wantGap = if ON then 0 else 30
		check(gap ~= nil and near(gap, wantGap), `{player.Name} : LockReadyAt = fin + {wantGap} s (trouvé {gap})`)
	end
	for _, key in Monetization.Asked do
		check(key == "FastOpen", `seule la clé FastOpen est demandée (trouvé {key})`)
	end
	if ON then
		check(#Monetization.Asked >= 5, `gamepass demandé à chaque verrou (trouvé {#Monetization.Asked})`)
	else
		check(#Monetization.Asked == 0, `coupé : gamepass jamais demandé (trouvé {#Monetization.Asked})`)
	end

	section("après la fin du verrou d'Ada (30 s)")
	advance(30.1)
	check(shopOf(ada):GetAttribute("LockedUntil") == nil, "verrou d'Ada fini")
	if ON then
		check(near(lockLeft(bob), 29.9), `Bob (gamepass) encore verrouillé 29,9 s (trouvé {lockLeft(bob)})`)
		advance(60)
		check(shopOf(ada):GetAttribute("LockedUntil") == nil, "sans demande, rien ne relance le verrou (60 s plus tard)")
		touch(ada, false)
		check(shopOf(ada):GetAttribute("LockedUntil") == nil, "Ada immobile sur le bouton au sol : pas de verrou")
		advance(2.1)
		touch(ada, false)
		check(shopOf(ada):GetAttribute("LockedUntil") == nil, "contact répété d'Ada immobile : toujours rien")
		touch(ada, true)
		check(near(lockLeft(ada), 30), `Ada bouge sur le bouton : verrou de 30 s (trouvé {lockLeft(ada)})`)
		advance(30.1)
		check(shopOf(ada):GetAttribute("LockedUntil") == nil, "second verrou fini")
		lock(ada)
		check(near(lockLeft(ada), 30), `relancé aussitôt par l'invite : verrou de 30 s (trouvé {lockLeft(ada)})`)
		check(lastNote(ada) == "Shop locked for 30s!", `aucun refus de recharge (« {lastNote(ada)} »)`)
		section("Bob (gamepass) relance à la main, sans recharge")
		check(shopOf(bob):GetAttribute("LockedUntil") == nil, "verrou de Bob fini")
		lock(bob)
		check(near(lockLeft(bob), 60), `Bob relance : 60 s (trouvé {lockLeft(bob)})`)
	else
		lock(ada)
		check(shopOf(ada):GetAttribute("LockedUntil") == nil, "pendant le trou : pas de verrou")
		check(lastNote(ada) == "Lock recharging: 30s left.", `refus « Lock recharging: 30s left. » (trouvé « {lastNote(ada)} »)`)
		advance(30.1)
		touch(ada, false)
		check(near(lockLeft(ada), 30), `après le trou, bouton au sol touché immobile : verrou de 30 s, comme avant (trouvé {lockLeft(ada)})`)
	end
end

section("sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[ShopLockController]", "WARN"), "aucune erreur de ShopLockController")
summary(`scénario {SCENARIO}`)
