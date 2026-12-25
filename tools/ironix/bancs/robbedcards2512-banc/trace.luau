---------------------------------------------------------------- robbedcards2512 : relevé de toutes les propriétés des écrans, image par image
-- Joué deux fois, sur ce code et sur celui de cette nuit : les deux relevés doivent être identiques (run.sh).
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
P1:SetAttribute("ShownSpeed", 500)
P1:SetAttribute("Cash", 0)
lance({ "HudController", "UiFeelController", "ChaseController", "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventTopController", "TreadmillGoalController", "WantedController", "TheftAlertController", "EventBannerController", "LockTrapController" })
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
requireModule(CONTROLLERS.ZoneGateController, "client").zone = 2
local WATCHED = { "UI_Chase", "UI_ZoneBanner", "UI_AnnounceChat", "UI_TheftAlert", "UI_NextPurchase", "UI_HUD", "UI_Wanted", "UI_EventTop", "UI_LockTrap" }
local KEYS = { "Enabled", "Visible", "Position", "Size", "AnchorPoint", "Rotation", "BackgroundTransparency", "ImageTransparency", "TextTransparency", "GroupTransparency", "Transparency", "Text", "Image", "Scale", "TextTruncate", "MinTextSize", "LayoutOrder" }
local function put(value)
	if type(value) ~= "table" then return tostring(value) end
	if type(rawget(value, "X")) == "table" then return `{value.X.Scale},{value.X.Offset},{value.Y.Scale},{value.Y.Offset}` end
	return if rawget(value, "X") then `{value.X},{value.Y}` else "table"
end
local function hash(gui)
	local h = 0
	-- La proposition d'achat est tirée au sort : seulement si elle est là, et où.
	for _, object in if gui.Name == "UI_NextPurchase" then { gui, gui.Banner } else { gui, table.unpack(gui:GetDescendants()) } do
		local props, words = rawget(object, "_props"), { object.Name }
		for _, key in KEYS do if props[key] ~= nil then table.insert(words, put(props[key])) end end
		local text = table.concat(words, "|")
		for i = 1, #text do h = (h * 31 + string.byte(text, i)) % 2147483647 end
	end
	return h
end
local frame = 0
local function play(seconds)
	for _ = 1, math.floor(seconds / IMAGE + 0.5) do
		step(IMAGE)
		frame += 1
		local words = {}
		for _, name in WATCHED do table.insert(words, `{string.sub(name, 4)}={hash(PLAYER_GUI[name])}`) end
		print(`T {frame} {table.concat(words, " ")}`)
	end
end
local players = { P2 }
for i = 2, 5 do
	players[i] = new("Player", { Name = "Voleur" .. i, UserId = 54 + i, DisplayName = "Voleur" .. i })
	players[i].Parent = Players
end
local function alert(i, item) NetServer.Server.TheftAlert:Fire(P1, true, players[i], if item then ITEM.Id else nil) end
local function calm() NetServer.Server.TheftAlert:Fire(P1, false) end
local function inside(i, item) NetServer.Server.Wanted:Fire(P1, players[i].UserId, players[i].DisplayName, true, item == true, if item then ITEM.Id else nil) end
local function outside(i, item) NetServer.Server.Wanted:Fire(P1, players[i].UserId, players[i].DisplayName, false, item == true, nil) end
local function lock(state, seconds)
	P1:SetAttribute("LockTrapEndsAt", if seconds then EPOCH + now() + seconds else nil)
	P1:SetAttribute("LockTrapState", state)
end
for _, row in { false, true } do
	Workspace:SetAttribute("AdminAbuseFactor_Speed", if row then 2 else nil)
	Workspace:SetAttribute("AdminAbuseEndsAt_Speed", if row then EPOCH + now() + 1e6 else nil)
	Workspace:SetAttribute("AdminAbuseList", if row then "Speed" else nil)
	play(2)
	-- casseur à la porte, entré, puis d'autres ; objet pris ; coups ; dans les deux ordres d'arrivée des messages
	alert(1) play(0.7) inside(1) play(0.5) inside(2) play(0.1) alert(2) play(0.5) alert(3) inside(3) alert(4) inside(4) alert(5) inside(5) play(1)
	alert(1, true) inside(1, true) play(0.6) outside(1) play(1)
	players[2]:SetAttribute("BatStun", frame) calm() alert(3) alert(4) alert(5) alert(1, true) play(0.4) outside(2) play(2)
	lock("Hunt", 15) play(4) HudMask.Push("LockDuel", { HideScreens = { "UI_TheftAlert" }, Also = { "UI_TheftAlert" } }) play(1.3) HudMask.Pop("LockDuel") play(2)
	outside(3) calm() alert(4) alert(5) alert(1, true) play(1)
	C.ZoneBannerController.Show(2) play(1) NetServer.Server.ChaseState:Fire(P1, true, nil) play(1.5) NetServer.Server.ChaseState:Fire(P1, false) play(1)
	lock("Escaping") play(0.6) lock("Chase") play(0.6) calm() alert(5) play(0.3) outside(4) play(0.5)
	players[5]:SetAttribute("BatStun", frame) calm() play(0.4) outside(5) play(3) lock(nil) play(2)
	lock("Trapped", 15) play(2) alert(2) inside(2) play(2) lock("Escape") play(1) calm() outside(2) play(1) lock(nil) play(6)
	C.AdminAnnouncementController.Show("Hello everyone", 3, 7, "Alex") alert(1) play(1) calm() play(4)
	P1:SetAttribute("Cash", 1e9) play(3) alert(1) inside(1) play(2) calm() outside(1) P1:SetAttribute("Cash", 0) play(3)
end
