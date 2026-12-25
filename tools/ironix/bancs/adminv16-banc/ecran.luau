-- Banc adminv16 : ajouté après adminf2r-banc/faux.luau (mêmes outils, ses locales sont visibles ici). Les modules de la v16, et les
-- deux écrans de Clément reconstruits depuis leur relevé dans la place (place-v3024.txt : noms, classes, niveaux, textes).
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

-- Écrans lus dans le relevé PLACE (place-v3024.txt, collé par run.sh) : l'arbre, puis les textes des boutons et des champs, dans le
-- même ordre. Le relevé ne donne pas le texte des autres étiquettes : « SAMPLE » ici, aucun ne doit rester là où le code écrit.
local CLASSES = { F = "Frame", ScrollingF = "ScrollingFrame", Button = "TextButton", IButton = "ImageButton", Box = "TextBox", Label = "TextLabel", ILabel = "ImageLabel" }
local STATIC = { Title = true, StatName = true }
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
			made.Text = if string.match(name, "LevelLabel$") then "Level 99" else "SAMPLE"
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
	gui.Enabled = false
	return gui
end
function V16_SCREEN(phone)
	return readScreen(if phone then "UI_Admin_V16_Phone" else "UI_Admin_V16")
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
				for _, sample in { "SAMPLE", "Night Owl", "Bolt", "Live: 3", "(2)", "0:41", "Donut", "Level 99" } do
					-- Label_2, Label_3… : titres et légendes de Clément, jamais écrits par le code
					if string.find(text, sample, 1, true) and not string.match(child.Name, "^Label_%d+$") then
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
