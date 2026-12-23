--!nonstrict
-- console_ancres_pose_2026-12-23.luau (agent UI, L-980 et L-1025). Remplace console_marges_tv.luau (jamais lancé pour de vrai).
-- DEV ou LAB, en Edit, par l'opérateur. Rejouable. Aucun nom changé, aucun script dans l'UI.
--   MARGES  : pose l'attribut TvPosition (UDim2) sur les éléments trop près du bord d'une télé. Aucune Position ne change :
--             téléphone et PC restent tels quels. Le code d'Ironix l'applique sur console seulement ; sans lui, rien ne bouge.
--   ANCRES  : 7 AnchorPoint au centre, Position compensée (L-1025, agents-rapport/centreui-2312.md, partie b).
--   CONTENT : cadre intérieur Content dans UI_HUD CashRow. À allumer seulement quand Ironix a écrit que GainController.iconPop
--             cherche CashIcon par Find.path : aujourd'hui il le cherche en enfant direct et l'icône ne rebondirait plus.
-- ANCRES et CONTENT sont d'abord faits sur une copie dans CoreGui, à 1920 x 1080 et 844 x 390 : plus de 0,5 px d'écart
-- au repos = arrêt, rien n'est écrit. DRY_RUN = true fait ce contrôle et n'écrit rien. REVERT = true remet l'état d'avant.
local DRY_RUN = true
local REVERT = false
local PARTIES = { MARGES = true, ANCRES = true, CONTENT = false }
local BACKUP = "2026-12-23_UI_console_ancres" -- dans ServerStorage.MapBackups

local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local CoreGui = game:GetService("CoreGui")
local History = game:GetService("ChangeHistoryService")
assert(game:GetService("RunService"):IsEdit(), "à lancer en Edit, pas en Play.")
assert(game.PlaceId == 131580149465482 or game.PlaceId == 97573431489081, "DEV ou LAB seulement.")

