-- Banc l880 : SOURCES et VERBOSE posés par run.sh. Faux Roblox minimal : nœuds, TweenService qui note, horloge de tâches.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

local GUI = { Frame = true, TextLabel = true, ImageLabel = true, TextButton = true }
local Inst = {}
Inst.__index = function(t, k)
	local m = rawget(Inst, k)
	if m ~= nil then
		return m
	end
	if k == "Parent" then
		return rawget(t, "_parent")
	end
	for _, kid in rawget(t, "kids") do
		if kid.Name == k then
			return kid
		end
	end
	return nil
end
Inst.__newindex = function(t, k, v)
	if k == "Parent" then
		local old = rawget(t, "_parent")
		if old then
			table.remove(old.kids, table.find(old.kids, t))
		end
		rawset(t, "_parent", v)
		if v then
			table.insert(v.kids, t)
		end
	else
		rawset(t, k, v)
	end
end
local function new(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, kids = {}, Visible = true, Text = "", Image = "" }, Inst)
	if parent then
		n.Parent = parent
	end
	return n
end
function Inst:IsA(c)
	return self.ClassName == c or (c == "GuiObject" and GUI[self.ClassName] == true)
end
function Inst:FindFirstChild(name, recursive)
	for _, k in self.kids do
		if k.Name == name then
			return k
		end
	end
	if recursive then
		for _, k in self.kids do
			local f = k:FindFirstChild(name, true)
			if f then
				return f
			end
		end
	end
	return nil
end
function Inst:WaitForChild(name)
	return assert(self:FindFirstChild(name), name)
end
function Inst:FindFirstChildOfClass(c)
	for _, k in self.kids do
		if k.ClassName == c then
			return k
		end
	end
	return nil
end
function Inst:GetChildren()
	return table.clone(self.kids)
end
function Inst:GetDescendants()
	local out = {}
	for _, k in self.kids do
		table.insert(out, k)
		for _, d in k:GetDescendants() do
			table.insert(out, d)
		end
	end
	return out
end
function Inst:Clone()
	local c = new(self.ClassName, self.Name)
	for k, v in self do
		if k ~= "kids" and k ~= "_parent" and k ~= "Name" and k ~= "ClassName" then
			c[k] = v
		end
	end
	for _, kid in self.kids do
		kid:Clone().Parent = c
	end
	return c
end
function Inst:Destroy()
	self.Parent = nil
	self.destroyed = true
end
function Inst:GetAttribute(k)
	return (rawget(self, "attrs") or {})[k]
end

-- Horloge de tâches.
local NOW = 0
local queue = {}
local TASK = {
	delay = function(s, fn)
		table.insert(queue, { at = NOW + s, fn = fn })
	end,
	spawn = function(fn)
		fn()
	end,
}
local function advance(s)
	local target = NOW + s
	while true do
		local best
		for i, e in queue do
			if e.at <= target and (best == nil or e.at < queue[best].at) then
				best = i
			end
		end
		if not best then
			break
		end
		local e = table.remove(queue, best)
		NOW = e.at
		e.fn()
	end
	NOW = target
end

local TWEENS = {}
local FakeTween = { Create = function(_, obj, _info, goals)
	table.insert(TWEENS, { obj = obj, goals = goals })
	return { Play = function() end, Cancel = function() end, Completed = { Connect = function() end } }
end }

-- Arbre : ReplicatedStorage/Shared/Config/{Features, ProductIds, AdminAnnounce, DeepFreeze}, Contract/Find.
local RS = new("Folder", "ReplicatedStorage")
local Shared = new("Folder", "Shared", RS)
local Config = new("Folder", "Config", Shared)
local mods = {}
for _, name in { "Features", "ProductIds", "AdminAnnounce", "DeepFreeze", "AdminAbuse" } do
	mods[name] = new("ModuleScript", name, Config)
end
local Contract = new("Folder", "Contract", Shared)
local findMod = new("ModuleScript", "Find", Contract)
local FEATURES: { [string]: any } = {}
local PRODUCT_IDS = { IsDev = true }
local cache = {}
local function req(m)
	if m == mods.Features then
		return FEATURES
	elseif m == mods.ProductIds then
		return PRODUCT_IDS
	end
	if cache[m] then
		return cache[m]
	end
	local path = if m == findMod then "src/shared/Contract/Find.luau" else "src/shared/Config/" .. m.Name .. ".luau"
	local fn = assert(loadstring(assert(SOURCES[path], path), "=" .. m.Name))
	setfenv(fn, setmetatable({ script = m, require = req, game = { GetService = function() return {} end } }, { __index = _G }))
	cache[m] = fn()
	return cache[m]
