--!nonstrict
-- zones_toucher_44px.luau (L-924 point 3, test T-034 ; demande du Chef de projet de Clément, 15/12/2026)
-- But : sur téléphone, chaque bouton de la liste de Cantin reçoit une zone de toucher d'au moins 44 × 44 px, sans que
-- l'image change d'un pixel (designs validés par Clément). À lancer en Edit par l'exécutant Studio, dans le DEV ou le LAB
-- (jamais le TEST ni la PROD). NON LANCÉ à l'écriture de ce fichier.
--
-- Méthode (« marge de toucher ») :
--   1. le bouton grandit de D px (Size + D en Offset, D pair) ; s'il n'est pas placé par un UIListLayout, sa Position
--      bouge de (AnchorPoint - 0,5) × D pour que son centre reste en place ;
--   2. un UIPadding « TouchPad » de D/2 de chaque côté (ou D/2 ajouté au UIPadding qu'il a déjà, en Offset) remet la boîte
--      de ses enfants exactement sur le rectangle d'avant : tous ses calques (Lip, Face, Shade, Icon, Studs, Label,
--      Selected, pastilles…) gardent taille et place au pixel ; son propre texte aussi (le UIPadding s'applique au texte) ;
--   3. un bouton qui se dessine lui-même (fond peint, contour UIStroke de bord : boutons du HUD) donne ce dessin à un cadre
--      enfant « TouchSkin » (premier enfant, au rectangle d'avant) : même couleur, transparence, bordure, UICorner,
--      UIGradient, UIStroke de bord et attribut Gleam ; le bouton devient transparent. ZIndex : celui du bouton (écran en
--      Global, le HUD) ou sous tous les autres calques (écran en Sibling) ;
--   4. UISizeConstraint du bouton : Min et Max + D ; rangée UIListLayout centrée dont tous les éléments grandissent : le
--      Padding baisse de D (les centres ne bougent pas). Rangée alignée au bord (TopLeftRow du HUD, alignée à gauche) :
--      pas de croissance dans le sens de la rangée (les icônes bougeraient), seulement dans l'autre sens si centré.
--   Jamais deux zones l'une sur l'autre : un voisin (bouton, champ de texte) limite la croissance de ce côté (moitié de
--   l'écart quand il grandit aussi) ; un bouton d'un Template de liste reste dans sa carte (+ moitié du Padding de la
--   liste, pour les copies voisines). Ce qui dépasse d'un ClipsDescendants ou d'une ScrollingFrame ne compte pas.
--
-- Ce que le code de Cantin en voit (lu sur origin/main le 15/12) : les boutons sont trouvés par Find.path (nom, récursif)
-- et écoutés sur eux-mêmes (Motion.Activated, Activated, InputBegan pour les onglets Frame de l'admin) ; aucun contrôleur
-- ne lit ni n'écrit leur Size ou leur Position (seulement Visible, Text, Image, attributs ; BackgroundColor3 seulement sur
-- les replis gris du code) : le bouton agrandi reçoit l'appui sans rien changer au code. Motion.Activated vérifie le
-- relâché sur l'AbsoluteSize du bouton : la marge compte aussi. Effets : Motion (UIScale Pop/Squash) grossit tout le
-- bouton, marge comprise (pendant l'appui, un bouton de rangée grossit depuis son coin : moins de 1 px d'écart) ;
-- SheenFx (FramewispFx, rangées du HUD) prend le TouchSkin comme fond (premier cadre enfant peint en Scale 1, contrôlé
-- dans le bilan) ; Gleam (UiAttrFx) suit l'attribut sur le TouchSkin.
-- Seul écart possible : HoverFit (Motion.fitLimit) mesure le bouton agrandi dans sa carte de liste et peut plafonner plus
-- tôt son grossissement au survol ; le bilan donne la limite avant / après. Correctif proposé à Cantin dans fitLimit :
-- retirer le UIPadding « TouchPad » du rectangle mesuré.
--
-- Bilan : bouton par bouton, taille visuelle et zone de toucher obtenue à 844 × 390 et 749 × 389 (mesurées sur une copie
-- de l'écran dans un cadre de cette taille, zone coupée par les ClipsDescendants et ScrollingFrame), ce qui limite la
-- croissance, recouvrements, et écart visuel mesuré (tous les GuiObject de l'écran, avant / après : doit être 0).
-- DRY_RUN = true : rien n'est écrit dans les écrans (tout se fait sur des copies, détruites à la fin). Écriture : seulement
-- les boutons dont l'écart visuel est nul aux deux tailles et sans nouveau recouvrement ; sauvegarde de chaque écran
-- touché dans ServerStorage/MapBackups/2026-12-15_zones_toucher_44px/<écran> ; une seule étape d'annulation (Ctrl+Z).
-- Rejouable : chaque passage défait d'abord le précédent (attributs Touch44_*), puis recalcule. REVERT = true : défait
-- seulement. Après une régénération F2R d'un écran, relancer ce script. Aucun script laissé dans l'UI.

local DRY_RUN = true
local REVERT = false

local MIN_W, MIN_H = 44, 44 -- règle du projet : 44 px de haut ; la largeur vise aussi 44 quand c'est possible
local SIZES = { { 844, 390 }, { 749, 389 } }
local TOL = 0.05 -- px : écart visuel toléré (arrondis de calcul)
local SETTLE = 0.4 -- s : temps laissé à Studio pour recalculer les tailles

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_NAME = "2026-12-15_zones_toucher_44px"
local HOLDER_NAME = "_CLAUDE_TOUCH44"
local SKIN = "TouchSkin"
local PAD = "TouchPad"
local HOVERFIT_INSET = 2 -- Config/UiMotion.HoverFit.Inset
local MOVED_ATTRIBUTES = { "Gleam" } -- effets d'attribut qui dessinent sur le fond du bouton (UiAttrFx)

-- Écrans en service et leurs versions F2R posées (absents : sautés).
local SCREENS = {
	"UI_HUD",
	"UI_Upgrades", "UI_Upgrades_F2R",
	"UI_Rewards", "UI_Rewards_F2R",
	"UI_ChanceDetails", "UI_ChanceDetails_F2R",
	"UI_Inventory", "UI_Inventory_F2R",
	"UI_RobuxShop_v2", "UI_RobuxShop_v2_F2R",
	"UI_Admin", "UI_Admin_F2R",
}

-- Les boutons de la liste de Cantin, par écran (nom sans _F2R). tabs : enfants « …Tab » d'un cadre « Tabs » (GuiButton,
-- ou Frame pour les onglets de l'admin écoutés par InputBegan) ; boxTabs : boutons de Root.BoxTabs (Template, Preview_n).
-- Un bouton déjà à 44 × 44 ou plus n'est pas touché.
local RULES = {
	UI_HUD = { names = { RewardsButton = true, InviteButton = true, SettingsButton = true, RebirthButton = true } },
	UI_Upgrades = { names = { CloseButton = true, BuyButton = true }, tabs = true },
	UI_Rewards = { names = { CloseButton = true, DailyClaimButton = true }, tabs = true },
	UI_ChanceDetails = { names = { PrevButton = true, NextButton = true, Close = true, CloseButton = true }, boxTabs = true },
	UI_Inventory = { tabs = true },
	UI_RobuxShop_v2 = { names = { ChancesButton = true } },
	UI_Admin = { tabs = true },
}

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "zones_toucher_44px : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`zones_toucher_44px : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

------------------------------------------------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------------------------------------------------

local function prop(inst: Instance, name: string): any
	local ok, value = pcall(function()
		return (inst :: any)[name]
	end)
	return if ok then value else nil
end

local function fmt(n: number): string
	if n == math.huge then
		return "∞"
	end
	local r = math.floor(n * 10 + 0.5) / 10
	local s = if r == math.floor(r) then tostring(math.floor(r)) else string.format("%.1f", r)
	return (string.gsub(s, "%.", ","))
end

local function rectOf(g: GuiObject)
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x = p.X, y = p.Y, w = s.X, h = s.Y }
end

local function inter(a, b)
	if a == nil or b == nil then
		return nil
	end
	local x0, y0 = math.max(a.x, b.x), math.max(a.y, b.y)
	local x1, y1 = math.min(a.x + a.w, b.x + b.w), math.min(a.y + a.h, b.y + b.h)
	if x1 <= x0 or y1 <= y0 then
		return nil
	end
	return { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
end

local function sameRect(a, b, tol: number): boolean
	return math.abs(a.x - b.x) <= tol and math.abs(a.y - b.y) <= tol and math.abs(a.w - b.w) <= tol and math.abs(a.h - b.h) <= tol
end

local function rectDev(a, b): number
	return math.max(
		math.abs(a.x - b.x),
		math.abs(a.y - b.y),
		math.abs(a.x + a.w - b.x - b.w),
		math.abs(a.y + a.h - b.y - b.h)
	)
end

local function grown(r, gx: number, gy: number)
	return { x = r.x - gx, y = r.y - gy, w = r.w + 2 * gx, h = r.h + 2 * gy }
end

local function ceilEven(x: number): number
	if x <= 1e-6 then
		return 0
	end
	return 2 * math.ceil(x / 2 - 1e-6)
end

local function floorEven(x: number): number
	if x >= 1e8 then
		return 1e8
	end
	if x <= 0 then
		return 0
	end
	return 2 * math.floor(x / 2 + 1e-6)
end

local function pathOf(inst: Instance, root: Instance): string
	local parts = {}
	local node: Instance? = inst
	while node ~= nil and node ~= root do
		table.insert(parts, 1, node.Name)
		node = node.Parent
	end
	return table.concat(parts, ".")
end

-- Clé stable d'un objet sous sa racine (nom + rang parmi les frères du même nom) : la même dans la copie et dans l'écran.
local SEP = "\1"
local function keyOf(inst: Instance, root: Instance): string?
	local parts = {}
	local node: Instance = inst
	while node ~= root do
		local parent = node.Parent
		if parent == nil then
			return nil
		end
		local n = 0
		for _, sibling in parent:GetChildren() do
			if sibling.Name == node.Name then
				n += 1
				if sibling == node then
					break
				end
			end
		end
		table.insert(parts, 1, `{node.Name}#{n}`)
		node = parent
	end
	return table.concat(parts, SEP)
end

local function resolve(root: Instance, key: string): Instance?
	local node = root
	for part in string.gmatch(key, "[^" .. SEP .. "]+") do
		local name, index = string.match(part, "^(.*)#(%d+)$")
		local wanted = tonumber(index)
		local found, n = nil, 0
		for _, child in node:GetChildren() do
			if child.Name == name then
				n += 1
				if n == wanted then
					found = child
					break
				end
			end
		end
		if found == nil then
			return nil
		end
		node = found
	end
	return node
end

local function isRelated(a: Instance, b: Instance): boolean
	return a:IsDescendantOf(b) or b:IsDescendantOf(a)
end

local function isShown(inst: Instance, root: Instance): boolean
	local node: Instance? = inst
	while node ~= nil and node ~= root do
		if node:IsA("GuiObject") and not (node :: GuiObject).Visible then
			return false
		end
		node = node.Parent
	end
	return node == root
end

local function scaleOf(inst: Instance, root: Instance): number
	local k = 1
	local node: Instance? = inst.Parent
	while node ~= nil do
		local scale = node:FindFirstChildOfClass("UIScale")
		if scale then
			k *= scale.Scale
		end
		if node == root then
			break
		end
		node = node.Parent
	end
	return k
end

-- La ScrollingFrame la plus proche au-dessus de `inst` (sous `root`), ou nil.
local function scrollOf(inst: Instance, root: Instance): Instance?
	local node: Instance? = inst.Parent
	while node ~= nil and node ~= root do
		if node:IsA("ScrollingFrame") then
			return node
		end
		node = node.Parent
	end
	return nil
end

-- Ce qui reste visible (et touchable) de `inst` : coupé par les ClipsDescendants et ScrollingFrame au-dessus de lui.
-- stopAt : une ScrollingFrame où s'arrêter (son contenu défile : on juge le bouton comme amené à l'écran, sans la
-- coupe de la ScrollingFrame ni du bord de l'écran).
local function clipOf(inst: Instance, root: GuiObject, stopAt: Instance?)
	local clip = { x = -1e7, y = -1e7, w = 2e7, h = 2e7 }
	local node: Instance? = inst.Parent
	while clip ~= nil and node ~= nil and node ~= root do
		if node == stopAt then
			return clip
		end
		if node:IsA("GuiObject") and ((node :: GuiObject).ClipsDescendants or node:IsA("ScrollingFrame")) then
			clip = inter(clip, rectOf(node :: GuiObject))
		end
		node = node.Parent
	end
	return inter(clip, rectOf(root))
end

local function isText(obj: Instance): boolean
	return obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox")
end

local function isBorderStroke(obj: Instance, stroke: Instance): boolean
	if not stroke:IsA("UIStroke") then
		return false
	end
	return (stroke :: UIStroke).ApplyStrokeMode == Enum.ApplyStrokeMode.Border or not isText(obj)
end

-- Le bouton se dessine lui-même : fond peint, ou contour UIStroke de bord visible.
local function selfDrawn(obj: GuiObject): boolean
	if obj.BackgroundTransparency < 1 then
		return true
	end
	for _, child in obj:GetChildren() do
		if isBorderStroke(obj, child) then
			local stroke = child :: UIStroke
			if stroke.Enabled and stroke.Transparency < 1 and stroke.Thickness > 0 then
				return true
			end
		end
	end
	return false
end

local function hasFigma(obj: Instance): boolean
	for name in obj:GetAttributes() do
		if string.sub(name, 1, 5) == "Figma" or name == "FW_Owned" then
			return true
		end
	end
	return false
end

------------------------------------------------------------------------------------------------------------------------
-- Défaire et appliquer (mêmes fonctions pour les copies de mesure et pour les vrais écrans)
------------------------------------------------------------------------------------------------------------------------

local OBJECT_ATTRIBUTES = { "Touch44", "Touch44_Size", "Touch44_Position", "Touch44_Bg", "Touch44_Attrs" }

local function addFinite(value: number, delta: number): number
	return if value < math.huge then value + delta else value
end

local function revertObject(obj: GuiObject)
	local size, position = obj:GetAttribute("Touch44_Size"), obj:GetAttribute("Touch44_Position")
	if typeof(size) == "UDim2" then
		obj.Size = size
	end
	if typeof(position) == "UDim2" then
		obj.Position = position
	end
	for _, child in obj:GetChildren() do
		if child:IsA("UIPadding") then
			if child:GetAttribute("Touch44_Created") == true then
				child:Destroy()
			elseif child:GetAttribute("Touch44_L") ~= nil then
				child.PaddingLeft = child:GetAttribute("Touch44_L")
				child.PaddingRight = child:GetAttribute("Touch44_R")
				child.PaddingTop = child:GetAttribute("Touch44_T")
				child.PaddingBottom = child:GetAttribute("Touch44_B")
				for _, name in { "Touch44_L", "Touch44_R", "Touch44_T", "Touch44_B" } do
					child:SetAttribute(name, nil)
				end
			end
		elseif child:IsA("UISizeConstraint") and child:GetAttribute("Touch44_DX") ~= nil then
			local dx, dy = child:GetAttribute("Touch44_DX"), child:GetAttribute("Touch44_DY")
			child.MinSize = child.MinSize - Vector2.new(dx, dy)
			child.MaxSize = Vector2.new(addFinite(child.MaxSize.X, -dx), addFinite(child.MaxSize.Y, -dy))
			child:SetAttribute("Touch44_DX", nil)
			child:SetAttribute("Touch44_DY", nil)
		end
	end
	local skin = obj:FindFirstChild(SKIN)
	if skin and skin:GetAttribute("Touch44_Skin") == true then
		for _, child in skin:GetChildren() do
			if child:GetAttribute("Touch44_Moved") == true then
				child:SetAttribute("Touch44_Moved", nil)
				child.Parent = obj
			end
		end
		local names = obj:GetAttribute("Touch44_Attrs")
		if type(names) == "string" then
			for name in string.gmatch(names, "[^,]+") do
				obj:SetAttribute(name, skin:GetAttribute(name))
			end
		end
		local background = obj:GetAttribute("Touch44_Bg")
		if type(background) == "number" then
			obj.BackgroundTransparency = background
		end
		skin:Destroy()
	end
	for _, name in OBJECT_ATTRIBUTES do
		obj:SetAttribute(name, nil)
	end
end

-- Défait un passage précédent sous `root` ; rend le nombre de boutons remis.
local function revertTree(root: Instance): number
	local count = 0
	for _, node in root:GetDescendants() do
		if node:IsA("GuiObject") and node:GetAttribute("Touch44") == true then
			revertObject(node)
			count += 1
		end
	end
	for _, node in root:GetDescendants() do
		if node:IsA("UIListLayout") and node:GetAttribute("Touch44_Padding") ~= nil then
			node.Padding = node:GetAttribute("Touch44_Padding")
			node:SetAttribute("Touch44_Padding", nil)
		end
	end
	return count
end

local function applyObject(obj: GuiObject, plan)
	local dx, dy = plan.dx, plan.dy
	local hx, hy = dx // 2, dy // 2
	obj:SetAttribute("Touch44_Size", obj.Size)
	obj:SetAttribute("Touch44_Position", obj.Position)
	local size, position = obj.Size, obj.Position
	obj.Size = UDim2.new(size.X.Scale, size.X.Offset + dx, size.Y.Scale, size.Y.Offset + dy)
	if not plan.laidOut then
		obj.Position = UDim2.new(position.X.Scale, position.X.Offset + plan.sx, position.Y.Scale, position.Y.Offset + plan.sy)
	end
	local pad = obj:FindFirstChildOfClass("UIPadding")
	local l0, r0, t0, b0 = 0, 0, 0, 0
	if pad then
		l0, r0, t0, b0 = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
		pad:SetAttribute("Touch44_L", pad.PaddingLeft)
		pad:SetAttribute("Touch44_R", pad.PaddingRight)
		pad:SetAttribute("Touch44_T", pad.PaddingTop)
		pad:SetAttribute("Touch44_B", pad.PaddingBottom)
		pad.PaddingLeft = UDim.new(pad.PaddingLeft.Scale, l0 + hx)
		pad.PaddingRight = UDim.new(pad.PaddingRight.Scale, r0 + hx)
		pad.PaddingTop = UDim.new(pad.PaddingTop.Scale, t0 + hy)
		pad.PaddingBottom = UDim.new(pad.PaddingBottom.Scale, b0 + hy)
	else
		local created = Instance.new("UIPadding")
		created.Name = PAD
		created.PaddingLeft = UDim.new(0, hx)
		created.PaddingRight = UDim.new(0, hx)
		created.PaddingTop = UDim.new(0, hy)
		created.PaddingBottom = UDim.new(0, hy)
		created:SetAttribute("Touch44_Created", true)
		created.Parent = obj
	end
	for _, child in obj:GetChildren() do
		if child:IsA("UISizeConstraint") then
			child:SetAttribute("Touch44_DX", dx)
			child:SetAttribute("Touch44_DY", dy)
			child.MinSize = child.MinSize + Vector2.new(dx, dy)
			child.MaxSize = Vector2.new(addFinite(child.MaxSize.X, dx), addFinite(child.MaxSize.Y, dy))
		end
	end
	if plan.skin then
		local skin = Instance.new("Frame")
		skin.Name = SKIN
		skin:SetAttribute("Touch44_Skin", true)
		skin.BackgroundColor3 = obj.BackgroundColor3
		skin.BackgroundTransparency = obj.BackgroundTransparency
		skin.BorderSizePixel = obj.BorderSizePixel
		skin.BorderColor3 = obj.BorderColor3
		pcall(function()
			skin.BorderMode = obj.BorderMode
		end)
		skin.AnchorPoint = Vector2.new(0, 0)
		skin.Position = UDim2.fromOffset(-l0, -t0)
		skin.Size = UDim2.new(1, l0 + r0, 1, t0 + b0)
		skin.ZIndex = plan.skinZ
		skin.Active = false
		skin.Selectable = false
		for _, child in obj:GetChildren() do
			if child:IsA("UICorner") or child:IsA("UIGradient") or isBorderStroke(obj, child) then
				child:SetAttribute("Touch44_Moved", true)
				child.Parent = skin
			end
		end
		local moved = {}
		for _, name in MOVED_ATTRIBUTES do
			local value = obj:GetAttribute(name)
			if value ~= nil then
				skin:SetAttribute(name, value)
				obj:SetAttribute(name, nil)
				table.insert(moved, name)
			end
		end
		if #moved > 0 then
			obj:SetAttribute("Touch44_Attrs", table.concat(moved, ","))
		end
		obj:SetAttribute("Touch44_Bg", obj.BackgroundTransparency)
		obj.BackgroundTransparency = 1
		-- Le TouchSkin passe en premier enfant (dessiné sous les autres calques ; fond trouvé en premier par SheenFx) :
		-- les autres enfants sont remis dans le même ordre après lui.
		local others = obj:GetChildren()
		skin.Parent = obj
		for _, child in others do
			child.Parent = nil
			child.Parent = obj
		end
	end
	obj:SetAttribute("Touch44", true)
end

local function applyLayout(layout: UIListLayout, d: number)
	layout:SetAttribute("Touch44_Padding", layout.Padding)
	layout.Padding = UDim.new(layout.Padding.Scale, layout.Padding.Offset - d)
end

------------------------------------------------------------------------------------------------------------------------
-- Cibles et raisons de ne pas toucher
------------------------------------------------------------------------------------------------------------------------

local function isTarget(rule, obj: Instance): boolean
	if not obj:IsA("GuiObject") or obj.Name == SKIN then
		return false
	end
	local parent = obj.Parent
	if rule.names and rule.names[obj.Name] and obj:IsA("GuiButton") then
		return true
	end
	if rule.tabs and parent and parent.Name == "Tabs" and string.match(obj.Name, "Tab$") ~= nil
		and (obj:IsA("GuiButton") or obj:IsA("Frame")) then
		return true
	end
	if rule.boxTabs and parent and parent.Name == "BoxTabs" and obj:IsA("GuiButton") then
		return true
	end
	return false
end

local function skipReason(t: GuiObject, root: Instance, global: boolean): string?
	if not isShown(t, root) then
		return "caché dans le Studio (Visible = false) : pas mesurable"
	end
	if prop(t, "AutomaticSize") ~= nil and prop(t, "AutomaticSize") ~= Enum.AutomaticSize.None then
		return "AutomaticSize sur le bouton"
	end
	if t.Rotation ~= 0 then
		return "bouton tourné (Rotation)"
	end
	if t.ClipsDescendants then
		return "ClipsDescendants sur le bouton (la marge montrerait ce qui dépasse)"
	end
	if t:FindFirstChildOfClass("UIAspectRatioConstraint") then
		return "UIAspectRatioConstraint sur le bouton"
	end
	local scale = t:FindFirstChildOfClass("UIScale")
	if scale and scale.Scale ~= 1 then
		return "UIScale différent de 1 sur le bouton"
	end
	if t:FindFirstChildOfClass("UIFlexItem") then
		return "UIFlexItem sur le bouton"
	end
	local parent = t.Parent
	if parent and (parent:FindFirstChildOfClass("UIGridLayout") or parent:FindFirstChildOfClass("UIPageLayout")
		or parent:FindFirstChildOfClass("UITableLayout")) then
		return "placé par une grille (UIGridLayout, UIPageLayout ou UITableLayout)"
	end
	if (t:IsA("ImageButton") or t:IsA("ImageLabel")) and (t :: any).Image ~= "" and (t :: any).ImageTransparency < 1 then
		return "image portée par le bouton lui-même (elle s'étirerait)"
	end
	if t:IsA("ImageButton") and ((t :: any).HoverImage ~= "" or (t :: any).PressedImage ~= "") then
		return "HoverImage ou PressedImage sur le bouton (elles s'étireraient)"
	end
	local pad = t:FindFirstChildOfClass("UIPadding")
	if pad and (pad.PaddingLeft.Scale ~= 0 or pad.PaddingRight.Scale ~= 0 or pad.PaddingTop.Scale ~= 0 or pad.PaddingBottom.Scale ~= 0) then
		return "UIPadding en Scale sur le bouton"
	end
	local drawn = selfDrawn(t)
	local ownText = isText(t) and (t :: any).Text ~= "" and (t :: any).TextTransparency < 1
	if ownText and (drawn or t:FindFirstChildOfClass("UIGradient") ~= nil) then
		return "texte du bouton lui-même sur son propre fond ou dégradé"
	end
	if drawn then
		if t:IsA("GuiButton") and (t :: GuiButton).AutoButtonColor then
			return "AutoButtonColor sur un bouton qui se dessine lui-même"
		end
		if hasFigma(t) then
			return "dessin Framewisp (attributs Figma*) porté par le bouton"
		end
		if not global and t:GetAttribute("Gleam") ~= nil then
			return "Gleam sur un bouton qui se dessine, écran en Sibling"
		end
	end
	return nil
end

------------------------------------------------------------------------------------------------------------------------
-- Copie de mesure : l'écran recopié dans un cadre de w × h px, passage précédent défait, chemins des cibles affichés
------------------------------------------------------------------------------------------------------------------------

local function snapshot(screen: ScreenGui, rule, w: number, h: number)
	local holder = Instance.new("ScreenGui")
	holder.Name = HOLDER_NAME
	holder.ZIndexBehavior = screen.ZIndexBehavior
	holder.ResetOnSpawn = false
	local frame = Instance.new("Frame")
	frame.Name = "Screen"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(w, h)
	frame.Parent = holder
	for _, child in screen:GetChildren() do
		local ok, copy = pcall(function()
			return child:Clone()
		end)
		if ok and copy then
			copy.Parent = frame
		end
	end
	revertTree(frame)
	local targets = {}
	for _, node in frame:GetDescendants() do
		if isTarget(rule, node) then
			local key = keyOf(node, frame)
			if key then
				targets[key] = node
			end
		end
	end
	for _, t in targets do
		if t.Name == "Template" then
			t.Visible = true -- le Template n'est jamais montré, ses copies oui
		end
		local node = t.Parent
		while node ~= nil and node ~= frame do
			if node:IsA("GuiObject") then
				node.Visible = true -- fenêtre fermée, page ou carte modèle cachée : on mesure comme à l'écran
			end
			node = node.Parent
		end
	end
	holder.Parent = StarterGui
	task.wait(SETTLE)
	local got = frame.AbsoluteSize
	if math.abs(got.X - w) > 1 or math.abs(got.Y - h) > 1 then
		holder:Destroy()
		error(`les tailles ne se calculent pas en Edit (cadre {got.X} × {got.Y} au lieu de {w} × {h}) : StarterGui.ShowDevelopmentGui ?`)
	end
	return { holder = holder, frame = frame, targets = targets }
end

local function measureAll(frame: GuiObject)
	local rects = {}
	for _, node in frame:GetDescendants() do
		if node:IsA("GuiObject") then
			rects[node] = rectOf(node)
		end
	end
	return rects
end

-- Les zones qui reçoivent l'appui : boutons, champs de texte et onglets Frame visibles.
local function touchables(frame: GuiObject, targetSet)
	local list = {}
	for _, node in frame:GetDescendants() do
		if (node:IsA("GuiButton") or node:IsA("TextBox") or targetSet[node]) and node.Name ~= SKIN and isShown(node, frame) then
			local r = rectOf(node)
			if r.w > 0 and r.h > 0 then
				table.insert(list, node)
			end
		end
	end
	return list
end

local function listInfo(container: Instance?)
	local layout = container and container:FindFirstChildOfClass("UIListLayout")
	if layout == nil then
		return nil
	end
	local horizontal = layout.FillDirection == Enum.FillDirection.Horizontal
	local mainCenter, crossCenter
	if horizontal then
		mainCenter = layout.HorizontalAlignment == Enum.HorizontalAlignment.Center
		crossCenter = layout.VerticalAlignment == Enum.VerticalAlignment.Center
	else
		mainCenter = layout.VerticalAlignment == Enum.VerticalAlignment.Center
		crossCenter = layout.HorizontalAlignment == Enum.HorizontalAlignment.Center
	end
	if prop(layout, "Wraps") == true then
		mainCenter = false
	end
	local flex = prop(layout, if horizontal then "HorizontalFlex" else "VerticalFlex")
	if flex ~= nil and flex ~= Enum.UIFlexAlignment.None then
		mainCenter = false
	end
	local line = prop(layout, "ItemLineAlignment")
	if line ~= nil and line ~= Enum.ItemLineAlignment.Automatic then
		crossCenter = line == Enum.ItemLineAlignment.Center
	end
	return { layout = layout, horizontal = horizontal, mainCenter = mainCenter, crossCenter = crossCenter }
end

-- Rectangle d'une carte de liste (Template sous un UIListLayout ou un UIGridLayout), agrandi de la moitié du Padding.
local function itemBound(t: GuiObject, frame: GuiObject)
	local node: Instance? = t
	while node ~= nil and node ~= frame do
		local parent = node.Parent
		if node.Name == "Template" and node:IsA("GuiObject") and parent and parent:IsA("GuiObject") then
			local container = parent :: GuiObject
			local k = scaleOf(node, frame)
			local box = rectOf(container)
			local px, py
			local list = container:FindFirstChildOfClass("UIListLayout")
			local grid = container:FindFirstChildOfClass("UIGridLayout")
			if list then
				local horizontal = list.FillDirection == Enum.FillDirection.Horizontal
				local length = if horizontal then box.w else box.h
				local p = list.Padding.Scale * length + list.Padding.Offset * k
				px, py = if horizontal then p else 0, if horizontal then 0 else p
			elseif grid then
				px = grid.CellPadding.X.Scale * box.w + grid.CellPadding.X.Offset * k
				py = grid.CellPadding.Y.Scale * box.h + grid.CellPadding.Y.Offset * k
			end
			if px then
				return node, grown(rectOf(node :: GuiObject), math.max(0, px) / 2, math.max(0, py) / 2)
			end
		end
		node = parent
	end
	return nil, nil
end

-- Ce que voit Motion.cardOf : la carte de liste qui contient le bouton (sous une ScrollingFrame), ou nil.
local function drawsFrame(object: GuiObject): boolean
	if object.BackgroundTransparency < 1 then
		return true
	end
	local stroke = object:FindFirstChildOfClass("UIStroke")
	if stroke and stroke.Enabled and stroke.Transparency < 1 then
		return true
	end
	if object:IsA("ImageLabel") or object:IsA("ImageButton") then
		return (object :: any).Image ~= "" and (object :: any).ImageTransparency < 1
	end
	return false
end

local function cardOf(button: GuiObject): GuiObject?
	local found, last = nil, nil
	local current = button.Parent
	while current ~= nil and not current:IsA("LayerCollector") do
		if current:IsA("ScrollingFrame") then
			return found or last
		end
		if current:IsA("GuiObject") then
			last = current
			if found == nil and drawsFrame(current) then
				found = current
			end
		end
		current = current.Parent
	end
	return nil
end

-- Même calcul que Motion.fitLimit : la plus grande échelle (UIScale autour de l'AnchorPoint) qui garde `r` dans la carte.
local function fitLimit(button: GuiObject, r, card: GuiObject): number?
	local inset = HOVERFIT_INSET
	local stroke = button:FindFirstChildOfClass("UIStroke")
	if stroke and stroke.Enabled and stroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
		inset += stroke.Thickness
	end
	local c = rectOf(card)
	local anchor = button.AnchorPoint
	local best = math.huge
	local function axis(pivot, a, length, low, high)
		if a > 0 then
			best = math.min(best, (pivot - low) / (a * length))
		end
		if a < 1 then
			best = math.min(best, (high - pivot) / ((1 - a) * length))
		end
	end
	axis(r.x + r.w * anchor.X, anchor.X, r.w, c.x + inset, c.x + c.w - inset)
	axis(r.y + r.h * anchor.Y, anchor.Y, r.h, c.y + inset, c.y + c.h - inset)
	return if best < math.huge then best else nil
end

------------------------------------------------------------------------------------------------------------------------
-- Mesure à une taille : rectangle visuel, échelle, coupe, limites de croissance (par côté, en px)
------------------------------------------------------------------------------------------------------------------------

local function analyze(snap, t: GuiObject, targetSet, touch)
	local frame = snap.frame
	local V = rectOf(t)
	local item, bound = itemBound(t, frame)
	local info = {
		V = V,
		k = scaleOf(t, frame),
		scroll = scrollOf(t, frame),
		lim = { x = math.huge, y = math.huge },
		why = { x = nil, y = nil },
		pre = {},
		groupKey = nil,
		main = nil,
	}
	local function limit(axis: string, value: number, why: string)
		value = math.max(0, value)
		if value < info.lim[axis] then
			info.lim[axis] = value
			info.why[axis] = why
		end
	end
	info.needX = math.max(0, MIN_W - V.w)
	info.needY = math.max(0, MIN_H - V.h)
	local parent = t.Parent
	local list = listInfo(parent)
	info.laidOut = list ~= nil
	if list then
		local main = if list.horizontal then "x" else "y"
		local cross = if list.horizontal then "y" else "x"
		info.main = main
		if not list.crossCenter then
			limit(cross, 0, "rangée UIListLayout alignée en haut ou en bas")
		end
		local members, allTargets = {}, true
		for _, child in parent:GetChildren() do
			if child:IsA("GuiObject") and child.Visible then
				table.insert(members, child)
				if not targetSet[child] or child:FindFirstChildOfClass("UIFlexItem") then
					allTargets = false
				end
			end
		end
		if not list.mainCenter then
			limit(main, 0, "rangée UIListLayout alignée sur un bord (les icônes bougeraient)")
		elseif not allTargets then
			limit(main, 0, "rangée UIListLayout partagée avec d'autres éléments")
		else
			table.sort(members, function(a, b)
				local ra, rb = rectOf(a), rectOf(b)
				return if main == "x" then ra.x < rb.x else ra.y < rb.y
			end)
			local gap = math.huge
			for i = 2, #members do
				local a, b = rectOf(members[i - 1]), rectOf(members[i])
				gap = math.min(gap, if main == "x" then b.x - a.x - a.w else b.y - a.y - a.h)
			end
			if gap < math.huge then
				limit(main, gap / 2, "Padding de la rangée")
			end
			info.groupKey = keyOf(list.layout, frame)
		end
	end
	if bound then
		local why = `carte {pathOf(item, frame)} (copies voisines)`
		limit("x", math.min(V.x - bound.x, bound.x + bound.w - V.x - V.w), why)
		limit("y", math.min(V.y - bound.y, bound.y + bound.h - V.y - V.h), why)
	end
	local planX = ceilEven(info.needX / info.k) * info.k / 2
	local planY = ceilEven(info.needY / info.k) * info.k / 2
	for _, n in touch do
		if n == t or isRelated(t, n) then
			continue
		end
		local raw = rectOf(n)
		if sameRect(V, raw, 0.5) then
			continue -- jumeau (Template et Preview_1 au même endroit)
		end
		-- même contenu défilant : comparés sans la coupe de leur ScrollingFrame ; sinon, comme à l'écran
		local stop = if info.scroll ~= nil and scrollOf(n, frame) == info.scroll then info.scroll else nil
		local E = inter(inter(raw, clipOf(n, frame, stop)), clipOf(t, frame, stop))
		if E == nil then
			continue -- hors de portée (coupé)
		end
		local gx = math.max(E.x - V.x - V.w, V.x - E.x - E.w)
		local gy = math.max(E.y - V.y - V.h, V.y - E.y - E.h)
		if gx < 0 and gy < 0 then
			table.insert(info.pre, pathOf(n, frame))
			continue
		end
		local share = if targetSet[n] then 0.5 else 1
		local why = `voisin {pathOf(n, frame)}`
		if gy < 0 then
			limit("x", gx * share, why)
		elseif gx < 0 then
			limit("y", gy * share, why)
		elseif planX <= gx * share + 1e-6 or planY <= gy * share + 1e-6 then
			-- en diagonale : un des deux sens reste séparé
		elseif gx >= gy then
			limit("x", gx * share, why)
		else
			limit("y", gy * share, why)
		end
	end
	return info
end

------------------------------------------------------------------------------------------------------------------------
-- Un écran
------------------------------------------------------------------------------------------------------------------------

local function say(text: string)
	print(text)
end

local summary = { full = {}, tall = {}, short = {}, skipped = {}, failed = {}, applied = 0, screens = 0 }

local function sizeLabel(s: number): string
	return `{SIZES[s][1]}×{SIZES[s][2]}`
end

local function processScreen(screen: ScreenGui, rule)
	local global = screen.ZIndexBehavior == Enum.ZIndexBehavior.Global
	summary.screens += 1
	say(`\n== {screen.Name} ({if global then "Global" else "Sibling"}) ==`)

	-- 1. Mesure aux deux tailles et plan
	local entries = {} -- key -> entry
	local order = {}
	for s, size in SIZES do
		local snap = snapshot(screen, rule, size[1], size[2])
		local targetSet = {}
		for key, t in snap.targets do
			local entry = entries[key]
			if entry == nil then
				entry = { key = key, path = pathOf(t, snap.frame), infos = {}, skip = nil }
				entries[key] = entry
				table.insert(order, key)
			end
			entry.skip = entry.skip or skipReason(t, snap.frame, global)
		end
		for key, t in snap.targets do
			if entries[key].skip == nil then
				targetSet[t] = true
			end
		end
		local touch = touchables(snap.frame, targetSet)
		for key, t in snap.targets do
			local entry = entries[key]
			if entry.skip == nil then
				entry.infos[s] = analyze(snap, t, targetSet, touch)
				if s == 1 then
					entry.anchor = t.AnchorPoint
					entry.skin = selfDrawn(t)
					if global then
						entry.skinZ = t.ZIndex
					else
						local low = math.huge
						for _, child in t:GetChildren() do
							if child:IsA("GuiObject") then
								low = math.min(low, child.ZIndex)
							end
						end
						entry.skinZ = if low == math.huge then t.ZIndex elseif low > 1 then low - 1 else low
					end
				end
			end
		end
		snap.holder:Destroy()
	end
	table.sort(order, function(a, b)
		return entries[a].path < entries[b].path
	end)

	local groups = {} -- clé du UIListLayout -> { main, members }
	for _, key in order do
		local entry = entries[key]
		if entry.skip then
			continue
		end
		local need = { x = 0, y = 0 }
		local lim = { x = 1e8, y = 1e8 }
		local why = { x = nil, y = nil }
		local small = false
		for s = 1, #SIZES do
			local info = entry.infos[s]
			if info == nil then
				entry.skip = "absent à une des tailles"
				break
			end
			small = small or info.needX > 0 or info.needY > 0
			need.x = math.max(need.x, ceilEven(info.needX / info.k))
			need.y = math.max(need.y, ceilEven(info.needY / info.k))
			for _, axis in { "x", "y" } do
				local l = floorEven(2 * info.lim[axis] / info.k)
				if l < lim[axis] then
					lim[axis] = l
					why[axis] = info.why[axis]
				end
			end
		end
		if entry.skip then
			continue
		end
		entry.need, entry.lim, entry.why = need, lim, why
		entry.small = small
		entry.d = { x = math.min(need.x, lim.x), y = math.min(need.y, lim.y) }
		local info = entry.infos[1]
		entry.laidOut = info.laidOut
		if info.groupKey then
			local gkey = info.groupKey
			local g = groups[gkey]
			if g == nil then
				g = { main = info.main, members = {} }
				groups[gkey] = g
			end
			table.insert(g.members, entry)
			entry.groupKey = gkey
		end
	end
	-- Rangée centrée : même croissance pour tous dans le sens de la rangée (le Padding baisse d'autant).
	for gkey, g in groups do
		local need, lim = 0, 1e8
		for _, entry in g.members do
			need = math.max(need, entry.need[g.main])
			lim = math.min(lim, entry.lim[g.main])
		end
		g.d = math.min(need, lim)
		for _, entry in g.members do
			entry.d[g.main] = g.d
		end
	end
	-- Position entière : (AnchorPoint - 0,5) × D doit tomber sur un pixel entier.
	for _, key in order do
		local entry = entries[key]
		if entry.skip or entry.laidOut then
			continue
		end
		for _, axis in { "x", "y" } do
			local a = if axis == "x" then entry.anchor.X else entry.anchor.Y
			local d = entry.d[axis]
			while d > 0 and math.abs((a - 0.5) * d - math.round((a - 0.5) * d)) > 1e-6 do
				d -= 2
			end
			if d < entry.d[axis] then
				entry.d[axis] = d
				entry.why[axis] = `AnchorPoint {a} (position au demi-pixel)`
			end
		end
	end
	local plans = {}
	for _, key in order do
		local entry = entries[key]
		if entry.skip == nil and (entry.d.x > 0 or entry.d.y > 0) then
			plans[key] = {
				dx = entry.d.x,
				dy = entry.d.y,
				sx = if entry.laidOut then 0 else math.round((entry.anchor.X - 0.5) * entry.d.x),
				sy = if entry.laidOut then 0 else math.round((entry.anchor.Y - 0.5) * entry.d.y),
				laidOut = entry.laidOut,
				skin = entry.skin,
				skinZ = entry.skinZ,
			}
		end
	end

	-- 2. Contrôle sur une copie neuve à chaque taille : appliquer, remesurer, comparer
	local outsideAny = false
	for s, size in SIZES do
		local snap = snapshot(screen, rule, size[1], size[2])
		local frame = snap.frame
		local before = measureAll(frame)
		local targetSet, byInst = {}, {}
		for key, t in snap.targets do
			if entries[key] and entries[key].skip == nil then
				targetSet[t] = true
				byInst[t] = entries[key]
			end
		end
		-- zone touchable de `n` vue depuis `t` (même règle que analyze)
		local function seen(n, t, r)
			local mine = scrollOf(t, frame)
			local stop = if mine ~= nil and scrollOf(n, frame) == mine then mine else nil
			return inter(r, clipOf(n, frame, stop)), stop
		end
		local hoverBefore = {}
		for key, plan in plans do
			local t = snap.targets[key]
			local card = t and cardOf(t)
			if card then
				hoverBefore[key] = fitLimit(t, rectOf(t), card)
			end
		end
		for key, plan in plans do
			local t = snap.targets[key]
			if t then
				applyObject(t, plan)
			end
		end
		for gkey, g in groups do
			if g.d > 0 then
				local layout = resolve(frame, gkey)
				if layout and layout:IsA("UIListLayout") then
					applyLayout(layout, g.d)
				end
			end
		end
		task.wait(SETTLE)
		local after = measureAll(frame)
		-- Écart visuel : chaque GuiObject d'avant doit être au même endroit (le bouton lui-même excepté)
		local outside = {}
		for node, r0 in before do
			if byInst[node] and plans[byInst[node].key] then
				continue
			end
			local r1 = after[node]
			if r1 == nil then
				continue
			end
			local dev = rectDev(r0, r1)
			if dev > TOL then
				local owner = nil
				local walk: Instance? = node.Parent
				while walk ~= nil and walk ~= frame do
					if byInst[walk] then
						owner = byInst[walk]
						break
					end
					walk = walk.Parent
				end
				if owner == nil and node.Parent then
					for _, sibling in node.Parent:GetChildren() do
						if byInst[sibling] and plans[byInst[sibling].key] then
							owner = byInst[sibling]
							break
						end
					end
				end
				if owner then
					owner.dev = math.max(owner.dev or 0, dev)
					owner.devWhat = owner.devWhat or pathOf(node, frame)
				else
					table.insert(outside, `{pathOf(node, frame)} ({fmt(dev)} px)`)
				end
			end
		end
		for key, plan in plans do
			local t = snap.targets[key]
			local entry = entries[key]
			if t == nil then
				continue
			end
			local r0, r1 = before[t], after[t]
			entry.results = entry.results or {}
			local res = {}
			if plan.skin then
				local skin = t:FindFirstChild(SKIN)
				local dev = if skin then rectDev(after[skin] or rectOf(skin), r0) else math.huge
				if dev > TOL then
					entry.dev = math.max(entry.dev or 0, dev)
					entry.devWhat = entry.devWhat or SKIN
				end
				-- SheenFx : le fond trouvé en premier doit être le TouchSkin
				local host = nil
				for _, child in t:GetChildren() do
					if child:IsA("GuiObject") and not child:IsA("GuiButton") and not child:IsA("TextLabel")
						and not child:IsA("TextBox") and child.BackgroundTransparency < 1
						and child.Size.X.Scale >= 0.8 and child.Size.Y.Scale >= 0.8 then
						host = child
						break
					end
				end
				if host ~= nil and host.Name ~= SKIN then
					entry.sheen = `reflet SheenFx : irait sur {host.Name} au lieu du TouchSkin`
				end
			end
			res.zone = inter(r1, clipOf(t, frame, scrollOf(t, frame)))
			local card = cardOf(t)
			if card and hoverBefore[key] then
				res.hover = { hoverBefore[key], fitLimit(t, r1, card) }
			end
			entry.results[s] = res
		end
		-- Recouvrements après : zone agrandie (coupée) contre chaque autre zone
		local touchAfter = touchables(frame, targetSet)
		for key, plan in plans do
			local t = snap.targets[key]
			local entry = entries[key]
			if t == nil or entry.results == nil or entry.results[s] == nil then
				continue
			end
			local r1 = after[t]
			for _, n in touchAfter do
				if n == t or isRelated(t, n) or (before[n] and sameRect(before[t], before[n], 0.5)) then
					continue
				end
				local other, stop = seen(n, t, rectOf(n))
				local hit = inter(inter(r1, clipOf(t, frame, stop)), other)
				if hit and hit.w * hit.h > 0.5 then
					local was = inter(inter(before[t], clipOf(t, frame, stop)), if before[n] then seen(n, t, before[n]) else nil)
					if was == nil or was.w * was.h <= 0.5 then
						entry.overlaps = entry.overlaps or {}
						entry.overlaps[pathOf(n, frame)] = true
					end
				end
			end
		end
		if #outside > 0 then
			outsideAny = true
			say(`  ! {sizeLabel(s)} : écart hors des boutons : {table.concat(outside, ", ")}`)
			for key in plans do
				entries[key].blocked = "écart visuel hors des boutons dans cet écran"
			end
		end
		snap.holder:Destroy()
	end

	-- 3. Bilan, bouton par bouton
	local okKeys = {}
	for _, key in order do
		local entry = entries[key]
		if entry.skip then
			say(`  - {entry.path} : non traité ({entry.skip})`)
			table.insert(summary.skipped, `{screen.Name}.{entry.path} ({entry.skip})`)
			continue
		end
		local plan = plans[key]
		local parts = {}
		for s = 1, #SIZES do
			local info = entry.infos[s]
			local res = entry.results and entry.results[s]
			local zone = if res and res.zone then res.zone elseif res then { w = 0, h = 0 } else info.V
			table.insert(parts, `{sizeLabel(s)} : visuel {fmt(info.V.w)}×{fmt(info.V.h)} -> toucher {fmt(zone.w)}×{fmt(zone.h)}`)
		end
		local line = `  - {entry.path} : {table.concat(parts, " ; ")}`
		if not entry.small and plan == nil then
			say(line .. " (déjà 44 × 44 ou plus : rien)")
			continue
		end
		if plan == nil then
			line ..= " ; rien d'appliqué"
		else
			line ..= ` ; +{plan.dx}×{plan.dy} (Offset)`
			if plan.skin then
				line ..= ", dessin dans TouchSkin"
			end
			if entry.groupKey and groups[entry.groupKey].d > 0 then
				line ..= `, Padding de la rangée -{groups[entry.groupKey].d}`
			end
		end
		local limits = {}
		for _, axis in { "x", "y" } do
			if entry.d[axis] < entry.need[axis] and entry.why[axis] then
				table.insert(limits, `{if axis == "x" then "largeur" else "hauteur"} limitée par {entry.why[axis]}`)
			end
		end
		if #limits > 0 then
			line ..= " ; " .. table.concat(limits, " ; ")
		end
		local pre = entry.infos[1].pre
		if #pre > 0 then
			line ..= ` ; déjà recouvert avant : {table.concat(pre, ", ")}`
		end
		local bad = nil
		if entry.dev and entry.dev > TOL then
			bad = `écart visuel {fmt(entry.dev)} px ({entry.devWhat})`
		elseif entry.overlaps then
			local names = {}
			for name in entry.overlaps do
				table.insert(names, name)
			end
			table.sort(names)
			bad = `recouvre {table.concat(names, ", ")}`
		elseif entry.sheen then
			bad = entry.sheen
		elseif entry.blocked then
			bad = entry.blocked
		end
		if plan then
			line ..= if bad then ` ; REFUSÉ : {bad}` else " ; écart visuel 0, aucun recouvrement"
			for s = 1, #SIZES do
				local res = entry.results and entry.results[s]
				if res and res.hover and res.hover[2] and res.hover[1] and res.hover[2] < res.hover[1] - 0.005 and res.hover[2] < 1.2 then
					line ..= ` ; HoverFit {sizeLabel(s)} : survol plafonné à ×{string.format("%.2f", res.hover[2])} au lieu de ×{string.format("%.2f", res.hover[1])}`
				end
			end
		end
		say(line)
		local label = `{screen.Name}.{entry.path}`
		if plan and bad then
			table.insert(summary.failed, `{label} ({bad})`)
		elseif plan then
			okKeys[key] = true
			local full, tall = true, true
			for s = 1, #SIZES do
				local res = entry.results and entry.results[s]
				local zone = (res and res.zone) or { w = 0, h = 0 }
				full = full and zone.w >= MIN_W - TOL and zone.h >= MIN_H - TOL
				tall = tall and zone.h >= MIN_H - TOL
			end
			if full then
				table.insert(summary.full, label)
			elseif tall then
				table.insert(summary.tall, label)
			else
				table.insert(summary.short, label)
			end
		else
			table.insert(summary.short, label)
		end
	end
	-- Une rangée centrée ne s'écrit que si tous ses boutons passent (Padding commun).
	for gkey, g in groups do
		for _, entry in g.members do
			if g.d > 0 and not okKeys[entry.key] then
				for _, other in g.members do
					if okKeys[other.key] then
						okKeys[other.key] = nil
						table.insert(summary.failed, `{screen.Name}.{other.path} (rangée : {entry.path} refusé)`)
					end
				end
				g.blocked = true
				break
			end
		end
	end
	if outsideAny then
		say(`  ! écart hors des boutons : rien n'est écrit dans {screen.Name}`)
		return
	end

	-- 4. Écriture (seulement hors DRY_RUN) : sur l'écran remis à zéro, mêmes opérations, mêmes boutons
	if DRY_RUN then
		return
	end
	local any = false
	for key in okKeys do
		any = true
		break
	end
	if not any then
		return
	end
	local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
	local folder = backups:FindFirstChild(BACKUP_NAME) or Instance.new("Folder")
	folder.Name = BACKUP_NAME
	folder.Parent = backups
	if folder:FindFirstChild(screen.Name) == nil then
		local copy = screen:Clone()
		copy.Enabled = false
		copy.Parent = folder
	end
	for key in okKeys do
		local t = resolve(screen, key)
		if t and t:IsA("GuiObject") then
			applyObject(t, plans[key])
			summary.applied += 1
		else
			say(`  ! {entries[key].path} introuvable dans l'écran : pas écrit`)
		end
	end
	for gkey, g in groups do
		if g.d > 0 and not g.blocked then
			local layout = resolve(screen, gkey)
			if layout and layout:IsA("UIListLayout") then
				applyLayout(layout, g.d)
			end
		end
	end
end

------------------------------------------------------------------------------------------------------------------------
-- Lancement
------------------------------------------------------------------------------------------------------------------------

for _, old in StarterGui:GetChildren() do
	if old.Name == HOLDER_NAME then
		old:Destroy() -- reste d'un passage interrompu
	end
end

local recording = nil
if not DRY_RUN or REVERT then
	recording = ChangeHistoryService:TryBeginRecording("Zones de toucher 44 px")
end

print(`[zones_toucher_44px] {if REVERT then "REVERT" elseif DRY_RUN then "DRY_RUN : rien n'est écrit" else "écriture"} ; place {game.PlaceId}`)

local ok, err = pcall(function()
	for _, name in SCREENS do
		local screen = StarterGui:FindFirstChild(name)
		if screen == nil or not screen:IsA("ScreenGui") then
			continue
		end
		if REVERT then
			local count = if DRY_RUN then 0 else revertTree(screen)
			say(`{name} : {if DRY_RUN then "DRY_RUN, rien défait" else `{count} bouton(s) remis`}`)
			continue
		end
		if not DRY_RUN then
			local count = revertTree(screen)
			if count > 0 then
				say(`{name} : passage précédent défait ({count} bouton(s))`)
			end
		end
		processScreen(screen, RULES[string.gsub(name, "_F2R$", "")])
	end
end)

for _, old in StarterGui:GetChildren() do
	if old.Name == HOLDER_NAME then
		old:Destroy()
	end
end
if recording then
	ChangeHistoryService:FinishRecording(recording, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
end
if not ok then
	error(`[zones_toucher_44px] arrêt : {err}`)
end

if not REVERT then
	say("\n== Résumé ==")
	say(`écrans lus : {summary.screens}`)
	say(`zone >= 44 × 44 aux deux tailles : {#summary.full} {if #summary.full > 0 then "(" .. table.concat(summary.full, ", ") .. ")" else ""}`)
	say(`44 de haut mais moins de 44 de large : {#summary.tall} {if #summary.tall > 0 then "(" .. table.concat(summary.tall, ", ") .. ")" else ""}`)
	say(`moins de 44 de haut (voisin, rangée ou coupe) : {#summary.short} {if #summary.short > 0 then "(" .. table.concat(summary.short, ", ") .. ")" else ""}`)
	say(`refusés au contrôle : {#summary.failed} {if #summary.failed > 0 then "(" .. table.concat(summary.failed, " ; ") .. ")" else ""}`)
	say(`non traités : {#summary.skipped} {if #summary.skipped > 0 then "(" .. table.concat(summary.skipped, " ; ") .. ")" else ""}`)
	if DRY_RUN then
		say("DRY_RUN : rien n'a été écrit.")
	elseif summary.applied == 0 then
		say("rien n'a été écrit (aucun bouton n'a passé le contrôle).")
	else
		say(`écrit : {summary.applied} bouton(s) ; sauvegarde ServerStorage/MapBackups/{BACKUP_NAME} ; faire save_place et une ligne dans docs/claude/journal-studio.md.`)
	end
end
