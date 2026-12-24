-- Banc hautlibre : compléments du faux Roblox (collé après ecransvol/pre.luau : voit PROPS).
UDim = UDim or { new = function(scale, offset) return { Scale = scale, Offset = offset } end }
for _, class in { "TextLabel", "TextButton" } do
	if PROPS[class].RichText == nil then
		PROPS[class].RichText = false
	end
end
if PROPS.ScreenGui.IgnoreGuiInset == nil then
	PROPS.ScreenGui.IgnoreGuiInset = false
end
