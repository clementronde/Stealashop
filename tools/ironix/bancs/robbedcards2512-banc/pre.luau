-- Banc robbedcards2512 : compléments du faux Roblox (collé après hautecran/pre.luau : voit PROPS).
-- UDim2 qui s'additionne, se soustrait et se compare par valeur, comme dans Roblox.
do
	local MT = { __type = "UDim2" }
	local function make(xs, xo, ys, yo)
		return setmetatable({ X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }, MT)
	end
	MT.__add = function(a, b) return make(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end
	MT.__sub = function(a, b) return make(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset) end
	MT.__mul = function(a, k) return make(a.X.Scale * k, a.X.Offset * k, a.Y.Scale * k, a.Y.Offset * k) end -- tween simulé
	MT.__eq = function(a, b) return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset end
	UDim2 = {
		new = make,
		fromScale = function(x, y) return make(x, 0, y, 0) end,
		fromOffset = function(x, y) return make(0, x, 0, y) end,
	}
end
for k, v in { Font = "", TextStrokeTransparency = 1, TextColor3 = false } do -- ligne de repli de LockTrapController
	if PROPS.TextLabel[k] == nil then PROPS.TextLabel[k] = v end
end
PROPS.TextLabel.TextTruncate = "Enum.TextTruncate.None"
PROPS.TextLabel.TextScaled = PROPS.TextLabel.TextScaled or false
ISA.UITextSizeConstraint = ISA.UITextSizeConstraint or {}
PROPS.UITextSizeConstraint = { MinTextSize = 1, MaxTextSize = 100 }
-- Services lus par le vrai ContractChecker (partie « contrat »), en plus de ceux du faux Roblox.
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			if name == "AnimationClipProvider" then return { GetAnimationClipAsync = function() error("pas d'animation ici") end } end
			local service = old:GetService(name)
			if name == "CollectionService" and rawget(service, "GetAllTags") == nil then rawset(service, "GetAllTags", function() return {} end) end
			return service
		end,
	}
end
