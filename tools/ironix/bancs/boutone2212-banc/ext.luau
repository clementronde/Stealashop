-- Ajouts au faux Roblox d'a300 (inséré avant la table EVENTS : PROPS et les types sont encore des locales visibles).
do
	local V2 = getmetatable(Vector2.new(0, 0))
	V2.__add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end
	V2.__sub = function(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end
	V2.__mul = function(a, b) return Vector2.new(a.X * b, a.Y * b) end
	V2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
	V2.__index = { Lerp = function(a, b, t) return Vector2.new(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t) end }
	Vector2.zero = Vector2.new(0, 0)
	for _, sample in { UDim2.new(0, 0, 0, 0), UDim2.fromScale(0, 0), UDim2.fromOffset(0, 0) } do
		getmetatable(sample).__eq = function(a, b)
			return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset
		end
	end
	local function extend(class, extra)
		local base = PROPS[class]
		PROPS[class] = function()
			local t = if base then base() else {}
			for k, v in extra do
				t[k] = v
			end
			return t
		end
	end
	local gui = { SizeConstraint = "RelativeXY", AbsolutePosition = Vector2.zero, AbsoluteSize = Vector2.zero, Active = false, Selectable = true }
	for _, class in { "Frame", "ImageLabel", "TextLabel", "TextButton" } do
		extend(class, gui)
	end
	extend("TextLabel", { TextXAlignment = "Center", TextYAlignment = "Center", AutoLocalize = true, RootLocalizationTable = NONE })
	extend("BillboardGui", { ClipsDescendants = true, SizeOffset = Vector2.zero, ZIndexBehavior = "Global", Active = false })
	extend("UICorner", { CornerRadius = UDim.new(0, 8) })
	extend("UIGradient", { Rotation = 0, Transparency = NumberSequence.new(0) })
	extend("ProximityPrompt", {
		ActionText = "Interact", ObjectText = "", Enabled = true, HoldDuration = 0, MaxActivationDistance = 10, RequiresLineOfSight = true,
		KeyboardKeyCode = Enum.KeyCode.E, GamepadKeyCode = Enum.KeyCode.ButtonX, UIOffset = Vector2.zero, ClickablePrompt = false,
		Style = Enum.ProximityPromptStyle.Default, AutoLocalize = true, RootLocalizationTable = NONE,
	})
	UIS = {
		GetStringForKeyCode = function(_, code) return code.Name end,
		GetImageForKeyCode = function(_, code) return "img/" .. code.Name end,
	}
end
