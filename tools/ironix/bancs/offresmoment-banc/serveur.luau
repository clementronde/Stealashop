--!nocheck
-- Banc offresmoment, serveur : vrais WindowService, InventoryService, DisplayService, ShopService, ToolService, DataService (faux Roblox
-- d'a53, comme argentmanque). MODE : serveur (jeu DEV, interrupteurs allumés), serveurprod (jeu PROD, coupés).
local ON = MODE == "serveur"
advance(1000)
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
SOURCES["stub/GuardMoment"] = [[
return { IsChased = function() return false end, IsStunned = function() return false end, OnCatch = function() return function() end end }
]]
moduleScript(SERVICES, "GuardService", "stub/GuardMoment")
local store = make("Model", { Name = "STORE_Z2_Bijouterie" })
make("Part", { Name = "Window", Anchored = true, Size = Vector3.new(12, 8, 0.4), CFrame = CFrame.new(2000, 4, 0) }, store)
store:SetAttribute("Zone", 2)
store.Parent = MAP
addTag(store, "NPCStore")
moduleScript(SERVICES, "WindowService", "server/Services/WindowService.luau")
startServer()
local Data, Windows, ToolS = serverModule("DataService"), serverModule("WindowService"), serverModule("ToolService")
local function profile()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	return data
end
-- Envois au joueur depuis `from` (indice de REMOTE_LOG) : « message », « MomentOffer:<moment>:<zone> », « CashShort ».
local function since(player, from)
	local list = {}
	for i = from + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		if e.to == player then
			if e.name == "Notify" then
				table.insert(list, e.args[1])
			elseif e.name == "MomentOffer" then
				table.insert(list, `MomentOffer:{e.args[1]}:{tostring(e.args[2])}`)
			elseif e.name == "CashShort" then
				table.insert(list, `CashShort:{e.args[1]}:{e.args[2]}`)
			end
		end
	end
	return table.concat(list, " | ")
end
local function want(offer) return if ON then " | " .. offer else "" end

section(`vitrine pas cassée à temps ({MODE})`)
local TOO_SLOW = "Too slow! The glass repaired itself. Hit harder!"
local ada, bob = join("Ada", profile(), 71), join("Bob", profile(), 72)
advance(3)
local window = store.Window
local id = window:GetAttribute("WindowId")
local FRONT = Vector3.new(2000, 3, 4)
local function hit(player) -- l'outil de casse en main, puis un coup
	for _, tool in player:FindFirstChild("Backpack"):GetChildren() do
		if tool:IsA("Tool") and not ToolS.IsHoldingTool(player) then
			tool.Parent = player.Character
			if not ToolS.IsHoldingTool(player) then tool.Parent = player:FindFirstChild("Backpack") end
		end
	end
	assert(ToolS.IsHoldingTool(player), "outil pas en main")
	fireAs(player, "HitWindow", id)
	flush()
end
moveTo(ada, FRONT)
moveTo(bob, FRONT + Vector3.new(2, 0, 0))
advance(1)
local full = window:GetAttribute("MaxHP")
check(type(full) == "number" and full > 40, `vitrine de la zone 2 suivie ({tostring(id)}, {tostring(full)} PV)`)
local from = #REMOTE_LOG
hit(ada)
advance(1)
hit(bob)
advance(6.5)
check(since(ada, from) == "" and since(bob, from) == "", `7,5 s après le premier coup : ni message ni offre ({since(ada, from)})`)
advance(1)
check(since(ada, from) == TOO_SLOW .. want("MomentOffer:Weapon:2"), `8 s : le message d'avant, puis l'offre ({since(ada, from)})`)
check(since(bob, from) == TOO_SLOW .. want("MomentOffer:Weapon:2"), `à chacun de ceux qui l'ont frappée ({since(bob, from)})`)
advance(20)
from = #REMOTE_LOG
hit(ada)
advance(1)
moveTo(ada, Vector3.new(0, 3, 0)) -- zone safe
advance(9)
check(since(ada, from) == "", `à l'abri en zone safe : ni message ni offre ({since(ada, from)})`)
advance(20)
moveTo(ada, FRONT)
table.insert(dataOf(ada).Tools.Owned, "MagmaHammer")
ToolS.Equip(ada, "MagmaHammer")
advance(1)
from = #REMOTE_LOG
hit(ada)
advance(10)
check(window:GetAttribute("Broken") == true and not string.find(since(ada, from), "MomentOffer") and not string.find(since(ada, from), "Too slow"), `cassée à temps : rien ({since(ada, from)})`)

section(`présentoirs pleins ({MODE})`)
local data = profile()
for index = 1, 5 do addItem(data, "objet" .. index, "Z1_ChocolatDeDubai", nil, 1, 2) end
local cleo = join("Cleo", data, 73)
advance(2)
local function place(uid)
	advance(1)
	local start = #REMOTE_LOG
	fireAs(cleo, "PlaceItemAuto", uid)
	flush()
	return since(cleo, start)
end
for index = 1, 4 do
	local got = place("objet" .. index)
	check(string.find(got, "placed on a display!") ~= nil and string.find(got, "MomentOffer") == nil, `objet {index} : posé, aucune offre ({got})`)
end
local got = place("objet5")
check(got == "All your displays are full!" .. want("MomentOffer:Displays:nil"), `5e objet : le message d'avant, puis l'offre ({got})`)
got = place("inconnu")
check(got == "", `objet inconnu : rien ({got})`)
got = place("objet1")
check(got == "", `déjà exposé : rien ({got})`)

section(`achat depuis le bandeau : le chemin normal ({MODE})`)
local function setCash(amount)
	local cash = dataOf(cleo).Cash
	if cash > amount then Data.SpendCash(cleo, cash - amount) elseif cash < amount then Data.AddCash(cleo, amount - cash) end
	flush()
end
local function buy(itemId)
	advance(2)
	local start = #REMOTE_LOG
	fireAs(cleo, "BuyItem", itemId)
	flush()
	return since(cleo, start)
end
local CASH = if ON then " | CashShort:%d:%s" else ""
moveTo(cleo, Vector3.new(1500, 3, 300))
setCash(30)
got = buy("Machete")
check(got == "Not enough cash: $2.7K needed." .. (if ON then " | CashShort:2670:Machete" else "") and dataOf(cleo).Cash == 30, `arme trop chère, loin du comptoir : refusée par le serveur, rien de débité ({got})`)
setCash(2700)
got = buy("Machete")
check(ToolS.Owns(cleo, "Machete") and dataOf(cleo).Cash == 0 and ToolS.GetEquippedId(cleo) == "Machete", `arme payée : donnée, équipée, 2 700 $ débités ({got})`)
moveTo(cleo, shopOf(cleo):GetPivot().Position + Vector3.new(0, 3, 0))
setCash(599)
got = buy("DisplaySlots")
check(got == "Not enough cash: $600 needed." .. (if ON then " | CashShort:1:Display Stands" else "") and dataOf(cleo).Cash == 599, `présentoir trop cher : refusé ({got})`)
setCash(600)
buy("DisplaySlots")
check(dataOf(cleo).Cash == 0 and cleo:GetAttribute("DisplaySlotsLevel") == 1, `présentoir payé : niveau 1 ({dataOf(cleo).Cash}, {tostring(cleo:GetAttribute("DisplaySlotsLevel"))})`)
got = place("objet5")
check(string.find(got, "placed on a display!") ~= nil, `… et l'objet trouve sa place ({got})`)
summary(MODE)