end

local Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function(_, k) return k end }) end })
local Me = new("Player", "Me")
local playerGui = new("PlayerGui", "PlayerGui", Me)
Me.UserId = 1
local services = {
	Players = { LocalPlayer = Me, GetUserThumbnailAsync = function() return "rbxthumb://head" end },
	ReplicatedStorage = RS,
	TweenService = FakeTween,
}
local game = { GetService = function(_, n) return assert(services[n], n) end }

-- UI_AnnounceChat de Clément (v2338) : Root > Line (caché) > AvatarRing > Avatar + UIStroke, TextCol > AuthorLabel, MessageLabel.
local chatGui = new("ScreenGui", "UI_AnnounceChat", playerGui)
chatGui.DisplayOrder = 0
local root = new("Frame", "Root", chatGui)
local line = new("Frame", "Line", root)
line.Visible = false
local ring = new("Frame", "AvatarRing", line)
new("ImageLabel", "Avatar", ring)
new("UIStroke", "Stroke", ring)
local col = new("Frame", "TextCol", line)
new("TextLabel", "AuthorLabel", col)
new("TextLabel", "MessageLabel", col)
new("UIStroke", "TextStroke", col:FindFirstChild("MessageLabel"))
local function lines()
	local out = {}
	for _, k in root.kids do
		if k ~= line and not k.destroyed then
			table.insert(out, k)
		end
	end
	return out
end

local fn = assert(loadstring(SOURCES["src/client/Controllers/AdminAnnouncementController.luau"], "=AdminAnnouncementController"))
setfenv(fn, setmetatable({ game = game, require = req, script = new("ModuleScript", "AAC"), Enum = Enum, task = TASK, TweenInfo = { new = function() return {} end } }, { __index = _G }))
local AAC = fn()

local function hasTween(class, prop)
	for _, t in TWEENS do
		if t.obj.ClassName == class and t.goals[prop] == 1 then
			return true
		end
	end
	return false
end

-- Allumé (AdminPanelV5Dev pour le chat, AdminL880Dev pour le fondu).
FEATURES.AdminPanelV5Dev = true
FEATURES.AdminL880Dev = true
for i = 1, 7 do
	AAC.Show("Message " .. i, 8, 100 + i, "Admin" .. i)
