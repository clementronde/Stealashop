--!nocheck
-- Banc ui1412 (14/12) : L-853 (Features.BarsHpStyle / BarsHpStyleDev, barres du code au style « barre de PV ») et L-900
-- (Features.UiMatchMockups / UiMatchMockupsDev, audit du DEV : ce que le code écrivait par-dessus les écrans de Clément).
-- Vrais modules de src (Config, LiveFeatures, Format, Controllers/UI/BarStyle, UiMatch, PanelFocus) dans un faux arbre
-- d'instances écrit ici. SOURCES est posé par run.sh. Chaque monde (PROD, DEV, TEST, DEV avec …Dev coupé, PROD avec X
-- allumé) vérifie la passe allumée ou coupée ; le câblage des contrôleurs (lecture de l'interrupteur au bon endroit) est
-- vérifié dans leur texte. Attentes en littéraux (couleurs de la recette de Clément, tools/clement/ui022_barres_style_pv.luau).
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

---------------------------------------------------------------- valeurs Roblox (assez pour la recette)
local function loose(kind)
	return setmetatable({ kind = kind }, { __index = function() return function() return { kind = kind } end end })
end
Vector3, Vector2, UDim, NumberRange, TweenInfo, CFrame, Rect, Font = loose("Vector3"), loose("Vector2"), loose("UDim"),
	loose("NumberRange"), loose("TweenInfo"), loose("CFrame"), loose("Rect"), loose("Font")
Color3 = setmetatable({
	fromHex = function(hex) return { kind = "Color3", hex = string.upper(hex) } end,
	fromRGB = function(r, g, b) return { kind = "Color3", rgb = { r, g, b } } end,
	new = function(r, g, b) return { kind = "Color3", rgb = { (r or 0) * 255, (g or 0) * 255, (b or 0) * 255 } } end,
}, { __index = function() return function() return { kind = "Color3" } end end })
UDim2 = setmetatable({
	fromScale = function(x, y) return { kind = "UDim2", sx = x, sy = y } end,
	new = function(sx, ox, sy, oy) return { kind = "UDim2", sx = sx, ox = ox, sy = sy, oy = oy } end,
	fromOffset = function(x, y) return { kind = "UDim2", ox = x, oy = y } end,
}, { __index = function() return function() return { kind = "UDim2" } end end })
ColorSequenceKeypoint = { new = function(t, c) return { t = t, c = c } end }
NumberSequenceKeypoint = { new = function(t, v) return { t = t, v = v } end }
ColorSequence = { new = function(a) return { kind = "ColorSequence", keys = if type(a) == "table" and a[1] ~= nil then a else { { t = 0, c = a } } } end }
NumberSequence = { new = function(a) return { kind = "NumberSequence", keys = if type(a) == "table" then a else { { t = 0, v = a } } } end }
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })

