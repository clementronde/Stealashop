---------------------------------------------------------------- ajouts correctifsecrans
-- Vector2 avec opérations (Focus du tuto), JSONDecode (PollState), achats sans effet. Voit les locales de stubs.luau.
local V2MT = { __type = "Vector2" }
V2MT.__index = V2MT
local function vec2(x, y)
	return setmetatable({ X = x, Y = y }, V2MT)
end
V2MT.__add = function(a, b) return vec2(a.X + b.X, a.Y + b.Y) end
V2MT.__sub = function(a, b) return vec2(a.X - b.X, a.Y - b.Y) end
V2MT.__mul = function(a, b)
	if type(a) == "number" then return vec2(a * b.X, a * b.Y) end
	if type(b) == "number" then return vec2(a.X * b, a.Y * b) end
	return vec2(a.X * b.X, a.Y * b.Y)
end
V2MT.__div = function(a, b) return vec2(a.X / b, a.Y / b) end
Vector2 = { new = function(x, y) return vec2(x or 0, y or 0) end, zero = vec2(0, 0), one = vec2(1, 1) }
for _, class in { "ScreenGui", "Frame", "TextLabel", "TextButton", "TextBox" } do
	PROPS[class] = PROPS[class] or {}
	local props = PROPS[class]
	props.AbsolutePosition = vec2(0, 0)
	props.AbsoluteSize = vec2(100, 50)
	props.AnchorPoint = vec2(0, 0)
	if class ~= "ScreenGui" and class ~= "Frame" then
		props.Text = props.Text or ""
	end
end
PROPS.ScreenGui.DisplayOrder = 0
PROPS.ScreenGui.IgnoreGuiInset = true
ISA.TextBox = ISA.TextBox or { "GuiObject" }
PROPS.TextBox.Visible = true
PROPS.UIStroke.Enabled = true
PROPS.UIStroke.Transparency = 0
-- Versions grises de ChanceView, TrainingTiers, GiftController et AdminAnnouncementController : propriétés d'aspect, sans effet ici.
local LOOK = {
	"BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "TextColor3", "TextScaled", "TextSize", "TextWrapped", "Font",
	"TextXAlignment", "TextYAlignment", "TextStrokeTransparency", "TextStrokeColor3", "TextTransparency", "TextTruncate", "RichText",
	"LayoutOrder", "ZIndex", "ClipsDescendants", "AutoButtonColor", "AutomaticSize", "Position", "Size", "Visible", "CanvasSize",
	"AutomaticCanvasSize", "ScrollBarThickness", "ScrollBarImageColor3", "ScrollingDirection", "CanvasPosition", "Rotation",
	"AspectRatio", "DominantAxis", "AspectType", "MinSize", "MaxSize", "MinTextSize", "MaxTextSize", "Padding", "SortOrder",
	"FillDirection", "HorizontalAlignment", "VerticalAlignment", "CornerRadius", "Thickness", "Color", "Transparency", "Enabled",
	"ApplyStrokeMode", "LineJoinMode", "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight", "ResetOnSpawn", "IgnoreGuiInset",
	"ScreenInsets", "ZIndexBehavior", "Image", "ImageColor3", "ImageTransparency", "ScaleType", "CellSize", "CellPadding", "Wraps",
	"AbsoluteSize", "AbsolutePosition", "AnchorPoint", "Text", "Active", "Modal", "Selectable", "LineHeight", "ClearTextOnFocus",
}
for _, class in {
	"ScreenGui", "Frame", "TextLabel", "TextButton", "ScrollingFrame", "ImageLabel", "ImageButton", "UIListLayout", "UIGridLayout", "UIStroke",
	"UICorner", "UIPadding", "UIGradient", "UIAspectRatioConstraint", "UISizeConstraint", "UITextSizeConstraint", "UIScale",
} do
	PROPS[class] = PROPS[class] or {}
	for _, name in LOOK do
		if PROPS[class][name] == nil then
			PROPS[class][name] = if name == "Enabled" or name == "Visible" then true elseif name == "Text" or name == "Image" then "" else 0
		end
	end
end
for _, class in { "ScrollingFrame", "ImageLabel", "ImageButton" } do
	ISA[class] = ISA[class] or { "GuiObject" }
end
PROPS.Workspace = PROPS.Workspace or {}
PROPS.Workspace.CurrentCamera = NONE
UDim = UDim or { new = function(scale, offset) return { Scale = scale or 0, Offset = offset or 0 } end }
JSON = {} -- texte envoyé → table rendue
for side, old in table.clone(games) do
	games[side] = setmetatable({
		GetService = function(_, name)
			if name == "HttpService" then
				return { JSONDecode = function(_, text) return assert(JSON[text], "JSON inconnu") end }
			elseif name == "MarketplaceService" then
				return { PromptProductPurchase = function() end, PromptGamePassPurchase = function() end }
			end
			return old:GetService(name)
		end,
	}, { __index = old })
end