end
advance(0)
local shown = lines()
check("A1 sept annonces : cinq lignes au plus", #shown == 5, #shown)
local texts = {}
for _, l in shown do
	table.insert(texts, l:FindFirstChild("MessageLabel", true).Text)
end
check("A2 les cinq dernières, dans l'ordre", table.concat(texts, "|") == "Message 3|Message 4|Message 5|Message 6|Message 7", table.concat(texts, "|"))
check("A3 écran allumé", chatGui.Enabled == true)
check("A4 modèle Line toujours caché", line.Visible == false)
TWEENS = {}
advance(7.1)
check("A5 allumé : le cercle AvatarRing s'efface (BackgroundTransparency 1)", hasTween("Frame", "BackgroundTransparency"))
check("A6 allumé : les UIStroke s'effacent (Transparency 1)", hasTween("UIStroke", "Transparency"))
check("A7 allumé : les textes s'effacent aussi", hasTween("TextLabel", "TextTransparency"))
check("A8 allumé : l'image de l'avatar s'efface", hasTween("ImageLabel", "ImageTransparency"))
advance(1)
check("A9 après 7 s et le fondu : plus de ligne, écran éteint", #lines() == 0 and chatGui.Enabled == false)

-- Coupé : comme avant (textes et image seulement).
FEATURES.AdminL880Dev = false
AAC.Show("Coupé", 8, 5, "Z")
TWEENS = {}
advance(7.1)
check("C1 coupé : AvatarRing et UIStroke ne sont pas touchés", not hasTween("Frame", "BackgroundTransparency") and not hasTween("UIStroke", "Transparency"))
check("C2 coupé : textes et image s'effacent comme avant", hasTween("TextLabel", "TextTransparency") and hasTween("ImageLabel", "ImageTransparency"))
advance(1)
-- PROD : seulement la variante Dev allumée = éteint ; AdminL880 = true = allumé.
FEATURES.AdminL880Dev = true
PRODUCT_IDS.IsDev = false
FEATURES.AdminPanelV5 = true
AAC.Show("Prod", 8, 5, "Z")
TWEENS = {}
advance(7.1)
check("C3 jeu PROD, variante Dev seule : éteint", not hasTween("UIStroke", "Transparency"))
advance(1)
FEATURES.AdminL880 = true
AAC.Show("Prod2", 8, 5, "Z")
TWEENS = {}
advance(7.1)
check("C4 jeu PROD, AdminL880 = true : allumé", hasTween("UIStroke", "Transparency"))
advance(1)
PRODUCT_IDS.IsDev = true
FEATURES.AdminL880 = nil
FEATURES.AdminPanelV5 = nil

------------------------------------------------------------------------------
-- 2. Décor CLOVERFALL pour un admin abuse Luck (EventThemeController.BoostTheme, Config/AdminAbuse.BoostThemes)
------------------------------------------------------------------------------
local cfg = req(mods.AdminAbuse)
check("B1 Config : Luck ×2 ou plus porte CLOVERFALL", type(cfg.BoostThemes) == "table" and cfg.BoostThemes.Luck ~= nil and cfg.BoostThemes.Luck.Theme == "Cloverfall" and cfg.BoostThemes.Luck.MinFactor == 2)
check("B2 Config : le thème existe", cfg.ThemeById.Cloverfall ~= nil)
local ws = new("Folder", "Workspace")
ws.attrs = {}
function ws:GetAttribute(k)
	return self.attrs[k]
end
local function launch(id, factor)
	local list = ws.attrs[cfg.ListAttribute]
	ws.attrs[cfg.ListAttribute] = if list then list .. "," .. id else id
	ws.attrs[cfg.FactorPrefix .. id] = factor
	ws.attrs[cfg.EndsAtPrefix .. id] = 1000
end
local etcCfgFolder = new("Folder", "Config")
local etcShared = new("Folder", "Shared")
etcCfgFolder.Parent = etcShared
local etcMod = new("ModuleScript", "AdminAbuse", etcCfgFolder)
local etcRS = new("Folder", "RS")
etcShared.Parent = etcRS
local etcEnv = setmetatable({
	game = { GetService = function(_, n) return ({ ReplicatedStorage = etcRS, Lighting = {}, Players = {}, RunService = {}, Workspace = {} })[n] end },
	script = { Parent = { FindFirstChild = function() return nil end } },
	require = function(m) return if m == etcMod then cfg else error("module inconnu") end,
	warn = function() end,
}, { __index = _G })
local efn = assert(loadstring(SOURCES["src/client/Controllers/EventThemeController.luau"], "=EventThemeController"))
setfenv(efn, etcEnv)
local ETC = efn()
check("B3 BoostTheme existe", type(ETC.BoostTheme) == "function")
if type(ETC.BoostTheme) == "function" then
	local function theme()
		return ETC.BoostTheme(cfg.ReadActive(ws, 10), cfg.BoostThemes)
	end
	check("B4 aucun boost : pas de thème", theme() == nil)
	launch("Cash", 5)
	check("B5 Cash ×5 : pas de thème", theme() == nil)
	launch("Luck", 1.5)
	check("B6 Luck ×1,5 : pas de thème", theme() == nil)
	ws.attrs[cfg.FactorPrefix .. "Luck"] = 2
	check("B7 Luck ×2 : CLOVERFALL", theme() == "Cloverfall")
	ws.attrs[cfg.FactorPrefix .. "Luck"] = 3
	check("B8 Luck ×3 : CLOVERFALL", theme() == "Cloverfall")
	ws.attrs[cfg.EndsAtPrefix .. "Luck"] = 5
	check("B9 Luck fini : pas de thème", theme() == nil)
	check("B10 sans table : pas de thème", ETC.BoostTheme(cfg.ReadActive(ws, 1), nil) == nil and ETC.BoostTheme(nil, cfg.BoostThemes) == nil)
	check("B11 un thème d'admin abuse passe devant (Wanted)", ETC.Wanted("Other", nil, nil, 0, {}) == "Other")
end

print(`banc l880 : {checks} vérification(s), {fails} échec(s)`)
