-- Banc hautecran : compléments du faux Roblox (collé après hautlibre/pre.luau : voit les locales de stubs.luau).
-- Mise en page : UIScale (le sien et ceux de ses parents), proportions, tailles limites, RelativeYY, listes centrées, et l'écran qui
-- commence sous la barre de Roblox (58 px) quand IgnoreGuiInset est faux.
BAR = 58
ISA.CanvasGroup = { "GuiObject", "GuiBase2d" }
PROPS.CanvasGroup = guiProps({ GroupTransparency = 0, LayoutOrder = 0 })
for _, class in { "Frame", "TextLabel", "TextButton", "ImageLabel", "ImageButton", "CanvasGroup" } do
	PROPS[class].SizeConstraint = "Enum.SizeConstraint.RelativeXY"
	PROPS[class].LayoutOrder = PROPS[class].LayoutOrder or 0
	PROPS[class].AutomaticSize = "Enum.AutomaticSize.None"
end
PROPS.ImageLabel.ImageRectOffset, PROPS.ImageLabel.ImageRectSize = 0, 0
PROPS.UIGradient.Transparency = 0
PROPS.UISizeConstraint.MinSize, PROPS.UISizeConstraint.MaxSize = Vector2.new(0, 0), Vector2.new(1e9, 1e9)
PROPS.UIListLayout.Padding = { Scale = 0, Offset = 0 }
PROPS.ScreenGui.DisplayOrder = PROPS.ScreenGui.DisplayOrder or 0
PROPS.ScreenGui.ScreenInsets = "Enum.ScreenInsets.DeviceSafeInsets"
PROPS.ScreenGui.ZIndexBehavior = "Enum.ZIndexBehavior.Sibling"
PROPS.Camera.ViewportSize = SCREEN_SIZE
PROPS.UIListLayout.AbsoluteContentSize = Vector2.new(0, 0)
do
	local MT = { __type = "ColorSequence" }
	ColorSequence = { new = function(...) return setmetatable({ Keypoints = { ... } }, MT) end }
end
local function childOf(inst, class)
	for _, child in rawget(inst, "_children") do
		if rawget(child, "_class") == class then return child end
	end
	return nil
end
local function ownScale(inst)
	local scale = childOf(inst, "UIScale")
	return if scale then rawget(scale, "_props").Scale else 1
end
local function limited(inst, w, h) -- sans échelle
	local ratio, limit = childOf(inst, "UIAspectRatioConstraint"), childOf(inst, "UISizeConstraint")
	local function fit(x, y)
		if ratio == nil then return x, y end
		local r = rawget(ratio, "_props").AspectRatio
		if x / r <= y then return x, x / r end
		return y * r, y
	end
	w, h = fit(w, h)
	if limit then
		local low, high = rawget(limit, "_props").MinSize, rawget(limit, "_props").MaxSize
		w, h = fit(math.min(w, high.X), math.min(h, high.Y))
		w, h = math.max(w, low.X), math.max(h, low.Y)
	end
	return w, h
end
local rectOf
local function sizeIn(inst, pw, ph, f) -- taille dessinée dans un parent de pw × ph ; f : échelle des parents
	local props = rawget(inst, "_props")
	local size = props.Size
	local bx, by = pw, ph
	if props.SizeConstraint == "Enum.SizeConstraint.RelativeYY" then bx = ph end
	local w, h = limited(inst, (bx * size.X.Scale) / f + size.X.Offset, (by * size.Y.Scale) / f + size.Y.Offset)
	local own = ownScale(inst)
	return w * f * own, h * f * own
