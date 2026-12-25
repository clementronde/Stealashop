-- Banc annonces2512 : compléments du faux Roblox (collé après hautecran/pre.luau : voit ses locales).
-- Téléphones à encoche (NOTCH : px pris à gauche, à droite, en bas), listes à droite avec marges, services de l'appareil.
SMALL_SIZES = { pc = { 1920, 1080 }, tel = { 844, 390 }, petit = { 667, 375 }, encoche = { 844, 390 }, tablette = { 1180, 820 }, tele = { 1920, 1080 } }
NOTCH = if SIZE == "encoche" then { L = 47, R = 47, B = 21 } else { L = 0, R = 0, B = 0 }
local SHAPE = Vector2.new(SMALL_SIZES[SIZE][1], SMALL_SIZES[SIZE][2])
TOUCH = SIZE == "tel" or SIZE == "petit" or SIZE == "encoche" or SIZE == "tablette"
function setShape() SCREEN_SIZE = SHAPE end

ISA.UIPadding = { "UIComponent" }
PROPS.UIPadding = { PaddingLeft = UDim.new(0, 0), PaddingRight = UDim.new(0, 0), PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 0) }
for k, v in { FillDirection = "Enum.FillDirection.Horizontal", HorizontalAlignment = "Enum.HorizontalAlignment.Center", VerticalAlignment = "Enum.VerticalAlignment.Center", SortOrder = "Enum.SortOrder.LayoutOrder" } do
	PROPS.UIListLayout[k] = v
end
PROPS.TextLabel.TextSize, PROPS.TextLabel.TextWrapped, PROPS.TextLabel.LineHeight = 14, false, 1
PROPS.ImageLabel.ScaleType = "Enum.ScaleType.Stretch"
PROPS.UIStroke.LineJoinMode = "Enum.LineJoinMode.Miter"
Font.new = function(...) return { ... } end
do -- UDim2.new(UDim, UDim)
	local four = UDim2.new
	UDim2.new = function(a, b, c, d)
		if type(a) == "table" then return four(a.Scale, a.Offset, b.Scale, b.Offset) end
		return four(a, b, c, d)
	end
end
for _, name in { "SelectionGained", "SelectionLost" } do EVENTS[name] = true end

do
	local plain = rectOf
	rectOf = function(inst)
		if rawget(inst, "_class") == "ScreenGui" then
			local x, y, w, h, f = plain(inst)
			return x, y, w - NOTCH.L - NOTCH.R, h - NOTCH.B, f
		end
		local parent = rawget(inst, "_parent")
		local list = if parent and isA(parent, "GuiBase2d") then childOf(parent, "UIListLayout") else nil
		if list == nil or rawget(list, "_props").HorizontalAlignment ~= "Enum.HorizontalAlignment.Right" then
			return plain(inst)
		end
		-- La liste des pastilles : en bas à droite de son cadre, moins ses marges ; le plus grand LayoutOrder à droite.
		local px, py, pw, ph, f = rectOf(parent)
		local pad = childOf(parent, "UIPadding")
		local right, bottom = 0, 0
		if pad then
			local p = rawget(pad, "_props")
			right, bottom = p.PaddingRight.Scale * pw + p.PaddingRight.Offset, p.PaddingBottom.Scale * ph + p.PaddingBottom.Offset
		end
		local row = {}
		for _, child in rawget(parent, "_children") do
			if isA(child, "GuiObject") and child.Visible then table.insert(row, child) end
		end
		table.sort(row, function(a, b) return a.LayoutOrder > b.LayoutOrder end)
		local x = px + pw - right
		for _, child in row do
			local w, h = sizeIn(child, pw, ph, f)
			if child == inst then return x - w, py + ph - bottom - h, w, h, f * ownScale(inst) end
			x -= w + rawget(list, "_props").Padding.Offset * f
		end
		return px, py, 0, 0, f
	end
end

INPUT = { TouchEnabled = TOUCH, KeyboardEnabled = not TOUCH, PreferredInput = if TOUCH then "Enum.PreferredInput.Touch" else "Enum.PreferredInput.KeyboardAndMouse", GetPropertyChangedSignal = function() return newSignal() end, LastInputTypeChanged = newSignal(), InputBegan = newSignal(), InputEnded = newSignal(), GamepadEnabled = false }
GUI_SERVICE.ReducedMotionEnabled = false
GUI_SERVICE.IsTenFootInterface = function() return SIZE == "tele" end
GUI_SERVICE.GetInsetArea = function()
	return { Min = Vector2.new(-NOTCH.L, -BAR), Max = Vector2.new(SCREEN_SIZE.X - NOTCH.L, SCREEN_SIZE.Y - BAR), Width = SCREEN_SIZE.X, Height = SCREEN_SIZE.Y }
end
for side, old in table.clone(games) do
	games[side] = {
		GameId = 10774974820, PlaceId = 131580149465482,
		GetService = function(_, name)
			return if name == "UserInputService" then INPUT else old:GetService(name)
		end,
	}
end
