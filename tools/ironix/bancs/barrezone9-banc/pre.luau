-- Banc barrezone9 : compléments du faux Roblox (collé après hautecran/pre.luau : voit les locales de stubs.luau).
-- La caméra regarde le joueur : la tête (racine + 3,2 studs) au milieu de l'écran entier, 14 px par stud au téléphone, 39 sur PC.
local PX = if SIZE == "pc" then 39 else 14
LOOK = { away = false } -- away : le joueur est hors de l'image
function Methods.WorldToViewportPoint(_, p)
	return Vector3.new(SCREEN_SIZE.X / 2 + PX * p.X, SCREEN_SIZE.Y / 2 - PX * (p.Y - 6.2), 10), not LOOK.away
end
function Methods.WorldToScreenPoint(self, p)
	local at, on = Methods.WorldToViewportPoint(self, p)
	return Vector3.new(at.X, at.Y - BAR, at.Z), on
end
PROPS.ImageLabel.ScaleType = "Enum.ScaleType.Stretch"
PROPS.Sound.TimePosition = 0
PROPS.TextLabel.TextWrapped, PROPS.TextLabel.TextSize, PROPS.TextLabel.TextStrokeColor3, PROPS.TextLabel.TextYAlignment = false, 14, Color3.new(0, 0, 0), "Enum.TextYAlignment.Center"
ISA.Highlight, PROPS.Highlight = {}, { FillColor = 0, OutlineColor = 0, FillTransparency = 0, OutlineTransparency = 0, DepthMode = 0, Adornee = NONE }
TOUCH = SIZE ~= "pc"
local INPUT = { InputBegan = newSignal(), InputEnded = newSignal(), InputChanged = newSignal(), LastInputTypeChanged = newSignal(), GetPropertyChangedSignal = function() return newSignal() end }
setmetatable(INPUT, { __index = function(_, key)
	if key == "TouchEnabled" then return TOUCH elseif key == "KeyboardEnabled" then return not TOUCH elseif key == "MouseEnabled" then return not TOUCH elseif key == "GamepadEnabled" then return false end
	return nil
end })
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			return if name == "UserInputService" then INPUT else old:GetService(name)
		end,
	}
end
