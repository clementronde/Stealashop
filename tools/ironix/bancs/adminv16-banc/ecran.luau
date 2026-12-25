-- Banc adminv16 : ajouté après adminf2r-banc/faux.luau (mêmes outils, ses locales sont visibles ici). Les modules de la v16, et les
-- deux écrans de Clément refaits d'après sa fiche docs/claude/notes/2026-12-25_admin_v16.md (noms, listes, hiérarchie). Le script de
-- pose tools/clement/ui_admin_v16_2026-12-22.luau n'est pas dans le dépôt : un nom que la fiche ne dit pas vient de la v10.
module("PanelV16", AdminF, "src/client/Controllers/Admin/PanelV16.luau")
module("UI", ContractF, "src/shared/Contract/UI.luau")
KIND = "Pc" -- appareil dit par HudDevice
cache[module("HudDevice", UIF)] = { Kind = function() return KIND end }
STARTER = node("StarterGui", "StarterGui")
services.StarterGui = STARTER
CLOSERS = {}
Motion.SetCloser = function(gui, close) CLOSERS[gui] = close end
CLOCK = 100
os = { clock = function() return CLOCK end, date = os.date, time = os.time }
WARNS = {}
warn = function(...) table.insert(WARNS, table.concat({ ... }, " ")) end
CLEARS = 0
NET.Client.AdminAnnounceClear = { Fire = function() CLEARS += 1 end }
LISTS.Events = {
	{ Id = "Truck", Label = "Truck" }, { Id = "Van", Label = "Van" }, { Id = "LuckRush", Label = "LUCK ×3" },
	{ Id = "SaleNight", Label = "SALE NIGHT" }, { Id = "StopLive", Label = "Stop live event" },
}

local function button(name, parent, text)
	local made = node("TextButton", name, parent)
	node("TextLabel", "Label", made).Text = text or name
	node("Frame", "Selected", made).Visible = false
	return made
end
local function list(name, parent, class, fields)
	local frame = node("ScrollingFrame", name, parent)
	node("UIGridLayout", "UIGridLayout", frame)
	local template = node(class, "Template", frame)
	template.Visible = false
	for _, field in fields do
		if string.match(field, "Button$") then
			button(field, template)
		else
			node(if field == "Selected" then "Frame" elseif field == "Avatar" or string.match(field, "Icon$") then "ImageLabel" else "TextLabel", field, template)
		end
	end
	return frame
end
local function section(name, body)
	local made = node("Frame", name, body)
	node("Frame", "Backdrop", made)
	return made
end

