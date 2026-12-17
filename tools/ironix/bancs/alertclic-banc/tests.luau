--!nocheck
-- Banc alertclic (L-935 point 28, Clément 16/12 ; Cantin 17/12 : au clic sur le « ! », l'écran concerné s'ouvre directement).
-- Vrai Controllers/UI/AlertClick (et vrais Features, LiveFeatures, ProductIds, UiMotion) dans un faux arbre d'instances (harnais
-- du banc fideliteui, plus InputBegan, UserInputService.InputEnded et task.spawn). SOURCES est posé par run.sh.
-- Mondes PROD, DEV, TEST, DEV avec AlertBadgeOpensDev coupé, PROD avec AlertBadgeOpens allumé : chaque scénario allumé et
-- coupé (coupé = aucun clic donné par une pastille). Câblage de Motion et des contrôleurs vérifié dans leur texte.
-- Attentes en littéraux.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

local PROD_GAME = 0
local DEV_GAME = 10774974820
local TEST_GAME = 10778712931

---------------------------------------------------------------- valeurs Roblox (assez pour les modules lus)
local function loose(kind)
	return setmetatable({ kind = kind }, { __index = function() return function() return { kind = kind } end end })
end
Vector3, UDim, NumberRange, TweenInfo, CFrame, Rect, Font = loose("Vector3"), loose("UDim"), loose("NumberRange"),
	loose("TweenInfo"), loose("CFrame"), loose("Rect"), loose("Font")
Vector2 = setmetatable({ new = function(x, y) return { X = x or 0, Y = y or 0 } end }, { __index = function() return function() return { X = 0, Y = 0 } end end })
Color3 = setmetatable({}, { __index = function() return function() return { kind = "Color3" } end end })
UDim2 = setmetatable({}, { __index = function() return function() return { kind = "UDim2" } end end })
ColorSequenceKeypoint = { new = function(t, c) return { t = t, c = c } end }
NumberSequenceKeypoint = { new = function(t, v) return { t = t, v = v } end }
ColorSequence = { new = function(a) return { kind = "ColorSequence", keys = a } end }
NumberSequence = { new = function(a) return { kind = "NumberSequence", keys = a } end }
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
task = {
	spawn = function(fn, ...) fn(...) end,
	defer = function(fn, ...) fn(...) end,
	delay = function() end,
	wait = function() return 0 end,
}

local function signal()
	local fns = {}
	return {
		Connect = function(_, fn)
			table.insert(fns, fn)
			return { Disconnect = function() end, Connected = true }
		end,
		Fire = function(_, ...)
			for _, fn in table.clone(fns) do
				fn(...)
			end
		end,
		Count = function() return #fns end,
	}
end

---------------------------------------------------------------- faux arbre d'instances
local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true }
local BUTTON = { TextButton = true, ImageButton = true }
local proto = {}
local mt = { __index = function(self, k)
	if k == "Parent" then
		return rawget(self, "__parent")
	end
	if proto[k] ~= nil then
		return proto[k]
	end
	for _, kid in rawget(self, "__kids") do
		if kid.Name == k then
			return kid
		end
	end
	return nil
end, __newindex = function(self, k, v)
	if k == "Parent" then
		proto.SetParent(self, v)
	else
		rawset(self, k, v)
	end
end }
local function new(class, props, parent)
	local self = setmetatable({ ClassName = class, Name = class, __kids = {}, __attrs = {} }, mt)
	if GUI[class] then
		self.Visible = true
		self.InputBegan = signal()
	end
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self.Parent = parent
	end
	return self
end
function proto:SetParent(parent)
	local old = rawget(self, "__parent")
	if old then
		for i, kid in old.__kids do
			if kid == self then
				table.remove(old.__kids, i)
				break
			end
		end
	end
	rawset(self, "__parent", parent)
	if parent then
		table.insert(parent.__kids, self)
	end
end
function proto:IsA(class)
	return self.ClassName == class or class == "Instance" or (class == "GuiObject" and GUI[self.ClassName] == true)
		or (class == "GuiButton" and BUTTON[self.ClassName] == true)
