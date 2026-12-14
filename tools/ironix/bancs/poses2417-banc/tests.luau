-- Banc poses2417 : SOURCES et VERBOSE posés par run.sh. Faux Roblox minimal (comme l880).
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


local RS = new("Folder", "ReplicatedStorage")
local Shared = new("Folder", "Shared", RS)
local Config = new("Folder", "Config", Shared)
local mods = {}
for _, name in { "Features", "ProductIds", "AdminAnnounce", "DeepFreeze" } do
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
local camera = { ViewportSize = { X = 667, Y = 317 } }
local workspace = { CurrentCamera = camera }

-- UI_AnnounceChat v2417 : Root > FitScale (UIScale), Line (caché) > Content > AvatarRing, TextCol ; Band.
local chatGui = new("ScreenGui", "UI_AnnounceChat", playerGui)
chatGui.DisplayOrder = 0
local root = new("Frame", "Root", chatGui)
local fitScale = new("UIScale", "FitScale", root)
fitScale.Scale = 1
local line = new("Frame", "Line", root)
line.Visible = false
local content = new("Frame", "Content", line)
local ring = new("Frame", "AvatarRing", content)
new("ImageLabel", "Avatar", ring)
new("UIStroke", "Stroke", ring)
local col = new("Frame", "TextCol", content)
new("TextLabel", "AuthorLabel", col)
new("TextLabel", "MessageLabel", col)
local band = new("Frame", "Band", line)
band.BackgroundTransparency = 0.3
local function lines()
	local out = {}
	for _, k in root.kids do
		if k.ClassName == "Frame" and k ~= line and not k.destroyed then
			table.insert(out, k)
		end
	end
	return out
end

local fn = assert(loadstring(SOURCES["src/client/Controllers/AdminAnnouncementController.luau"], "=AdminAnnouncementController"))
setfenv(fn, setmetatable({ game = game, workspace = workspace, require = req, script = new("ModuleScript", "AAC"), Enum = Enum, task = TASK, TweenInfo = { new = function() return {} end } }, { __index = _G }))
local AAC = fn()
local function near(a, b)
	return math.abs(a - b) < 1e-9
end
local function bandFades()
	for _, t in TWEENS do
		if t.obj.Name == "Band" and t.goals.BackgroundTransparency == 1 then
			return true
		end
	end
	return false
end

-- Valeurs écrites en dur : bornes 0,8 et 2,8 ; 667 × 317 = 1.
check("F1 667 × 317 : ×1", near(AAC.FitScaleFor(667, 317), 1))
check("F2 1920 × 1022 : min(2,879, 3,224) = 2,8 borné", near(AAC.FitScaleFor(1920, 1022), 2.8))
check("F3 1400 × 700 : min(2,0990, 2,2082) = 2,0990", near(AAC.FitScaleFor(1400, 700), 1400 / 667))
check("F4 téléphone étroit 320 × 568 : 0,48 borné à 0,8", near(AAC.FitScaleFor(320, 568), 0.8))
check("F5 hauteur qui limite (900 × 300) : 300 / 317", near(AAC.FitScaleFor(900, 300), 300 / 317))
check("F6 écran nul : ×1", AAC.FitScaleFor(0, 0) == 1)

FEATURES.AdminPanelV5Dev = true
-- Allumé (DEV)
FEATURES.AdminAnnounceBigDev = true
camera.ViewportSize = { X = 1920, Y = 1022 }
AAC.Show("A", 8, 1, "Un")
check("G1 allumé : FitScale écrit à 1920 × 1022 (2,8)", near(fitScale.Scale, 2.8), fitScale.Scale)
camera.ViewportSize = { X = 320, Y = 568 }
AAC.Show("B", 8, 2, "Deux")
check("G2 allumé, téléphone étroit : 0,8", near(fitScale.Scale, 0.8), fitScale.Scale)
camera.ViewportSize = { X = 667, Y = 317 }
AAC.Show("C", 8, 3, "Trois")
check("G3 allumé, 667 × 317 : 1", near(fitScale.Scale, 1))
AAC.Show("D", 8, 4, "Quatre")
AAC.Show("E", 8, 5, "Cinq")
advance(0)
local texts = {}
for _, l in lines() do
	table.insert(texts, l:FindFirstChild("MessageLabel", true).Text)
end
check("G4 allumé : trois lignes au plus, les plus récentes", table.concat(texts, "|") == "C|D|E", table.concat(texts, "|"))
check("G5 modèle Line caché et FitScale seul UIScale", line.Visible == false)

-- Voile Band : effacé avec la ligne allumé, sans AdminL880
TWEENS = {}
advance(7.1)
check("G6 allumé sans L-880 : Band s'efface (BackgroundTransparency 1)", bandFades())
advance(1)

-- Sans FitScale : rien (pas d'erreur)
fitScale.Parent = nil
camera.ViewportSize = { X = 1920, Y = 1022 }
local okShow = pcall(AAC.Show, "F", 8, 6, "Six")
check("G7 sans FitScale : annonce montrée, sans erreur", okShow and #lines() == 1)
advance(9)
fitScale.Parent = root
fitScale.Scale = 1

-- Coupé : comme avant (5 lignes, FitScale intact, Band non touché sans L-880)
FEATURES.AdminAnnounceBigDev = false
camera.ViewportSize = { X = 1920, Y = 1022 }
for i = 1, 7 do
	AAC.Show("M" .. i, 8, 10 + i, "N" .. i)
end
advance(0)
check("C1 coupé : cinq lignes au plus", #lines() == 5, #lines())
check("C2 coupé : FitScale non touché (1)", fitScale.Scale == 1)
TWEENS = {}
advance(7.1)
check("C3 coupé : Band non touché", not bandFades())
advance(1)

-- PROD : variante Dev seule = coupé ; AdminAnnounceBig = true = allumé
PRODUCT_IDS.IsDev = false
FEATURES.AdminPanelV5 = true
FEATURES.AdminAnnounceBigDev = true
AAC.Show("P", 8, 5, "Z")
check("P1 jeu PROD, variante Dev seule : FitScale non touché", fitScale.Scale == 1)
advance(9)
FEATURES.AdminAnnounceBig = true
AAC.Show("Q", 8, 5, "Z")
check("P2 jeu PROD, AdminAnnounceBig = true : FitScale écrit (2,8)", near(fitScale.Scale, 2.8), fitScale.Scale)
advance(9)

-- Config
local cfg = req(mods.AdminAnnounce)
check("K1 Config : ChatMaxLinesBig = 3, ChatMaxLines = 5 (coupé)", cfg.ChatMaxLinesBig == 3 and cfg.ChatMaxLines == 5)
check("K2 Config : références 667 × 317, bornes 0,8 et 2,8", cfg.FitRefWidth == 667 and cfg.FitRefHeight == 317 and cfg.FitMin == 0.8 and cfg.FitMax == 2.8)

print(`banc poses2417 : {checks} vérification(s), {fails} échec(s)`)