function V16_SCREEN(phone)
	local gui = node("ScreenGui", if phone then "UI_Admin_V16_Phone" else "UI_Admin_V16")
	gui.Enabled = false
	local root = node("Frame", "Root", gui)
	root:SetAttribute("F2R", "v16")
	local header = node("Frame", "Header", root)
	button("CloseButton", header)
	node("TextLabel", "StatusLabel", root)
	local tabs = node("Frame", "Tabs", root)
	for _, name in { "Give", "Abuse", "Stats", "Announce", "Polls", "Mail", "Log", "Reset" } do
		local tab = button(name .. "Tab", tabs)
		tab:SetAttribute("Page", "?")
		tab.Position = UDim2.fromScale(0, 0)
	end
	local body = node("Frame", "Body", root)
	node("TextLabel", "EnvChip", node("Frame", "ContextBar", header))
	if phone then
		node("TextLabel", "TargetChipLabel", button("PlayerMenuButton", header))
		button("LiveMenuButton", header)
	end
	local target = if phone then node("Frame", "PlayerMenu", root) else section("TargetSection", body)
	if not phone then
		node("TextLabel", "TargetLabel", target)
	end
	node("TextBox", "PlayerSearchBox", target)
	list("PlayerList", target, "TextButton", { "Avatar", "EntryName", "UserLabel", "Selected" })

	local give = section("GiveSection", body)
	local kinds = node("Frame", "KindRow", give)
	for _, name in { "Item", "Box", "Trail", "Weapon", "Gamepass", "Mega" } do
		button(name .. "KindButton", kinds, string.upper(name))
	end
	if phone then
		button("KindMenuButton", give, "?")
	end
	node("TextBox", "SearchBox", give)
	button("MutationButton", give)
	list("ChoiceList", give, "TextButton", { "ItemIcon", "EntryName", "Selected" })
	button("GiveButton", give)

	local abuse = section("AdminAbuseSection", body)
	list("EventList", abuse, "TextButton", { "EntryName", "RowIcon", "StateLabel", "ActionLabel", "Selected" })
	for _, name in { "LaunchEventButton", "StopEventButton", "SelectAllButton", "ClearButton" } do
		button(name, abuse)
	end
	node("TextBox", "MinutesBox", abuse)
	node("TextLabel", "AbuseStatus", abuse)
	if phone then
		button("PowerMenuButton", abuse)
		button("ScopeMenuButton", abuse)
	else
		node("TextBox", "FactorBox", abuse)
		list("FactorList", abuse, "TextButton", { "EntryName", "Selected" })
		button("ScopeThisButton", abuse)
		button("ScopeAllButton", abuse)
	end
	local live = if phone then node("Frame", "LiveMenu", root) else abuse
	list("RunningList", live, "Frame", { "EntryName", "StateLabel", "StopButton" })
	button("StopAllButton", live)

	if phone then
		local subs = node("Frame", "PlayerSubTabs", body)
		for _, name in { "Money", "Teleport", "Titles", "Base" } do
			button(`Sub{name}Button`, subs)
		end
	end
	local stats = section("StatsSection", body)
	for _, row in { "Cash", "Speed" } do
		local line = node("Frame", row .. "Row", stats)
		node("TextBox", row .. "Box", line)
		button(`Give{row}Button`, line)
	end
	list("ZoneList", section("TeleportSection", body), "TextButton", { "EntryName", "Selected" })
	local titles = section("TitlesSection", body)
	for _, name in { "TitleOwnerButton", "TitleOgButton", "TitleTesterButton", "GiveTitleButton", "RemoveTitleButton" } do
		button(name, titles)
	end
	local base = section("BaseSection", body)
	for _, row in { "Treadmill", "ShopLevel", "Rayons" } do
		local line = node("Frame", row .. "Row", base)
		button(row .. "MinusButton", line)
		button(row .. "PlusButton", line)
		node("TextLabel", row .. "LevelLabel", line)
	end
	local announce = section("AnnounceSection", body)
	node("TextBox", "AnnounceBox", announce)
	node("TextLabel", "AnnounceCount", announce)
	node("TextBox", "SecondsBox", announce)
	button("ScopeThisButton", announce)
	button("ScopeAllButton", announce)
	button("ClearAnnounceButton", announce)
	button("SendAllButton", announce)
	local polls = section("PollsSection", body)
	for _, name in { "PollQuestionBox", "AnswerBox1", "AnswerBox2", "AnswerBox3", "AnswerBox4" } do
		node("TextBox", name, polls)
	end
	list("PollDurationList", polls, "TextButton", { "Label", "Selected" })
	button("LaunchPollButton", polls)
	button("EndPollButton", polls)
	if not phone then
		local pollLive = node("Frame", "PollLive", polls)
		node("TextLabel", "PollStatus", pollLive)
		list("PollResultList", pollLive, "Frame", { "EntryName", "PercentLabel" })
	end
	local mail = section("MailSection", body)
	list("DayList", mail, "Frame", { "DayButton" })
	list("MailList", mail, "Frame", { "Avatar", "SenderName", "When", "MessageText" })
	local log = section("LogSection", body)
	for _, name in { "FilterAll", "FilterMe", "FilterBans", "FilterEvents" } do
		button(name, log)
	end
	list("LogList", log, "Frame", { "Time", "Who", "Action", "Server" })
	local danger = section("DangerSection", body)
	list("ResetList", danger, "Frame", { "EntryName", "ResetItemButton" })
	button("ResetProfileButton", danger)
	node("Frame", "ConfirmScrim", root).Visible = true
	local dialog = node("Frame", "ConfirmDialog", root)
	node("TextLabel", "DialogTitle", dialog)
	node("TextLabel", "DialogText", dialog)
	button("DialogYesButton", dialog)
	button("DialogNoButton", dialog)
	local reset = node("Frame", "ResetConfirm", root)
	node("TextLabel", "ConfirmText", reset)
	node("TextBox", "ConfirmBox", reset)
	button("ConfirmButton", reset)
	button("CancelButton", reset)
	return gui
end

-- Les trois écrans du DEV : l'ancien et les deux v16, éteints, aussi dans StarterGui.
function pose(without)
	for name, made in { UI_Admin = OLD_SCREEN(), UI_Admin_V16 = V16_SCREEN(false), UI_Admin_V16_Phone = V16_SCREEN(true) } do
		made.Enabled = false
		if name ~= without then
			made:Clone().Parent = STARTER
			made.Parent = PLAYER_GUI
		end
	end
end
function snapshot(gui)
	local parts = {}
	for _, d in gui:GetDescendants() do
		table.insert(parts, d:GetFullName() .. tostring(d.Visible) .. tostring(d.Text) .. tostring(d:GetAttribute("Page")))
	end
	return table.concat(parts, "\n")
end
function sentSince(from) -- commandes parties depuis le rang `from`
	local out = {}
	for index = from + 1, #SENT do
		table.insert(out, last({ SENT[index] }))
	end
	return table.concat(out, " / ")
end
function pumps(count)
	for _ = 1, count do
		pump()
	end
end
function shownIn(gui)
	local out = {}
	for _, child in find(gui, "Body"):GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(out, child.Name)
		end
	end
	table.sort(out)
	return table.concat(out, ",")
end
function event(gui, key)
	for _, copy in copies(find(gui, "EventList")) do
		if copy:GetAttribute("EntryId") == key then
			return copy
		end
	end
	error("pas d'événement " .. key)
end
