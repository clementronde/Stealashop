--!nocheck
-- Banc clicpose (Clément 14/12, précisé par Cantin ; Features.ClickToPlace). Passe CLICPOSE_PASS = "on" ou "off" (run.sh).
-- Ada a 4 présentoirs (1 pris par « x »), 5 objets libres (a à e) et rapporte des objets sous antivol (bringItem).
-- standNear(point) met son HumanoidRootPart (2 studs de haut, HipHeight 2 du faux Roblox) à point + (1,5 ; 3 ; 1,5) :
-- ses pieds sont donc à point + (1,5 ; 0 ; 1,5). Attentes en littéraux.
local ON = CLICPOSE_PASS == "on"
advance(1000)
startServer()
local data = newProfile()
addItem(data, "x", "Z1_Banane", 1, 1, 1)
for i, uid in { "a", "b", "c", "d", "e" } do
	addItem(data, uid, "Z1_Banane", nil, 1, 1 + i)
end
local ada = join("Ada", data)
advance(1.5)
buildInventoryUi(ada)
buildHotbarUi(ada)
startClient(ada)
advance(1)
local Inventory = clientModule("InventoryController")
moduleScript(CONTROLLERS, "TutorialController", "stub/TutorialController")
local Tuto = clientModule("TutorialController")
local Features = sharedModule("Config/Features", "client")
local S = refsOfShop(shopOf(ada))
local FULL = "All your displays are full!"

