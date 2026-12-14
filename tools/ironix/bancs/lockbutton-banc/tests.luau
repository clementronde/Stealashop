--!nocheck
-- Banc lockbutton (14/12, Clément « Lock la boutique, bouton au sol comme steal a brainrot »). SCENARIO (posé par run.sh) :
--   on          Features.ShopLockFloorButton allumé, LockButton (avec Timer.Label « LOCK ») dans les boutiques d'Ada et de Bob ;
--   off         coupé, mêmes boutons : rien ne change (contact sans effet, Timer intact, LockShop comme avant) ;
--   sansbouton  allumé, aucun LockButton : LockShop comme avant, aucune erreur ;
--   verrouoff   allumé, mais Features.ShopLock = false : contact sans effet.
-- Attentes en littéraux : 30 s de verrou (Lock.BaseDuration), 60 s au niveau 1 de Curtain (liste d.améliorations L-801, Features.UpgradesList = true), 120 s de recharge après la fin.
-- Régressions attrapées : bouton qui verrouille la boutique d'un autre (ou celle du toucheur) ; recharge ou verrou en cours
-- ignorés ; amélioration oubliée ; contact compté coupé ; Timer écrit coupé ou jamais remis ; erreur sans bouton.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local FLOOR_ON = SCENARIO ~= "off"
local WITH_BUTTONS = SCENARIO ~= "sansbouton"
setFeature("ShopLock", SCENARIO ~= "verrouoff")
setFeature("ShopLockFloorButton", FLOOR_ON)
setFeature("ShopLockFloorButtonDev", false)
setFeature("LockNoCooldown", false)
setFeature("LockNoCooldownDev", false)

-- SkillTreeService (vrai) et TelemetryService (bouchon) ajoutés au faux arbre d'a32 ; ShopLockController côté client.
SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(CONTROLLERS, "ShopLockController", "client/Controllers/ShopLockController.luau")

-- Bouton au sol comme Clément le poserait : rangé dans un sous-modèle (recherche par nom dans toute la parcelle).
local function addButton(shopModel)
	local holder = make("Model", { Name = "LockPad" }, shopModel)
	local origin = shopModel.PrimaryPart.CFrame
	local button = make("Part", { Name = "LockButton", Anchored = true, CanCollide = false, Size = Vector3.new(4, 0.3, 4), CFrame = origin * CFrame.new(10, 0.3, -30) }, holder)
	local gui = make("BillboardGui", { Name = "Timer" }, button)
	local label = make("TextLabel", { Name = "Label", Text = "LOCK" }, gui)
	return button, label
end

local adaButton, adaLabel
if WITH_BUTTONS then
	adaButton, adaLabel = addButton(SHOPS[1].model) -- posé avant le démarrage
end

startServer()
local SkillTree = sharedModule("Config/SkillTree")
local ada = join("Ada", victimProfile())
local bobData = newProfile()
bobData.SkillTree = { Curtain = 1 }
local bob = join("Bob", bobData)
advance(1.2)
startClient(ada)
advance(0.5)
local adaShop = shopOf(ada)
local bobShop = shopOf(bob)
local bobButton, bobLabel
if WITH_BUTTONS then
	bobButton, bobLabel = addButton(bobShop) -- posé après le démarrage (DescendantAdded)
	flush()
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft(shop)
	local u = shop:GetAttribute("LockedUntil")
	return if type(u) == "number" then u - serverNow() else 0
end
local function readyIn(player)
	local r = player:GetAttribute("LockReadyAt")
	return if type(r) == "number" then r - serverNow() else 0
end
local function lastNote(player)
	local l = notifies(player)
	return if #l > 0 then l[#l].args[1] else nil
end
local function touch(player, button)
	button.Touched:Fire(rootOf(player))
	flush()
end

section(`configuration (passe {SCENARIO})`)
check(adaShop == SHOPS[1].model, "Ada a la boutique 1")
check(bobShop ~= nil and bobShop ~= adaShop, "Bob a une autre boutique")
check(SkillTree.Lock.BaseDuration == 30 and SkillTree.Lock.Cooldown == 120, `Lock : 30 s, recharge 120 (trouvé {SkillTree.Lock.BaseDuration}, {SkillTree.Lock.Cooldown})`)
check(SkillTree.ById.Curtain.Effects[1] == 60, `Curtain niveau 1 = 60 s (L-801) (trouvé {SkillTree.ById.Curtain.Effects[1]})`)