end
function rectOf(inst) -- x, y, largeur, hauteur, échelle pour ses enfants
	if rawget(inst, "_class") == "ScreenGui" then
		if rawget(inst, "_props").IgnoreGuiInset then return 0, -BAR, SCREEN_SIZE.X, SCREEN_SIZE.Y, 1 end
		return 0, 0, SCREEN_SIZE.X, SCREEN_SIZE.Y - BAR, 1
	end
	local parent = rawget(inst, "_parent")
	if parent == nil or not isA(parent, "GuiBase2d") then
		local size = rawget(inst, "_props").Size
		return 0, 0, size.X.Offset, size.Y.Offset, 1
	end
	local px, py, pw, ph, f = rectOf(parent)
	local w, h = sizeIn(inst, pw, ph, f)
	local props = rawget(inst, "_props")
	local list = childOf(parent, "UIListLayout")
	if list then
		local row, gap, total = {}, rawget(list, "_props").Padding.Offset * f, 0
		for _, child in rawget(parent, "_children") do
			if isA(child, "GuiObject") and (child.Visible or child == inst) then table.insert(row, child) end
		end
		table.sort(row, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		local x = 0
		for _, child in row do
			local cw = sizeIn(child, pw, ph, f)
			if child == inst then x = total end
			total += cw + gap
		end
		return px + pw / 2 - (total - gap) / 2 + x, py + ph / 2 - h / 2, w, h, f * ownScale(inst)
	end
	local anchor, at = props.AnchorPoint, props.Position
	return px + pw * at.X.Scale + at.X.Offset * f - anchor.X * w, py + ph * at.Y.Scale + at.Y.Offset * f - anchor.Y * h, w, h, f * ownScale(inst)
end
absSize = function(inst)
	local _, _, w, h = rectOf(inst)
	return v2(w, h)
end
absPos = function(inst)
	local x, y = rectOf(inst)
	return v2(x, y)
end
-- Attributs : AttributeChanged (Workspace, joueur) en plus du signal par attribut.
EVENTS.AttributeChanged = true
do
	local plain = Methods.SetAttribute
	function Methods.SetAttribute(self, name, value)
		local before = rawget(self, "_attrs")[name]
		plain(self, name, value)
		if before ~= value then self.AttributeChanged:Fire(name) end
	end
	function Methods.GetAttributes(self) return table.clone(rawget(self, "_attrs")) end
	function Methods.FindFirstAncestorWhichIsA(self, class)
		local node = rawget(self, "_parent")
		while node and not isA(node, class) do node = rawget(node, "_parent") end
		return node
	end
end
PRELOADED = {}
CONTENT = { PreloadAsync = function(_, list) for _, image in list do PRELOADED[image] = true end end }
GUI_SERVICE = {
	TopbarInset = { Min = Vector2.new(0, 0), Max = Vector2.new(1280, 58) },
	GetInsetArea = function() return { Min = Vector2.new(0, -BAR), Max = Vector2.new(SCREEN_SIZE.X, SCREEN_SIZE.Y - BAR), Width = SCREEN_SIZE.X, Height = SCREEN_SIZE.Y } end,
	IsTenFootInterface = function() return false end,
	GetPropertyChangedSignal = function() return newSignal() end,
}
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			return if name == "GuiService" then GUI_SERVICE elseif name == "ContentProvider" then CONTENT else old:GetService(name)
		end,
	}
end
for _, class in { "Frame", "TextLabel", "ImageLabel" } do PROPS[class].BorderSizePixel = 1 end
do -- courbes de plus que ext-motion
	local more = {
		["Enum.EasingStyle.Quint"] = function(u) return u ^ 5 end,
		["Enum.EasingStyle.Sine"] = function(u) return 1 - math.cos(u * math.pi / 2) end,
	}
	local plain = EASE
	function EASE(style, direction, u)
		local f = more[style]
		if f == nil then return plain(style, direction, u) end
		if direction == "Enum.EasingDirection.In" then return f(u) end
		if direction == "Enum.EasingDirection.Out" then return 1 - f(1 - u) end
		return if u < 0.5 then f(2 * u) / 2 else 1 - f(2 * (1 - u)) / 2
	end
end
