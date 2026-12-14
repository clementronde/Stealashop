--!strict
-- ScrollTo (L-905, client ; module d'aide, le Loader ne le démarre pas) : fait défiler la liste (ScrollingFrame) qui
-- contient une carte pour que la carte soit au milieu de la fenêtre visible, sans sortir du canvas. Utilisé par
-- WeaponShopController.OpenOn et AuraShopController.OpenOn (BUY d'un bandeau Unlock : la boutique s'ouvre sur l'objet,
-- sans avoir à faire défiler). Seul CanvasPosition change, dans l'axe où la liste défile.
--
-- API :
--   ScrollTo.Target(itemStart, itemSize, listStart, canvasPos, window, canvas) -> number
--       un axe, en pixels : la position du canvas qui centre la carte ; entre 0 et canvas − window (règle seule, bancs).
--   ScrollTo.Show(item)   la carte `item` au centre de sa liste ; rien sans ScrollingFrame parent.

local ScrollTo = {}

function ScrollTo.Target(itemStart: number, itemSize: number, listStart: number, canvasPos: number, window: number, canvas: number): number
	local inCanvas = itemStart - listStart + canvasPos
	local target = inCanvas - (window - itemSize) / 2
	return math.clamp(target, 0, math.max(0, canvas - window))
end

function ScrollTo.Show(item: GuiObject)
	local found = item:FindFirstAncestorWhichIsA("ScrollingFrame")
	if found == nil then
		return
	end
	local list = found :: ScrollingFrame
	local window = list.AbsoluteWindowSize
	local canvas = list.AbsoluteCanvasSize
	local position = list.CanvasPosition
	local direction = list.ScrollingDirection
	local x = position.X
	local y = position.Y
	if direction ~= Enum.ScrollingDirection.Y then
		x = ScrollTo.Target(item.AbsolutePosition.X, item.AbsoluteSize.X, list.AbsolutePosition.X, position.X, window.X, canvas.X)
	end
	if direction ~= Enum.ScrollingDirection.X then
		y = ScrollTo.Target(item.AbsolutePosition.Y, item.AbsoluteSize.Y, list.AbsolutePosition.Y, position.Y, window.Y, canvas.Y)
	end
	list.CanvasPosition = Vector2.new(x, y)
end

return ScrollTo