end
function proto:GetChildren() return table.clone(self.__kids) end
function proto:GetDescendants()
	local out = {}
	local function walk(n)
		for _, k in n.__kids do
			table.insert(out, k)
			walk(k)
		end
	end
	walk(self)
	return out
end
function proto:FindFirstChild(name, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function proto:WaitForChild(name) return assert(self:FindFirstChild(name), "WaitForChild " .. name) end
function proto:FindFirstChildOfClass(class)
	for _, k in self.__kids do
		if k.ClassName == class then
			return k
		end
	end
	return nil
end
function proto:GetAttribute(name) return self.__attrs[name] end
function proto:SetAttribute(name, value) self.__attrs[name] = value end
function proto:Destroy() self.Parent = nil end
Instance = { new = function(class) return new(class) end }

---------------------------------------------------------------- monde : vrais modules dans le faux arbre
local function world(gameId, subs)
	local replicated = new("Folder", { Name = "ReplicatedStorage" })
	local shared = new("Folder", { Name = "Shared" }, replicated)
	local client = new("Folder", { Name = "Controllers" })
	local ui = new("Folder", { Name = "UI" }, client)
	local function place(path)
		local root, rest
		if string.sub(path, 1, 7) == "shared/" then
			root, rest = shared, string.sub(path, 8)
		elseif string.sub(path, 1, 22) == "client/Controllers/UI/" then
			root, rest = ui, string.sub(path, 23)
		else
			return
		end
		rest = string.gsub(rest, "%.luau$", "")
		local node = root
		local parts = string.split(rest, "/")
		for i, part in parts do
			local found = node:FindFirstChild(part)
			if found == nil then
				found = new(if i == #parts then "ModuleScript" else "Folder", { Name = part }, node)
			end
			node = found
		end
		node.__source = path
	end
	for path in SOURCES do
		place(path)
	end
	local runService = { IsStudio = function() return false end, IsRunning = function() return false end,
		IsClient = function() return true end, IsServer = function() return false end }
	local uis = { InputEnded = signal() }
	local workspace = new("Folder", { Name = "Workspace" })
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0, CreatorId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		if name == "RunService" then return runService end
		if name == "Workspace" then return workspace end
		if name == "UserInputService" then return uis end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = assert(n.__source, "pas un module : " .. tostring(n.Name))
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path], "source absente : " .. path)
		if path == "shared/Config/Features.luau" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, workspace = workspace, task = task }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local alertNode = ui:FindFirstChild("AlertClick")
	return {
		Features = req(shared.Config.Features),
		LiveFeatures = req(shared.LiveFeatures),
		AlertClick = if alertNode then req(alertNode) else nil,
		UIS = uis,
	}
end

---------------------------------------------------------------- fichier : interrupteur
local W0 = world(PROD_GAME)
check(W0.Features.AlertBadgeOpens == true and W0.Features.AlertBadgeOpensDev == true, "fichier : AlertBadgeOpens = true (alignement du 17/12 tard ; avant : false), AlertBadgeOpensDev = true")
check(W0.AlertClick ~= nil, "Controllers/UI/AlertClick existe")

---------------------------------------------------------------- mondes : appuis sur une pastille
local MOUSE = "UserInputType.MouseButton1"
local TOUCH = "UserInputType.Touch"
local function input(kind, x, y)
	return { UserInputType = kind, Position = { X = x, Y = y } }
end

local function sub(name, from, to)
	return { "\n\t" .. name .. " = " .. from .. ",", "\n\t" .. name .. " = " .. to .. "," }
