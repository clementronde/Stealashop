--!nocheck
-- Banc argentmanque, serveur : vrais ShopService, SkillTreeService, GearService, DataService (harnais d'achats1312).
-- AM_PASS : « on » (CashShortOffer allumé), « off » (coupé).
local ON = AM_PASS == "on"
advance(1000)
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
startServer()
-- Voisins de SkillTreeService et GearService que ce harnais n'a pas : faux qui acceptent tout (posés après le Loader).
SOURCES["fake/Any"] = [[
return setmetatable({}, { __index = function(t, k)
	local f = function() return nil end
	rawset(t, k, f)
	return f
end })
]]
for _, name in { "WindowService", "BatService", "GlassThrowService", "GuardService", "InvisibleService", "NightCycleService" } do
	local old = SERVICES:FindFirstChild(name)
	if old then
		old.Name = name .. "_Harnais"
	end
	moduleScript(SERVICES, name, "fake/Any")
end
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(SERVICES, "GearService", "server/Services/GearService.luau")
local Data = serverModule("DataService")
local ST = serverModule("SkillTreeService")
local G = serverModule("GearService")
for _, m in { ST, G } do
	if m.Init then m.Init() end
	if m.Start then taskLib.spawn(m.Start) end
end
flush()
local Tuto = serverModule("TutorialService")
if Tuto.IsActive == nil then
	Tuto.IsActive = function() return false end
end
local function setCash(player, amount)
	local cash = dataOf(player).Cash
	if cash > amount then
		Data.SpendCash(player, cash - amount)
	elseif cash < amount then
		Data.AddCash(player, amount - cash)
	end
	flush()
	assert(dataOf(player).Cash == amount and player:GetAttribute("Cash") == amount, `argent pas posé : {dataOf(player).Cash}`)
end
-- Envois au joueur depuis `from` (indice de REMOTE_LOG) : messages et CashShort, dans l'ordre.
local function since(player, from)
	local list = {}
	for i = from + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		if e.to == player and (e.name == "Notify" or e.name == "CashShort") then
			table.insert(list, e)
		end
	end
	return list
end
local function counter(tag, position)
	local part = make("Part", { Name = tag .. "Counter", Anchored = true, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(position) }, MAP)
	addTag(part, tag)
	return part
end
-- Un achat refusé faute d'argent : le message d'avant, puis (allumé) CashShort(manque, nom) ; rien de débité.
local function refused(label, player, act, cash, message, missing, name, icon)
	setCash(player, cash)
	advance(2) -- débit des remotes (Net)
	local from = #REMOTE_LOG
	act()
	flush()
	local list = since(player, from)
	local first, second = list[1], list[2]
	check(first ~= nil and first.name == "Notify" and first.args[1] == message and first.args[2] == "Warning", `{label} : message d'avant « {message} » ({if first then tostring(first.args[1]) else "aucun"})`)
	check(dataOf(player).Cash == cash, `{label} : rien de débité ({dataOf(player).Cash})`)
	if ON then
		check(#list == 2 and second.name == "CashShort" and second.args[1] == missing and second.args[2] == name and second.args[3] == icon, `{label} : puis CashShort({missing}, "{name}", {tostring(icon)}) ({#list} envois ; {if second then `{second.name}, {tostring(second.args[1])}, {tostring(second.args[2])}` else "aucun"})`)
	else
		check(#list == 1, `{label} : coupé, le message seul ({#list} envois)`)
	end
end
local function quiet(label, player, act)
	advance(2)
	local from = #REMOTE_LOG
	act()
	flush()
	local n = 0
	for _, e in since(player, from) do
		if e.name == "CashShort" then
			n += 1
		end
	end
	check(n == 0, `{label} : aucun CashShort ({n})`)
end

section(`achats refusés faute d'argent (passe {AM_PASS})`)
check(sharedModule("CashShort").On() == ON, `CashShortOffer lu {tostring(ON)}`)
local ada = join("Ada", newProfile8(), 71)
advance(6)
local plot = shopOf(ada)
local here = Vector3.new(0, 3, 0)
counter("WeaponShop", here + Vector3.new(3, 0, 0))
counter("AuraShop", here + Vector3.new(-3, 0, 0))
local function buy(player, id) return function() fireAs(player, "BuyItem", id) end end
local function skill(player, id) return function() fireAs(player, "BuySkill", id) end end
local function gear(player, id) return function() G.Buy(player, id) end end

-- ShopService : armes, trails (comptoirs à 3 studs), améliorations (sur sa parcelle)
moveTo(ada, here)
refused("arme (Plunger, 110 $)", ada, buy(ada, "Plunger"), 30, "Not enough cash: $110 needed.", 80, "Plunger", "TOOL_Plunger")
refused("trail (Sweat, 40 $)", ada, buy(ada, "Sweat"), 15, "Not enough cash: $40 needed.", 25, "Sweat", "Trail_Sueur")
moveTo(ada, plot:GetPivot().Position + Vector3.new(0, 3, 0))
refused("tapis (Treadmill, 150 $)", ada, buy(ada, "Treadmill"), 149, "Not enough cash: $150 needed.", 1, "Treadmill", "Treadmill")
refused("présentoir (DisplaySlots, 600 $)", ada, buy(ada, "DisplaySlots"), 0, "Not enough cash: $600 needed.", 600, "Display Stands", "DisplaySlots")
-- SkillTreeService : compétences
refused("compétence (GlassThickness, 1 000 $)", ada, skill(ada, "GlassThickness"), 400, "Not enough cash: $1K needed.", 600, "Reinforced Door", "rbxassetid://76731488222083")
-- GearService : équipements
local from = #REMOTE_LOG
setCash(ada, 20000)
check(G.Buy(ada, "Springs") == false and dataOf(ada).Cash == 20000, "équipement (Springs, 50 000 $) : refusé, rien de débité")
flush()
local list = since(ada, from)
check(list[1] ~= nil and list[1].name == "Notify" and list[1].args[1] == "You need $50K for the Spring Boots.", `équipement : message d'avant ({if list[1] then tostring(list[1].args[1]) else "aucun"})`)
if ON then
	check(#list == 2 and list[2].name == "CashShort" and list[2].args[1] == 30000 and list[2].args[2] == "Spring Boots" and list[2].args[3] == "TOOL_Springs", `équipement : puis CashShort(30000, "Spring Boots") ({#list} envois)`)
else
	check(#list == 1, `équipement : coupé, le message seul ({#list} envois)`)
end
-- Deux refus de suite par un bouton : deux envois
setCash(ada, 400)
from = #REMOTE_LOG
advance(2)
fireAs(ada, "BuySkill", "GlassThickness")
advance(2)
fireAs(ada, "BuySkill", "GlassThickness")
flush()
local n = 0
for _, e in since(ada, from) do
	n += if e.name == "CashShort" then 1 else 0
end
check(n == (if ON then 2 else 0), `deux refus de suite par un bouton : {if ON then 2 else 0} envois ({n})`)

section(`autres refus : jamais d'envoi (passe {AM_PASS})`)
setCash(ada, 0)
moveTo(ada, Vector3.new(0, 3, 300))
quiet("arme loin du comptoir, sans argent", ada, buy(ada, "Plunger"))
quiet("amélioration hors de sa parcelle, sans argent", ada, buy(ada, "Treadmill"))
quiet("compétence pas codée (Traps), sans argent", ada, skill(ada, "Traps"))
quiet("Id inconnu", ada, buy(ada, "Nimporte"))
local wasActive = Tuto.IsActive
Tuto.IsActive = function() return true end
quiet("équipement pendant le tuto, sans argent", ada, gear(ada, "Springs"))
Tuto.IsActive = wasActive

section(`achats réussis : rien ne s'ouvre (passe {AM_PASS})`)
moveTo(ada, here)
setCash(ada, 110)
quiet("arme payée", ada, buy(ada, "Plunger"))
check(dataOf(ada).Cash == 0 and serverModule("ToolService").Owns(ada, "Plunger"), `Plunger achetée, 110 $ débités ({dataOf(ada).Cash})`)
quiet("arme déjà possédée, sans argent", ada, buy(ada, "Plunger"))
setCash(ada, 40)
quiet("trail payé", ada, buy(ada, "Sweat"))
check(dataOf(ada).Cash == 0, `Sweat acheté ({dataOf(ada).Cash})`)
moveTo(ada, plot:GetPivot().Position + Vector3.new(0, 3, 0))
setCash(ada, 150)
quiet("tapis payé", ada, buy(ada, "Treadmill"))
check(dataOf(ada).Cash == 0 and ada:GetAttribute("TreadmillLevel") == 1, `tapis niveau 1 ({dataOf(ada).Cash}, {tostring(ada:GetAttribute("TreadmillLevel"))})`)
setCash(ada, 1000)
quiet("compétence payée", ada, skill(ada, "GlassThickness"))
check(dataOf(ada).Cash == 0 and ada:GetAttribute("Skill_GlassThickness") == 1, `GlassThickness niveau 1 ({dataOf(ada).Cash})`)
setCash(ada, 50000)
from = #REMOTE_LOG
check(G.Buy(ada, "Springs") == true and dataOf(ada).Cash == 0, `Springs achetées ({dataOf(ada).Cash})`)
quiet("équipement payé", ada, function() end)
n = 0
for i = from + 1, #REMOTE_LOG do
	n += if REMOTE_LOG[i].name == "CashShort" then 1 else 0
end
check(n == 0, `équipement payé : aucun CashShort ({n})`)
summary(`serveur {AM_PASS}`)