---------------------------------------------------------------- faux arbre d'instances
local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true }
local BUTTON = { TextButton = true, ImageButton = true }
local proto = {}
local function new(class, props, parent)
	local self = { ClassName = class, Name = class, __kids = {}, __attrs = {} }
	if GUI[class] then
		self.Visible = true
	end
	if class == "ScreenGui" then
		self.Enabled = true
	end
	setmetatable(self, { __index = proto })
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self:SetParent(parent)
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
-- `Parent` se lit et s'écrit comme dans Roblox.
local mt = { __index = function(self, k)
	if k == "Parent" then
		return rawget(self, "__parent")
	end
	if proto[k] ~= nil then
		return proto[k]
	end
	for _, kid in rawget(self, "__kids") do -- script.Parent.Config.ProductIds, comme dans Roblox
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
local rawNew = new
new = function(class, props, parent)
	local self = rawNew(class, nil, nil)
	setmetatable(self, mt)
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self.Parent = parent
	end
	return self
end
function proto:IsA(class)
	return self.ClassName == class or class == "Instance" or (class == "GuiObject" and GUI[self.ClassName] == true)
		or (class == "GuiButton" and BUTTON[self.ClassName] == true) or (class == "LayerCollector" and self.ClassName == "ScreenGui")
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
function proto:FindFirstChildWhichIsA(class, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k:IsA(class) then
			return k
		end
	end
	return nil
end
function proto:GetAttribute(name) return self.__attrs[name] end
function proto:SetAttribute(name, value) self.__attrs[name] = value end
function proto:Destroy() self.Parent = nil end
function proto:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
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
	local workspace = new("Folder", { Name = "Workspace" })
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0, CreatorId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		if name == "RunService" then return runService end
		if name == "Workspace" then return workspace end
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
	return {
		Features = req(shared.Config.Features),
		BarStyle = req(ui.BarStyle),
		UiMatch = req(ui.UiMatch),
		PanelFocus = req(ui.PanelFocus),
	}
end

---------------------------------------------------------------- fichier
do
	local F = world(PROD_GAME).Features
	check(F.BarsHpStyle == true and F.BarsHpStyleDev == true, "fichier : BarsHpStyle = true (alignement du 17/12 tard ; avant : false), BarsHpStyleDev = true")
	check(F.UiMatchMockups == true and F.UiMatchMockupsDev == true, "fichier : UiMatchMockups = true (alignement du 17/12 tard ; avant : false), UiMatchMockupsDev = true")
end

---------------------------------------------------------------- passes allumées et coupées
local function sub(name, from, to)
	return { "\n\t" .. name .. " = " .. from .. ",", "\n\t" .. name .. " = " .. to .. "," }
end
local MONDES = {
	-- Alignement du 17/12 tard (copie d'avant : .avant-alignement) : BarsHpStyle et UiMatchMockups = true dans le dépôt ; la PROD du
	-- fichier est allumée, les mondes coupés remettent eux-mêmes les interrupteurs à false, et …Dev seul n'allume que le jeu DEV.
	{ tag = "PROD (fichier)", game = PROD_GAME, subs = nil, on = true },
	{ tag = "PROD, X coupés (…Dev seuls)", game = PROD_GAME, subs = { sub("BarsHpStyle", "true", "false"), sub("UiMatchMockups", "true", "false") }, on = false },
	{ tag = "DEV, X coupés (…Dev seuls)", game = DEV_GAME, subs = { sub("BarsHpStyle", "true", "false"), sub("UiMatchMockups", "true", "false") }, on = true },
	{ tag = "DEV (fichier)", game = DEV_GAME, subs = nil, on = true },
	{ tag = "TEST (fichier)", game = TEST_GAME, subs = nil, on = true },
	{ tag = "DEV, X et …Dev coupés", game = DEV_GAME, subs = { sub("BarsHpStyle", "true", "false"), sub("UiMatchMockups", "true", "false"), sub("BarsHpStyleDev", "true", "false"), sub("UiMatchMockupsDev", "true", "false") }, on = false },
	{ tag = "PROD, X allumés seuls (…Dev coupés)", game = PROD_GAME, subs = { sub("BarsHpStyleDev", "true", "false"), sub("UiMatchMockupsDev", "true", "false") }, on = true },
}

local GREY = Color3.fromRGB(50, 50, 50) -- valeurs du repli du tuto (TutorialV4Controller), avant le style
local GOLD = Color3.fromRGB(255, 197, 46)

for _, M in MONDES do
	local W = world(M.game, M.subs)
	local tag = M.tag .. (if M.on then ", allumé" else ", coupé")

	-- L-853 : une barre du code (piste grise à coins, remplissage or à coins), comme le repli du tuto.
	local track = new("Frame", { Name = "ProgressBar", BackgroundColor3 = GREY, BackgroundTransparency = 0, BorderSizePixel = 0 })
	new("UICorner", {}, track)
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 1 }, track)
	new("UICorner", {}, fill)
	local applied = W.BarStyle.Apply(track, fill)
	check(applied == M.on, `{tag} : BarStyle.Apply rend {tostring(M.on)} (vu {tostring(applied)})`)
	check(W.BarStyle.On() == M.on, `{tag} : BarStyle.On() = {tostring(M.on)}`)
	local stroke = track:FindFirstChildOfClass("UIStroke")
	local gradient = fill:FindFirstChildOfClass("UIGradient")
	local gloss = fill:FindFirstChild("FillGloss")
	if M.on then
		check(track.BackgroundColor3.hex == "#10152E", `{tag} : piste bleu nuit #10152E`)
		check(track.BackgroundTransparency == 0.06, `{tag} : piste transparente à 0,06`)
		check(track:FindFirstChildOfClass("UICorner") == nil and fill:FindFirstChildOfClass("UICorner") == nil, `{tag} : coins droits (aucun UICorner)`)
		check(stroke ~= nil and stroke.Color.hex == "#05070F" and stroke.Thickness == 1.5, `{tag} : bord #05070F de 1,5 px`)
		check(stroke ~= nil and stroke.LineJoinMode == "LineJoinMode.Miter" and stroke.ApplyStrokeMode == "ApplyStrokeMode.Border", `{tag} : bord en jointure Miter, sur le cadre`)
		check(fill.BackgroundColor3.rgb ~= nil and fill.BackgroundColor3.rgb[1] == 255 and fill.BackgroundColor3.rgb[3] == 255, `{tag} : remplissage blanc sous le dégradé`)
		local keys = gradient and gradient.Color.keys
		check(gradient ~= nil and gradient.Rotation == 90 and keys ~= nil and #keys == 6, `{tag} : dégradé vertical à 6 points`)
		check(keys ~= nil and keys[1].c.hex == "#C6FF4F" and keys[4].t == 0.41 and keys[4].c.hex == "#7DE81A" and keys[6].c.hex == "#55C410",
			`{tag} : lime #C6FF4F en haut, cassure #7DE81A à 0,41, #55C410 en bas`)
		check(gloss ~= nil and gloss.Size.sy == 0.16 and gloss.BackgroundColor3.hex == "#F3FFD0", `{tag} : reflet FillGloss de 16 %, #F3FFD0`)
		local gg = gloss and gloss:FindFirstChildOfClass("UIGradient")
		check(gg ~= nil and gg.Transparency.keys[1].v == 0.66 and gg.Transparency.keys[4].v == 1, `{tag} : reflet de 34 % à 0 % d'opacité`)
		-- Rejouable : un 2e passage ne double rien.
		W.BarStyle.Apply(track, fill)
		local n = 0
		for _, k in fill:GetChildren() do
			if k.Name == "FillGloss" then n += 1 end
		end
		check(n == 1 and #track:GetChildren() == 2, `{tag} : 2e passage, un seul reflet et un seul bord`)
	else
		check(track.BackgroundColor3 == GREY and fill.BackgroundColor3 == GOLD, `{tag} : piste grise et remplissage or, comme avant`)
		check(track:FindFirstChildOfClass("UICorner") ~= nil and fill:FindFirstChildOfClass("UICorner") ~= nil, `{tag} : coins gardés`)
		check(stroke == nil and gradient == nil and gloss == nil, `{tag} : ni bord, ni dégradé, ni reflet`)
	end

	-- L-900 : interrupteur, et UI_Upgrades fenêtre (point 7).
	local U, P = W.UiMatch, W.PanelFocus
	check(U.On() == M.on, `{tag} : UiMatch.On() = {tostring(M.on)}`)
	local playerGui = new("Folder", { Name = "PlayerGui" })
	local upgrades = new("ScreenGui", { Name = "UI_Upgrades", Enabled = false }, playerGui)
	local upgradesFallback = new("ScreenGui", { Name = "UI_UpgradesFallback", Enabled = false }, playerGui)
	local shop = new("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, playerGui)
	local hud = new("ScreenGui", { Name = "UI_HUD" }, playerGui)
	local offline = new("ScreenGui", { Name = "UI_Offline" }, playerGui)
	check(P.IsPanel(upgrades) == M.on, `{tag} : UI_Upgrades est une fenêtre : {tostring(M.on)}`)
	check(P.IsPanel(upgradesFallback) == M.on, `{tag} : UI_UpgradesFallback est une fenêtre : {tostring(M.on)}`)
	check(P.IsPanel(shop) == true and P.IsPanel(offline) == true, `{tag} : UI_RobuxShop_v2 et UI_Offline restent des fenêtres`)
	check(P.IsPanel(hud) == false, `{tag} : UI_HUD n'est pas une fenêtre`)
	-- Point 2 : UI_Offline attend tant qu'une autre fenêtre est allumée (règle de PanelFocus.IsPanel).
	check(U.OtherPanelOpen(offline, P.IsPanel) == false, `{tag} : aucune autre fenêtre allumée : UI_Offline peut s'ouvrir`)
	shop.Enabled = true
	check(U.OtherPanelOpen(offline, P.IsPanel) == true, `{tag} : boutique Robux allumée : UI_Offline attend`)
	shop.Enabled = false
	upgrades.Enabled = true
	check(U.OtherPanelOpen(offline, P.IsPanel) == M.on, `{tag} : UI_Upgrades allumé : UI_Offline attend = {tostring(M.on)}`)
	check(U.OtherPanelOpen(upgrades, P.IsPanel) == true, `{tag} : vu de UI_Upgrades, UI_Offline allumé compte`)
end

---------------------------------------------------------------- règles pures de UiMatch (points 1 et 3)
do
	local U = world(DEV_GAME).UiMatch
	check(#U.ExtraGrids == 2 and U.ExtraGrids[1] == "GridLarge" and U.ExtraGrids[2] == "GridWide", "grilles en plus : GridLarge, GridWide")
	-- Point 1 : une section Cash de la boutique v8 (cartes d'exemple de Clément, icônes par IconAsset).
	local large = new("Frame", { Name = "GridLarge" })
	new("Frame", { Name = "Template", Visible = false }, large)
	for i, asset in { "UI_Icon_Cash60", "UI_Icon_Cash180" } do
		local card = new("Frame", { Name = "Preview_" .. i }, large)
		local icon = new("ImageLabel", { Name = "Icon" }, new("Frame", { Name = "Clip" }, card))
		icon:SetAttribute("IconAsset", asset)
	end
	local wide = new("Frame", { Name = "GridWide" })
	local wideCard = new("Frame", { Name = "Preview_1" }, wide)
	new("ImageLabel", { Name = "Icon" }, wideCard):SetAttribute("IconAsset", "UI_Icon_Cash720")
	new("ImageLabel", { Name = "Icon" }, new("Frame", { Name = "Template" }, wide)):SetAttribute("IconAsset", "UI_Icon_Template")
	local li, wi = U.GridIcons(large), U.GridIcons(wide)
	check(li.UI_Icon_Cash60 == true and li.UI_Icon_Cash180 == true and li.UI_Icon_Cash720 == nil, "GridLarge : icônes Cash60 et Cash180")
	check(wi.UI_Icon_Cash720 == true and wi.UI_Icon_Template == nil, "GridWide : icône Cash720, pas celle du Template")
	local grids = { li, wi }
	check(U.GridIndex("UI_Icon_Cash180", grids) == 1, "offre Cash180 : GridLarge (1)")
	check(U.GridIndex("UI_Icon_Cash720", grids) == 2, "offre Cash720 : GridWide (2)")
	check(U.GridIndex("UI_Icon_DoubleCash", grids) == 0, "offre sans carte d'exemple : Grid (0)")
	check(U.GridIndex(nil, grids) == 0, "offre sans icône : Grid (0)")
	-- Point 3 : bouton grisé (DisabledShade ou DisabledVeil visible), ombre du texte.
	local claim = new("TextButton", { Name = "ClaimButton" })
	local shade = new("Frame", { Name = "DisabledShade", Visible = true }, claim)
	local labelShadow = new("TextLabel", { Name = "LabelShadow" }, claim)
	local label = new("TextLabel", { Name = "Label" }, claim)
	check(U.GleamOff(claim) == true, "CLAIM grisé (DisabledShade visible) : aucun reflet")
	shade.Visible = false
	check(U.GleamOff(claim) == false, "CLAIM actif (DisabledShade caché) : reflet")
	local buy = new("TextButton", { Name = "BuyButton" })
	new("Frame", { Name = "DisabledVeil", Visible = true }, new("Frame", { Name = "Content" }, buy))
	check(U.GleamOff(buy) == true, "BuyButton sous DisabledVeil (MAX) : aucun reflet")
	check(U.NoGleamPart(labelShadow) == true and U.NoGleamPart(label) == false, "LabelShadow sans reflet, Label avec")
	local f2rShadow = new("TextLabel", { Name = "F2R_Shadow_BalanceLabel" })
	check(U.NoGleamPart(f2rShadow) == true, "F2R_Shadow_BalanceLabel (ombre d'un écran F2R) sans reflet")
end

---------------------------------------------------------------- câblage des contrôleurs (lecture de l'interrupteur)
local function has(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) ~= nil, `câblage : {what} ({path})`)
end
has("client/Controllers/TutorialV4Controller.luau", "styleBar(frame, fill) -- L-853", "barres ProgressBar et GoalBar du repli stylées")
has("client/Controllers/TutorialV4Controller.luau", "styleBar(nil, fill) -- L-853", "remplissage HoldRing.Fill du repli stylé")
has("client/Controllers/RobuxShopController.luau", "if uiMatch ~= nil and grid ~= nil and uiMatch.On() then", "point 1 : grilles en plus lues seulement allumé")
has("client/Controllers/RobuxShopController.luau", "removePreviews(other)", "point 1 : Preview_* de GridLarge et GridWide retirées")
has("client/Controllers/RobuxShopController.luau", "if section.fit and extras == nil then", "point 1 : hauteurs de Clément gardées avec les grilles en plus")
has("client/Controllers/OfflineController.luau", "if match == nil or focus == nil or not match.On() then", "point 2 : coupé, seul le groupe compte")
has("client/Controllers/OfflineController.luau", "if panelBusy(gui) then", "point 2 : une autre fenêtre allumée fait attendre UI_Offline")
has("client/Controllers/UI/FramewispFx.luau", "or (matchOn() and uiMatch.GleamOff(root)) then", "point 3 : reflet FW_GleamShine coupé sur bouton grisé")
has("client/Controllers/UI/FramewispFx.luau", "or (matchOn() and uiMatch.GleamOff(entry.button)) then", "point 3 : reflet du bouton entier coupé sur bouton grisé")
has("client/Controllers/UI/FramewispFx.luau", "and not (matchOn() and uiMatch.NoGleamPart(node)) then", "point 3 : LabelShadow hors des pièces du reflet")
has("client/Controllers/RewardsController.luau", "if matchOn() and timer ~= nil and timer:IsA(\"GuiObject\") then", "point 4 : Timer visible selon la case prête")
has("client/Controllers/RewardsController.luau", "setVisible(timer :: GuiObject, ready)", "point 4 : Timer visible = case prête")
has("client/Controllers/RewardsController.luau", "if not matchOn() or not giftOn() or gift.page == nil then", "point 5 : préchargement seulement allumé")
has("client/Controllers/RewardsController.luau", "preloadGift(gui, current.gift)", "point 5 : préchargé à la liaison de UI_Rewards")
has("client/Controllers/UpgradesListController.luau", "local box = if matchOn() then Find.path(current.gui, \"BalanceBox\") else nil", "point 6 : solde écrit seulement allumé")
has("client/Controllers/UpgradesListController.luau", "paintBalance(current) -- L-900 point 6", "point 6 : solde écrit à l'ouverture")
has("client/Controllers/UI/PanelFocus.luau", "or (uiMatch ~= nil and uiMatch.IsPanel(gui.Name) == true)", "point 7 : UI_Upgrades fenêtre de PanelFocus")

print(`{checks} vérification(s), {fails} échec(s)`)