end
local MONDES = {
	-- Alignement du 17/12 tard (copie d'avant : .avant-alignement) : AlertBadgeOpens = true dans le dépôt ; la PROD du fichier est allumée,
	-- les mondes coupés remettent eux-mêmes l'interrupteur à false, et …Dev seul n'allume que le jeu DEV.
	{ tag = "PROD (fichier)", game = PROD_GAME, subs = nil, on = true },
	{ tag = "PROD, AlertBadgeOpens coupé (…Dev seul)", game = PROD_GAME, subs = { sub("AlertBadgeOpens", "true", "false") }, on = false },
	{ tag = "DEV, AlertBadgeOpens coupé (…Dev seul)", game = DEV_GAME, subs = { sub("AlertBadgeOpens", "true", "false") }, on = true },
	{ tag = "DEV (fichier)", game = DEV_GAME, subs = nil, on = true },
	{ tag = "TEST (fichier)", game = TEST_GAME, subs = nil, on = true },
	{ tag = "DEV, AlertBadgeOpens et AlertBadgeOpensDev coupés", game = DEV_GAME, subs = { sub("AlertBadgeOpens", "true", "false"), sub("AlertBadgeOpensDev", "true", "false") }, on = false },
	{ tag = "PROD, AlertBadgeOpens allumé seul (…Dev coupé)", game = PROD_GAME, subs = { sub("AlertBadgeOpensDev", "true", "false") }, on = true },
}
for _, M in MONDES do
	local W = world(M.game, M.subs)
	local tag = M.tag .. (if M.on then ", allumé" else ", coupé")
	local A = W.AlertClick
	if A == nil then
		check(false, `{tag} : AlertClick absent`)
		continue
	end
	check(A.On() == M.on, `{tag} : AlertClick.On() = {tostring(M.on)}`)
	local want = if M.on then 1 else 0

	-- Bouton du HUD à pastille (IndexButton.IndexAlert, UIScale Pulse), un bouton imbriqué à pastille, un texte sans pastille.
	local hud = new("ScreenGui", { Name = "UI_HUD" })
	local button = new("TextButton", { Name = "IndexButton" }, hud)
	local badge = new("Frame", { Name = "IndexAlert" }, button)
	new("UIScale", { Name = "Pulse" }, badge)
	new("TextLabel", { Name = "AlertLabel" }, badge)
	local label = new("TextLabel", { Name = "Label" }, button)
	local inner = new("TextButton", { Name = "Inner" }, button)
	local innerBadge = new("Frame", { Name = "InnerAlert" }, inner)
	local fired = 0
	A.Wire(button, function() fired += 1 end)
	A.Wire(button, function() fired += 100 end) -- 2e branchement : sans effet

	-- 1. Appui sur la pastille hors du bouton (souris), relâché sur place : un clic du bouton.
	fired = 0
	badge.InputBegan:Fire(input(MOUSE, 120, 8))
	W.UIS.InputEnded:Fire(input(MOUSE, 121, 9))
	check(fired == want, `{tag} : clic souris sur la pastille hors du bouton → {want} clic du bouton (vu {fired})`)

	-- 3. Glissé de 30 px avant le relâché (liste qui défile) : pas de clic.
	fired = 0
	badge.InputBegan:Fire(input(MOUSE, 120, 8))
	W.UIS.InputEnded:Fire(input(MOUSE, 150, 8))
	check(fired == 0, `{tag} : glissé de 30 px → 0 clic (vu {fired})`)

	-- 4. Doigt : un autre doigt relâché ne compte pas, le bon oui.
	fired = 0
	local finger = input(TOUCH, 120, 8)
	badge.InputBegan:Fire(finger)
	W.UIS.InputEnded:Fire(input(TOUCH, 120, 8))
	check(fired == 0, `{tag} : doigt : un autre doigt relâché → 0 clic (vu {fired})`)
	W.UIS.InputEnded:Fire(finger)
	check(fired == want, `{tag} : doigt sur la pastille, relâché → {want} clic du bouton (vu {fired})`)

	-- 5. Pastille éteinte (cachée) avant le relâché : pas de clic.
	fired = 0
	badge.InputBegan:Fire(input(MOUSE, 120, 8))
	badge.Visible = false
	W.UIS.InputEnded:Fire(input(MOUSE, 120, 8))
	badge.Visible = true
	check(fired == 0, `{tag} : pastille cachée avant le relâché → 0 clic (vu {fired})`)

	-- 6. Pastille du bouton imbriqué et texte sans « Alert » : pas branchés au bouton.
	fired = 0
	check(innerBadge.InputBegan:Count() == 0, `{tag} : pastille d'un bouton imbriqué pas branchée au bouton`)
	check(label.InputBegan:Count() == 0, `{tag} : texte « Label » pas pris pour une pastille`)
	check(badge.InputBegan:Count() == 1, `{tag} : la pastille branchée une seule fois (2e Wire sans effet)`)

	-- 7. Clic droit : rien.
	fired = 0
	badge.InputBegan:Fire(input("UserInputType.MouseButton2", 120, 8))
	W.UIS.InputEnded:Fire(input("UserInputType.MouseButton2", 120, 8))
	check(fired == 0, `{tag} : clic droit → 0 clic (vu {fired})`)

	-- 2. (en dernier : l'heure de l'appui du bouton couvre SAME_PRESS) Même appui reçu aussi par le bouton (pastille posée sur lui) : le bouton clique seul, rien en plus.
	fired = 0
	badge.InputBegan:Fire(input(MOUSE, 100, 20))
	button.InputBegan:Fire(input(MOUSE, 100, 20))
	W.UIS.InputEnded:Fire(input(MOUSE, 100, 20))
	check(fired == 0, `{tag} : appui reçu aussi par le bouton → 0 clic en plus (vu {fired})`)

	-- 8. Onglet cadre (Rewards : TabAlert d'un Frame) : même règle.
	local tab = new("Frame", { Name = "DailyTab" }, hud)
	local tabAlert = new("Frame", { Name = "TabAlert" }, tab)
	local tabFired = 0
	A.Wire(tab, function() tabFired += 1 end)
	tabAlert.InputBegan:Fire(input(MOUSE, 60, 4))
	W.UIS.InputEnded:Fire(input(MOUSE, 60, 4))
	check(tabFired == want, `{tag} : TabAlert d'un onglet cadre → {want} clic de l'onglet (vu {tabFired})`)

	-- 9. Pick : l'onglet à montrer (Rewards : Daily, Playtime, Gift ; Index : rangs de zone).
	local function only(set)
		return function(name) return set[name] == true end
	end
	local order = { "Daily", "Playtime", "Gift" }
	check(A.Pick("Daily", order, only({ Playtime = true })) == "Playtime", `{tag} : Pick : Daily sans rien, Playtime à réclamer → Playtime`)
	check(A.Pick("Playtime", order, only({ Daily = true, Playtime = true })) == "Playtime", `{tag} : Pick : l'actuel gardé s'il a quelque chose`)
	check(A.Pick("Gift", order, only({ Daily = true, Gift = false })) == "Daily", `{tag} : Pick : Gift sans rien → Daily, le premier à réclamer`)
	check(A.Pick("Gift", order, only({})) == "Gift", `{tag} : Pick : rien à réclamer → l'actuel`)
	check(A.Pick("", { "1", "2", "3", "4", "5", "6", "7" }, only({ ["3"] = true, ["5"] = true })) == "3", `{tag} : Pick : Index, zones 3 et 5 à réclamer → rang 3`)
	check(A.Pick("Money", { "Defense", "Attack", "Money" }, only({ Attack = true })) == "Attack", `{tag} : Pick : Upgrades, achat dans Attack seulement → Attack`)
end

---------------------------------------------------------------- câblage dans le texte de Motion et des contrôleurs
local function has(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) ~= nil, `câblage : {what} ({path})`)
end
local MOTION = "client/Controllers/UI/Motion.luau"
has(MOTION, "\t\ttrack(button, state)\n\t\t-- L-935 point 28 : une pastille « ! » du bouton clique comme lui (coupé : rien).\n\t\tMotion.AlertClicks(button, function(input: any)\n\t\t\tfireClicks(created, input, 1)\n\t\tend)",
	"Motion.Activated : la pastille d'un bouton donne le clic du bouton (tous les boutons branchés par Motion.Activated)")
has(MOTION, "local module = script.Parent:FindFirstChild(\"AlertClick\")", "Motion lit Controllers/UI/AlertClick")
has(MOTION, "if module == nil or not module.On() then\n\t\treturn current\n\tend\n\treturn module.Pick(current, order, pending)", "Motion.AlertTab : coupé, l'onglet actuel ; allumé, Pick")
has(MOTION, "pcall(module.Wire, owner, fire)", "Motion.AlertClicks protégé (faux Roblox d'un banc)")

-- Boutons du HUD à pastille : tous par Motion.Activated (donc leur pastille clique comme eux).
has("client/Controllers/IndexController.luau", "Motion.Activated(button):Connect(toggle)", "IndexButton (IndexAlert) → toggle de l'Index")
has("client/Controllers/RewardsController.luau", "Motion.Activated(found :: GuiButton):Connect(toggle)", "RewardsButton (RewardsAlert) → toggle des récompenses")
has("client/Controllers/UpgradesListController.luau", "Motion.Activated(found :: GuiButton):Connect(toggle)", "SkillTreeButton (SkillTreeAlert) → toggle d'Upgrades")
has("client/Controllers/RebirthController.luau", "Motion.Activated(found :: GuiButton):Connect(toggle)", "RebirthButton (RebirthAlert) → toggle de la renaissance")
has("client/Controllers/QuestController.luau", "Motion.Activated(found :: GuiButton):Connect(toggle)", "QuestsButton (QuestsAlert) → toggle des quêtes")
has("client/Controllers/WheelController.luau", "Motion.Activated(found :: GuiButton):Connect(toggle)", "WheelButton (WheelAlert) → toggle de la roue")
has("client/Controllers/DisplayedController.luau", "Motion.Activated(inst :: GuiButton):Connect(function()", "UI_Hotbar.InventoryButton (InventoryAlert) par Motion.Activated")

-- À l'endroit concerné.
local REW = "client/Controllers/RewardsController.luau"
has(REW, "\telse\n\t\ttab = alertTab()\n\t\topen()\n\tend", "Rewards : le bouton du HUD ouvre sur l'onglet à réclamer")
has(REW, "Motion.AlertTab(tab, { \"Daily\", \"Playtime\", \"Gift\" }, function(name: string): boolean", "Rewards : ordre Daily, Playtime, Gift")
has(REW, "if name == \"Daily\" then\n\t\t\treturn dailyPending(status)\n\t\telseif name == \"Playtime\" then\n\t\t\treturn playtimePending(status)", "Rewards : mêmes règles que les pastilles DailyTab et PlaytimeTab")
has(REW, "return name == \"Gift\" and current.gift.page ~= nil and giftWaiting()", "Rewards : Gift, même règle que la pastille de GiftTab")
has(REW, "Motion.AlertClicks(element :: GuiObject, function()\n\t\t\thandler()\n\t\tend)", "Rewards : TabAlert d'un onglet cadre clique comme l'onglet")
local UPG = "client/Controllers/UpgradesListController.luau"
has(UPG, "\t\ttab = Motion.AlertTab(tab, TABS, tabHasBuy)\n\t\topen()", "Upgrades : le bouton du HUD ouvre sur l'onglet qui a un achat possible (règle de TabAlert)")
local IDX = "client/Controllers/IndexController.luau"
has(IDX, "local target = tonumber(Motion.AlertTab(\"\", ranks, function(name: string): boolean", "Index : la première zone à réclamer")
has(IDX, "return def ~= nil and isClaimable(def.zone)", "Index : zone à réclamer = règle de la pastille (isClaimable)")
has(IDX, "\t\tif targetZone then\n\t\t\tf2rCategory = NORMAL\n\t\tend\n\t\topenF2R(validated)", "Index validé : WORLD avant l'ouverture")
has(IDX, "if targetZone and current then\n\t\t\tscrollF2RTo(current, targetZone)", "Index validé : la liste défile jusqu'à la zone")
has(IDX, "if section.zone == zone then\n\t\t\t\tlocal y = section.frame.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y", "Index validé : défilement jusqu'à la section de la zone")
has(IDX, "\t\tif target then\n\t\t\tv4Tab = target\n\t\t\tv4Page = 1\n\t\tend\n\t\topenV4(gui)", "Index v4 : onglet de la zone")
has(IDX, "\t\tif targetZone then\n\t\t\tcategory = NORMAL\n\t\tend\n\t\topen()", "Index v3 : catégorie NORMAL")
has("client/Controllers/HotbarController.luau", "Motion.AlertClicks(frame, function()\n\t\tif not suppressed() then\n\t\t\tuse(view.slot)\n\t\tend\n\tend)", "barre d'objets : SlotAlert clique comme la case")

print(`{checks} vérification(s), {fails} échec(s)`)
