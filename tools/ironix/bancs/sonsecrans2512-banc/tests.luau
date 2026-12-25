--!nocheck
-- Voir run.sh. PASS = "pose", "absent" ou "coupe" ; ON : les sons neufs doivent se jouer.
(function() -- le faux Roblox a déjà beaucoup de variables locales
local ON = PASS == "pose"
-- Ce que le faux Roblox d'a60 n'a pas et que ces contrôleurs lisent.
function Methods.AddTag(self, tag)
	addTag(self, tag)
end
function Methods.FindFirstAncestorOfClass(self, class)
	local current = self.Parent
	while current ~= nil and current.ClassName ~= class do
		current = current.Parent
	end
	return current
end
function Methods.GetAttributes(self)
	return table.clone(rawget(self, "_attrs"))
end
for _, name in { "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "UDim", "Rect", "RaycastParams", "OverlapParams" } do
	if getfenv(1)[name] == nil then
		getfenv(1)[name] = {
			new = function(...)
				return { ... }
			end,
		}
	end
end
do -- propriétés de Roblox que le faux ne connaît pas
	local write = InstanceMT.__newindex
	InstanceMT.__newindex = function(self, key, value)
		local class = rawget(self, "_class")
		PROPS[class] = PROPS[class] or {}
		if key ~= "Parent" and key ~= "Name" and PROPS[class][key] == nil then
			PROPS[class][key] = if value == nil then false else value
		end
		write(self, key, value)
	end
end
do
	local ease = EASE
	EASE = function(style, direction, u) -- la roue : Quint, Out
		return if style == "Enum.EasingStyle.Quint" then 1 - (1 - u) ^ 5 else ease(style, direction, u)
	end
	local other = {}
	local client = games.client
	games.client = {
		PlaceId = 0,
		GameId = 0,
		GetService = function(_, name)
			local ok, found = pcall(client.GetService, client, name)
			if ok then
				return found
			end
			other[name] = other[name] or new("Folder", { Name = name })
			return other[name]
		end,
	}
end
local NEW = {
	"Zone_Enter", "Tuto_Reward", "Gift_Unlock", "Reward_Claim", "NextPurchase_Pop", "Badge_Pop", "Index_New", "Tab_Switch", "Item_Remove",
	"Shop_Lock", "Wheel_Tick", "Tier_Up",
}
for _, name in { "UI_Open", "UI_Close", "UI_Equip", "Index_Reward" } do
	new("Sound", { Name = name }, SOUNDS)
end
if PASS ~= "absent" then
	for _, name in NEW do
		new("Sound", { Name = name }, SOUNDS)
	end
end

---------------------------------------------------------------- remotes, contrôleurs voisins
local remotes = {}
local function remote(name)
	if remotes[name] == nil then
		remotes[name] = { sent = {}, listeners = {} }
	end
	return remotes[name]
end
TEST_NET = {
	Client = setmetatable({}, {
		__index = function(_, name)
			local entry = remote(name)
			return {
				Fire = function(_, ...)
					table.insert(entry.sent, { ... })
				end,
				Connect = function(_, fn)
					table.insert(entry.listeners, fn)
					return { Disconnect = function() end }
				end,
			}
		end,
	}),
}
local function receive(name, ...)
	for _, fn in remote(name).listeners do
		fn(...)
	end
end
SOURCES["shared/Net/Net.luau"] = "return TEST_NET"
SOURCES["stub/ZoneGateController"] = [==[
local Z = { zone = 0 }
function Z.OnZoneChanged(fn) Z.fn = fn end
function Z.GetZone() return Z.zone end
return Z
]==]
SOURCES["stub/RewardsController"] = SOURCES["client/Controllers/RewardsController.luau"]
for key in SOURCES do
	local name = string.match(key, "^client/Controllers/UI/(.+)%.luau$")
	if name and UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, key)
	end
end
local unboxFolder = folder(CONTROLLERS, "Unbox")
for key in SOURCES do
	local name = string.match(key, "^client/Controllers/Unbox/(.+)%.luau$")
	if name then
		moduleScript(unboxFolder, name, key)
	end
end
local controller = {}
for _, name in { "Quest", "Wheel", "Code", "Index", "Unbox", "ShopLock", "ZoneBanner" } do
	controller[name] = moduleScript(CONTROLLERS, name .. "Controller", `client/Controllers/{name}Controller.luau`)
end
local gateModule = moduleScript(CONTROLLERS, "ZoneGateController", "stub/ZoneGateController")

---------------------------------------------------------------- écrans
local function screen(name, props)
	local gui = new("ScreenGui", { Name = name, Enabled = props and props.on == true or false }, nil)
	if props == nil or props.group ~= false then
		gui:SetAttribute("ScreenGroup", "Menu")
	end
	return gui
end
local hud = new("ScreenGui", { Name = "UI_HUD", Enabled = true })
local rail = new("Frame", { Name = "LeftRail", Size = UDim2.fromScale(0.2, 0.5) }, hud)
local function badge(button, name)
	local host = new("TextButton", { Name = button, Size = UDim2.fromScale(1, 0.2) }, rail)
	return new("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(0.2, 0.2) }, host)
end
local questsAlert = badge("QuestsButton", "QuestsAlert")
badge("RewardsButton", "RewardsAlert")
badge("WheelButton", "WheelAlert")
hud.Parent = PLAYER_GUI

local quests = screen("UI_Quests")
do
	local list = new("Frame", { Name = "List", Size = UDim2.fromScale(1, 1) }, quests)
	local template = new("Frame", { Name = "Template", Size = UDim2.fromScale(1, 0.2) }, list)
	new("TextButton", { Name = "ClaimButton", Size = UDim2.fromScale(0.2, 0.5) }, template)
end
quests.Parent = PLAYER_GUI
local rewards = screen("UI_Rewards")
local dailyClaim, dailyTab, playtimeTab
do
	local tabs = new("Frame", { Name = "Tabs", Size = UDim2.fromScale(1, 0.2) }, rewards)
	dailyTab = new("TextButton", { Name = "DailyTab", Size = UDim2.fromScale(0.3, 1) }, tabs)
	playtimeTab = new("TextButton", { Name = "PlaytimeTab", Size = UDim2.fromScale(0.3, 1) }, tabs)
	local page = new("Frame", { Name = "DailyPage", Size = UDim2.fromScale(1, 0.8) }, rewards)
	dailyClaim = new("TextButton", { Name = "DailyClaimButton", Size = UDim2.fromScale(0.3, 0.2) }, page)
end
rewards.Parent = PLAYER_GUI
local settings = screen("UI_Settings", { group = false })
settings.Parent = PLAYER_GUI
local wheelGui = screen("UI_Wheel")
local wheel
do
	wheel = new("Frame", { Name = "Wheel", Size = UDim2.fromScale(0.6, 0.6), Rotation = 0 }, wheelGui)
	new("Frame", { Name = "Pointer", Size = UDim2.fromScale(0.05, 0.05) }, wheelGui)
	new("TextButton", { Name = "SpinButton", Size = UDim2.fromScale(0.2, 0.1) }, wheelGui)
end
wheelGui.Parent = PLAYER_GUI
local zoneGui = screen("UI_ZoneBanner", { group = false })
do
	local banner = new("Frame", { Name = "Banner", Size = UDim2.fromScale(0.4, 0.1) }, zoneGui)
	new("TextLabel", { Name = "ZoneName", Text = "" }, banner)
end
zoneGui.Parent = PLAYER_GUI

---------------------------------------------------------------- boutique
local plot = new("Model", { Name = "Plot" }, Workspace)
plot:SetAttribute("OwnerUserId", 101)
plot:AddTag("PlayerPlot")
local floorItems = {}
local function floorItem(itemId, seconds)
	local model = new("Model", { Name = "FloorItem" })
	local part = new("Part", { Name = "Root", CFrame = CFrame.new(0, 3, 0) }, model)
	model.PrimaryPart = part
	model:SetAttribute("ItemUid", "uid" .. itemId)
	model:SetAttribute("ItemId", itemId)
	model:SetAttribute("OwnerUserId", 101)
	model:SetAttribute("UnlockAt", Workspace:GetServerTimeNow() + seconds)
	model.Parent = plot
	model:AddTag("FloorItem")
	table.insert(floorItems, model)
	return model
end

local ItemsC = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local ids = {}
for id in ItemsC.ById do
	table.insert(ids, id)
end
table.sort(ids)

---------------------------------------------------------------- outils
local Motion = requireModule(MOTION_MODULE, "client")
local AlertBadge = requireModule(ReplicatedStorage.Shared.AlertBadge, "client")
local mark = 0
local function heard() -- les sons joués depuis la dernière fois, survol mis à part
	local list = {}
	for _, name in soundsSince(mark) do
		if name ~= "UI_Hover" then
			table.insert(list, name)
		end
	end
	mark = #SOUNDS_PLAYED
	return table.concat(list, "+")
end
local function count(name)
	local n = 0
	for _, played in soundsSince(mark) do
		if played == name then
			n += 1
		end
	end
	return n
end
local function expect(label, on, before)
	local got = heard()
	local want = if ON then on else before
	check(got == want, `{label} : « {want} » ({got})`)
end
-- Clic : SettingsController (Motion.Click, son de clic), puis le contrôleur.
local function press(button)
	Motion.Click(button, function()
		SOUNDS:FindFirstChild("UI_Click_Tick"):Clone():Play()
	end)
	button.Activated:Fire()
end
-- Message « Success » du serveur : la règle de NotifyController (0,15 s, rien si un son de geste vient de partir).
local function successMessage()
	local arrived = simTime
	taskLib.delay(0.15, function()
		if Motion.LastActionSound() < arrived - 0.35 then
			Motion.PlaySound("UI_Success")
		end
	end)
end

---------------------------------------------------------------- chargement : rien ne sonne
print("\n== Chargement")
P1:SetAttribute("Quest1", "Heist3")
taskLib.spawn(requireModule(FEEL_MODULE, "client").Start)
for _, name in { "Quest", "Wheel", "Code", "Index", "Unbox", "ShopLock", "ZoneBanner" } do
	taskLib.spawn(requireModule(controller[name], "client").Start)
end
taskLib.spawn(requireModule(REWARDS_MODULE, "client").Start)
local Quests = requireModule(ReplicatedStorage.Shared.Config.Quests, "client")
local questId = next(Quests.ById)
step(2)
P1:SetAttribute("ProfileLoaded", true)
P1:SetAttribute("LoadingDone", true)
P1:SetAttribute("IndexDiscovered", ids[3])
step(0.6)
local function quest(slot, progress, claimed)
	P1:SetAttribute("Quest" .. slot, questId)
	P1:SetAttribute(string.format(Quests.Attributes.Goal, slot), 3)
	P1:SetAttribute(string.format(Quests.Attributes.Progress, slot), progress)
	P1:SetAttribute(string.format(Quests.Attributes.Claimed, slot), claimed)
end
quest(1, 3, false)
step(2)
check(questsAlert.Visible == true, "C1 la pastille des quêtes s'allume au chargement")
expect("C2 pastille, Index et parcelle du chargement", "", "")

---------------------------------------------------------------- pastilles
print("\n== Pastilles")
local other = badge("IndexButton", "IndexAlert")
AlertBadge.Set(other, false)
quest(1, 0, false)
step(8)
expect("P0 pastille éteinte", "", "")
quest(1, 3, false)
step(0.5)
expect("P1 une quête finie en jeu", "Badge_Pop", "")
AlertBadge.Set(other, true)
step(0.5)
expect("P2 une autre dans la même seconde", "", "")
for _ = 1, 5 do
	AlertBadge.Set(other, true)
	step(1.1)
end
expect("P3 déjà allumée", "", "")
local inWindow = new("Frame", { Name = "TabAlert", Visible = false }, dailyTab)
AlertBadge.Set(inWindow, false)
rewards.Enabled = true
step(3)
AlertBadge.Set(inWindow, true)
rewards.Enabled = false
expect("P4 pastille d'une fenêtre", "", "")
local fresh = badge("InventoryButton", "InventoryAlert")
AlertBadge.Set(fresh, false)
AlertBadge.Set(fresh, true)
expect("P5 HUD refait à la réapparition", "", "")
AlertBadge.Set(other, false)
hud.Enabled = false
step(3)
AlertBadge.Set(other, true)
expect("P6 HUD caché", "", "")
hud.Enabled = true

---------------------------------------------------------------- onglets, ouverture d'un écran
print("\n== Onglets et écran du cadeau")
press(playtimeTab)
step(0.5)
expect("O1 un onglet", "Tab_Switch", "UI_Click_Tick")
press(dailyClaim)
step(0.5)
expect("O2 un autre bouton", "UI_Click_Tick", "UI_Click_Tick")
step(6)
heard()
local reward = screen("UI_TutoReward")
new("Frame", { Name = "Stage", Size = UDim2.fromScale(1, 1) }, reward)
reward.Parent = PLAYER_GUI
local moments = requireModule(ReplicatedStorage.Shared.MomentSounds, "client")
Motion.Open(reward, if moments.Has("Tuto_Reward") then "Tuto_Reward" else nil) -- la ligne d'UI/TutoReward
step(0.5)
expect("O3 un écran ouvert avec son son", "Tuto_Reward", "UI_Open")
Motion.Close(reward)
step(1)
heard()

---------------------------------------------------------------- récompenses
print("\n== Récompenses")
local QuestApi = requireModule(controller.Quest, "client")
QuestApi.Open()
step(1)
heard()
local claimButton = quests.List:FindFirstChild("Quest_1").ClaimButton
step(0.5)
heard()
press(claimButton)
step(0.5)
check(#remote("ClaimQuest").sent == 1, "R1 la demande part")
expect("R2 pas encore confirmée : le clic seul", "UI_Click_Tick", "UI_Click_Tick")
P1:SetAttribute(string.format(Quests.Attributes.Claimed, 1), true)
successMessage()
step(1)
expect("R3 confirmée, avec son message", "Reward_Claim", "UI_Success")
quest(2, 3, false)
step(1)
heard()
press(quests.List:FindFirstChild("Quest_2").ClaimButton)
step(7)
expect("R4 refusée ou sans réponse", "UI_Click_Tick", "UI_Click_Tick")
P1:SetAttribute(string.format(Quests.Attributes.Claimed, 2), true)
step(1)
expect("R5 changée plus tard, sans demande", "", "")
P1:SetAttribute("RewardDay", 2)
P1:SetAttribute("RewardPlayStart", Workspace:GetServerTimeNow())
P1:SetAttribute("RewardDailyClaimed", false)
requireModule(REWARDS_MODULE, "client").Open()
step(1)
heard()
press(dailyClaim)
step(0.3)
heard()
check(#remote("ClaimDaily").sent == 1, "R6 la demande du jour part")
P1:SetAttribute("RewardDailyClaimed", true)
successMessage()
step(1)
expect("R7 récompense du jour confirmée", "Reward_Claim", "UI_Success")
receive("CodeResult", "Invalid", "Invalid code")
step(1)
expect("R8 code refusé", "", "")
receive("CodeResult", "Redeemed", "Code redeemed!")
successMessage()
step(1)
expect("R9 code accepté, avec son message", "Reward_Claim", "UI_Success")
-- Prime de l'Index (IndexController.onClaimedChanged) : le bouton saute, sans UI_Success en plus.
local cues = requireModule(UI_FOLDER.MomentCues, "client")
if cues.Action("Reward_Claim") then
	Motion.Confirmed(dailyClaim)
else
	Motion.PlaySound("Index_Reward")
	Motion.Success(dailyClaim)
end
step(1)
expect("R10 prime de l'Index", "Reward_Claim", "Index_Reward+UI_Success")

---------------------------------------------------------------- roue
print("\n== Roue")
local Wheel = requireModule(controller.Wheel, "client")
Wheel.Open()
step(1)
heard()
local ticks, crossed, lastCell = 0, 0, math.floor(wheel.Rotation / 45 + 0.5)
receive("WheelResult", 3, "+$500!")
local times = {}
for frame = 1, 135 do
	step(1 / 30)
	local cell = math.floor(wheel.Rotation / 45 + 0.5)
	if cell ~= lastCell then
		lastCell = cell
		crossed += 1
	end
	local now = count("Wheel_Tick")
	if now > ticks then
		table.insert(times, frame)
		ticks = now
	end
end
check(wheel.Rotation > 1700, `W1 la roue a fait ses tours ({wheel.Rotation})`)
if ON then
	check(ticks >= 12 and ticks <= crossed, `W2 des tics, jamais plus que de cases vues ({ticks} pour {crossed})`)
	check(times[#times] - times[#times - 1] >= 3 * (times[2] - times[1]), "W3 ils ralentissent avec elle")
else
	check(ticks == 0, "W2 aucun tic")
end
step(0.5)
check(count("Reward_Claim") == (if ON then 1 else 0), `W4 le gain : {if ON then "Reward_Claim une fois" else "muet"}`)
heard()
step(3)
expect("W5 arrêtée : plus un tic", "", "")
receive("WheelResult", 2, "")
step(5)
check(count("Reward_Claim") == 0, "W6 une caisse va s'ouvrir : pas de Reward_Claim")
heard()

---------------------------------------------------------------- Index
print("\n== Index")
step(2)
P1:SetAttribute("RevealProtected", true)
P1:SetAttribute("IndexDiscovered", ids[1])
step(4)
expect("I1 pendant l'ouverture d'un colis", "", "")
P1:SetAttribute("RevealProtected", nil)
step(3)
expect("I2 un nouvel objet, une fois l'ouverture finie", "Index_New", "")
P1:SetAttribute("IndexDiscovered", ids[1])
step(4)
expect("I3 rien de neuf", "", "")

---------------------------------------------------------------- boutique
print("\n== Boutique")
local gift = requireModule(ReplicatedStorage.Shared.Config.Tutorial, "client").V5.Gift.ItemId
floorItem(gift, -5)
step(1)
expect("B1 cadeau déjà débloqué à l'arrivée", "", "")
floorItem(gift, 3)
step(4)
expect("B2 l'antivol du cadeau finit", "Gift_Unlock", "UI_Success")
local common = if ids[1] ~= gift then ids[1] else ids[2]
floorItem(common, 3)
step(4)
expect("B3 celui d'un autre objet, comme avant", "UI_Success", "UI_Success")
local function lock(seconds) -- SkillTreeService.armLock
	plot:SetAttribute("LockedUntil", nil)
	plot:SetAttribute("LockedUntil", Workspace:GetServerTimeNow() + seconds)
	successMessage()
end
lock(10)
step(1)
expect("B4 le verrou se ferme", "Shop_Lock", "UI_Success")
lock(20)
step(1)
expect("B5 prolongé : le son du message, comme avant", "UI_Success", "UI_Success")
plot:SetAttribute("LockedUntil", nil)
step(1)
expect("B6 il se lève", "", "")
lock(10)
step(1)
expect("B7 refermé", "Shop_Lock", "UI_Success")

local State = requireModule(ReplicatedStorage.Shared.InventoryState, "client")
local function inventory(slot)
	P1:SetAttribute("InventoryState", State.Encode({ Items = { { Uid = "u1", ItemId = ids[1], Income = 5, Slot = slot }, { Uid = "u2", ItemId = ids[2], Income = 5, Slot = 2 } } }))
end
inventory(1)
cues.ItemRemoved("u1")
P1:SetAttribute("InventoryState", P1:GetAttribute("InventoryState") .. ";")
step(0.3)
expect("B8 retrait demandé, pas encore fait", "", "")
inventory(nil)
check(cues.Covers("u1") == ON and cues.Covers("u2") == false, "B9 UI_Equip se tait pour lui seul")
step(0.5)
expect("B10 l'objet a quitté son présentoir", "Item_Remove", "")
step(2)
check(cues.Covers("u1") == false, "B11 repris en main plus tard : UI_Equip, comme avant")

---------------------------------------------------------------- entrée de zone
print("\n== Entrée de zone")
local gate = requireModule(gateModule, "client")
gate.zone = 2
gate.fn(2, 1)
step(3)
expect("Z1 le nom de la zone apparaît", "Zone_Enter", "")
step(8)
expect("Z2 rien ensuite", "", "")
end)()
summary()