-- { écran, chemin, dx, dy } : TvPosition = Position + (dx, dy) en px
local MARGES = {
	{ "UI_TheftAlert", "Banner", 0, 48 },
	{ "UI_EventPills_F2R", "Ribbon", 0, 16 }, -- texte visible à 42 px (son cadre, invisible, commence à 11)
	{ "UI_EventPills_F2R", "Pills", -40, 0 },
	{ "UI_SkillTree", "CloseButton", -72, 24 }, -- 24 : reste sous 54 px même sans la barre de Roblox
	{ "UI_SkillTree", "InfoPanel", 60, 0 },
	{ "UI_Displayed", "Dock", -80, 0 }, -- tout le volet, croix comprise
	{ "UI_TreadmillAd", "F2R_RailPC", -100, 0 }, -- la carte entière : croix et titre
	{ "UI_NextPurchase", "UnlockBounds.Column.Window.Banner", 0, 38 }, -- remplace UI_NextPurchase_F2R
	{ "UI_Revenge", "Panel", 0, 20 },
	{ "UI_StealWin", "Panel", 0, 20 },
	{ "UI_Escape", "SecuredBanner", 0, 20 },
}
-- { racine, chemin, Position attendue (relevé d'Ironix) : X.Scale, X.Offset, Y.Scale, Y.Offset }
local ANCRES = {
	{ "UI_Rewards", "Root.Tabs.DailyTab.TabAlert", 0.91173, 0, 0.17378, 0 },
	{ "UI_Rewards", "Root.Tabs.PlaytimeTab.TabAlert", 0.91173, 0, 0.17378, 0 },
	{ "UI_Lockpick", "ResultLabel", 0.71, 0, 0.33322, -10 },
	{ "UI_Lockpick", "ResultLabelShadow", 0.71, 0, 0.33826, -10 },
	{ "BB_GuardShout", "Bubble", 0.45, 0, 0.36, 0 },
	{ "BB_GuardShout", "Bang", 0.94, 0, 0.45, 0 },
	{ "BB_ShelfOpen", "Row", 0.5, 0, 0.5, 0 },
}
local CASH_ROW = { "UI_HUD", "BottomLeft.StatsPanel.CashRow" }
local CENTER = Vector2.new(0.5, 0.5)

local problems = {}
local function rootOf(name)
	if name:sub(1, 3) == "BB_" then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local ui = assets and assets:FindFirstChild("UI")
		return ui and ui:FindFirstChild(name)
	end
	return StarterGui:FindFirstChild(name)
end
local function walk(root, path)
	local node = root
	for part in path:gmatch("[^.]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end
local function resolve(name, path)
	local node = walk(rootOf(name), path)
	if not (node and node:IsA("GuiObject")) then
		table.insert(problems, `{name}.{path} introuvable`)
		return nil
	end
	return node
end
local function keyOf(name, path)
	local key = string.gsub(`{name}__{path}`, "%.", "_")
	return key
end
local function text(value)
	if value == nil then
		return "(aucun)"
	end
	return tostring(value)
end

----------------------------------------------------------------------------------------------------
-- Les deux gestes, faits tels quels sur la copie puis sur la place
----------------------------------------------------------------------------------------------------
local function centredPosition(node)
	local a, p, s = node.AnchorPoint, node.Position, node.Size
	local kx, ky = 0.5 - a.X, 0.5 - a.Y
	return UDim2.new(p.X.Scale + kx * s.X.Scale, p.X.Offset + kx * s.X.Offset, p.Y.Scale + ky * s.Y.Scale, p.Y.Offset + ky * s.Y.Offset)
end
local function centre(node)
	local position = centredPosition(node)
	node.AnchorPoint, node.Position = CENTER, position
end
local function movable(child)
	return child:IsA("GuiObject") or child:IsA("UILayout") or child:IsA("UIPadding")
end
local function wrap(row)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.AnchorPoint = CENTER
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromScale(1, 1)
	local children = row:GetChildren()
	content.Parent = row
	for _, child in children do
		if movable(child) then
			child.Parent = content
		end
	end
end
local function unwrap(row)
	local content = row:FindFirstChild("Content")
	for _, child in content:GetChildren() do
		child.Parent = row
	end
	content:Destroy()
end

----------------------------------------------------------------------------------------------------
-- Contrôle au pixel, sur une copie
----------------------------------------------------------------------------------------------------
local TAILLES = { { 1920, 1080 }, { 844, 390 } }
local function check(name, path, act)
	local worst = 0
	for _, size in TAILLES do
		local host = Instance.new("ScreenGui")
		host.Name = "_ANCRES_CLAUDE"
		host.IgnoreGuiInset = true
		host.Parent = CoreGui
		local ok, err = pcall(function()
			local box = Instance.new("Frame")
			local small = name:sub(1, 3) == "BB_"
			box.Size = if small then UDim2.fromOffset(size[1] // 4, size[2] // 8) else UDim2.fromOffset(size[1], size[2] - 58)
			box.BackgroundTransparency = 1
			box.Parent = host
			local copy = rootOf(name):Clone()
			for _, child in copy:GetChildren() do
				if not child:IsA("LuaSourceContainer") then
					child.Parent = box
				end
			end
			copy:Destroy()
			local target = walk(box, path)
			local up = target
			while up and up ~= box do
				up.Visible = true
				up = up.Parent
			end
			local list = { target }
			for _, d in target:GetDescendants() do
				if d:IsA("GuiObject") then
					table.insert(list, d)
				end
			end
			task.wait()
			task.wait()
			local before = {}
			for i, node in list do
				before[i] = { node.AbsolutePosition, node.AbsoluteSize }
			end
			assert(before[1][2].X > 0, "copie non mesurée")
			act(target)
			task.wait()
			task.wait()
			for i, node in list do
				local p, s = node.AbsolutePosition, node.AbsoluteSize
				local b = before[i]
				worst = math.max(worst, math.abs(p.X - b[1].X), math.abs(p.Y - b[1].Y), math.abs(s.X - b[2].X), math.abs(s.Y - b[2].Y))
			end
		end)
		host:Destroy()
		if not ok then
			table.insert(problems, `{name}.{path} : contrôle impossible ({err})`)
			return
		end
	end
	print(string.format("[pixel] %s.%s : écart max %.3f px (1920 x 1080 et 844 x 390)", name, path, worst))
	if worst > 0.5 then
		table.insert(problems, `{name}.{path} bougerait de {worst} px au repos`)
	end
end

----------------------------------------------------------------------------------------------------
-- Plan
----------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups")
local store = backups and backups:FindFirstChild(BACKUP)
local plan = {} -- { texte, écrire }
local saves = {} -- { clé, valeurs } gardées avant la première écriture
local function add(label, run)
	table.insert(plan, { label, run })
end

if REVERT then
	assert(store, "aucune sauvegarde : rien à remettre.")
	if PARTIES.MARGES then
		for _, m in MARGES do
			local keep, node = store:FindFirstChild(keyOf(m[1], m[2])), resolve(m[1], m[2])
			if keep and node and node:GetAttribute("TvPosition") ~= keep:GetAttribute("TvPosition") then
				add(`{m[1]}.{m[2]} TvPosition -> {text(keep:GetAttribute("TvPosition"))}`, function()
					node:SetAttribute("TvPosition", keep:GetAttribute("TvPosition"))
				end)
			end
		end
	end
	if PARTIES.ANCRES then
		for _, a in ANCRES do
			local keep, node = store:FindFirstChild(keyOf(a[1], a[2])), resolve(a[1], a[2])
			if keep and node and node.AnchorPoint ~= keep:GetAttribute("AnchorPoint") then
				add(`{a[1]}.{a[2]} AnchorPoint et Position d'avant`, function()
					node.AnchorPoint, node.Position = keep:GetAttribute("AnchorPoint"), keep:GetAttribute("Position")
				end)
			end
		end
	end
	if PARTIES.CONTENT then
		local row = resolve(CASH_ROW[1], CASH_ROW[2])
		if row and row:FindFirstChild("Content") then
			add("UI_HUD CashRow : Content retiré, enfants remis", function()
				unwrap(row)
			end)
		end
	end
else
	if PARTIES.MARGES then
		for _, m in MARGES do
			local node = resolve(m[1], m[2])
			if node then
				local p = node.Position
				local want = UDim2.new(p.X.Scale, p.X.Offset + m[3], p.Y.Scale, p.Y.Offset + m[4])
				local now = node:GetAttribute("TvPosition")
				if now ~= want then
					table.insert(saves, { keyOf(m[1], m[2]), { TvPosition = now } })
					add(`{m[1]}.{m[2]} TvPosition : {text(now)} -> {text(want)} (Position {text(p)} inchangée)`, function()
						node:SetAttribute("TvPosition", want)
					end)
				end
			end
		end
	end
	if PARTIES.ANCRES then
		for _, a in ANCRES do
			local node = resolve(a[1], a[2])
			if node and node.AnchorPoint ~= CENTER then
				local want = centredPosition(node)
				local off = math.max(math.abs(want.X.Scale - a[3]), math.abs(want.Y.Scale - a[5]))
				if off > 0.002 or want.X.Offset ~= a[4] or want.Y.Offset ~= a[6] then
					table.insert(problems, `{a[1]}.{a[2]} a changé depuis le relevé d'Ironix : {text(want)}`)
				end
				check(a[1], a[2], centre)
				table.insert(saves, { keyOf(a[1], a[2]), { AnchorPoint = node.AnchorPoint, Position = node.Position } })
				add(`{a[1]}.{a[2]} : ancre {text(node.AnchorPoint)} -> 0.5, 0.5 ; Position {text(node.Position)} -> {text(want)}`, function()
					centre(node)
				end)
			end
		end
	end
	if PARTIES.CONTENT then
		local row = resolve(CASH_ROW[1], CASH_ROW[2])
		if row and not row:FindFirstChild("Content") then
			check(CASH_ROW[1], CASH_ROW[2], wrap)
			add("UI_HUD CashRow : cadre Content, enfants et liste rangés dedans", function()
				wrap(row)
			end)
		end
	end
end

for _, item in plan do
	print((if DRY_RUN then "[essai] " else "[pose] ") .. item[1])
end
if #problems > 0 then
	for _, problem in problems do
		warn(`[console] {problem}`)
	end
	error(`[console] {#problems} problème(s) : rien n'est écrit.`)
end
if DRY_RUN or #plan == 0 then
	print(`[console] {if #plan == 0 then "déjà à jour" else "essai à blanc"} : {#plan} changement(s), rien d'écrit.`)
	return
end

if not REVERT then
	if not backups then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
	end
	if not store then
		store = Instance.new("Folder")
		store.Name = BACKUP
		store.Parent = backups
	end
	for _, save in saves do
		if not store:FindFirstChild(save[1]) then -- la première sauvegarde gagne
			local keep = Instance.new("Configuration")
			keep.Name = save[1]
			for name, value in save[2] do
				keep:SetAttribute(name, value)
			end
			keep.Parent = store
		end
	end
end
for _, item in plan do
	item[2]()
end
History:SetWaypoint("UI console : marges télé et ancres")
print(`[console] {#plan} changement(s) {if REVERT then "remis" else "posé(s)"}. Sauvegarde : ServerStorage.MapBackups.{BACKUP}`)