if SCENARIO == "on" then
	section("un autre joueur touche le bouton d'Ada")
	local adaNotes, bobNotes = #notifies(ada), #notifies(bob)
	touch(bob, adaButton)
	check(adaShop:GetAttribute("LockedUntil") == nil, "boutique d'Ada pas verrouillée")
	check(bobShop:GetAttribute("LockedUntil") == nil, "boutique de Bob pas verrouillée")
	check(#notifies(ada) == adaNotes and #notifies(bob) == bobNotes, "aucun message")
	adaButton.Touched:Fire(make("Part", { Name = "Ball" }, Workspace))
	flush()
	check(adaShop:GetAttribute("LockedUntil") == nil, "une pièce qui n'est pas un personnage : rien")

	section("Ada touche son bouton : verrou comme l'invite")
	touch(ada, adaButton)
	check(math.abs(lockLeft(adaShop) - 30) < 0.2, `verrou de 30 s (trouvé {lockLeft(adaShop)})`)
	check(math.abs(readyIn(ada) - 150) < 0.2, `LockReadyAt = fin + 120 s (dans {readyIn(ada)} s)`)
	check(lastNote(ada) == "Shop locked for 30s!", `message « {lastNote(ada)} »`)
	advance(0.3)
	check(adaLabel.Text == "Locked 30s", `Timer.Label = « Locked 30s » (trouvé « {adaLabel.Text} »)`)
	check(bobLabel.Text == "LOCK", `Timer de Bob intact (« {bobLabel.Text} »)`)

	section("contacts répétés et verrou en cours")
	local notes = #notifies(ada)
	touch(ada, adaButton)
	check(#notifies(ada) == notes, "second contact dans les 2 s : ignoré")
	advance(2.1)
	local untilBefore = adaShop:GetAttribute("LockedUntil")
	touch(ada, adaButton)
	check(lastNote(ada) == "Your shop is already locked.", `déjà verrouillée : « {lastNote(ada)} »`)
	check(adaShop:GetAttribute("LockedUntil") == untilBefore, "verrou inchangé")

	section("recharge respectée")
	advance(29)
	check(adaShop:GetAttribute("LockedUntil") == nil, "après 30 s : verrou fini")
	advance(0.3)
	check(adaLabel.Text == "Ready in 1:59", `Timer.Label = « Ready in 1:59 » (trouvé « {adaLabel.Text} »)`)
	touch(ada, adaButton)
	check(string.find(lastNote(ada) or "", "Lock recharging: ", 1, true) == 1, `en recharge : refusé (« {lastNote(ada)} »)`)
	check(adaShop:GetAttribute("LockedUntil") == nil, "pas de verrou pendant la recharge")
	advance(120)
	check(adaLabel.Text == "LOCK", `recharge finie : texte de Clément remis (« {adaLabel.Text} »)`)
	touch(ada, adaButton)
	check(math.abs(lockLeft(adaShop) - 30) < 0.2, `recharge finie : nouveau verrou de 30 s (trouvé {lockLeft(adaShop)})`)

	section("Bob, bouton posé après le démarrage, Curtain niveau 1")
	touch(ada, bobButton)
	check(bobShop:GetAttribute("LockedUntil") == nil, "Ada sur le bouton de Bob : rien")
	touch(bob, bobButton)
	check(math.abs(lockLeft(bobShop) - 60) < 0.2, `verrou de 60 s (trouvé {lockLeft(bobShop)})`)
	check(math.abs(readyIn(bob) - 180) < 0.2, `LockReadyAt de Bob = fin + 120 s (dans {readyIn(bob)} s)`)
	check(lastNote(bob) == "Shop locked for 60s!", `message « {lastNote(bob)} »`)
	advance(0.3)
	check(bobLabel.Text == "Locked 60s", `Timer de Bob vu par le client d'Ada : « Locked 60s » (trouvé « {bobLabel.Text} »)`)
else
	section("contact du propriétaire sans effet, ou pas de bouton")
	local notes = #notifies(ada)
	if WITH_BUTTONS then
		touch(ada, adaButton)
		check(adaShop:GetAttribute("LockedUntil") == nil, "contact d'Ada : pas de verrou")
		check(#notifies(ada) == notes, "contact d'Ada : aucun message")
		touch(bob, bobButton)
		check(bobShop:GetAttribute("LockedUntil") == nil, "contact de Bob : pas de verrou")
	end
	section("l'invite LockShop, comme avant")
	fireAs(ada, "LockShop")
	flush()
	if SCENARIO == "verrouoff" then
		check(adaShop:GetAttribute("LockedUntil") == nil and #notifies(ada) == notes, "verrou éteint : LockShop ignoré, comme avant")
	else
		check(math.abs(lockLeft(adaShop) - 30) < 0.2, `LockShop : verrou de 30 s (trouvé {lockLeft(adaShop)})`)
		check(math.abs(readyIn(ada) - 150) < 0.2, `LockShop : recharge 120 s après la fin (dans {readyIn(ada)} s)`)
	end
	advance(0.3)
	if WITH_BUTTONS then
		check(adaLabel.Text == "LOCK", `Timer d'Ada jamais écrit (« {adaLabel.Text} »)`)
		check(bobLabel.Text == "LOCK", `Timer de Bob jamais écrit (« {bobLabel.Text} »)`)
	end
end

section("sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[ShopLockController]", "WARN"), "aucune erreur de ShopLockController")
summary(`scénario {SCENARIO}`)
