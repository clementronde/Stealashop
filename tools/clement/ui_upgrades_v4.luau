--!nocheck
-- UPG-001 v4 (13/12 nuit) : regles de la v4 appliquees a UI_Upgrades (version grise deja posee dans le LAB).
-- Rejouable. DRY_RUN = true : ne fait que dire ce qu'il changerait. Edit seulement, LAB ou DEV.
-- Aucun script dans l'UI. Aucun bouton invente : le BuyButton vert, les onglets et la croix valides restent tels quels.
--
-- Ce que fait la v4 (maquette Figma, section 953:4668, planche 969:4549) :
--  1. Texte des onglets centre sur la FACE du bouton (sans le talon Lip), onglets plus ecartes (ecart 8 px a 844 de large).
--  2. Croix reduite par son centre a 62 % de la hauteur du bandeau, centree sur la face du ruban.
--  3. Icones d'une famille : ICON_SKILL_* (Adrenaline, BatStun, QuickGrab, BoxLuck, OfflineTime) quand elles sont
--     publiees ; on prend la TEXTURE du Decal (ID d'image), jamais l'ID du Decal. Lock, porte, reparation et
--     Door Breaker gardent leurs icones.
--  4. Lignes allegees : trame Pattern a 0,10 de transparence, un seul contour blanc fin (1,5 px sur 58 de haut).
--  5. Un seul « BEST » : BestTag (etiquette doree) + contour dore sur la meilleure amelioration achetable.
--     Le code choisit la ligne (la moins chere des achetables) ; ici on ne pose que le style et on cache les autres.
--  6. Onglet Money moins vide : ComingSoon (cadre + texte MORE UPGRADES COMING SOON), cache par defaut, montre par le code sous Money.
--
-- Noms lus par le code (rien ne change) : Window, Header, CloseButton, Tabs, DefenseTab, AttackTab, MoneyTab (Label, Face,
-- Lip, Selected, TabAlert), List, Template, Preview_<Id>, IconTile > Icon, Pattern, BuyButton.
-- Nouveaux : BestTag (dans la ligne, un seul visible), ComingSoon (dans List, Visible = false par defaut).

local DRY_RUN = true
local DEV_PLACE, LAB_PLACE = 131580149465482, 97573431489081
local DATE = "2026-12-13"

assert(game.PlaceId == DEV_PLACE or game.PlaceId == LAB_PLACE, "UPG-001 v4 : DEV ou LAB seulement.")
assert(not game:GetService("RunService"):IsRunning(), "UPG-001 v4 : en Edit seulement.")

local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ICON_BY_ROW = { -- ligne -> Decal des icones (Assets/Icons)
	Preview_Adrenaline = "ICON_SKILL_Adrenaline",
	Preview_BatStun = "ICON_SKILL_BatStun",
	Preview_QuickGrab = "ICON_SKILL_QuickGrab",
	Preview_BoxLuck = "ICON_SKILL_BoxLuck",
	Preview_OfflineTime = "ICON_SKILL_OfflineTime",
}
local BEST_ROW = { Preview_Adrenaline = true, Preview_DoorBreaker = true, Preview_BoxLuck = true } -- exemples de la maquette (un par onglet) ; le code pose BestTag sur la meilleure ligne achetable
local GOLD = Color3.fromHex("#FFC21A")
local MIN_TEXT = 11
local TAB_GAP_RATIO = 8 / 46.1 -- ecart / hauteur d'un onglet (844 de large) ; en Scale, il suit la taille
local CLOSE_RATIO = 0.62

local report = {}
local function say(s) table.insert(report, s); print("[UPG-001 v4] " .. s) end
local function find(parent, name) return parent and parent:FindFirstChild(name, true) end

local gui = StarterGui:FindFirstChild("UI_Upgrades")
if not gui then
	warn("[UPG-001 v4] UI_Upgrades absent de StarterGui : la version grise n'est pas posee (attendre le oui de Clement et les noms de Cantin).")
	return
end

-- Sauvegarde
if not DRY_RUN then
	local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"; backups.Parent = ServerStorage
	local b = gui:Clone(); b.Name = DATE .. "_UI_Upgrades_v4"; b.Parent = backups
end

local function apply(label, fn) if DRY_RUN then say("DRY_RUN " .. label) else fn(); say("fait : " .. label) end end

-- 1. Onglets : texte centre sur la face, onglets ecartes
local tabs = find(gui, "Tabs")
if tabs then
	local order = { "DefenseTab", "AttackTab", "MoneyTab" }
	for i, name in order do
		local tab = tabs:FindFirstChild(name)
		if tab then
			local face, lip, label = tab:FindFirstChild("Face"), tab:FindFirstChild("Lip"), tab:FindFirstChild("Label")
			if face and label then
				apply(name .. " : Label centre sur Face", function()
					label.AnchorPoint = Vector2.new(0.5, 0.5)
					label.Position = UDim2.fromScale(face.Position.X.Scale + face.Size.X.Scale / 2, face.Position.Y.Scale + face.Size.Y.Scale / 2)
				end)
			end
			apply(name .. " : ecart " .. i, function()
				local h = tab.Size.Y.Scale
				tab.Position = UDim2.new(tab.Position.X.Scale, tab.Position.X.Offset, (i - 1) * (h + TAB_GAP_RATIO * h), 0)
			end)
		end
	end
else
	say("Tabs introuvable")
end

-- 2. Croix reduite par son centre
local close = find(gui, "CloseButton")
local header = find(gui, "Header")
if close and header then
	apply("CloseButton : 62 % du bandeau, centree sur la face", function()
		local cx = close.Position.X.Scale + close.Size.X.Scale / 2
		local k = CLOSE_RATIO * header.Size.Y.Scale / math.max(close.Size.Y.Scale, 0.0001)
		close.Size = UDim2.fromScale(close.Size.X.Scale * k, close.Size.Y.Scale * k)
		close.AnchorPoint = Vector2.new(0.5, 0.5)
		close.Position = UDim2.fromScale(cx, header.Position.Y.Scale + 0.394 * header.Size.Y.Scale)
	end)
end

-- 3 a 6. Lignes
local function style_row(row)
	local pattern = row:FindFirstChild("Pattern")
	if pattern then apply(row.Name .. " : Pattern 0,10", function() pattern.BackgroundTransparency = 0.9; if pattern:IsA("ImageLabel") then pattern.ImageTransparency = 0.9 end end) end
	local tile = row:FindFirstChild("IconTile")
	local decalName = ICON_BY_ROW[row.Name]
	if tile and decalName then
		local decal = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons") and ReplicatedStorage.Assets.Icons:FindFirstChild(decalName)
		local icon = tile:FindFirstChild("Icon")
		if decal and decal:IsA("Decal") and icon and icon:IsA("ImageLabel") then
			apply(row.Name .. " : icone " .. decalName .. " (Texture du Decal)", function() icon.Image = decal.Texture end)
		else
			say(row.Name .. " : " .. decalName .. " pas encore publiee (Clement), icone laissee telle quelle")
		end
	end
	if BEST_ROW[row.Name] then
		apply(row.Name .. " : BestTag + contour dore", function()
			local stroke = row:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
			stroke.Color = GOLD; stroke.Thickness = 2.5; stroke.Parent = row
			local tag = row:FindFirstChild("BestTag") or Instance.new("Frame")
			tag.Name = "BestTag"; tag.Size = UDim2.fromOffset(44, 16); tag.Position = UDim2.fromOffset(8, -8)
			tag.BackgroundColor3 = GOLD; tag.BorderSizePixel = 0; tag.ZIndex = row.ZIndex + 5; tag.Parent = row
			local ts = tag:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke"); ts.Color = Color3.new(0, 0, 0); ts.Thickness = 1.5; ts.Parent = tag
			local txt = tag:FindFirstChild("BestLabel") or Instance.new("TextLabel")
			txt.Name = "BestLabel"; txt.Size = UDim2.fromScale(1, 1); txt.BackgroundTransparency = 1
			txt.Font = Enum.Font.GothamBlack; txt.Text = "BEST"; txt.TextColor3 = Color3.new(0, 0, 0)
			txt.TextSize = MIN_TEXT; txt.TextScaled = true; txt.TextWrapped = true; txt.ZIndex = tag.ZIndex + 1; txt.Parent = tag
			local c = txt:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint"); c.MinTextSize = MIN_TEXT; c.MaxTextSize = 12; c.Parent = txt
		end)
	end
end

local list = find(gui, "List")
if list then
	for _, row in list:GetChildren() do
		if row.Name:sub(1, 8) == "Preview_" then style_row(row) end
	end
	-- 6. ComingSoon : le code l'affiche seulement sous les lignes de l'onglet Money (List est partagee entre les 3 onglets)
	if not list:FindFirstChild("ComingSoon") then
		apply("List : ComingSoon (invisible, affiche par le code sous l'onglet Money)", function()
			local f = Instance.new("Frame"); f.Name = "ComingSoon"; f.Visible = false
			f.Size = UDim2.new(1, 0, 0, 58); f.BackgroundColor3 = Color3.new(0, 0, 0); f.BackgroundTransparency = 0.75
			f.BorderSizePixel = 0; f.LayoutOrder = 999
			local s = Instance.new("UIStroke"); s.Color = Color3.fromHex("#55607A"); s.Thickness = 1.5; s.Parent = f
			local t = Instance.new("TextLabel"); t.Name = "ComingSoonLabel"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1
			t.Font = Enum.Font.GothamBlack; t.Text = "MORE UPGRADES COMING SOON"; t.TextColor3 = Color3.fromHex("#AEB6CC")
			t.TextSize = 14; t.TextScaled = true; t.TextWrapped = true; t.Parent = f
			local c = Instance.new("UITextSizeConstraint"); c.MinTextSize = MIN_TEXT; c.MaxTextSize = 16; c.Parent = t
			f.Parent = list
		end)
	end
else
	say("List introuvable")
end

say(DRY_RUN and "DRY_RUN termine : rien ecrit." or "Termine : sauvegarde dans ServerStorage/MapBackups/" .. DATE .. "_UI_Upgrades_v4")
