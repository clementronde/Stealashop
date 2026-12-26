-- Banc adminv16 : ajouté après adminf2r-banc/faux.luau (mêmes outils, ses locales sont visibles ici). Les modules de la v16, et les
-- deux écrans de Clément reconstruits depuis leur relevé dans la place : place-v3043.txt (tout l'arbre), ou, avec ANCIEN = true,
-- place-v3024.txt (avant Mega, titres de la semaine, portée de l'annonce, recherche sur ordinateur et nouvelle carte de joueur).
module("PanelV16", AdminF, "src/client/Controllers/Admin/PanelV16.luau")
module("UI", ContractF, "src/shared/Contract/UI.luau")
KIND = "Pc" -- appareil dit par HudDevice
cache[module("HudDevice", UIF)] = { Kind = function() return KIND end }
STARTER = node("StarterGui", "StarterGui")
services.StarterGui = STARTER
-- Couleurs lisibles : « #haut>#bas » pour un dégradé, le code lui-même pour une couleur.
Color3.fromHex = function(hex) return hex end
ColorSequence.new = function(top, bottom) return `{tostring(top)}>{tostring(bottom)}` end
CLOSERS = {}
Motion.SetCloser = function(gui, close) CLOSERS[gui] = close end
CLOCK = 100
os = { clock = function() return CLOCK end, date = os.date, time = os.time }
WARNS = {}
warn = function(...) table.insert(WARNS, table.concat({ ... }, " ")) end
CLEARS = 0
WORLD = {} -- tags présents dans la map (camion, vitrine de la Fortune Tower)
services.CollectionService = { GetTagged = function(_, tag)
	return if WORLD[tag] then { { IsDescendantOf = function() return true end } } else {}
end }
LOCAL:SetAttribute("AdminOnlineEvents", "Truck,Van,Night,Day") -- posé par AdminService au DEV publié
NET.Client.AdminAnnounceClear = { Fire = function() CLEARS += 1 end }
LISTS.Events = {
	{ Id = "Truck", Label = "Truck" }, { Id = "Van", Label = "Van" },
	{ Id = "Night", Label = "Night" }, { Id = "Day", Label = "Day" }, { Id = "Fortune", Label = "Fortune" }, { Id = "LuckRush", Label = "LUCK ×3" },
	{ Id = "SaleNight", Label = "SALE NIGHT" }, { Id = "StopLive", Label = "Stop live event" },
}

-- Écrans lus dans le relevé PLACE (place-v3024.txt, collé par run.sh) : l'arbre, puis les textes des boutons et des champs, dans le
-- même ordre. Le relevé ne donne pas le texte des autres étiquettes : « SAMPLE » ici, aucun ne doit rester là où le code écrit.
local CLASSES = { F = "Frame", ScrollingF = "ScrollingFrame", Button = "TextButton", IButton = "ImageButton", Box = "TextBox", Label = "TextLabel", ILabel = "ImageLabel" }
local STATIC = { Title = true, StatName = true }
-- Étiquettes hors boutons relevées ensuite dans la place : leur texte d'exemple. Les « Label » ne sont pas dans l'arbre : ajoutées ici.
local BOTH = {
	["CashRow.NowLabel"] = "Now: $12.4M", ["SpeedRow.NowLabel"] = "Now: 420", AnnounceCount = "38 / 150",
	TreadmillLevelLabel = "Level 99", ShopLevelLevelLabel = "Level 98", RayonsLevelLabel = "Level 97", ConfirmText = "Reset cash of Night Owl?",
}
local OWN = {
	UI_Admin_V16 = {
		["GiveSection.Label_10"] = "Selected: Treasure Chest (Rare, Zone 2)", ["AnnounceSection.Label_7"] = "Sale night in 5 minutes, be ready!",
		["TitlesSection.Label_3"] = "Night Owl has: VIP", PollStatus = "23 votes - 0:41 left", CountLabel = "4 messages", AbuseStatus = "3 live now",
	},
	UI_Admin_V16_Phone = {
		["AnnounceSection.Label"] = "Sale night in 5 minutes, be ready!", ["TitlesSection.Label"] = "Night Owl has: VIP", ["Header.Title"] = "EVENTS",
	},
}
EXAMPLES = { "SAMPLE", "Night Owl", "Bolt", "Live: 3", "(2)", "0:41", "Donut" }
local function texts(screen)
	local out, reading = {}, false
	local part = string.split(PLACE, "=== Textes")[2]
	for line in string.gmatch(part, "[^\n]+") do
		local name = string.match(line, "^### (%S+)")
		if name then
			reading = name == screen
		elseif reading and string.find(line, ":Text", 1, true) then
			table.insert(out, line)
		end
	end
	return out
end
local function readTree(screen) -- place-v3043.txt : une ligne par instance
	local gui = node("ScreenGui", screen)
	local stack, reading, count = { [0] = gui }, false, 0
	for line in string.gmatch(PLACE_NEUVE, "[^\n]+") do
		local title = string.match(line, "^### (%S+)")
		if title then
			reading = title == screen
			continue
		end
		local spaces, name, class, rest = string.match(line, "^( *)([%w_]+):(%a+)(.*)$")
		if not reading or name == nil then
			continue
		end
		local depth = #spaces + 1
		local made = node(CLASSES[class] or class, name, stack[depth - 1])
		stack[depth] = made
		count += 1
		local text = string.match(rest, " ='(.*)'$")
		local head = if text then string.sub(rest, 1, #rest - #text - 5) else rest
		made.Text = text or ""
		made.Visible = string.find(head, "(x)", 1, true) == nil
		made.Position, made.Size = UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)
		made.Image = if string.find(head, " img", 1, true) then "modele" else ""
		for key, value in string.gmatch(string.match(head, "{(.*)}") or "", "(%w+)=([^,}]+)") do
			made:SetAttribute(key, value)
		end
		if class == "UIPadding" then
			made.PaddingTop = UDim.new(tonumber(string.match(head, "top=([%d%.]+)")), 0)
		elseif class == "UIGradient" then
			made.Color = "modele"
		elseif class == "ScrollingF" then
			made.AbsoluteSize = { X = 800, Y = 250 }
		end
		if name == "Fill_2" then
			made.BackgroundColor3 = "modele"
		end
	end
	assert(count > 700, `{screen} : {count} instances relevées`)
	return gui
end
local function examples(gui, sets) -- textes d'exemple posés, et retenus pour samples()
	for _, set in sets do
		for path, text in set do
			assert(find(gui, path), path).Text = text
			if path ~= "Header.Title" then -- « EVENTS » est aussi le vrai titre de la page Events
				table.insert(EXAMPLES, text)
			end
		end
	end
end
local function readScreen(screen)
	local gui = node("ScreenGui", screen)
	local stack, reading, order = { [0] = gui }, false, {}
	for line in string.gmatch(string.split(PLACE, "=== Textes")[1], "[^\n]+") do
		local title = string.match(line, "^### (%S+)")
		if title then
			reading = title == screen
			continue
		end
		local spaces, name, class = string.match(line, "^( *)([%w_]+):(%a+)")
		if not reading or name == nil then
			continue
		end
		local depth = #spaces + 1
		local made = node(assert(CLASSES[class], class), name, stack[depth - 1])
		made.Visible = string.find(line, "(x)", 1, true) == nil
		made.Position = UDim2.fromScale(0, 0)
		made.Size = UDim2.fromScale(1, 1)
		for key, value in string.gmatch(string.match(line, "{(.*)}") or "", "(%w+)=([^,}]+)") do
			made:SetAttribute(key, value)
		end
		if class == "ILabel" then
			made.Image = "modele"
		elseif class == "Label" and not STATIC[name] then
			made.Text = if string.match(name, "^Label_%d+$") then name else "SAMPLE" -- Label_n : titres et légendes de Clément
		elseif class == "Button" or class == "Box" then
			table.insert(order, made)
		end
		stack[depth] = made
	end
	local lines = texts(screen)
	assert(#lines == #order, `{screen} : {#lines} textes, {#order} boutons et champs`)
	for index, line in lines do
		local made = order[index]
		assert(string.match(line, "^([%w_]+):") == made.Name, `{screen} : {line} au lieu de {made.Name}`)
		for name in string.gmatch(line, "(%w+)%(img%)") do
			if made:FindFirstChild(name) == nil then
				node("ImageLabel", name, made).Image = "modele"
			end
		end
		for name, text in string.gmatch(line, "(%w+)='([^']*)'") do
			local label = made:FindFirstChild(name) or node("TextLabel", name, made)
			label.Text = text
		end
	end
	for _, set in { BOTH, OWN[screen] } do
		for path, text in set do
			local found = find(gui, path)
			local section = string.match(path, "^(.*)%.Label$")
			if section then
				local parent = find(gui, section)
				found = parent:FindFirstChild("Label") or node("TextLabel", "Label", parent)
			end
			assert(found, path).Text = text
			if path ~= "Header.Title" then -- « EVENTS » est aussi le vrai titre de la page Events
				table.insert(EXAMPLES, text)
			end
		end
	end
	-- Cartes : couleurs du modèle, et son dégradé (absent du relevé, vu dans la place le 25/12)
	for _, path in { "EventList", "ZoneList", "ChoiceList" } do
		local list = find(gui, path)
		list.AbsoluteSize = { X = 800, Y = 250 }
		node("UIPadding", "UIPadding", list).PaddingTop = UDim.new(0.0246, 0)
		local card = assert(list:FindFirstChild("Template"), path)
		find(card, "Fill_2").BackgroundColor3 = "modele"
		node("UIGradient", "UIGradient", find(card, "Fill_3")).Color = "modele"
	end
	gui.Enabled = false
	return gui
end
function V16_SCREEN(phone)
	local screen = if phone then "UI_Admin_V16_Phone" else "UI_Admin_V16"
	if ANCIEN then
		return readScreen(screen)
	end
	local gui = readTree(screen)
	examples(gui, { BOTH, OWN[screen] })
	gui.Enabled = false
	return gui
end

-- Les trois écrans du DEV : l'ancien et les deux v16, éteints, aussi dans StarterGui.
function pose(without)
	for name, made in { UI_Admin = OLD_SCREEN(), UI_Admin_V16 = V16_SCREEN(false), UI_Admin_V16_Phone = V16_SCREEN(true) } do
		made.Enabled = false
		if name == "UI_Admin" and MEGA_PANEL then
			made = MEGA_PANEL()
		end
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
function colors(card) -- bord et dégradé d'une carte
	return `{find(card, "Fill_2").BackgroundColor3} {find(card, "Fill_3.UIGradient").Color}`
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
-- Textes d'exemple encore visibles : un ancêtre ou un Template caché ne compte pas.
function samples(gui)
	local out = {}
	local function walk(object)
		for _, child in object:GetChildren() do
			if child:IsA("GuiObject") and child.Visible then
				local text = tostring(child.Text)
				for _, sample in EXAMPLES do
					if string.find(text, sample, 1, true) then
						table.insert(out, `{child:GetFullName()} = {text}`)
					end
				end
				if child:IsA("ImageLabel") and child.Image == "modele" and (child.Name == "Avatar" or child.Name == "ItemIcon") then
					table.insert(out, child:GetFullName())
				end
				walk(child)
			end
		end
	end
	walk(gui)
	return table.concat(out, " ; ")
end
function event(gui, key)
	for _, copy in copies(find(gui, "EventList")) do
		if copy:GetAttribute("EntryId") == key then
			return copy
		end
	end
	error("pas d'événement " .. key)
end