local function lastCall(name)
	local list = serverCalls(name)
	return list[#list]
end
local function count(name)
	return #serverCalls(name)
end
-- Visée dans le vide : le rayon part vers le haut, il ne touche rien (le clic d'avant ne posait rien).
local function aimVoid(at)
	AIM_RAY = { Origin = at + Vector3.new(0, 50, 0), Direction = Vector3.new(0, 1, 0) }
end
local function feetOf(target)
	return target + Vector3.new(1.5, 0, 1.5)
end
local function click(processed)
	UserInputServiceStub.InputBegan:Fire({ UserInputType = "Enum.UserInputType.MouseButton1", KeyCode = "Enum.KeyCode.Unknown", Position = Vector3.new(MOUSE.X, MOUSE.Y, 0) }, processed == true)
	flush()
	advance(0.6)
end
local function tap(processed)
	UserInputServiceStub.TouchTap:Fire({ { X = MOUSE.X, Y = MOUSE.Y } }, processed == true)
	flush()
	advance(0.6)
end
local function hold(uid)
	holdAs(ada, uid)
	advance(0.3)
end

section("0. interrupteur (" .. CLICPOSE_PASS .. ")")
check((Features.ClickToPlace == true) == ON and Features.ClickToPlaceDev == false, `ClickToPlace = {tostring(ON)}, ClickToPlaceDev = false (lus {tostring(Features.ClickToPlace)}, {tostring(Features.ClickToPlaceDev)})`)
check(Tuto.GetState().Hint == nil and ada:GetAttribute("TutorialStep") == nil, "(banc) pas de tuto au départ")

section("1. objet sous antivol, mode pose, dans sa boutique, clic qui vise le vide")
local u1 = bringItem(ada, "Z3_Smartphone", "Rare", 3)
check(u1 ~= nil and dataOf(ada).Items[u1].AntiTheft == true and dataOf(ada).Items[u1].Spot == nil, "(banc) objet sous antivol dans l'inventaire")
Inventory.StartPlacing(u1)
local t1 = floorPoint(ada, 18, 20)
standNear(ada, t1)
aimVoid(t1)
advance(0.2)
check(Inventory.GetState().Placing == u1 and Inventory.GetState().Aim == nil, "(banc) mode pose, visée dans le vide")
local n = count("PlaceBox")
click()
if ON then
	local call = lastCall("PlaceBox")
	check(count("PlaceBox") == n + 1 and call.args[1] == u1, "1a clic : un PlaceBox de cet objet")
	check(call and xzDistance(call.args[2], feetOf(t1)) < 0.05 and math.abs(call.args[2].Y - t1.Y) < 0.05, `1b point envoyé = ses pieds ({call and call.args[2]})`)
	local model = floorItemOf(ada, u1)
	check(dataOf(ada).Items[u1].Spot ~= nil and model ~= nil, "1c posé au sol par le serveur (même chemin PlaceBox)")
	check(model and xzDistance(model:GetPivot().Position, feetOf(t1)) < 0.05, `1d posé à ses pieds ({model and model:GetPivot().Position})`)
	check(model and type(model:GetAttribute("UnlockAt")) == "number" and type(dataOf(ada).Items[u1].UnlockAt) == "number", "1e antivol lancé : UnlockAt sur le modèle (minuteur BB_AntiTheft) et dans le profil")
	check(Inventory.GetState().Placing == nil, "1f posé : fin du mode pose")
else
	check(count("PlaceBox") == n and dataOf(ada).Items[u1].Spot == nil, "1a coupé : visée dans le vide, rien envoyé (comme avant)")
	aimAt(t1)
	advance(0.2)
	click()
	local model = floorItemOf(ada, u1)
	check(model and xzDistance(model:GetPivot().Position, t1) < 0.05, `1b coupé : posé au point visé, comme avant ({model and model:GetPivot().Position})`)
end

section("2. objet sous antivol en main, sans mode pose")
local u2 = bringItem(ada, "Z3_TeleGeante", "Epic", 3)
local t2 = floorPoint(ada, 6, 20)
standNear(ada, t2)
hold(u2)
check(heldTool(ada) ~= nil and Inventory.GetState().Placing == nil, "(banc) objet sous antivol en main, pas de mode pose")
aimVoid(t2)
n = count("PlaceBox")
click()
if ON then
	local model = floorItemOf(ada, u2)
	check(count("PlaceBox") == n + 1 and model ~= nil and xzDistance(model:GetPivot().Position, feetOf(t2)) < 0.05, `2a clic : posé au sol à ses pieds ({model and model:GetPivot().Position})`)
	check(heldTool(ada) == nil, "2b plus en main")
else
	check(count("PlaceBox") == n and dataOf(ada).Items[u2].Spot == nil and heldTool(ada) ~= nil, "2a coupé : rien envoyé, toujours en main (comme avant)")
end

section("3. hors de sa boutique : comme avant")
local u3 = bringItem(ada, "Z3_Smartphone", "Rare", 3)
Inventory.StartPlacing(u3)
local outside = S.center + Vector3.new(0, 0, 60)
moveTo(ada, outside)
aimVoid(outside)
advance(0.2)
check(Inventory.GetState().Placing == u3, "(banc) mode pose de l'objet")
n = count("PlaceBox")
click()
check(count("PlaceBox") == n and dataOf(ada).Items[u3].Spot == nil, "3a hors de sa boutique, visée dans le vide : rien envoyé")
local t3 = floorPoint(ada, -6, 20)
aimAt(t3)
advance(0.2)
click()
local call3 = lastCall("PlaceBox")
check(count("PlaceBox") == n + 1 and call3 and xzDistance(call3.args[2], t3) < 0.05, `3b visée au sol : PlaceBox au point visé, pas à ses pieds ({call3 and call3.args[2]})`)
check(dataOf(ada).Items[u3].Spot == nil, "3c refusé par le serveur (trop loin), rien posé")
Inventory.StopPlacing()
hold("a")
check(heldTool(ada) ~= nil, "(banc) objet libre « a » en main, hors de sa boutique")
local auto = count("PlaceItemAuto")
click()
tap()
check(count("PlaceItemAuto") == auto and displayedAt(ada, "a") == nil and heldTool(ada) ~= nil, "3d objet libre en main : ni clic ni toucher n'envoie rien")

section("4. objet libre en main dans sa boutique : présentoir libre le plus proche")
standBySlot(ada, 4)
advance(0.3)
auto = count("PlaceItemAuto")
click()
if ON then
	check(count("PlaceItemAuto") == auto + 1 and lastCall("PlaceItemAuto").args[1] == "a", "4a clic : PlaceItemAuto(« a »)")
	check(displayedAt(ada, "a") == 4, `4b posé sur le présentoir 4, le libre le plus proche (lu {tostring(displayedAt(ada, "a"))} ; libres : 2, 3, 4)`)
	check(heldTool(ada) == nil, "4c plus en main")
else
	check(count("PlaceItemAuto") == auto and displayedAt(ada, "a") == nil and heldTool(ada) ~= nil, "4a coupé : rien envoyé, toujours en main")
end
hold("b")
standBySlot(ada, 2)
advance(0.3)
auto = count("PlaceItemAuto")
tap(true)
click(true)
check(count("PlaceItemAuto") == auto and displayedAt(ada, "b") == nil, "4d toucher ou clic sur un bouton d'UI (processed) : rien")
tap()
if ON then
	check(displayedAt(ada, "b") == 2, `4e toucher (TouchTap) : posé sur le présentoir 2 (lu {tostring(displayedAt(ada, "b"))})`)
else
	check(count("PlaceItemAuto") == auto and displayedAt(ada, "b") == nil, "4e coupé : toucher, rien envoyé")
end
if ON then
	hold("c")
	standBySlot(ada, 3)
	advance(0.3)
	click()
	check(displayedAt(ada, "c") == 3, `4f posé sur le présentoir 3 (lu {tostring(displayedAt(ada, "c"))})`)
	section("5. aucun présentoir libre : refus, message habituel")
	hold("d")
	check(heldTool(ada) ~= nil, "(banc) « d » en main, présentoirs 1 à 4 pris")
	local told = #notifies(ada, FULL)
	auto = count("PlaceItemAuto")
	click()
	check(count("PlaceItemAuto") == auto + 1, "5a clic : PlaceItemAuto envoyé (le serveur juge)")
	check(displayedAt(ada, "d") == nil and heldTool(ada) ~= nil, "5b refusé : pas exposé, toujours en main")
	check(#notifies(ada, FULL) == told + 1, "5c Notify « All your displays are full! »")
	fireAs(ada, "UnplaceItem", "a")
	flush()
	advance(0.6)
	check(displayedAt(ada, "a") == nil, "(banc) « a » retiré : le présentoir 4 est libre")
end

section("6. tuto en cours : seulement l'étape qui attend cette pose")
ada:SetAttribute("TutorialStep", 5)
Tuto.Step = 5
Tuto.Hint = "CollectCash"
hold("e")
standBySlot(ada, 4)
advance(0.3)
auto = count("PlaceItemAuto")
click()
tap()
check(count("PlaceItemAuto") == auto and displayedAt(ada, "e") == nil and heldTool(ada) ~= nil, "6a étape qui attend autre chose (CollectCash) : objet libre, rien envoyé")
Tuto.Hint = "DisplayUnlocked"
click()
if ON then
	check(displayedAt(ada, "e") == 4, `6b étape DisplayUnlocked : posé sur le présentoir 4 (lu {tostring(displayedAt(ada, "e"))})`)
else
	check(count("PlaceItemAuto") == auto and displayedAt(ada, "e") == nil, "6b coupé : étape DisplayUnlocked, rien envoyé (l'invite « Display » reste)")
end
local u4 = bringItem(ada, "Z3_Smartphone", "Rare", 3)
Inventory.StartPlacing(u4)
local t4 = floorPoint(ada, -6, 20)
standNear(ada, t4)
Tuto.Hint = "WaitUnlock"
aimVoid(t4)
advance(0.2)
n = count("PlaceBox")
click()
check(count("PlaceBox") == n and dataOf(ada).Items[u4].Spot == nil, "6c étape qui attend autre chose (WaitUnlock), visée dans le vide : rien envoyé")
aimAt(t4)
advance(0.2)
click()
local model4 = floorItemOf(ada, u4)
check(model4 and xzDistance(model4:GetPivot().Position, t4) < 0.05, `6d visée au sol : posé au point visé, comme avant ({model4 and model4:GetPivot().Position})`)
local u5 = bringItem(ada, "Z3_TeleGeante", "Epic", 3)
Inventory.StartPlacing(u5)
local t5 = floorPoint(ada, 12, 20)
standNear(ada, t5)
Tuto.Hint = "PlaceFloorItem"
aimVoid(t5)
advance(0.2)
n = count("PlaceBox")
click()
local model5 = floorItemOf(ada, u5)
if ON then
	check(model5 and xzDistance(model5:GetPivot().Position, feetOf(t5)) < 0.05, `6e étape PlaceFloorItem : posé à ses pieds ({model5 and model5:GetPivot().Position})`)
else
	check(count("PlaceBox") == n and model5 == nil, "6e coupé : étape PlaceFloorItem, visée dans le vide : rien envoyé")
end
ada:SetAttribute("TutorialStep", 0)
Tuto.Step = 0
Tuto.Hint = nil

summary("banc clicpose " .. CLICPOSE_PASS)
