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
