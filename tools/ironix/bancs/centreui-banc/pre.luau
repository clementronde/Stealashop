-- Banc centreui : géométrie d'écran du faux Roblox (collé après stubs, ext-motion, ext-a60, ext-a75 : voit leurs locales).
-- Un UIScale grossit l'élément autour de son AnchorPoint ; les pixels (Offset) d'un enfant suivent l'échelle de ses parents ;
-- UIAspectRatioConstraint, UISizeConstraint et UIPadding comptent. AbsoluteSize, AbsolutePosition et TextBounds en sortent.
for _, class in { "Frame", "TextLabel", "TextButton", "ImageLabel", "ImageButton" } do
	PROPS[class].AutomaticSize = "Enum.AutomaticSize.None"
	PROPS[class].Selectable = false
	PROPS[class].Rotation = PROPS[class].Rotation or 0
end
PROPS.TextLabel.TextXAlignment = "Enum.TextXAlignment.Center"
PROPS.TextLabel.TextYAlignment = "Enum.TextYAlignment.Center"
PROPS.TextLabel.TextBounds = nil
PROPS.UISizeConstraint = { MaxSize = Vector2.new(1e6, 1e6) }
ISA.UIPadding = { "UIComponent" }
PROPS.UIPadding = { PX = 0, PY = 0 } -- marge en part de la taille, la même des deux côtés
for k, v in { Offset = Vector2.new(0, 0), Color = false } do
	PROPS.UIGradient[k] = v
end
ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
ColorSequence = { new = function(points) return { Keypoints = points } end }
SCREEN = { X = 1920, Y = 1080 }

local function own(inst, class)
	for _, child in rawget(inst, "_children") do
		if rawget(child, "_class") == class then
			return rawget(child, "_props")
		end
	end
	return nil
end
-- { x, y, w, h, s } : coin haut gauche, taille, échelle portée aux enfants. `as` = { anchor, position } : comme si l'élément
-- avait encore ceux-là, à l'échelle 1 (sa place de repos).
function rect(inst, as)
	local class = rawget(inst, "_class")
	if class == "ScreenGui" then
		return { x = 0, y = 0, w = SCREEN.X, h = SCREEN.Y, s = 1 }
	elseif class == "BillboardGui" then
		return { x = 0, y = 0, w = 200, h = 50, s = 1 }
	end
	local parent = rawget(inst, "_parent")
	local p = if parent and rawget(parent, "_props").Size or parent and rawget(parent, "_class") == "ScreenGui" then rect(parent) else { x = 0, y = 0, w = SCREEN.X, h = SCREEN.Y, s = 1 }
	local pad = if parent then own(parent, "UIPadding") else nil
	if pad then
		p = { x = p.x + p.w * pad.PX, y = p.y + p.h * pad.PY, w = p.w * (1 - 2 * pad.PX), h = p.h * (1 - 2 * pad.PY), s = p.s }
	end
	local props = rawget(inst, "_props")
	local w = p.w * props.Size.X.Scale + props.Size.X.Offset * p.s
	local h = p.h * props.Size.Y.Scale + props.Size.Y.Offset * p.s
	local aspect, limit, scale = own(inst, "UIAspectRatioConstraint"), own(inst, "UISizeConstraint"), own(inst, "UIScale")
	if limit then
		w, h = math.min(w, limit.MaxSize.X * p.s), math.min(h, limit.MaxSize.Y * p.s)
	end
	if aspect then
		w, h = math.min(w, h * aspect.AspectRatio), math.min(h, w / aspect.AspectRatio)
	end
	local k = if scale and not as then scale.Scale else 1
	w, h = w * k, h * k
	local anchor, position = if as then as.anchor else props.AnchorPoint, if as then as.position else props.Position
	return {
		x = p.x + p.w * position.X.Scale + position.X.Offset * p.s - anchor.X * w,
		y = p.y + p.h * position.Y.Scale + position.Y.Offset * p.s - anchor.Y * h,
		w = w,
		h = h,
		s = p.s * k,
	}
end
-- Texte : 0,5 × la hauteur de la case par caractère, au plus la largeur.
local function textWidth(inst, r)
	return math.min(0.5 * #rawget(inst, "_props").Text * r.h, r.w)
end
-- Milieu de ce qu'on voit : le texte sans fond collé à gauche ou à droite de sa case, sinon la case.
function middle(inst, as)
	local r, props = rect(inst, as), rawget(inst, "_props")
	local x = r.x + r.w / 2
	if rawget(inst, "_class") == "TextLabel" and props.BackgroundTransparency >= 1 then
		if props.TextXAlignment == "Enum.TextXAlignment.Left" then
			x = r.x + textWidth(inst, r) / 2
		elseif props.TextXAlignment == "Enum.TextXAlignment.Right" then
			x = r.x + r.w - textWidth(inst, r) / 2
		end
	end
	return x, r.y + r.h / 2, r
end
local before = InstanceMT.__index
InstanceMT.__index = function(self, key)
	if key == "AbsoluteSize" and isA(self, "GuiBase2d") then
		local r = rect(self)
		return v2(r.w, r.h)
	elseif key == "AbsolutePosition" and isA(self, "GuiBase2d") then
		local r = rect(self)
		return v2(r.x, r.y)
	elseif key == "TextBounds" then
		local r = rect(self)
		return v2(textWidth(self, r), r.h)
	end
	return before(self, key)
end
-- Quint et Quart (courbes que ext-motion ne simule pas toutes).
local plain = EASE
function EASE(style, direction, u)
	if style == "Enum.EasingStyle.Quint" and direction == "Enum.EasingDirection.Out" then
		return 1 - (1 - u) ^ 5
	end
	return plain(style, direction, u)
end
SOURCES["fake/VfxController.luau"] = [[
return { Escape = function() return nil end }
]]
StarterGuiStub = newInstance("Folder")
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			return if name == "StarterGui" then StarterGuiStub else old:GetService(name)
		end,
	}
end
